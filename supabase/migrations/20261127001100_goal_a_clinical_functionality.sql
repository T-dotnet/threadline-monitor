-- Product Completion Programme Goal A: neutral clinical recording and structured tolerability.
-- This migration adds no diagnosis, recommendation, threshold, triage or restricted instrument content.

create table public.clinical_information_records (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete cascade,
  record_type text not null check (record_type in (
    'assessment_coverage','diagnosis_history','symptom_summary','impairment_setting','cooccurring_condition',
    'medication_initiation','medication_response_review','cardiac_history_review','cardiovascular_exam',
    'medication_consent','misuse_diversion_review','poor_response_review','school_performance',
    'peer_relationships','mood_anxiety','daily_functioning'
  )),
  status text not null check (status in ('confirmed','reported','unknown','completed','not_completed','not_applicable','planned','in_progress','reviewed')),
  title text not null check (char_length(btrim(title)) between 1 and 160),
  detail text not null default '' check (char_length(detail) <= 4000),
  observed_on date not null,
  setting text not null default '' check (char_length(setting) <= 120),
  structured_data jsonb not null default '{}'::jsonb check (jsonb_typeof(structured_data)='object'),
  clinician_id uuid not null references public.profiles(id),
  source_kind text not null default 'clinician_record',
  source_record_key text not null unique,
  source_snapshot jsonb not null,
  created_at timestamptz not null default now()
);

create index clinical_information_patient_date_idx on public.clinical_information_records(patient_id, observed_on desc, created_at desc);
alter table public.clinical_information_records enable row level security;
create policy clinical_information_clinician_read on public.clinical_information_records for select to authenticated
using (private.is_patient_clinician(patient_id));

create or replace function public.record_clinical_information(
  p_patient_id uuid,
  p_record_type text,
  p_status text,
  p_title text,
  p_detail text,
  p_observed_on date,
  p_setting text default '',
  p_structured_data jsonb default '{}'::jsonb
) returns uuid
language plpgsql security definer set search_path=''
as $$
declare actor public.profiles; result uuid; snapshot jsonb;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.id is null or actor.role<>'clinician' or actor.status<>'approved' then
    raise exception 'approved clinician access required' using errcode='42501';
  end if;
  if not private.is_patient_clinician(p_patient_id) then
    raise exception 'clinician patient relationship required' using errcode='42501';
  end if;
  if p_record_type not in (
    'assessment_coverage','diagnosis_history','symptom_summary','impairment_setting','cooccurring_condition',
    'medication_initiation','medication_response_review','cardiac_history_review','cardiovascular_exam',
    'medication_consent','misuse_diversion_review','poor_response_review','school_performance',
    'peer_relationships','mood_anxiety','daily_functioning'
  ) then raise exception 'unsupported clinical information type'; end if;
  if p_status not in ('confirmed','reported','unknown','completed','not_completed','not_applicable','planned','in_progress','reviewed') then
    raise exception 'unsupported clinical information status';
  end if;
  if p_record_type='impairment_setting' and nullif(btrim(coalesce(p_setting,'')),'') is null then
    raise exception 'impairment setting is required';
  end if;
  if p_record_type in ('diagnosis_history','medication_consent') and p_status not in ('confirmed','reported','unknown','not_applicable') then
    raise exception 'confirmation record status is invalid';
  end if;
  if jsonb_typeof(coalesce(p_structured_data,'{}'::jsonb))<>'object' then raise exception 'structured data must be an object'; end if;
  snapshot:=jsonb_build_object(
    'recordType',p_record_type,'status',p_status,'title',btrim(p_title),'detail',coalesce(p_detail,''),
    'observedOn',p_observed_on,'setting',coalesce(p_setting,''),'structuredData',coalesce(p_structured_data,'{}'::jsonb),
    'boundary','clinician_recorded_fact_no_automated_interpretation'
  );
  insert into public.clinical_information_records(
    patient_id,record_type,status,title,detail,observed_on,setting,structured_data,clinician_id,source_record_key,source_snapshot
  ) values (
    p_patient_id,p_record_type,p_status,btrim(p_title),coalesce(p_detail,''),p_observed_on,coalesce(p_setting,''),
    coalesce(p_structured_data,'{}'::jsonb),auth.uid(),gen_random_uuid()::text,snapshot
  ) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),p_patient_id,'clinical_information_recorded',jsonb_build_object('record_id',result,'record_type',p_record_type,'status',p_status,'interpretation','none'));
  return result;
