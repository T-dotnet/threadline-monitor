-- Goal D3B item commit variable disambiguation.

create or replace function public.commit_thread_item(p_inbox_id uuid,p_item jsonb,p_status_assertion jsonb,p_receiver_document jsonb default null) returns uuid language plpgsql security definer set search_path='' as $$
declare inbox public.sync_inbox%rowtype; connection public.product_connections%rowtype; link public.external_subject_links%rowtype; v_grant jsonb; patient public.patients%rowtype; permission public.integration_export_permissions%rowtype; result uuid; existing uuid; clinical_status text; v_origin_system text; v_origin_namespace text; v_origin_record text; v_origin_version integer; v_source_subject_ref text; route jsonb; document jsonb;
begin
  select * into inbox from public.sync_inbox where id=p_inbox_id for update;
  if inbox.id is null or inbox.status<>'processing' or inbox.lease_expires_at<=clock_timestamp() then raise exception 'active inbox lease required' using errcode='42501'; end if;
  select * into connection from public.product_connections where id=inbox.connection_id for update;
  select * into link from public.external_subject_links where id=connection.external_subject_link_id for share;
  select * into patient from public.patients where id=connection.patient_id for share;
  select g.grant_snapshot into v_grant from public.connection_grants g where g.connection_id=connection.id and g.grant_version=connection.current_grant_version;
  if connection.status<>'active' or link.status<>'active' then raise exception 'connection or child link is not active' using errcode='42501'; end if;
  if not exists(select 1 from public.guardian_relationships where patient_id=patient.id and status='active') and not exists(select 1 from public.care_relationships where patient_id=patient.id and status='active') then raise exception 'receiver authority is no longer current' using errcode='42501'; end if;
  if p_item->>'schemaVersion'<>'1.1' or p_item->>'connectionId'<>connection.id::text or p_item->>'itemKey'<>inbox.item_key or (p_item->>'itemVersion')::integer<>inbox.item_version then raise exception 'item does not match the leased event'; end if;
  if p_item->>'confidentiality'<>'shareable' or p_item->>'releaseStatus'<>'released' then raise exception 'item is not eligible for sharing' using errcode='42501'; end if;
  if (p_item->>'grantVersion')::integer<>connection.current_grant_version or not ((v_grant->'categories') ? (p_item->>'category')) then raise exception 'current grant does not cover the item' using errcode='42501'; end if;
  if v_grant->>'selectionMode'='selected' and not ((v_grant->'selectedItemKeys') ? (p_item->>'itemKey')) then raise exception 'item is awaiting explicit approval' using errcode='42501'; end if;
  if p_item ? 'document' and coalesce((v_grant->>'includeDocuments')::boolean,false)=false then raise exception 'document transfer is not authorised' using errcode='42501'; end if;
  if p_status_assertion->>'connectionId'<>connection.id::text or p_status_assertion->>'itemKey'<>p_item->>'itemKey' or (p_status_assertion->>'itemVersion')::integer<>(p_item->>'itemVersion')::integer or (p_status_assertion->>'grantVersion')::integer<>connection.current_grant_version or coalesce((p_status_assertion->>'stillShareable')::boolean,false)=false or clock_timestamp()-(p_status_assertion->>'assertedAt')::timestamptz>interval '60 seconds' or (p_status_assertion->>'assertedAt')::timestamptz>clock_timestamp()+interval '5 seconds' then raise exception 'fresh source status assertion required' using errcode='42501'; end if;
  if p_item->>'instrumentKey' is not null then
    select * into permission from public.integration_export_permissions where source_system=connection.source_system and receiver_system='monitor' and instrument_key=p_item->>'instrumentKey' and instrument_version=p_item->>'instrumentVersion' and active=true and rights_status in ('approved_synthetic','approved') order by recorded_at desc limit 1;
    if permission.id is null then raise exception 'instrument export permission is not active' using errcode='42501'; end if;
    if (p_item#>'{payload,responses}') is not null and not permission.responses then raise exception 'response export is not permitted' using errcode='42501'; end if;
    if (p_item#>'{payload,scores}') is not null and not permission.scores then raise exception 'score export is not permitted' using errcode='42501'; end if;
    if (p_item#>'{payload,itemWording}') is not null and not permission.item_wording then raise exception 'item wording export is not permitted' using errcode='42501'; end if;
  end if;
  v_origin_system:=p_item#>>'{origin,originSystem}'; v_origin_namespace:=p_item#>>'{origin,originNamespace}'; v_origin_record:=p_item#>>'{origin,originRecordId}'; v_origin_version:=(p_item#>>'{origin,originVersion}')::integer; v_source_subject_ref:=p_item#>>'{origin,originSubjectRef}';
  if v_origin_system='snap5' and connection.source_system='navigator' and (p_item#>>'{onwardAuthorisation,allowedReceiver}'<>'monitor' or p_item#>>'{onwardAuthorisation,originConnectionId}' is null) then raise exception 'original SNAP-5 onward authorisation is required' using errcode='42501'; end if;
  if v_origin_system='snap5' and connection.source_system='navigator' and exists(select 1 from public.external_subject_links l where l.patient_id=patient.id and l.source_system='snap5' and l.status='active' and l.source_subject_ref<>v_source_subject_ref) then raise exception 'cross-route child identity conflict' using errcode='42501'; end if;
  route:=jsonb_build_object('connectionId',connection.id,'sourceSystem',connection.source_system,'receivedAt',clock_timestamp(),'itemKey',p_item->>'itemKey');
  select r.id into existing from public.received_item_versions r where r.patient_id=patient.id and r.origin_system=v_origin_system and r.origin_namespace=v_origin_namespace and r.origin_record_id=v_origin_record and r.origin_version=v_origin_version for update;
  if existing is not null then
    update public.received_item_versions set provenance_routes=case when provenance_routes @> jsonb_build_array(jsonb_build_object('connectionId',connection.id)) then provenance_routes else provenance_routes||jsonb_build_array(route) end where id=existing;
    result:=existing;
    perform private.thread_activity(patient.id,connection.id,'duplicate_prevented','system',jsonb_build_object('received_item_id',existing,'origin_system',v_origin_system,'origin_record_id',v_origin_record,'origin_version',v_origin_version));
    update public.sync_inbox set status='committed',lease_id=null,lease_expires_at=null,committed_at=clock_timestamp(),acknowledgement_status='duplicate',acknowledgement_reason='origin_version_already_received' where id=inbox.id;
    return result;
  end if;
  update public.received_item_versions set current_status='superseded',derivative_review_required=derivative_review_required or clinical_status='clinician_confirmed' or baseline_status<>'not_baseline'
  where patient_id=patient.id and received_item_versions.origin_system=v_origin_system and received_item_versions.origin_namespace=v_origin_namespace and received_item_versions.origin_record_id=v_origin_record and current_status='current';
  clinical_status:=case when patient.tracking_mode='family_independent' then 'family_provided_history' else 'awaiting_clinician_review' end;
  insert into public.received_item_versions(patient_id,connection_id,item_key,item_version,supersedes_version,contract,category,instrument_key,instrument_version,origin_system,origin_namespace,origin_record_id,origin_version,origin_content_sha256,origin_subject_ref,relay_chain,provenance_routes,clinical_status,item_snapshot,source_status_assertion,export_permissions_applied)
  values(patient.id,connection.id,p_item->>'itemKey',(p_item->>'itemVersion')::integer,nullif(p_item->>'supersedesVersion','')::integer,p_item->>'contract',p_item->>'category',p_item->>'instrumentKey',p_item->>'instrumentVersion',v_origin_system,v_origin_namespace,v_origin_record,v_origin_version,p_item#>>'{origin,originContentSha256}',v_source_subject_ref,coalesce(p_item#>'{origin,relayChain}','[]'::jsonb),jsonb_build_array(route),clinical_status,p_item,p_status_assertion,coalesce(p_item->'exportPermissionsApplied','[]'::jsonb)) returning id into result;
  if p_item ? 'document' then
    document:=p_item->'document';
    if document->>'classification'<>'synthetic' then raise exception 'real document transfer is not approved' using errcode='42501'; end if;
    if document->>'scanStatus'<>'clean' or p_receiver_document is null or p_receiver_document->>'scanStatus'<>'clean' then raise exception 'clean malware scan evidence is required' using errcode='42501'; end if;
    if (document->>'byteLength')::bigint>5242880 or document->>'mimeType' not in ('application/pdf','application/json','text/plain') or document->>'contentSha256'<>p_receiver_document->>'contentSha256' or (document->>'byteLength')::bigint<>(p_receiver_document->>'byteLength')::bigint then raise exception 'document integrity validation failed'; end if;
    insert into public.received_documents(received_item_version_id,patient_id,source_document_id,original_filename,mime_type,byte_length,content_sha256,classification,scan_status,scan_adapter_version,storage_bucket,storage_path,status)
    values(result,patient.id,(document->>'documentId')::uuid,document->>'originalFilename',document->>'mimeType',(document->>'byteLength')::bigint,document->>'contentSha256','synthetic','clean',p_receiver_document->>'scanAdapterVersion',p_receiver_document->>'storageBucket',p_receiver_document->>'storagePath','available');
  end if;
  update public.sync_inbox set status='committed',lease_id=null,lease_expires_at=null,committed_at=clock_timestamp(),acknowledgement_status='accepted' where id=inbox.id;
  update public.product_connections set feed_cursor=greatest(feed_cursor,inbox.seq),last_successful_sync_at=clock_timestamp(),failure_since=null where id=connection.id;
  perform private.thread_activity(patient.id,connection.id,'sync.item_committed','system',jsonb_build_object('received_item_id',result,'seq',inbox.seq,'item_key',p_item->>'itemKey','item_version',(p_item->>'itemVersion')::integer,'clinical_status',clinical_status,'original_release_at',p_item->>'releasedAt'));
  return result;
end;
$$;
