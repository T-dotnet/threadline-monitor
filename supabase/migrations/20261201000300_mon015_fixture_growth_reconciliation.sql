-- MON-015 append-only correction foundation and synthetic CDC fixture reconciliation.
create table if not exists public.longitudinal_record_corrections (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  record_type text not null check (record_type in ('physical_health','medication')),
  original_record_id uuid not null, replacement_record_id uuid not null,
  reason text not null check (btrim(reason)<>''), corrected_by uuid references public.profiles(id) on delete restrict,
  source_snapshot jsonb not null check (jsonb_typeof(source_snapshot)='object'), created_at timestamptz not null default now(),
  unique(record_type,original_record_id), unique(record_type,replacement_record_id), check (original_record_id<>replacement_record_id)
);
alter table public.longitudinal_record_corrections enable row level security;
create policy longitudinal_record_corrections_read on public.longitudinal_record_corrections for select to authenticated using (private.can_access_patient(patient_id));
revoke all on public.longitudinal_record_corrections from public,anon,authenticated;
grant select on public.longitudinal_record_corrections to authenticated;
create trigger longitudinal_record_corrections_immutable before update or delete on public.longitudinal_record_corrections for each row execute function private.prevent_longitudinal_change();

create or replace view public.current_physical_health_measurements with (security_invoker=true) as
select measurement.* from public.physical_health_measurements measurement where not exists (
  select 1 from public.longitudinal_record_corrections correction where correction.record_type='physical_health' and correction.original_record_id=measurement.id
);
create or replace view public.current_medication_events with (security_invoker=true) as
select event.* from public.medication_events event where not exists (
  select 1 from public.longitudinal_record_corrections correction where correction.record_type='medication' and correction.original_record_id=event.id
);
revoke all on public.current_physical_health_measurements,public.current_medication_events from public,anon;
grant select on public.current_physical_health_measurements,public.current_medication_events to authenticated;

