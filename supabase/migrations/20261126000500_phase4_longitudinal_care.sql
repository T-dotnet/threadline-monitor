create type public.longitudinal_informant as enum ('parent', 'teacher', 'child', 'clinician');

create table public.clinical_reviews (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  reviewed_on date not null, summary text not null default '', contributor_id uuid not null references public.profiles(id),
  source_kind text not null, source_record_key text not null unique, source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'),
  created_at timestamptz not null default now()
);

create table public.medication_events (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  event_type text not null check (event_type in ('started', 'dose_changed', 'stopped', 'adherence_report')),
  medication_name text not null, formulation text not null default '', dose_value numeric, dose_unit text not null default '',
  schedule text not null default '', adherence text, reason text not null default '', occurred_on date not null,
  contributor_id uuid not null references public.profiles(id), source_kind text not null,
  source_record_key text not null unique, source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'),
  created_at timestamptz not null default now()
);

create table public.intervention_events (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  intervention_type text not null check (intervention_type in ('school_adjustment', 'psychological_support', 'parent_support', 'occupational_therapy', 'environmental', 'other')),
  title text not null, detail text not null default '', occurred_on date not null, ended_on date,
  contributor_id uuid not null references public.profiles(id), source_kind text not null,
  source_record_key text not null unique, source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'),
  created_at timestamptz not null default now(), check (ended_on is null or ended_on >= occurred_on)
);

create table public.tolerability_observations (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  symptom text not null, severity text not null check (severity in ('none', 'mild', 'moderate', 'marked', 'not_known')),
  observed_on date not null, informant public.longitudinal_informant not null, treatment_context text not null default '',
  is_baseline boolean not null default false, original_response jsonb not null check (jsonb_typeof(original_response) = 'object'),
  contributor_id uuid not null references public.profiles(id), source_kind text not null,
  source_record_key text not null unique, created_at timestamptz not null default now()
);

create table public.physical_health_measurements (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  observed_on date not null, height_cm numeric check (height_cm is null or height_cm between 20 and 250),
  weight_kg numeric check (weight_kg is null or weight_kg between 1 and 300),
  systolic_bp smallint check (systolic_bp is null or systolic_bp between 40 and 260),
  diastolic_bp smallint check (diastolic_bp is null or diastolic_bp between 20 and 180),
  heart_rate smallint check (heart_rate is null or heart_rate between 20 and 250), bmi numeric,
  calculation_provenance jsonb not null default '{}'::jsonb check (jsonb_typeof(calculation_provenance) = 'object'),
  context text not null default '', contributor_id uuid not null references public.profiles(id), source_kind text not null,
  source_record_key text not null unique, source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'),
  created_at timestamptz not null default now(),
  check (num_nonnulls(height_cm, weight_kg, systolic_bp, diastolic_bp, heart_rate) > 0)
);

create table public.personalised_goals (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  title text not null, description text not null default '', owner_type text not null check (owner_type in ('family_defined', 'clinician_agreed')),
  measurement_type text not null check (measurement_type in ('count', 'duration', 'frequency', 'numeric', 'rating', 'milestone', 'qualitative')),
  unit text not null default '', baseline_value jsonb not null default '{}'::jsonb, desired_outcome jsonb not null default '{}'::jsonb,
  target_date date, status text not null default 'active' check (status in ('active', 'achieved', 'paused', 'closed')),
  created_by uuid not null references public.profiles(id), source_kind text not null, source_record_key text not null unique,
  created_at timestamptz not null default now()
);

