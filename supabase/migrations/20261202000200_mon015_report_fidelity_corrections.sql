-- MON-015 append-only correction of two conflicting synthetic medication entries.
do $mon015$
declare
  actor_id uuid;
  target_patient uuid := '8eb7211f-099f-4568-a3b8-fe8887d51aeb';
begin
  if not exists (select 1 from public.patients where id=target_patient and is_synthetic=true) then
    raise notice 'MON-015 medication reconciliation skipped because the isolated synthetic fixture is absent';
    return;
  end if;
  select created_by into actor_id from public.patients where id=target_patient;

  insert into public.medication_events(
    id,patient_id,event_type,medication_name,formulation,dose_value,dose_unit,schedule,adherence,reason,occurred_on,
    contributor_id,source_kind,source_record_key,source_snapshot,created_at)
  select values.replacement_id,source.patient_id,'adherence_report','Methylphenidate modified-release capsule','Modified-release capsule',20,'mg','20 mg each morning',
    'Current recorded dose confirmed','The current recorded dose was confirmed. No dose change was documented.',source.occurred_on,
    source.contributor_id,'mon015_authorised_correction',source.source_record_key||':fidelity-corrected',
    jsonb_build_object(
      'originalRecordId',source.id,
      'originalSourceSnapshot',source.source_snapshot,
      'authority','product_owner_mon015_final_report_fidelity',
      'correction','conflicting restart or dose-change presentation replaced with a neutral current-dose confirmation',
      'clinicalReviewStatus','provisional synthetic example pending qualified clinical approval',
      'syntheticOnly',true),source.created_at
  from (values
    ('f09c95d7-da7e-49bd-9b07-61b1a2534e99'::uuid,'5b6e1d82-9249-41ad-96f8-4ca2110fe5b1'::uuid),
    ('baa03d2e-bab9-4033-97e8-aca41e46cf27'::uuid,'c874f3ab-66aa-4965-a78a-55f762f08490'::uuid)
  ) as values(original_id,replacement_id)
  join public.medication_events source on source.id=values.original_id and source.patient_id=target_patient
  on conflict (source_record_key) do nothing;

  insert into public.longitudinal_record_corrections(patient_id,record_type,original_record_id,replacement_record_id,reason,corrected_by,source_snapshot)
  select target_patient,'medication',values.original_id,values.replacement_id,
    'Authorised synthetic fixture correction: remove the conflicting restart and later dose-change presentation while preserving the source record.',actor_id,
    jsonb_build_object('originalRecordsUnchanged',true,'clinicalReviewStatus','provisional synthetic example pending qualified clinical approval','syntheticOnly',true)
  from (values
    ('f09c95d7-da7e-49bd-9b07-61b1a2534e99'::uuid,'5b6e1d82-9249-41ad-96f8-4ca2110fe5b1'::uuid),
    ('baa03d2e-bab9-4033-97e8-aca41e46cf27'::uuid,'c874f3ab-66aa-4965-a78a-55f762f08490'::uuid)
  ) as values(original_id,replacement_id)
  where exists(select 1 from public.medication_events where id=values.replacement_id)
  on conflict (record_type,original_record_id) do nothing;

  insert into public.audit_events(actor_id,patient_id,action,detail)
  select actor_id,target_patient,'mon015_report_fidelity_medication_corrected_append_only',
    jsonb_build_object('recordCount',2,'originalRecordsUnchanged',true,'clinicalReviewStatus','pending qualified clinical approval','syntheticOnly',true)
  where not exists(
    select 1 from public.audit_events
    where action='mon015_report_fidelity_medication_corrected_append_only' and patient_id=target_patient
  );
end;
$mon015$;