do $mon015$
declare actor_id uuid; target_patient uuid := '8eb7211f-099f-4568-a3b8-fe8887d51aeb';
begin
  if not exists (select 1 from public.patients where id=target_patient and is_synthetic=true) then raise notice 'MON-015 synthetic growth reconciliation skipped because the isolated fixture is absent'; return; end if;
  select created_by into actor_id from public.patients where id=target_patient;
  insert into public.physical_health_measurements(
    id,patient_id,observed_on,height_cm,weight_kg,systolic_bp,diastolic_bp,heart_rate,bmi,age_months,height_z,height_percentile,weight_z,weight_percentile,bmi_z,bmi_percentile,
    calculation_provenance,growth_reference,context,contributor_id,source_kind,source_record_key,source_snapshot,record_status,created_at)
  select values.replacement_id,source.patient_id,source.observed_on,source.height_cm,source.weight_kg,source.systolic_bp,source.diastolic_bp,source.heart_rate,source.bmi,values.age_months,
    values.height_z,values.height_percentile,values.weight_z,values.weight_percentile,values.bmi_z,values.bmi_percentile,
    jsonb_build_object('serverControlled',true,'authority','mon015_governed_fixture_reconciliation','method','cdc-lms-linear-interp-v1','calculatedAt','2026-12-01T00:00:00Z','interpretation','descriptive_only','syntheticOnly',true),
    jsonb_build_object('status','verified','configurationKey','cdc-child-growth-provisional','configurationVersion','2026-11-27','clinicalApproval','provisional_not_approved','heightReference','cdc-2000','weightReference','cdc-2000','bmiReference','cdc-2022-extended-bmi','limitation','US reference population; no threshold or clinical interpretation'),
    source.context,source.contributor_id,'mon015_authorised_correction',source.source_record_key||':mon015-corrected',
    jsonb_build_object('originalRecordId',source.id,'originalSourceSnapshot',source.source_snapshot,'authority','product_owner_mon015','syntheticOnly',true),'active',source.created_at
  from (values
    ('6c185409-de0c-4e72-847b-19909e64edf2'::uuid,'d6b37965-3cf2-47a1-8b5d-9186d75555c1'::uuid,109.569::numeric,-0.0333::numeric,48.67::numeric,0.2424::numeric,59.58::numeric,0.3123::numeric,62.26::numeric),
    ('20e3b33c-030a-4c9f-9d62-1f6a863aa043'::uuid,'e6e7b597-6a35-4185-b81f-fb6bb4ebfa35'::uuid,110.259::numeric,-0.0336::numeric,48.66::numeric,0.1678::numeric,56.66::numeric,0.2083::numeric,58.25::numeric),
    ('3a697152-a9d9-4b51-a326-67b16015f0ad'::uuid,'b9c071ea-9606-48ef-aa65-a4a34876ed83'::uuid,110.949::numeric,-0.0337::numeric,48.66::numeric,0.0132::numeric,50.53::numeric,-0.0164::numeric,49.34::numeric),
    ('2ed9ca64-6eb3-4163-b810-418e9233b90f'::uuid,'9f509915-7587-44c0-8758-4a849d17e86e'::uuid,111.639::numeric,-0.0335::numeric,48.67::numeric,-0.1271::numeric,44.94::numeric,-0.2281::numeric,40.98::numeric),
    ('6af5fdb4-1b36-48e1-9a18-5ba349677c9a'::uuid,'6a29103d-668d-43c6-86b9-c7284067b895'::uuid,112.329::numeric,-0.0330::numeric,48.69::numeric,-0.0825::numeric,46.71::numeric,-0.1558::numeric,43.81::numeric),
    ('00dadd84-e742-457a-a47e-db6bef50995c'::uuid,'0091d58d-065e-4b00-95fa-a641c9829246'::uuid,113.248::numeric,-0.0476::numeric,48.10::numeric,-0.0325::numeric,48.70::numeric,-0.0623::numeric,47.51::numeric)
  ) as values(original_id,replacement_id,age_months,height_z,height_percentile,weight_z,weight_percentile,bmi_z,bmi_percentile)
  join public.physical_health_measurements source on source.id=values.original_id and source.patient_id=target_patient on conflict (source_record_key) do nothing;
  insert into public.longitudinal_record_corrections(patient_id,record_type,original_record_id,replacement_record_id,reason,corrected_by,source_snapshot)
  select target_patient,'physical_health',values.original_id,values.replacement_id,'Authorised synthetic fixture correction: calculate pinned CDC descriptive centiles through the verified methodology.',actor_id,
    jsonb_build_object('method','cdc-lms-linear-interp-v1','clinicalApproval','provisional_not_approved','syntheticOnly',true)
  from (values
    ('6c185409-de0c-4e72-847b-19909e64edf2'::uuid,'d6b37965-3cf2-47a1-8b5d-9186d75555c1'::uuid),('20e3b33c-030a-4c9f-9d62-1f6a863aa043'::uuid,'e6e7b597-6a35-4185-b81f-fb6bb4ebfa35'::uuid),
    ('3a697152-a9d9-4b51-a326-67b16015f0ad'::uuid,'b9c071ea-9606-48ef-aa65-a4a34876ed83'::uuid),('2ed9ca64-6eb3-4163-b810-418e9233b90f'::uuid,'9f509915-7587-44c0-8758-4a849d17e86e'::uuid),
    ('6af5fdb4-1b36-48e1-9a18-5ba349677c9a'::uuid,'6a29103d-668d-43c6-86b9-c7284067b895'::uuid),('00dadd84-e742-457a-a47e-db6bef50995c'::uuid,'0091d58d-065e-4b00-95fa-a641c9829246'::uuid)
  ) as values(original_id,replacement_id) where exists(select 1 from public.physical_health_measurements where id=values.replacement_id)
  on conflict (record_type,original_record_id) do nothing;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  select actor_id,target_patient,'mon015_fixture_growth_corrected_append_only',jsonb_build_object('recordCount',6,'method','cdc-lms-linear-interp-v1','originalRecordsUnchanged',true,'syntheticOnly',true)
  where not exists(select 1 from public.audit_events where action='mon015_fixture_growth_corrected_append_only' and patient_id=target_patient);
end;
$mon015$;
