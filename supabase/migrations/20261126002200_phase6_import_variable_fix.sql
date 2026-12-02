create or replace function public.import_measurement(p_patient_id uuid,p_import jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare
  v_result uuid; v_existing uuid; v_schema text:=p_import->>'schemaVersion'; v_sharing jsonb:=coalesce(p_import->'sharingAuthorisation','{}'::jsonb);
  v_source_record text:=p_import->>'sourceRecordId'; v_source_version text:=p_import->>'sourceVersion'; v_source_system text:=p_import->>'sourceSystem'; v_respondent text;
begin
  perform private.require_patient_writer(p_patient_id,false);
  if p_import#>>'{subject,externalId}'<>p_patient_id::text or p_import#>>'{manifest,algorithm}'<>'sha256' then raise exception 'invalid or mismatched measurement import'; end if;
  if v_schema not in ('0.1','1.0') then raise exception 'unsupported measurement exchange contract'; end if;
  if v_schema='1.0' and not ((v_sharing->'scope') ? 'monitor.measurement.import') then raise exception 'explicit measurement sharing authorisation required' using errcode='42501'; end if;
  v_respondent:=case when v_schema='1.0' then p_import#>>'{informant,role}' else p_import->>'respondent' end;
  if v_respondent not in ('parent','teacher','clinician','child') then raise exception 'invalid informant role'; end if;
  select mi.id into v_existing from public.measurement_imports mi where mi.source_system=v_source_system and mi.source_record_id=v_source_record and mi.source_version=v_source_version;
  if v_existing is not null then insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'measurement_import_duplicate_prevented',jsonb_build_object('existing_import_id',v_existing,'source_system',v_source_system,'source_record_id',v_source_record,'source_version',v_source_version)); return v_existing; end if;
  insert into public.measurement_imports(import_id,exchange_id,patient_id,source_system,source_record_id,source_version,schema_version,instrument_key,instrument_version,respondent,checksum,original_import,imported_by,exported_at,submitted_at,measured_at,definition_hash,informant_identity,scoring_provenance,sharing_authorisation,patient_match_snapshot)
  values(coalesce((p_import->>'importId')::uuid,(p_import->>'exchangeId')::uuid),case when v_schema='1.0' then (p_import->>'exchangeId')::uuid else null end,p_patient_id,v_source_system,v_source_record,v_source_version,v_schema,p_import#>>'{instrument,key}',p_import#>>'{instrument,version}',v_respondent,p_import#>>'{manifest,checksum}',p_import,auth.uid(),nullif(p_import->>'exportedAt','')::timestamptz,nullif(p_import->>'submittedAt','')::timestamptz,coalesce(nullif(p_import->>'measuredAt','')::timestamptz,nullif(p_import->>'recordedAt','')::timestamptz),p_import#>>'{instrument,definitionHash}',coalesce(p_import->'informant',jsonb_build_object('role',v_respondent)),coalesce(p_import->'scoring','{}'::jsonb),v_sharing,jsonb_build_object('method','external_id_and_namespace','externalId',p_import#>>'{subject,externalId}','namespace',p_import#>>'{subject,namespace}','matchedPatientId',p_patient_id,'exact',true)) returning id into v_result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'measurement_exchange_imported',jsonb_build_object('import_id',v_result,'schema_version',v_schema,'source_system',v_source_system,'instrument_key',p_import#>>'{instrument,key}','instrument_version',p_import#>>'{instrument,version}','informant_role',v_respondent,'sharing_authorisation_reference',v_sharing->>'reference'));
  return v_result;
end; $$;

create or replace function public.import_evidence_package(p_patient_id uuid,p_package jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare
  v_result uuid; v_existing uuid; v_item jsonb; v_schema text:=p_package->>'schemaVersion'; v_source_system text:=p_package->>'sourceSystem';
  v_source_record text:=p_package->>'sourceRecordId'; v_source_version text:=p_package->>'sourceVersion'; v_category text; v_role text;
begin
  perform private.require_patient_writer(p_patient_id,false);
  if p_package#>>'{subject,externalId}'<>p_patient_id::text or p_package#>>'{manifest,algorithm}'<>'sha256' then raise exception 'invalid or mismatched Evidence Package'; end if;
  if v_schema not in ('0.1','1.0') then raise exception 'unsupported Evidence Package contract'; end if;
  if v_schema='0.1' and not ((p_package#>'{consent,scope}') ? 'evidence.import') then raise exception 'evidence import consent required' using errcode='42501'; end if;
  if v_schema='1.0' and not ((p_package#>'{sharingAuthorisation,scope}') ? 'monitor.evidence.import') then raise exception 'explicit evidence sharing authorisation required' using errcode='42501'; end if;
  select ei.id into v_existing from public.evidence_imports ei where ei.source_system=v_source_system and ei.source_record_id=v_source_record and ei.source_version=v_source_version;
  if v_existing is not null then insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'evidence_import_duplicate_prevented',jsonb_build_object('existing_import_id',v_existing,'source_system',v_source_system,'source_record_id',v_source_record,'source_version',v_source_version)); return v_existing; end if;
  insert into public.evidence_imports(package_id,patient_id,source_system,source_record_id,source_version,schema_version,checksum,original_package,imported_by,package_kind,sharing_authorisation,patient_match_snapshot,seal_snapshot)
  values((p_package->>'packageId')::uuid,p_patient_id,v_source_system,v_source_record,v_source_version,v_schema,p_package#>>'{manifest,checksum}',p_package,auth.uid(),coalesce(p_package->>'packageKind','legacy_evidence_package'),coalesce(p_package->'sharingAuthorisation',p_package->'consent','{}'::jsonb),jsonb_build_object('method','external_id_and_namespace','externalId',p_package#>>'{subject,externalId}','namespace',p_package#>>'{subject,namespace}','matchedPatientId',p_patient_id,'exact',true),coalesce(p_package->'seal','{}'::jsonb)) returning id into v_result;
  for v_item in select value from jsonb_array_elements(p_package->'items') loop
    v_category:=case when v_schema='1.0' then v_item->>'category' else 'legacy_item' end;
    v_role:=case when v_schema='1.0' then v_item#>>'{informant,role}' else v_item#>>'{reporter,role}' end;
    insert into public.evidence_import_items(evidence_import_id,patient_id,source_item_id,source_version,category,source_status,observed_at,recorded_at,informant,provenance,collected_state,verification,payload,instrument_snapshot,response_snapshot,document_snapshot,supersedes_source_item_id)
    values(v_result,p_patient_id,v_item->>'sourceItemId',v_item->>'sourceVersion',v_category,coalesce(v_item->>'status','final'),nullif(v_item->>'observedAt','')::timestamptz,(v_item->>'recordedAt')::timestamptz,coalesce(v_item->'informant',v_item->'reporter','{}'::jsonb),coalesce(v_item->>'provenance','seed'),v_item->>'collectedState',v_item->>'verification',coalesce(v_item->'payload','{}'::jsonb),coalesce(v_item->'instrument','{}'::jsonb),coalesce(v_item->'responses','[]'::jsonb),coalesce(v_item->'sourceDocument','{}'::jsonb),v_item->>'supersedesSourceItemId');
    if v_category='historical_measurement' and jsonb_typeof(v_item->'instrument')='object' and jsonb_typeof(v_item->'responses')='array' then
      insert into public.measurement_imports(import_id,patient_id,source_system,source_record_id,source_version,schema_version,instrument_key,instrument_version,respondent,checksum,original_import,imported_by,measured_at,definition_hash,informant_identity,scoring_provenance,sharing_authorisation,patient_match_snapshot)
      values(gen_random_uuid(),p_patient_id,v_source_system,v_source_record||':'||(v_item->>'sourceItemId'),v_item->>'sourceVersion','1.0-evidence',v_item#>>'{instrument,key}',v_item#>>'{instrument,version}',v_role,p_package#>>'{manifest,checksum}',jsonb_build_object('schemaVersion','1.0-evidence','sourceSystem',v_source_system,'sourceRecordId',v_source_record||':'||(v_item->>'sourceItemId'),'sourceVersion',v_item->>'sourceVersion','measuredAt',v_item->>'observedAt','instrument',v_item->'instrument','respondent',v_role,'informant',v_item->'informant','scoring',coalesce(v_item#>'{payload,scoring}','{}'::jsonb)||jsonb_build_object('methodologyKey',v_item#>>'{instrument,scoringMethodologyKey}','methodologyVersion',v_item#>>'{instrument,scoringMethodologyVersion}'),'responses',v_item->'responses','sharingAuthorisation',p_package->'sharingAuthorisation','sourceEvidencePackageId',v_result),auth.uid(),nullif(v_item->>'observedAt','')::timestamptz,v_item#>>'{instrument,definitionHash}',v_item->'informant',coalesce(v_item#>'{payload,scoring}','{}'::jsonb),p_package->'sharingAuthorisation',jsonb_build_object('method','evidence_package_subject_match','matchedPatientId',p_patient_id,'exact',true)) on conflict(source_system,source_record_id,source_version) do nothing;
    end if;
  end loop;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'evidence_package_imported',jsonb_build_object('import_id',v_result,'schema_version',v_schema,'package_kind',coalesce(p_package->>'packageKind','legacy_evidence_package'),'item_count',jsonb_array_length(p_package->'items'),'sharing_authorisation_reference',p_package#>>'{sharingAuthorisation,reference}'));
  return v_result;
end; $$;

revoke all on function public.import_measurement(uuid,jsonb),public.import_evidence_package(uuid,jsonb) from public,anon;
grant execute on function public.import_measurement(uuid,jsonb),public.import_evidence_package(uuid,jsonb) to authenticated;