end $$;

alter table public.tolerability_observations
  add column observation_key text not null default 'other' check (observation_key in ('sleep','appetite','gastrointestinal','headache','chest_symptom','mood','other')),
  add column response_state text not null default 'answered' check (response_state in ('answered','not_collected','not_applicable','unknown')),
  add column impact text not null default 'not_known' check (impact in ('none','mild','moderate','marked','not_known')),
  add column notes text not null default '' check (char_length(notes)<=2000);

create or replace function public.record_tolerability_observation_v2(
  p_patient_id uuid,
  p_observation_key text,
  p_symptom text,
  p_response_state text,
  p_severity text,
  p_impact text,
  p_observed_on date,
  p_informant public.longitudinal_informant,
  p_treatment_context text default '',
  p_is_baseline boolean default false,
  p_notes text default ''
) returns uuid
language plpgsql security definer set search_path=''
as $$
declare actor public.profiles; result uuid; original jsonb; stored_severity text;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.id is null or actor.role<>'clinician' or actor.status<>'approved' or not private.is_patient_clinician(p_patient_id) then
    raise exception 'approved patient clinician access required' using errcode='42501';
  end if;
  if p_observation_key not in ('sleep','appetite','gastrointestinal','headache','chest_symptom','mood','other') then raise exception 'unsupported observation type'; end if;
  if p_response_state not in ('answered','not_collected','not_applicable','unknown') then raise exception 'unsupported response state'; end if;
  if p_response_state='answered' and p_severity not in ('none','mild','moderate','marked','not_known') then raise exception 'severity is required for an answered observation'; end if;
  if p_impact not in ('none','mild','moderate','marked','not_known') then raise exception 'unsupported impact'; end if;
  stored_severity:=case when p_response_state='answered' then p_severity else 'not_known' end;
  original:=jsonb_build_object(
    'observationKey',p_observation_key,'symptom',btrim(p_symptom),'responseState',p_response_state,
    'severity',case when p_response_state='answered' then p_severity else null end,'impact',p_impact,
    'observedOn',p_observed_on,'informant',p_informant,'treatmentContext',coalesce(p_treatment_context,''),
    'isBaseline',p_is_baseline,'notes',coalesce(p_notes,''),'instrument','threadline_structured_tolerability_v1',
    'validatedInstrument',false,'medicationCausalityInferred',false
  );
  insert into public.tolerability_observations(
    patient_id,symptom,severity,observed_on,informant,treatment_context,is_baseline,original_response,
    contributor_id,source_kind,source_record_key,observation_key,response_state,impact,notes
  ) values (
    p_patient_id,btrim(p_symptom),stored_severity,p_observed_on,p_informant,coalesce(p_treatment_context,''),p_is_baseline,original,
    auth.uid(),'threadline_structured_tolerability_v1',gen_random_uuid()::text,p_observation_key,p_response_state,p_impact,coalesce(p_notes,'')
  ) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),p_patient_id,'tolerability_observation_recorded',jsonb_build_object('record_id',result,'observation_key',p_observation_key,'response_state',p_response_state,'causality_inferred',false));
  return result;
end $$;

