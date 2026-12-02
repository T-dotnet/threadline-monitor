create function public.preview_thread_connection_request(p_code_sha256 text,p_source_system text) returns jsonb language plpgsql stable security definer set search_path='' as $$
declare request public.thread_connection_requests%rowtype;
begin
  if p_code_sha256!~'^[a-f0-9]{64}$' or p_source_system not in ('snap5','navigator') then return jsonb_build_object('code','invalid'); end if;
  select * into request from public.thread_connection_requests where request_code_sha256=p_code_sha256 and source_system=p_source_system;
  if request.id is null then return jsonb_build_object('code','not_found'); end if;
  if request.status<>'issued' or request.expires_at<=clock_timestamp() then return jsonb_build_object('code','gone'); end if;
  return jsonb_build_object('code','ok','schemaVersion','1.0','connectionRequestId',request.id,'sourceSystem',request.source_system,'receiverSystem','monitor','suggestedCategories',request.suggested_categories,'expiresAt',request.expires_at);
end; $$;

create function public.validate_thread_connection_request(p_request_id uuid,p_patient_id uuid,p_source_system text) returns boolean language plpgsql stable security definer set search_path='' as $$
begin
  return exists(select 1 from public.thread_connection_requests r where r.id=p_request_id and r.patient_id=p_patient_id and r.source_system=p_source_system and r.status='issued' and r.expires_at>clock_timestamp() and private.can_access_patient(r.patient_id));
end; $$;

create function public.commit_thread_control_event(p_inbox_id uuid) returns void language plpgsql security definer set search_path='' as $$
declare inbox public.sync_inbox%rowtype; connection public.product_connections%rowtype; control jsonb; grant_version integer;
begin
  select * into inbox from public.sync_inbox where id=p_inbox_id and status='processing' and lease_expires_at>clock_timestamp() for update;
  if inbox.id is null then raise exception 'active inbox lease required' using errcode='42501'; end if;
  select * into connection from public.product_connections where id=inbox.connection_id for update;
  control:=coalesce(inbox.event_snapshot->'control','{}'::jsonb);
  if inbox.event_type='grant.changed' then
    grant_version:=(control->>'grantVersion')::integer;
    if grant_version<>connection.current_grant_version+1 or control->>'changeKind' not in ('expansion','narrowing','mode_change') then raise exception 'invalid grant transition'; end if;
    insert into public.connection_grants(connection_id,grant_version,grant_snapshot,change_kind,approved_by,approved_role,authority_basis,approved_at,recent_auth_at)
    values(connection.id,grant_version,control,control->>'changeKind',connection.established_by,'family','active SNAP-5 parent session',(control->>'approvedAt')::timestamptz,(control->>'recentAuthAt')::timestamptz);
    update public.product_connections set current_grant_version=grant_version where id=connection.id;
    perform private.thread_activity(connection.patient_id,connection.id,'connection.grant_changed','source',jsonb_build_object('grant_version',grant_version,'change_kind',control->>'changeKind'));
  elsif inbox.event_type='item.withdrawn' then
    update public.received_item_versions set current_status='withdrawn',derivative_review_required=derivative_review_required or clinical_status='clinician_confirmed' or baseline_status<>'not_baseline'
    where connection_id=connection.id and item_key=inbox.item_key and item_version=inbox.item_version and current_status='current';
    update public.received_documents set status='withdrawn' where received_item_version_id in (select id from public.received_item_versions where connection_id=connection.id and item_key=inbox.item_key and item_version=inbox.item_version);
    perform private.thread_activity(connection.patient_id,connection.id,'sync.item_withdrawn','source',jsonb_build_object('item_key',inbox.item_key,'item_version',inbox.item_version,'reason',control->>'reason'));
  elsif inbox.event_type='connection.disconnected' then
    update public.product_connections set status='disconnected',disconnected_at=clock_timestamp(),disconnected_reason=left(coalesce(control->>'reason','Disconnected at source'),500),remote_revoke_status='accepted' where id=connection.id;
    update public.external_subject_links set status='revoked',revoked_at=clock_timestamp() where id=connection.external_subject_link_id and status='active';
  else raise exception 'unsupported control event';
  end if;
  update public.sync_inbox set status='committed',lease_id=null,lease_expires_at=null,committed_at=clock_timestamp(),acknowledgement_status='accepted' where id=inbox.id;
  update public.product_connections set feed_cursor=greatest(feed_cursor,inbox.seq),last_successful_sync_at=clock_timestamp() where id=connection.id;
end; $$;

revoke all on function public.preview_thread_connection_request(text,text),public.validate_thread_connection_request(uuid,uuid,text),public.commit_thread_control_event(uuid) from public,anon,authenticated;
grant execute on function public.preview_thread_connection_request(text,text),public.commit_thread_control_event(uuid) to service_role;
grant execute on function public.validate_thread_connection_request(uuid,uuid,text) to authenticated;

do $$ declare procedure_record record; begin
  for procedure_record in select p.oid::regprocedure as signature from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' loop
    execute format('revoke execute on function %s from public, anon',procedure_record.signature);
  end loop;
end $$;
grant execute on function public.get_collection_invitation(text),public.start_invited_measurement_session(text,jsonb),public.save_invited_measurement_response(text,text,public.response_state,jsonb),public.submit_invited_measurement_session(text,date) to anon;
