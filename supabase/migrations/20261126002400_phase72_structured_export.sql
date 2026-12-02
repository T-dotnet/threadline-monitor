create table public.data_export_records (
  id uuid primary key default gen_random_uuid(),
  requested_by uuid not null references public.profiles(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  export_kind text not null check (export_kind in ('patient_structured_record')),
  schema_version text not null,
  manifest jsonb not null check (jsonb_typeof(manifest)='object'),
  checksum text not null check (checksum ~ '^[a-f0-9]{64}$'),
  created_at timestamptz not null default now()
);
alter table public.data_export_records enable row level security;
create policy data_export_requester_read on public.data_export_records for select to authenticated using (requested_by=auth.uid() or private.is_admin());
revoke all on public.data_export_records from public,anon;
grant select on public.data_export_records to authenticated;

create function public.create_patient_data_export(p_patient_id uuid) returns jsonb language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; subject public.patients%rowtype; generated_at timestamptz := now(); payload jsonb; manifest jsonb; checksum_value text; export_id uuid;
begin
  select * into actor from public.profiles where id=auth.uid();
  select * into subject from public.patients where id=p_patient_id;
  if actor.id is null or subject.id is null or not private.can_access_patient(p_patient_id) then raise exception 'patient export access denied' using errcode='42501'; end if;
  payload := jsonb_build_object(
    'schema','threadline.monitor.patient-export.v1',
    'schemaVersion','1.0',
    'generatedAt',generated_at,
    'syntheticOnly',true,
    'subject',jsonb_build_object('id',subject.id,'givenName',subject.given_name,'birthYear',subject.birth_year,'trackingMode',subject.tracking_mode,'nextReviewDate',subject.next_review_date),
    'authority',jsonb_build_object('requestedBy',auth.uid(),'requesterRole',actor.role,'patientAccessVerified',true,'purpose','authorised_record_portability'),
    'careRelationships',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select clinician_id as "userId",care_role as role,status,created_at as "createdAt",revoked_at as "revokedAt" from public.care_relationships where patient_id=p_patient_id) t),
    'guardianRelationships',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select guardian_id as "userId",authority,status,created_at as "createdAt",revoked_at as "revokedAt" from public.guardian_relationships where patient_id=p_patient_id) t),
    'measurementSessions',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select s.id,s.request_id as "requestId",s.instrument_key as "instrumentKey",s.instrument_version as "instrumentVersion",s.definition_hash as "definitionHash",s.informant,s.status,s.context,s.started_at as "startedAt",s.submitted_at as "submittedAt",(select coalesce(jsonb_agg(jsonb_build_object('itemKey',r.item_key,'state',r.state,'rawValue',r.raw_value,'savedAt',r.saved_at) order by r.item_key),'[]'::jsonb) from public.measurement_responses r where r.session_id=s.id) as responses from public.measurement_sessions s where s.patient_id=p_patient_id) t),
    'measurementResults',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select id,session_id as "sessionId",instrument_key as "instrumentKey",instrument_version as "instrumentVersion",informant,observed_on as "observedOn",scoring_key as "scoringKey",scoring_version as "scoringVersion",values,answered_counts as "answeredCounts",calculation_provenance as "calculationProvenance" from public.measurement_results where patient_id=p_patient_id) t),
    'measurementBaselines',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select id,result_id as "resultId",measurement_import_id as "measurementImportId",baseline_type as "baselineType",confirmed_at as "confirmedAt",note from public.measurement_baselines where patient_id=p_patient_id and revoked_at is null) t),
    'measurementImports',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select id,exchange_id as "exchangeId",source_system as "sourceSystem",source_record_id as "sourceRecordId",source_version as "sourceVersion",instrument_key as "instrumentKey",instrument_version as "instrumentVersion",respondent,measured_at as "measuredAt",submitted_at as "submittedAt",definition_hash as "definitionHash",informant_identity as "informantIdentity",scoring_provenance as "scoringProvenance",sharing_authorisation as "sharingAuthorisation",patient_match_snapshot as "patientMatchSnapshot",original_import as "originalImport" from public.measurement_imports where patient_id=p_patient_id) t),
    'evidencePackages',case when actor.role='clinician' then (select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select id,package_id as "packageId",source_system as "sourceSystem",source_record_id as "sourceRecordId",source_version as "sourceVersion",package_kind as "packageKind",sharing_authorisation as "sharingAuthorisation",patient_match_snapshot as "patientMatchSnapshot",seal_snapshot as "sealSnapshot",imported_at as "importedAt" from public.evidence_imports where patient_id=p_patient_id) t) else '[]'::jsonb end,
    'evidenceItems',case when actor.role='clinician' then (select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select i.id,i.evidence_import_id as "importId",i.source_item_id as "sourceItemId",i.source_version as "sourceVersion",i.category,i.source_status as "sourceStatus",i.observed_at as "observedAt",i.recorded_at as "recordedAt",i.informant,i.provenance,i.collected_state as "collectedState",i.verification,i.payload,i.instrument_snapshot as "instrumentSnapshot",i.response_snapshot as "responseSnapshot",i.document_snapshot as "documentSnapshot",i.supersedes_source_item_id as "supersedesSourceItemId",i.relevance_status as "relevanceStatus",i.relevance_note as "relevanceNote" from public.evidence_import_items i where i.patient_id=p_patient_id) t) else '[]'::jsonb end,
    'medicationEvents',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select * from public.medication_events where patient_id=p_patient_id) t),
    'interventionEvents',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select * from public.intervention_events where patient_id=p_patient_id) t),
    'tolerabilityObservations',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select * from public.tolerability_observations where patient_id=p_patient_id) t),
    'physicalHealth',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select * from public.physical_health_measurements where patient_id=p_patient_id) t),
    'goals',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select * from public.personalised_goals where patient_id=p_patient_id) t),
    'goalProgress',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select * from public.goal_progress where patient_id=p_patient_id) t),
    'strengths',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select * from public.strength_reflections where patient_id=p_patient_id) t),
    'observations',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select * from public.everyday_observations where patient_id=p_patient_id) t),
    'reviews',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select id,review_type as "reviewType",status,configuration_key as "configurationKey",configuration_version as "configurationVersion",scheduled_on as "scheduledOn",started_at as "startedAt",approved_at as "approvedAt",previous_review_id as "previousReviewId" from public.review_instances where patient_id=p_patient_id) t),
    'reports',(select coalesce(jsonb_agg(to_jsonb(t)),'[]'::jsonb) from (select id,review_id as "reviewId",audience,version,status,title,content,source_snapshot as "sourceSnapshot",generation_provenance as "generationProvenance",evidence_snapshot as "evidenceSnapshot",approved_at as "approvedAt",supersedes_id as "supersedesId",sharing_status as "sharingStatus",shared_at as "sharedAt" from public.review_reports where patient_id=p_patient_id and (actor.role='clinician' or (actor.role='family' and audience='family' and status='approved' and sharing_status='shared'))) t)
  );
  manifest := jsonb_build_object(
    'measurementSessions',jsonb_array_length(payload->'measurementSessions'),
    'measurementResults',jsonb_array_length(payload->'measurementResults'),
    'measurementImports',jsonb_array_length(payload->'measurementImports'),
    'evidencePackages',jsonb_array_length(payload->'evidencePackages'),
    'evidenceItems',jsonb_array_length(payload->'evidenceItems'),
    'reports',jsonb_array_length(payload->'reports'),
    'documents',coalesce((select jsonb_agg(jsonb_build_object('id',id,'title',title,'audience',audience,'version',version,'status',status)) from public.review_reports where patient_id=p_patient_id and (actor.role='clinician' or (actor.role='family' and audience='family' and status='approved' and sharing_status='shared'))),'[]'::jsonb)
  );
  payload := payload || jsonb_build_object('manifest',manifest);
  checksum_value := encode(extensions.digest(convert_to(payload::text,'UTF8'),'sha256'),'hex');
  insert into public.data_export_records(requested_by,patient_id,export_kind,schema_version,manifest,checksum)
    values(auth.uid(),p_patient_id,'patient_structured_record','1.0',manifest,checksum_value) returning id into export_id;
  payload := payload || jsonb_build_object('exportId',export_id,'checksum',checksum_value);
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'patient_data_export_created',jsonb_build_object('export_id',export_id,'schema_version','1.0','checksum',checksum_value,'manifest',manifest));
  return payload;
end; $$;
revoke all on function public.create_patient_data_export(uuid) from public,anon;
grant execute on function public.create_patient_data_export(uuid) to authenticated;