revoke all on table public.clinical_information_records from public,anon,authenticated;
grant select on table public.clinical_information_records to authenticated;
revoke all on function public.record_clinical_information(uuid,text,text,text,text,date,text,jsonb),public.record_tolerability_observation_v2(uuid,text,text,text,text,text,date,public.longitudinal_informant,text,boolean,text) from public,anon;
grant execute on function public.record_clinical_information(uuid,text,text,text,text,date,text,jsonb),public.record_tolerability_observation_v2(uuid,text,text,text,text,text,date,public.longitudinal_informant,text,boolean,text) to authenticated;

comment on table public.clinical_information_records is 'Append-only clinician-confirmed and reported information. It does not diagnose, recommend, triage or prescribe.';
comment on function public.record_tolerability_observation_v2(uuid,text,text,text,text,text,date,public.longitudinal_informant,text,boolean,text) is 'Threadline-authored structured observation, not a validated side-effect instrument and not a medication-causality assessment.';

create table public.growth_reference_configurations (
  configuration_key text not null,
  version text not null,
  display_name text not null,
  lifecycle_status text not null check (lifecycle_status in ('provisional_evaluation','clinically_approved','inactive')),
  is_active boolean not null default false,
  supported_indicators text[] not null,
  age_min_months numeric not null,
  age_max_months_exclusive numeric not null,
  dataset_manifest jsonb not null check (jsonb_typeof(dataset_manifest)='object'),
  methodology_manifest jsonb not null check (jsonb_typeof(methodology_manifest)='object'),
  source_references jsonb not null check (jsonb_typeof(source_references)='array'),
  limitation text not null,
  created_at timestamptz not null default now(),
  primary key(configuration_key,version)
);
create unique index one_active_growth_reference_configuration on public.growth_reference_configurations((is_active)) where is_active;
alter table public.growth_reference_configurations enable row level security;
create policy growth_reference_configuration_admin_read on public.growth_reference_configurations for select to authenticated using (private.is_admin());
insert into public.growth_reference_configurations(
  configuration_key,version,display_name,lifecycle_status,is_active,supported_indicators,age_min_months,age_max_months_exclusive,
  dataset_manifest,methodology_manifest,source_references,limitation
) values(
  'cdc-child-growth-provisional','2026-11-27','CDC child growth reference, provisional Monitor evaluation','provisional_evaluation',true,
  array['stature_for_age','weight_for_age','bmi_for_age'],24,240,
  jsonb_build_object(
    'stature',jsonb_build_object('version','CDC 2000 LMS','checksum','45130d2a9d7c50c54a47e7ba626b66c61d4554bc2d901198cedd9419a53f7251'),
    'weight',jsonb_build_object('version','CDC 2000 LMS','checksum','3406c9d125bcb69c062a9e84eb8c0209bfe9346542bdc1d308643750dcc241b7'),
    'bmi',jsonb_build_object('version','CDC 2000 LMS with December 2022 extended BMI','checksum','7f416a213157a5209bb6cbfd1b19292510248f3f31fe43c9ff63f6d8e39f7890')
  ),
  jsonb_build_object('age','days / 30.4375','stature','LMS with linear age interpolation','weight','LMS with linear age interpolation','bmi','LMS with CDC 2022 half-normal extension above P95'),
  jsonb_build_array('https://www.cdc.gov/growthcharts/percentile_data_files.htm','https://www.cdc.gov/nccdphp/dnpao/growthcharts/extended-growth-charts.html'),
  'Calculation implementation is technically verified for synthetic evaluation. Australian clinical suitability and release approval remain unresolved.'
);
revoke all on table public.growth_reference_configurations from public,anon,authenticated;
grant select on table public.growth_reference_configurations to authenticated;
comment on table public.growth_reference_configurations is 'Versioned, reversible physical-growth calculation configurations. Active does not mean clinically approved.';