create table public.goal_progress (
  id uuid primary key default gen_random_uuid(), goal_id uuid not null references public.personalised_goals(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict, observed_on date not null,
  value jsonb not null, note text not null default '', contributor_id uuid not null references public.profiles(id),
  source_kind text not null, source_record_key text not null unique, created_at timestamptz not null default now()
);

create table public.strength_reflections (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  category text not null check (category in ('strength', 'interest', 'positive_experience', 'relationship', 'what_helps', 'support_strategy', 'child_priority')),
  reflection text not null, observed_on date not null, informant public.longitudinal_informant not null,
  contributor_id uuid not null references public.profiles(id), source_kind text not null, source_record_key text not null unique,
  source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'), created_at timestamptz not null default now()
);

create table public.everyday_observations (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  category text not null default 'everyday', observation_date date not null, observation text not null,
  informant public.longitudinal_informant not null, contributor_id uuid not null references public.profiles(id),
  version integer not null default 1 check (version > 0), supersedes_id uuid references public.everyday_observations(id) on delete restrict,
  correction_reason text not null default '', source_kind text not null, source_record_key text not null unique,
  source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'), submitted_at timestamptz not null default now()
);

create function private.prevent_longitudinal_change() returns trigger language plpgsql security definer set search_path = '' as $$
begin raise exception 'submitted longitudinal records are immutable' using errcode = '55000'; end; $$;

do $$ declare table_name text; begin
  foreach table_name in array array['clinical_reviews','medication_events','intervention_events','tolerability_observations','physical_health_measurements','personalised_goals','goal_progress','strength_reflections','everyday_observations'] loop
    execute format('alter table public.%I enable row level security', table_name);
    execute format('create policy %I on public.%I for select to authenticated using (private.can_access_patient(patient_id))', table_name || '_read', table_name);
    execute format('revoke all on public.%I from anon', table_name);
    execute format('grant select on public.%I to authenticated', table_name);
    execute format('create trigger %I before update or delete on public.%I for each row execute function private.prevent_longitudinal_change()', table_name || '_immutable', table_name);
  end loop;
end $$;

create function private.require_patient_writer(p_patient_id uuid, p_allow_family boolean default false) returns public.profiles
language plpgsql stable security definer set search_path = '' as $$
declare actor public.profiles%rowtype;
begin
  select * into actor from public.profiles where id = auth.uid();
  if not private.can_access_patient(p_patient_id) then raise exception 'patient access denied' using errcode = '42501'; end if;
  if actor.role = 'clinician' and actor.status = 'approved' then return actor; end if;
  if p_allow_family and actor.role = 'family' and actor.status = 'active' then return actor; end if;
  raise exception 'approved clinician access required' using errcode = '42501';
end; $$;
revoke all on function private.require_patient_writer(uuid, boolean) from public;
grant execute on function private.require_patient_writer(uuid, boolean) to authenticated;

create function public.record_clinical_review(p_patient_id uuid, p_reviewed_on date, p_summary text default '') returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype; snapshot jsonb;
begin actor := private.require_patient_writer(p_patient_id,false); snapshot := jsonb_build_object('reviewedOn',p_reviewed_on,'summary',coalesce(p_summary,''));
  insert into public.clinical_reviews(patient_id,reviewed_on,summary,contributor_id,source_kind,source_record_key,source_snapshot) values(p_patient_id,p_reviewed_on,coalesce(p_summary,''),auth.uid(),'clinician_entry',gen_random_uuid()::text,snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'clinical_review_recorded',jsonb_build_object('record_id',result)); return result; end; $$;

create function public.record_medication_event(p_patient_id uuid, p_event_type text, p_medication_name text, p_formulation text, p_dose_value numeric, p_dose_unit text, p_schedule text, p_adherence text, p_reason text, p_occurred_on date) returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype; snapshot jsonb;
begin
  actor := private.require_patient_writer(p_patient_id, false);
  snapshot := jsonb_build_object('eventType',p_event_type,'medicationName',btrim(p_medication_name),'formulation',coalesce(p_formulation,''),'doseValue',p_dose_value,'doseUnit',coalesce(p_dose_unit,''),'schedule',coalesce(p_schedule,''),'adherence',p_adherence,'reason',coalesce(p_reason,''),'occurredOn',p_occurred_on);
  insert into public.medication_events(patient_id,event_type,medication_name,formulation,dose_value,dose_unit,schedule,adherence,reason,occurred_on,contributor_id,source_kind,source_record_key,source_snapshot)
  values(p_patient_id,p_event_type,btrim(p_medication_name),coalesce(p_formulation,''),p_dose_value,coalesce(p_dose_unit,''),coalesce(p_schedule,''),p_adherence,coalesce(p_reason,''),p_occurred_on,auth.uid(),'clinician_entry',gen_random_uuid()::text,snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'medication_event_recorded',jsonb_build_object('record_id',result,'event_type',p_event_type)); return result;
end; $$;

create function public.record_intervention_event(p_patient_id uuid, p_intervention_type text, p_title text, p_detail text, p_occurred_on date, p_ended_on date default null) returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype; snapshot jsonb;
begin actor := private.require_patient_writer(p_patient_id,false); snapshot := jsonb_build_object('interventionType',p_intervention_type,'title',btrim(p_title),'detail',coalesce(p_detail,''),'occurredOn',p_occurred_on,'endedOn',p_ended_on);
  insert into public.intervention_events(patient_id,intervention_type,title,detail,occurred_on,ended_on,contributor_id,source_kind,source_record_key,source_snapshot) values(p_patient_id,p_intervention_type,btrim(p_title),coalesce(p_detail,''),p_occurred_on,p_ended_on,auth.uid(),'clinician_entry',gen_random_uuid()::text,snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'intervention_event_recorded',jsonb_build_object('record_id',result)); return result; end; $$;

create function public.record_tolerability_observation(p_patient_id uuid, p_symptom text, p_severity text, p_observed_on date, p_informant public.longitudinal_informant, p_treatment_context text default '', p_is_baseline boolean default false) returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype; original jsonb;
begin actor := private.require_patient_writer(p_patient_id,false); original := jsonb_build_object('symptom',btrim(p_symptom),'severity',p_severity,'informant',p_informant,'treatmentContext',coalesce(p_treatment_context,''),'isBaseline',p_is_baseline);
  insert into public.tolerability_observations(patient_id,symptom,severity,observed_on,informant,treatment_context,is_baseline,original_response,contributor_id,source_kind,source_record_key) values(p_patient_id,btrim(p_symptom),p_severity,p_observed_on,p_informant,coalesce(p_treatment_context,''),p_is_baseline,original,auth.uid(),'structured_observation',gen_random_uuid()::text) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'tolerability_observation_recorded',jsonb_build_object('record_id',result)); return result; end; $$;

