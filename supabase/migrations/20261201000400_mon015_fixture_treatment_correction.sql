-- MON-015 append-only synthetic treatment correction.
do $mon015$
declare actor_id uuid; target_patient uuid := '8eb7211f-099f-4568-a3b8-fe8887d51aeb';
begin
  if not exists (select 1 from public.patients where id=target_patient and is_synthetic=true) then raise notice 'MON-015 synthetic treatment correction skipped because the isolated fixture is absent'; return; end if;
  select created_by into actor_id from public.patients where id=target_patient;
  insert into public.medication_events(id,patient_id,event_type,medication_name,formulation,dose_value,dose_unit,schedule,adherence,reason,occurred_on,contributor_id,source_kind,source_record_key,source_snapshot,created_at)
  select values.replacement_id,source.patient_id,values.event_type,'Methylphenidate modified-release capsule','Modified-release capsule',values.dose_value,'mg',values.schedule,values.adherence,values.reason,source.occurred_on,source.contributor_id,'mon015_authorised_correction',source.source_record_key||':mon015-corrected',
    jsonb_build_object('originalRecordId',source.id,'originalSourceSnapshot',source.source_snapshot,'authority','product_owner_mon015','clinicalReviewStatus','provisional synthetic example pending final product-owner acceptance','syntheticOnly',true),source.created_at
  from (values
    ('8e5d2021-0307-44d4-9501-afeae1580e46'::uuid,'b6bf3551-40fc-4be1-9cf9-4aec91b7ba15'::uuid,'started',10::numeric,'10 mg each morning','Not assessed at treatment start','Treatment commenced following the recorded clinical decision.'),
    ('eedfb41e-4ad7-4736-8ed2-d35ea2c1d4cc'::uuid,'561b87d1-b893-4941-a6f0-b649f86688e6'::uuid,'dose_changed',20::numeric,'20 mg each morning','Recorded as taken as agreed','Dose increased during monitored titration after response and tolerability were reviewed.'),
    ('d52d8843-001e-460d-bbd6-6327103798ae'::uuid,'7ea0c73f-0a93-4b19-aead-1d9c195c4573'::uuid,'dose_changed',30::numeric,'30 mg each morning','Recorded as taken as agreed','Dose increased during monitored titration after response and tolerability were reviewed.'),
    ('f1266b0d-6822-47aa-9fe2-e90176a024c9'::uuid,'660752d2-3cbf-4647-ab86-a14f40d5bf55'::uuid,'adherence_report',30::numeric,'30 mg each morning','Family reported doses were taken as agreed','Adherence and tolerability were reviewed without changing the recorded dose.'),
    ('9a617a09-2ef0-4572-b814-b0bd49d37675'::uuid,'7591e58f-1568-4d2f-b48f-328073f546bd'::uuid,'dose_changed',20::numeric,'20 mg each morning','Recorded as taken as agreed','Dose reduced after clinician review because appetite and physical measures required further observation.'),
    ('e9f9c3c6-8901-4d4a-9dba-8a0cbe145dc3'::uuid,'9f783af2-93fd-4f27-9785-bb75a3d97c4d'::uuid,'adherence_report',20::numeric,'20 mg each morning','Family reported doses were taken as agreed','Current dose and adherence were recorded at the continuing-care review.')
  ) as values(original_id,replacement_id,event_type,dose_value,schedule,adherence,reason)
  join public.medication_events source on source.id=values.original_id and source.patient_id=target_patient on conflict (source_record_key) do nothing;
  insert into public.longitudinal_record_corrections(patient_id,record_type,original_record_id,replacement_record_id,reason,corrected_by,source_snapshot)
  select target_patient,'medication',values.original_id,values.replacement_id,'Authorised synthetic fixture correction: replace presentation placeholder with a coherent provisional treatment example.',actor_id,
    jsonb_build_object('originalRecordsUnchanged',true,'clinicalReviewStatus','provisional synthetic example pending final product-owner acceptance','syntheticOnly',true)
  from (values
    ('8e5d2021-0307-44d4-9501-afeae1580e46'::uuid,'b6bf3551-40fc-4be1-9cf9-4aec91b7ba15'::uuid),('eedfb41e-4ad7-4736-8ed2-d35ea2c1d4cc'::uuid,'561b87d1-b893-4941-a6f0-b649f86688e6'::uuid),
    ('d52d8843-001e-460d-bbd6-6327103798ae'::uuid,'7ea0c73f-0a93-4b19-aead-1d9c195c4573'::uuid),('f1266b0d-6822-47aa-9fe2-e90176a024c9'::uuid,'660752d2-3cbf-4647-ab86-a14f40d5bf55'::uuid),
    ('9a617a09-2ef0-4572-b814-b0bd49d37675'::uuid,'7591e58f-1568-4d2f-b48f-328073f546bd'::uuid),('e9f9c3c6-8901-4d4a-9dba-8a0cbe145dc3'::uuid,'9f783af2-93fd-4f27-9785-bb75a3d97c4d'::uuid)
  ) as values(original_id,replacement_id) where exists(select 1 from public.medication_events where id=values.replacement_id)
  on conflict (record_type,original_record_id) do nothing;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  select actor_id,target_patient,'mon015_synthetic_treatment_corrected_append_only',jsonb_build_object('recordCount',6,'originalRecordsUnchanged',true,'syntheticOnly',true)
  where not exists(select 1 from public.audit_events where action='mon015_synthetic_treatment_corrected_append_only' and patient_id=target_patient);
end;
$mon015$;