-- These two functions are restricted to the Monitor Worker service role. The Worker authenticates the
-- application user, obtains patient context from the database, calculates from pinned CDC datasets and
-- writes the raw values and provenance together. Browsers cannot submit derived growth values directly.
create or replace function public.get_growth_patient_context(p_actor_id uuid,p_patient_id uuid)
returns table(date_of_birth date,growth_reference_sex text,reference_configuration jsonb)
language plpgsql security definer set search_path=''
as $$
begin
  if not exists(
    select 1 from public.profiles p join public.care_relationships c on c.clinician_id=p.id
    where p.id=p_actor_id and p.role='clinician' and p.status='approved' and c.patient_id=p_patient_id and c.status='active'
  ) then raise exception 'approved patient clinician access required' using errcode='42501'; end if;
  return query select p.date_of_birth,p.growth_reference_sex::text,
    (select jsonb_build_object(
      'configurationKey',g.configuration_key,'version',g.version,'lifecycleStatus',g.lifecycle_status,
      'supportedIndicators',g.supported_indicators,'ageMinimumMonths',g.age_min_months,
      'ageMaximumMonthsExclusive',g.age_max_months_exclusive,'datasetManifest',g.dataset_manifest,
      'methodologyManifest',g.methodology_manifest,'sourceReferences',g.source_references,'limitation',g.limitation
    ) from public.growth_reference_configurations g where g.is_active)
  from public.patients p where p.id=p_patient_id;
end $$;

create or replace function public.record_physical_health_server(
  p_actor_id uuid,p_patient_id uuid,p_observed_on date,p_height_cm numeric default null,p_weight_kg numeric default null,
  p_systolic_bp smallint default null,p_diastolic_bp smallint default null,p_heart_rate smallint default null,
  p_context text default '',p_growth jsonb default '{}'::jsonb
) returns uuid
language plpgsql security definer set search_path=''
as $$
declare patient public.patients; configuration public.growth_reference_configurations; result uuid; calculated_age numeric; calculated_bmi numeric; status text;
  height_z numeric; height_pct numeric; weight_z numeric; weight_pct numeric; bmi_z numeric; bmi_pct numeric;