create function public.record_physical_health(p_patient_id uuid, p_observed_on date, p_height_cm numeric default null, p_weight_kg numeric default null, p_systolic_bp smallint default null, p_diastolic_bp smallint default null, p_heart_rate smallint default null, p_context text default '') returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype; calculated_bmi numeric; provenance jsonb; snapshot jsonb;
begin actor := private.require_patient_writer(p_patient_id,false);
  if p_height_cm is not null and p_weight_kg is not null then calculated_bmi := round(p_weight_kg / power(p_height_cm / 100, 2), 2); provenance := jsonb_build_object('method','weight_kg / height_m^2','inputs',jsonb_build_object('heightCm',p_height_cm,'weightKg',p_weight_kg),'interpretation','none'); else provenance := jsonb_build_object('method','not_calculated','interpretation','none'); end if;
  snapshot := jsonb_build_object('observedOn',p_observed_on,'heightCm',p_height_cm,'weightKg',p_weight_kg,'systolicBp',p_systolic_bp,'diastolicBp',p_diastolic_bp,'heartRate',p_heart_rate,'context',coalesce(p_context,''));
  insert into public.physical_health_measurements(patient_id,observed_on,height_cm,weight_kg,systolic_bp,diastolic_bp,heart_rate,bmi,calculation_provenance,context,contributor_id,source_kind,source_record_key,source_snapshot) values(p_patient_id,p_observed_on,p_height_cm,p_weight_kg,p_systolic_bp,p_diastolic_bp,p_heart_rate,calculated_bmi,provenance,coalesce(p_context,''),auth.uid(),'clinician_entry',gen_random_uuid()::text,snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'physical_health_recorded',jsonb_build_object('record_id',result)); return result; end; $$;

create function public.create_personalised_goal(p_patient_id uuid, p_title text, p_description text, p_measurement_type text, p_unit text default '', p_target_date date default null) returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype; ownership text;
begin actor := private.require_patient_writer(p_patient_id,true); ownership := case when actor.role = 'family' then 'family_defined' else 'clinician_agreed' end;
  insert into public.personalised_goals(patient_id,title,description,owner_type,measurement_type,unit,target_date,created_by,source_kind,source_record_key) values(p_patient_id,btrim(p_title),coalesce(p_description,''),ownership,p_measurement_type,coalesce(p_unit,''),p_target_date,auth.uid(),case when actor.role='family' then 'family_entry' else 'clinician_entry' end,gen_random_uuid()::text) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'personalised_goal_created',jsonb_build_object('record_id',result,'owner_type',ownership)); return result; end; $$;

create function public.record_goal_progress(p_goal_id uuid, p_observed_on date, p_value jsonb, p_note text default '') returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; goal public.personalised_goals%rowtype; actor public.profiles%rowtype;
begin select * into goal from public.personalised_goals where id=p_goal_id; if goal.id is null then raise exception 'goal not found' using errcode='P0002'; end if; actor := private.require_patient_writer(goal.patient_id,true);
  insert into public.goal_progress(goal_id,patient_id,observed_on,value,note,contributor_id,source_kind,source_record_key) values(goal.id,goal.patient_id,p_observed_on,p_value,coalesce(p_note,''),auth.uid(),case when actor.role='family' then 'family_entry' else 'clinician_entry' end,gen_random_uuid()::text) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),goal.patient_id,'goal_progress_recorded',jsonb_build_object('record_id',result,'goal_id',goal.id)); return result; end; $$;

