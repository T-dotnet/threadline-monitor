alter table public.measurement_imports
  add column if not exists exchange_id uuid,
  add column if not exists exported_at timestamptz,
  add column if not exists submitted_at timestamptz,
  add column if not exists measured_at timestamptz,
  add column if not exists definition_hash text,
  add column if not exists informant_identity jsonb not null default '{}'::jsonb check (jsonb_typeof(informant_identity) = 'object'),
  add column if not exists scoring_provenance jsonb not null default '{}'::jsonb check (jsonb_typeof(scoring_provenance) = 'object'),
  add column if not exists sharing_authorisation jsonb not null default '{}'::jsonb check (jsonb_typeof(sharing_authorisation) = 'object'),
  add column if not exists patient_match_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(patient_match_snapshot) = 'object');

create unique index if not exists measurement_import_exchange_id_unique
  on public.measurement_imports(exchange_id) where exchange_id is not null;

create or replace function public.import_measurement(p_patient_id uuid, p_import jsonb) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  result uuid;
  existing uuid;
  schema_version text := p_import->>'schemaVersion';
  sharing jsonb := coalesce(p_import->'sharingAuthorisation','{}'::jsonb);
  source_record text := p_import->>'sourceRecordId';
  source_version text := p_import->>'sourceVersion';
  source_system text := p_import->>'sourceSystem';
  respondent_role text;
begin
  perform private.require_patient_writer(p_patient_id,false);
  if p_import#>>'{subject,externalId}' <> p_patient_id::text or p_import#>>'{manifest,algorithm}' <> 'sha256' then
    raise exception 'invalid or mismatched measurement import';
  end if;
  if schema_version not in ('0.1','1.0') then raise exception 'unsupported measurement exchange contract'; end if;
  if schema_version = '1.0' and not ((sharing->'scope') ? 'monitor.measurement.import') then
    raise exception 'explicit measurement sharing authorisation required' using errcode='42501';
  end if;
  respondent_role := case when schema_version='1.0' then p_import#>>'{informant,role}' else p_import->>'respondent' end;
  if respondent_role not in ('parent','teacher','clinician','child') then raise exception 'invalid informant role'; end if;
  select id into existing from public.measurement_imports
    where measurement_imports.source_system=source_system and measurement_imports.source_record_id=source_record and measurement_imports.source_version=source_version;
  if existing is not null then
    insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'measurement_import_duplicate_prevented',jsonb_build_object('existing_import_id',existing,'source_system',source_system,'source_record_id',source_record,'source_version',source_version));
    return existing;
  end if;
  insert into public.measurement_imports(
    import_id,exchange_id,patient_id,source_system,source_record_id,source_version,schema_version,
    instrument_key,instrument_version,respondent,checksum,original_import,imported_by,
    exported_at,submitted_at,measured_at,definition_hash,informant_identity,scoring_provenance,
    sharing_authorisation,patient_match_snapshot
  ) values (
    coalesce((p_import->>'importId')::uuid,(p_import->>'exchangeId')::uuid),
    case when schema_version='1.0' then (p_import->>'exchangeId')::uuid else null end,
    p_patient_id,source_system,source_record,source_version,schema_version,
    p_import#>>'{instrument,key}',p_import#>>'{instrument,version}',respondent_role,
    p_import#>>'{manifest,checksum}',p_import,auth.uid(),
    nullif(p_import->>'exportedAt','')::timestamptz,nullif(p_import->>'submittedAt','')::timestamptz,
    coalesce(nullif(p_import->>'measuredAt','')::timestamptz,nullif(p_import->>'recordedAt','')::timestamptz),
    p_import#>>'{instrument,definitionHash}',coalesce(p_import->'informant',jsonb_build_object('role',respondent_role)),
    coalesce(p_import->'scoring','{}'::jsonb),sharing,
    jsonb_build_object('method','external_id_and_namespace','externalId',p_import#>>'{subject,externalId}','namespace',p_import#>>'{subject,namespace}','matchedPatientId',p_patient_id,'exact',true)
  ) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'measurement_exchange_imported',jsonb_build_object('import_id',result,'schema_version',schema_version,'source_system',source_system,'instrument_key',p_import#>>'{instrument,key}','instrument_version',p_import#>>'{instrument,version}','informant_role',respondent_role,'sharing_authorisation_reference',sharing->>'reference'));
  return result;
end; $$;

revoke all on function public.import_measurement(uuid,jsonb) from public, anon;
grant execute on function public.import_measurement(uuid,jsonb) to authenticated;