begin
  if not exists(
    select 1 from public.profiles p join public.care_relationships c on c.clinician_id=p.id
    where p.id=p_actor_id and p.role='clinician' and p.status='approved' and c.patient_id=p_patient_id and c.status='active'
  ) then raise exception 'approved patient clinician access required' using errcode='42501'; end if;
  select * into patient from public.patients where id=p_patient_id;
  if patient.id is null then raise exception 'patient not found'; end if;
  select * into configuration from public.growth_reference_configurations where is_active;
  if p_observed_on>current_date then raise exception 'future physical measurements are not permitted'; end if;
  if p_height_cm is not null and (p_height_cm<30 or p_height_cm>250) then raise exception 'height outside supported recording bounds'; end if;
  if p_weight_kg is not null and (p_weight_kg<1 or p_weight_kg>350) then raise exception 'weight outside supported recording bounds'; end if;
  if (p_systolic_bp is null)<>(p_diastolic_bp is null) then raise exception 'blood pressure requires both values'; end if;
  calculated_age:=case when patient.date_of_birth is null then null else round(((p_observed_on-patient.date_of_birth)::numeric/30.4375),3) end;
  calculated_bmi:=case when p_height_cm is null or p_weight_kg is null then null else round(p_weight_kg/power(p_height_cm/100,2),2) end;
  status:=coalesce(p_growth->>'status','reference_not_eligible');
  if status='server_calculated' then
    if configuration.configuration_key is null then raise exception 'active growth reference configuration unavailable'; end if;
    if p_growth->>'configurationKey'<>configuration.configuration_key or p_growth->>'configurationVersion'<>configuration.version then raise exception 'growth reference configuration mismatch'; end if;
    if p_growth->>'authority'<>'cloudflare_worker' then raise exception 'untrusted growth authority'; end if;
    if calculated_age is null or abs(calculated_age-(p_growth->>'ageMonths')::numeric)>0.01 then raise exception 'growth age mismatch'; end if;
    if p_height_cm is not null then
      if p_growth#>>'{height,referenceChecksum}'<>configuration.dataset_manifest#>>'{stature,checksum}' then raise exception 'height reference checksum mismatch'; end if;
      height_z:=(p_growth#>>'{height,z}')::numeric;height_pct:=(p_growth#>>'{height,percentile}')::numeric;
    end if;
    if p_weight_kg is not null then
      if p_growth#>>'{weight,referenceChecksum}'<>configuration.dataset_manifest#>>'{weight,checksum}' then raise exception 'weight reference checksum mismatch'; end if;
      weight_z:=(p_growth#>>'{weight,z}')::numeric;weight_pct:=(p_growth#>>'{weight,percentile}')::numeric;
    end if;
    if calculated_bmi is not null then
      if p_growth#>>'{bmi,referenceChecksum}'<>configuration.dataset_manifest#>>'{bmi,checksum}' then raise exception 'BMI reference checksum mismatch'; end if;
      if abs(calculated_bmi-(p_growth#>>'{bmi,value}')::numeric)>0.02 then raise exception 'BMI calculation mismatch'; end if;
      bmi_z:=(p_growth#>>'{bmi,z}')::numeric;bmi_pct:=(p_growth#>>'{bmi,percentile}')::numeric;
    end if;
  else
    status:='reference_not_eligible';
  end if;
  insert into public.physical_health_measurements(
    patient_id,observed_on,height_cm,weight_kg,systolic_bp,diastolic_bp,heart_rate,bmi,age_months,
    height_z,height_percentile,weight_z,weight_percentile,bmi_z,bmi_percentile,calculation_provenance,growth_reference,
    context,contributor_id,source_kind,source_record_key,source_snapshot
  ) values(
    p_patient_id,p_observed_on,p_height_cm,p_weight_kg,p_systolic_bp,p_diastolic_bp,p_heart_rate,calculated_bmi,calculated_age,
    height_z,height_pct,weight_z,weight_pct,bmi_z,bmi_pct,
    jsonb_build_object('authority','cloudflare_worker','serverControlled',true,'ageMethod','days / 30.4375','bmiMethod','weight_kg / height_m^2','growthReferenceStatus',case when status='server_calculated' then 'verified' else status end,'clinicalApproval','provisional_not_approved','interpretation','none','clientDerivedValuesTrusted',false),
    case when status='server_calculated' then p_growth||jsonb_build_object('status','verified','calculationStatus','server_calculated','clinicalApproval','provisional_not_approved') else p_growth end,coalesce(p_context,''),p_actor_id,'server_controlled_physical_health',gen_random_uuid()::text,
    jsonb_build_object('observedOn',p_observed_on,'heightCm',p_height_cm,'weightKg',p_weight_kg,'systolicBp',p_systolic_bp,'diastolicBp',p_diastolic_bp,'heartRate',p_heart_rate,'context',coalesce(p_context,''),'growthReference',p_growth)
  ) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(p_actor_id,p_patient_id,'physical_health_recorded',jsonb_build_object('record_id',result,'server_controlled',true,'growth_reference_status',status,'interpretation','none'));
  return result;
end $$;

revoke all on function public.get_growth_patient_context(uuid,uuid),public.record_physical_health_server(uuid,uuid,date,numeric,numeric,smallint,smallint,smallint,text,jsonb) from public,anon,authenticated;
grant execute on function public.get_growth_patient_context(uuid,uuid),public.record_physical_health_server(uuid,uuid,date,numeric,numeric,smallint,smallint,smallint,text,jsonb) to service_role;
comment on function public.record_physical_health_server(uuid,uuid,date,numeric,numeric,smallint,smallint,smallint,text,jsonb) is 'Service-only persistence for pinned CDC calculations. It stores descriptive references without thresholds, flags or recommendations.';