create function public.record_strength_reflection(p_patient_id uuid, p_category text, p_reflection text, p_observed_on date, p_informant public.longitudinal_informant) returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype; snapshot jsonb;
begin actor := private.require_patient_writer(p_patient_id,true); if actor.role='family' and p_informant <> 'parent' then raise exception 'family entries must use parent informant' using errcode='42501'; end if; snapshot := jsonb_build_object('category',p_category,'reflection',btrim(p_reflection),'observedOn',p_observed_on,'informant',p_informant);
  insert into public.strength_reflections(patient_id,category,reflection,observed_on,informant,contributor_id,source_kind,source_record_key,source_snapshot) values(p_patient_id,p_category,btrim(p_reflection),p_observed_on,p_informant,auth.uid(),case when actor.role='family' then 'family_entry' else 'clinician_entry' end,gen_random_uuid()::text,snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'strength_reflection_recorded',jsonb_build_object('record_id',result)); return result; end; $$;

create function public.record_everyday_observation(p_patient_id uuid, p_category text, p_observation_date date, p_observation text, p_informant public.longitudinal_informant, p_supersedes_id uuid default null, p_correction_reason text default '') returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype; prior public.everyday_observations%rowtype; next_version integer := 1; snapshot jsonb;
begin actor := private.require_patient_writer(p_patient_id,true); if actor.role='family' and p_informant <> 'parent' then raise exception 'family entries must use parent informant' using errcode='42501'; end if;
  if p_supersedes_id is not null then select * into prior from public.everyday_observations where id=p_supersedes_id and patient_id=p_patient_id; if prior.id is null or btrim(coalesce(p_correction_reason,''))='' then raise exception 'valid source and correction reason required'; end if; next_version := prior.version + 1; end if;
  snapshot := jsonb_build_object('category',coalesce(p_category,'everyday'),'observationDate',p_observation_date,'observation',btrim(p_observation),'informant',p_informant,'version',next_version,'supersedesId',p_supersedes_id);
  insert into public.everyday_observations(patient_id,category,observation_date,observation,informant,contributor_id,version,supersedes_id,correction_reason,source_kind,source_record_key,source_snapshot) values(p_patient_id,coalesce(nullif(btrim(p_category),''),'everyday'),p_observation_date,btrim(p_observation),p_informant,auth.uid(),next_version,p_supersedes_id,coalesce(p_correction_reason,''),case when actor.role='family' then 'family_entry' else 'clinician_entry' end,gen_random_uuid()::text,snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,case when p_supersedes_id is null then 'everyday_observation_recorded' else 'everyday_observation_corrected' end,jsonb_build_object('record_id',result,'supersedes_id',p_supersedes_id)); return result; end; $$;

revoke all on function public.record_clinical_review(uuid,date,text), public.record_medication_event(uuid,text,text,text,numeric,text,text,text,text,date), public.record_intervention_event(uuid,text,text,text,date,date), public.record_tolerability_observation(uuid,text,text,date,public.longitudinal_informant,text,boolean), public.record_physical_health(uuid,date,numeric,numeric,smallint,smallint,smallint,text), public.create_personalised_goal(uuid,text,text,text,text,date), public.record_goal_progress(uuid,date,jsonb,text), public.record_strength_reflection(uuid,text,text,date,public.longitudinal_informant), public.record_everyday_observation(uuid,text,date,text,public.longitudinal_informant,uuid,text) from public, anon;
grant execute on function public.record_clinical_review(uuid,date,text), public.record_medication_event(uuid,text,text,text,numeric,text,text,text,text,date), public.record_intervention_event(uuid,text,text,text,date,date), public.record_tolerability_observation(uuid,text,text,date,public.longitudinal_informant,text,boolean), public.record_physical_health(uuid,date,numeric,numeric,smallint,smallint,smallint,text), public.create_personalised_goal(uuid,text,text,text,text,date), public.record_goal_progress(uuid,date,jsonb,text), public.record_strength_reflection(uuid,text,text,date,public.longitudinal_informant), public.record_everyday_observation(uuid,text,date,text,public.longitudinal_informant,uuid,text) to authenticated;
