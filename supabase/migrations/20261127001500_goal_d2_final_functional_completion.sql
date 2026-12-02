-- Goal D2 final functional completion foundations.
-- All clinical configurations remain provisional and synthetic-only pending specialist review.

create table public.sleep_records (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null unique references public.patients(id) on delete restrict,
  status text not null default 'active' check (status in ('active','paused','closed')),
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now()
);

create table public.sleep_observations (
  id uuid primary key default gen_random_uuid(),
  sleep_record_id uuid not null references public.sleep_records(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  observed_on date not null,
  informant public.longitudinal_informant not null,
  response_state text not null check (response_state in ('answered','not_observed','not_sure','declined','not_applicable')),
  sleep_latency_band text check (sleep_latency_band is null or sleep_latency_band in ('under_15_minutes','15_to_30_minutes','31_to_60_minutes','over_60_minutes','not_known')),
  bedtime time,
  wake_time time,
  context text not null default '',
  stage_key text,
  linked_medication_event_id uuid references public.medication_events(id) on delete restrict,
  baseline_status text not null default 'not_baseline' check (baseline_status in ('confirmed_treatment_baseline','historical_unconfirmed','not_baseline')),
  source_kind text not null,
  source_record_key text not null unique,
  source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'),
  contributor_id uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  check (response_state <> 'answered' or sleep_latency_band is not null or bedtime is not null or wake_time is not null or btrim(context) <> '')
);

create table public.sleep_layer_activations (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  layer_key text not null check (layer_key in ('brief_observation','seven_night_diary','promis_sleep_disturbance','promis_sleep_impairment','cshq')),
  status text not null default 'active' check (status in ('active','completed','cancelled')),
  activated_on date not null default current_date,
  due_on date,
  rationale text not null,
  governance_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(governance_snapshot) = 'object'),
  activated_by uuid not null references public.profiles(id) on delete restrict,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  check (due_on is null or due_on >= activated_on)
);

create table public.sleep_diary_entries (
  id uuid primary key default gen_random_uuid(),
  activation_id uuid not null references public.sleep_layer_activations(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  diary_date date not null,
  response_state text not null check (response_state in ('answered','not_observed','not_sure','declined','not_applicable')),
  bedtime time,
  sleep_onset_time time,
  wake_time time,
  night_wakings smallint check (night_wakings is null or night_wakings between 0 and 30),
  daytime_impact text not null default '',
  informant public.longitudinal_informant not null,
  contributor_id uuid not null references public.profiles(id) on delete restrict,
  source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'),
  created_at timestamptz not null default now(),
  unique (activation_id, diary_date),
  check (response_state <> 'answered' or num_nonnulls(bedtime,sleep_onset_time,wake_time,night_wakings) > 0 or btrim(daytime_impact) <> '')
);

create table public.check_in_budget_configurations (
  audience text primary key check (audience in ('parent','child')),
  target_seconds integer not null check (target_seconds > 0),
  ceiling_seconds integer not null check (ceiling_seconds >= target_seconds),
  maximum_optional_instruments smallint not null default 1 check (maximum_optional_instruments >= 0),
  version text not null,
  clinical_status text not null default 'provisional' check (clinical_status in ('provisional','approved','retired')),
  updated_at timestamptz not null default now()
);

create table public.check_in_bundles (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  audience text not null check (audience in ('parent','child')),
  stage_key text not null,
  expected_seconds integer not null check (expected_seconds >= 0),
  target_seconds integer not null check (target_seconds > 0),
  ceiling_seconds integer not null check (ceiling_seconds >= target_seconds),
  exceeds_ceiling boolean generated always as (expected_seconds > ceiling_seconds) stored,
  exception_reason text not null default '',
  status text not null default 'planned' check (status in ('planned','issued','completed','cancelled')),
  bundle_version text not null,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  check (expected_seconds <= ceiling_seconds or btrim(exception_reason) <> '')
);

create table public.check_in_bundle_items (
  id uuid primary key default gen_random_uuid(),
  bundle_id uuid not null references public.check_in_bundles(id) on delete cascade,
  item_key text not null,
  item_type text not null check (item_type in ('instrument','sleep_observation','physical_health','goal_review','child_contribution')),
  label text not null,
  expected_seconds integer not null check (expected_seconds >= 0),
  required boolean not null default false,
  selected boolean not null default true,
  rotation_group text,
  governance_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(governance_snapshot) = 'object'),
  unique (bundle_id,item_key)
);

create table public.child_participation_profiles (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null unique references public.patients(id) on delete restrict,
  status text not null default 'not_configured' check (status in ('not_configured','enabled','paused','withdrawn')),
  participation_mode text not null default 'clinician_facilitated' check (participation_mode in ('clinician_facilitated','guardian_facilitated')),
  remote_collection_enabled boolean not null default false,
  guardian_authority text not null default 'not_recorded' check (guardian_authority in ('not_recorded','confirmed','not_required','withdrawn')),
  assent_status text not null default 'not_recorded' check (assent_status in ('not_recorded','agreed','declined','withdrawn','not_applicable')),
  confidentiality_scope text not null default 'shared_with_care_team',
  configuration_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(configuration_snapshot) = 'object'),
  configured_by uuid not null references public.profiles(id) on delete restrict,
  updated_at timestamptz not null default now()
);

create table public.child_structured_contributions (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  profile_id uuid not null references public.child_participation_profiles(id) on delete restrict,
  observed_on date not null,
  category text not null check (category in ('what_matters','what_helps','daily_functioning','school_experience','friendships','wellbeing','sleep','treatment_experience','goal_priority')),
  response_kind text not null check (response_kind in ('choice','rating','short_text')),
  response_value jsonb not null,
  age_at_contribution numeric(4,2) not null check (age_at_contribution between 0 and 17.99),
  facilitated_by uuid not null references public.profiles(id) on delete restrict,
  source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'),
  created_at timestamptz not null default now()
);

create table public.care_mode_transitions (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  from_mode text not null check (from_mode in ('family_independent','clinician_connected')),
  to_mode text not null check (to_mode in ('family_independent','clinician_connected')),
  status text not null default 'requested' check (status in ('requested','accepted','declined','cancelled')),
  requested_clinician_email text,
  sharing_scope jsonb not null default '{}'::jsonb check (jsonb_typeof(sharing_scope) = 'object'),
  preservation_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(preservation_snapshot) = 'object'),
  requested_by uuid not null references public.profiles(id) on delete restrict,
  requested_at timestamptz not null default now(),
  resolved_by uuid references public.profiles(id) on delete restrict,
  resolved_at timestamptz,
  resolution_note text not null default '',
  check (from_mode <> to_mode)
);

create table public.clinical_reference_configurations (
  reference_key text primary key,
  title text not null,
  source_url text not null,
  source_version text not null,
  intended_use text not null,
  limitation text not null,
  implementation_status text not null check (implementation_status in ('provisional_evaluation','approved','retired')),
  server_controlled boolean not null default true,
  updated_at timestamptz not null default now()
);

insert into public.check_in_budget_configurations(audience,target_seconds,ceiling_seconds,maximum_optional_instruments,version) values
('parent',300,600,1,'goal-d2-v1'),('child',180,300,1,'goal-d2-v1')
on conflict(audience) do update set target_seconds=excluded.target_seconds,ceiling_seconds=excluded.ceiling_seconds,maximum_optional_instruments=excluded.maximum_optional_instruments,version=excluded.version,updated_at=now();

insert into public.clinical_reference_configurations(reference_key,title,source_url,source_version,intended_use,limitation,implementation_status) values
('aap-2017-bp-screening','AAP simplified paediatric blood pressure screening table','https://publications.aap.org/pediatrics/article/140/3/e20171904/38358/Clinical-Practice-Guideline-for-Screening-and','AAP 2017','Factual comparison with the simplified further-evaluation screening value.','The simplified values are not blood pressure centiles and cannot classify or diagnose hypertension. Full age, sex and height tables and clinical assessment are required.','provisional_evaluation'),
('rch-paediatric-heart-rate','Royal Children''s Hospital paediatric heart-rate guide','https://www.rch.org.au/clinicalguide/guideline_index/Basic_paediatric_ECG_interpretation/','RCH accessed 2026-11-27','Factual comparison with the nearest listed age guide range.','The guide is not a diagnostic threshold. The child''s clinical context and repeated observations remain necessary.','provisional_evaluation')
on conflict(reference_key) do update set title=excluded.title,source_url=excluded.source_url,source_version=excluded.source_version,intended_use=excluded.intended_use,limitation=excluded.limitation,implementation_status=excluded.implementation_status,updated_at=now();

do $$ declare table_name text; begin
  foreach table_name in array array['sleep_records','sleep_observations','sleep_layer_activations','sleep_diary_entries','check_in_bundles','check_in_bundle_items','child_participation_profiles','child_structured_contributions','care_mode_transitions'] loop
    execute format('alter table public.%I enable row level security',table_name);
    execute format('revoke all on public.%I from anon',table_name);
  end loop;
end $$;
alter table public.check_in_budget_configurations enable row level security;
alter table public.clinical_reference_configurations enable row level security;
revoke all on public.check_in_budget_configurations, public.clinical_reference_configurations from anon;

create policy sleep_records_read on public.sleep_records for select to authenticated using (private.can_access_patient(patient_id));
create policy sleep_observations_read on public.sleep_observations for select to authenticated using (private.can_access_patient(patient_id));
create policy sleep_layer_activations_read on public.sleep_layer_activations for select to authenticated using (private.can_access_patient(patient_id));
create policy sleep_diary_entries_read on public.sleep_diary_entries for select to authenticated using (private.can_access_patient(patient_id));
create policy check_in_bundles_read on public.check_in_bundles for select to authenticated using (private.can_access_patient(patient_id));
create policy check_in_bundle_items_read on public.check_in_bundle_items for select to authenticated using (exists(select 1 from public.check_in_bundles b where b.id=bundle_id and private.can_access_patient(b.patient_id)));
create policy child_participation_profiles_read on public.child_participation_profiles for select to authenticated using (private.can_access_patient(patient_id));
create policy child_structured_contributions_read on public.child_structured_contributions for select to authenticated using (private.can_access_patient(patient_id));
create policy care_mode_transitions_read on public.care_mode_transitions for select to authenticated using (private.can_access_patient(patient_id));
create policy check_in_budget_configurations_read on public.check_in_budget_configurations for select to authenticated using (private.can_use_app());
create policy clinical_reference_configurations_read on public.clinical_reference_configurations for select to authenticated using (private.can_use_app());

grant select on public.sleep_records,public.sleep_observations,public.sleep_layer_activations,public.sleep_diary_entries,public.check_in_budget_configurations,public.check_in_bundles,public.check_in_bundle_items,public.child_participation_profiles,public.child_structured_contributions,public.care_mode_transitions,public.clinical_reference_configurations to authenticated;

create trigger sleep_observations_immutable before update or delete on public.sleep_observations for each row execute function private.prevent_longitudinal_change();
create trigger sleep_diary_entries_immutable before update or delete on public.sleep_diary_entries for each row execute function private.prevent_longitudinal_change();
create trigger child_structured_contributions_immutable before update or delete on public.child_structured_contributions for each row execute function private.prevent_longitudinal_change();

create function public.record_sleep_observation(p_patient_id uuid,p_observed_on date,p_informant public.longitudinal_informant,p_response_state text,p_sleep_latency_band text default null,p_bedtime time default null,p_wake_time time default null,p_context text default '',p_stage_key text default null,p_linked_medication_event_id uuid default null,p_baseline_status text default 'not_baseline') returns uuid
language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; record_id uuid; result uuid; snapshot jsonb;
begin
  actor:=private.require_patient_writer(p_patient_id,true);
  if actor.role='family' and p_informant<>'parent' then raise exception 'family entries must use parent informant' using errcode='42501'; end if;
  if p_baseline_status='confirmed_treatment_baseline' and actor.role<>'clinician' then raise exception 'clinician confirmation is required for a treatment baseline' using errcode='42501'; end if;
  if p_linked_medication_event_id is not null and not exists(select 1 from public.medication_events where id=p_linked_medication_event_id and patient_id=p_patient_id) then raise exception 'linked medication event is not available for this patient'; end if;
  insert into public.sleep_records(patient_id,created_by) values(p_patient_id,auth.uid()) on conflict(patient_id) do nothing;
  select id into record_id from public.sleep_records where patient_id=p_patient_id;
  snapshot:=jsonb_build_object('observedOn',p_observed_on,'informant',p_informant,'responseState',p_response_state,'sleepLatencyBand',p_sleep_latency_band,'bedtime',p_bedtime,'wakeTime',p_wake_time,'context',coalesce(p_context,''),'stageKey',p_stage_key,'linkedMedicationEventId',p_linked_medication_event_id,'baselineStatus',p_baseline_status);
  insert into public.sleep_observations(sleep_record_id,patient_id,observed_on,informant,response_state,sleep_latency_band,bedtime,wake_time,context,stage_key,linked_medication_event_id,baseline_status,source_kind,source_record_key,source_snapshot,contributor_id)
  values(record_id,p_patient_id,p_observed_on,p_informant,p_response_state,p_sleep_latency_band,p_bedtime,p_wake_time,coalesce(p_context,''),p_stage_key,p_linked_medication_event_id,p_baseline_status,case when actor.role='family' then 'family_entry' else 'clinician_entry' end,gen_random_uuid()::text,snapshot,auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'sleep_observation_recorded',jsonb_build_object('record_id',result,'response_state',p_response_state,'baseline_status',p_baseline_status));
  return result;
end; $$;

create function public.activate_sleep_layer(p_patient_id uuid,p_layer_key text,p_activated_on date,p_due_on date,p_rationale text) returns uuid
language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; result uuid; shell_available boolean;
begin
  actor:=private.require_patient_writer(p_patient_id,false);
  if btrim(coalesce(p_rationale,''))='' then raise exception 'a clinician rationale is required'; end if;
  if p_layer_key in ('promis_sleep_disturbance','promis_sleep_impairment','cshq') then
    select exists(select 1 from public.instrument_catalogue where family_key=p_layer_key and availability in ('synthetic_only','clinical') and licensing_status in ('approved_with_limits','approved') and clinical_status='approved') into shell_available;
    if not shell_available then raise exception 'this instrument layer is unavailable pending rights and clinical approval' using errcode='55000'; end if;
  end if;
  if exists(select 1 from public.sleep_layer_activations where patient_id=p_patient_id and layer_key=p_layer_key and status='active') then raise exception 'this sleep layer is already active'; end if;
  insert into public.sleep_layer_activations(patient_id,layer_key,activated_on,due_on,rationale,governance_snapshot,activated_by)
  values(p_patient_id,p_layer_key,p_activated_on,p_due_on,btrim(p_rationale),jsonb_build_object('syntheticOnly',true,'clinicalStatus','provisional','activatedByRole',actor.role),auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'sleep_layer_activated',jsonb_build_object('activation_id',result,'layer_key',p_layer_key,'rationale',btrim(p_rationale)));
  return result;
end; $$;

create function public.record_sleep_diary_entry(p_activation_id uuid,p_diary_date date,p_response_state text,p_bedtime time default null,p_sleep_onset_time time default null,p_wake_time time default null,p_night_wakings smallint default null,p_daytime_impact text default '',p_informant public.longitudinal_informant default 'parent') returns uuid
language plpgsql security definer set search_path='' as $$
declare activation public.sleep_layer_activations%rowtype; actor public.profiles%rowtype; result uuid; snapshot jsonb;
begin
  select * into activation from public.sleep_layer_activations where id=p_activation_id and status='active';
  if activation.id is null or activation.layer_key<>'seven_night_diary' then raise exception 'active seven-night diary not found'; end if;
  actor:=private.require_patient_writer(activation.patient_id,true);
  if actor.role='family' and p_informant<>'parent' then raise exception 'family entries must use parent informant' using errcode='42501'; end if;
  snapshot:=jsonb_build_object('diaryDate',p_diary_date,'responseState',p_response_state,'bedtime',p_bedtime,'sleepOnsetTime',p_sleep_onset_time,'wakeTime',p_wake_time,'nightWakings',p_night_wakings,'daytimeImpact',coalesce(p_daytime_impact,''),'informant',p_informant);
  insert into public.sleep_diary_entries(activation_id,patient_id,diary_date,response_state,bedtime,sleep_onset_time,wake_time,night_wakings,daytime_impact,informant,contributor_id,source_snapshot)
  values(activation.id,activation.patient_id,p_diary_date,p_response_state,p_bedtime,p_sleep_onset_time,p_wake_time,p_night_wakings,coalesce(p_daytime_impact,''),p_informant,auth.uid(),snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),activation.patient_id,'sleep_diary_entry_recorded',jsonb_build_object('record_id',result,'activation_id',activation.id,'response_state',p_response_state));
  return result;
end; $$;

create function public.configure_child_participation(p_patient_id uuid,p_status text,p_participation_mode text,p_guardian_authority text,p_assent_status text,p_confidentiality_scope text) returns uuid
language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; result uuid; patient_age numeric;
begin
  actor:=private.require_patient_writer(p_patient_id,false);
  select extract(year from age(current_date,date_of_birth)) into patient_age from public.patients where id=p_patient_id;
  if patient_age is null or patient_age>=18 then raise exception 'this provisional child-participation pathway is limited to patients under 18'; end if;
  insert into public.child_participation_profiles(patient_id,status,participation_mode,remote_collection_enabled,guardian_authority,assent_status,confidentiality_scope,configuration_snapshot,configured_by)
  values(p_patient_id,p_status,p_participation_mode,false,p_guardian_authority,p_assent_status,btrim(p_confidentiality_scope),jsonb_build_object('version','goal-d2-v1','remoteCollectionEnabled',false,'instrumentContentEnabled',false,'configuredOn',current_date),auth.uid())
  on conflict(patient_id) do update set status=excluded.status,participation_mode=excluded.participation_mode,remote_collection_enabled=false,guardian_authority=excluded.guardian_authority,assent_status=excluded.assent_status,confidentiality_scope=excluded.confidentiality_scope,configuration_snapshot=excluded.configuration_snapshot,configured_by=auth.uid(),updated_at=now()
  returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'child_participation_configured',jsonb_build_object('profile_id',result,'status',p_status,'mode',p_participation_mode,'remote_collection_enabled',false));
  return result;
end; $$;

create function public.record_child_structured_contribution(p_patient_id uuid,p_observed_on date,p_category text,p_response_kind text,p_response_value jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; profile public.child_participation_profiles%rowtype; result uuid; patient_age numeric; snapshot jsonb;
begin
  actor:=private.require_patient_writer(p_patient_id,false);
  select * into profile from public.child_participation_profiles where patient_id=p_patient_id and status='enabled';
  if profile.id is null or profile.assent_status<>'agreed' then raise exception 'enabled participation and recorded assent are required'; end if;
  select round((extract(epoch from age(p_observed_on,date_of_birth))/(365.2425*86400))::numeric,2) into patient_age from public.patients where id=p_patient_id;
  if patient_age<0 or patient_age>=18 then raise exception 'contribution date is outside the supported child age range'; end if;
  if p_response_kind='short_text' and profile.participation_mode<>'clinician_facilitated' then raise exception 'short text is limited to clinician-facilitated participation'; end if;
  snapshot:=jsonb_build_object('observedOn',p_observed_on,'category',p_category,'responseKind',p_response_kind,'responseValue',p_response_value,'ageAtContribution',patient_age,'source','child','assentStatus',profile.assent_status);
  insert into public.child_structured_contributions(patient_id,profile_id,observed_on,category,response_kind,response_value,age_at_contribution,facilitated_by,source_snapshot)
  values(p_patient_id,profile.id,p_observed_on,p_category,p_response_kind,p_response_value,patient_age,auth.uid(),snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'child_contribution_recorded',jsonb_build_object('record_id',result,'category',p_category,'source','child'));
  return result;
end; $$;

create function public.request_clinician_connection(p_patient_id uuid,p_clinician_email text,p_sharing_scope jsonb default '{}'::jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; patient_row public.patients%rowtype; result uuid;
begin
  actor:=private.require_patient_writer(p_patient_id,true);
  if actor.role<>'family' then raise exception 'a family account must request this transition' using errcode='42501'; end if;
  select * into patient_row from public.patients where id=p_patient_id for update;
  if patient_row.tracking_mode<>'family_independent' then raise exception 'the patient is not in independent family monitoring'; end if;
  if exists(select 1 from public.care_mode_transitions where patient_id=p_patient_id and to_mode='clinician_connected' and status='requested') then raise exception 'a clinician connection request is already pending'; end if;
  insert into public.care_mode_transitions(patient_id,from_mode,to_mode,requested_clinician_email,sharing_scope,preservation_snapshot,requested_by)
  values(p_patient_id,'family_independent','clinician_connected',lower(btrim(p_clinician_email)),p_sharing_scope,jsonb_build_object('preserveOriginalDates',true,'preserveSources',true,'preserveBaselines',true,'automaticBaselineChange',false),auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'care_mode_transition_requested',jsonb_build_object('transition_id',result,'to_mode','clinician_connected','requested_clinician_email',lower(btrim(p_clinician_email))));
  return result;
end; $$;

create function public.confirm_care_mode_transition(p_transition_id uuid,p_resolution_note text default '') returns void
language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; transition_row public.care_mode_transitions%rowtype;
begin
  select * into transition_row from public.care_mode_transitions where id=p_transition_id and status='requested' for update;
  if transition_row.id is null then raise exception 'pending transition not found'; end if;
  actor:=private.require_patient_writer(transition_row.patient_id,false);
  if not exists(select 1 from public.care_relationships where patient_id=transition_row.patient_id and user_id=auth.uid() and status='active') then raise exception 'an accepted patient relationship is required' using errcode='42501'; end if;
  update public.patients set tracking_mode=transition_row.to_mode where id=transition_row.patient_id;
  update public.care_mode_transitions set status='accepted',resolved_by=auth.uid(),resolved_at=now(),resolution_note=coalesce(p_resolution_note,'') where id=p_transition_id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),transition_row.patient_id,'care_mode_transition_accepted',jsonb_build_object('transition_id',p_transition_id,'from_mode',transition_row.from_mode,'to_mode',transition_row.to_mode,'records_preserved',true,'baseline_changed',false));
end; $$;

grant execute on function public.record_sleep_observation(uuid,date,public.longitudinal_informant,text,text,time,time,text,text,uuid,text) to authenticated;
grant execute on function public.activate_sleep_layer(uuid,text,date,date,text) to authenticated;
grant execute on function public.record_sleep_diary_entry(uuid,date,text,time,time,time,smallint,text,public.longitudinal_informant) to authenticated;
grant execute on function public.configure_child_participation(uuid,text,text,text,text,text) to authenticated;
grant execute on function public.record_child_structured_contribution(uuid,date,text,text,jsonb) to authenticated;
grant execute on function public.request_clinician_connection(uuid,text,jsonb) to authenticated;
grant execute on function public.confirm_care_mode_transition(uuid,text) to authenticated;

insert into public.instrument_catalogue(family_key,display_order,full_name,abbreviated_name,measurement_domain,purpose,description,eligible_informants,age_groups,intended_uses,technical_status,licensing_status,clinical_status,lifecycle_status,availability,current_definition_version,authoritative_source_url,outstanding_issues) values
('promis_sleep_disturbance',8,'PROMIS Pediatric Sleep Disturbance','PROMIS Sleep Disturbance','Sleep','Potential optional sleep measurement layer.','Metadata shell only. No item content, form definition, scoring or norms are implemented.','["child","parent_proxy"]','["Parent proxy generally 5 to 17","Child self-report generally 8 to 17; confirm exact form"]','["Optional governed sleep measurement"]','planned','pending','not_reviewed','planned','unavailable',null,'https://www.healthmeasures.net/','["Obtain or confirm digital rights","Select authoritative short form","Validate official scoring","Clinical approval required"]'),
('promis_sleep_impairment',9,'PROMIS Pediatric Sleep-Related Impairment','PROMIS Sleep-Related Impairment','Sleep','Potential optional daytime sleep-impact measurement layer.','Metadata shell only. No item content, form definition, scoring or norms are implemented.','["child","parent_proxy"]','["Parent proxy generally 5 to 17","Child self-report generally 8 to 17; confirm exact form"]','["Optional governed sleep measurement"]','planned','pending','not_reviewed','planned','unavailable',null,'https://www.healthmeasures.net/','["Obtain or confirm digital rights","Select authoritative short form","Validate official scoring","Clinical approval required"]'),
('cshq',10,'Children''s Sleep Habits Questionnaire','CSHQ','Sleep','Potential optional parent-reported sleep questionnaire for the validated age range.','Metadata shell only. No item content, definition, scoring or cut-offs are implemented.','["parent"]','["Original validation commonly ages 4 to 10; authoritative confirmation required"]','["Optional governed sleep measurement"]','planned','pending','not_reviewed','planned','unavailable',null,null,'["Identify authoritative licensor and source","Obtain digital and scoring rights","Confirm applicable form and age range","Clinical approval required"]')
on conflict(family_key) do update set display_order=excluded.display_order,full_name=excluded.full_name,abbreviated_name=excluded.abbreviated_name,measurement_domain=excluded.measurement_domain,purpose=excluded.purpose,description=excluded.description,eligible_informants=excluded.eligible_informants,age_groups=excluded.age_groups,intended_uses=excluded.intended_uses,technical_status=excluded.technical_status,licensing_status=excluded.licensing_status,clinical_status=excluded.clinical_status,lifecycle_status=excluded.lifecycle_status,availability=excluded.availability,current_definition_version=null,authoritative_source_url=excluded.authoritative_source_url,outstanding_issues=excluded.outstanding_issues,updated_at=now();

insert into public.instrument_licensing_records(family_key,instrument_version,copyright_owner,official_source_url,permission_status,approved_organisation,approved_products,digital_reproduction_rights,scoring_rights,commercial_use_rights,modification_restrictions,outstanding_questions,responsible_person) values
('promis_sleep_disturbance',null,'HealthMeasures / applicable instrument owner','https://www.healthmeasures.net/','pending','Threadline','["Monitor"]','Not established','Not established','Not established','Do not reproduce item content or scoring.','["Confirm authoritative form, digital rights, scoring method and clinical approval"]','Unassigned'),
('promis_sleep_impairment',null,'HealthMeasures / applicable instrument owner','https://www.healthmeasures.net/','pending','Threadline','["Monitor"]','Not established','Not established','Not established','Do not reproduce item content or scoring.','["Confirm authoritative form, digital rights, scoring method and clinical approval"]','Unassigned'),
('cshq',null,'To be verified','','pending','Threadline','["Monitor"]','Not established','Not established','Not established','Do not reproduce item content or scoring.','["Identify rights holder and authoritative source","Confirm digital and scoring rights"]','Unassigned')
on conflict(family_key,instrument_version) do nothing;

-- Migrate the existing factual sleep tolerability entries without changing or deleting their source records.
insert into public.sleep_records(patient_id,created_by)
select distinct patient_id,contributor_id from public.tolerability_observations where observation_key='sleep'
on conflict(patient_id) do nothing;

insert into public.sleep_observations(sleep_record_id,patient_id,observed_on,informant,response_state,context,baseline_status,source_kind,source_record_key,source_snapshot,contributor_id,created_at)
select sr.id,t.patient_id,t.observed_on,t.informant,case t.response_state when 'not_collected' then 'not_observed' when 'unknown' then 'not_sure' else coalesce(t.response_state,'answered') end,concat_ws(' ',nullif(t.symptom,''),nullif(t.notes,'')),'historical_unconfirmed','legacy_tolerability_reference','sleep-tolerability-'||t.id::text,jsonb_build_object('originalTolerabilityObservationId',t.id,'originalResponse',t.original_response,'migratedWithoutChangingSource',true),t.contributor_id,t.created_at
from public.tolerability_observations t join public.sleep_records sr on sr.patient_id=t.patient_id
where t.observation_key='sleep'
on conflict(source_record_key) do nothing;

insert into public.audit_events(actor_id,action,detail)
values(null,'goal_d2_configuration_installed',jsonb_build_object('synthetic_only',true,'clinical_status','provisional','sleep_instrument_content_included',false));

update public.measurement_profiles set is_active=false where profile_key='paediatric_adhd_demo';
insert into public.measurement_profiles(profile_key,version,name,description,provisional,definition,is_active)
values('paediatric_adhd_demo',3,'Paediatric ADHD monitoring','Complete provisional stage-based monitoring configuration. Each stage requires clinician confirmation and does not constitute clinical advice.',true,
$profile${
  "defaultStage":"P1",
  "configurationStatus":"provisional_pending_clinical_review",
  "checkInBudgets":{"parent":{"targetSeconds":300,"ceilingSeconds":600},"child":{"targetSeconds":180,"ceilingSeconds":300}},
  "stages":[
    {"key":"P1","label":"Pre-treatment baseline","purpose":"Establish clinician-confirmed symptoms, functioning, treatment context, physical health and sleep context before treatment.","recordRequirements":["clinical baseline confirmation","height and weight","blood pressure and heart rate","brief sleep observation","tolerability context","family and child priorities"],"items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"ad_hoc","dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"ad_hoc","dueOffsetDays":10}]},
    {"key":"P2","label":"Medication initiation","purpose":"Record initiation and arrange the first factual monitoring check without automated treatment advice.","recordRequirements":["medication initiation record","physical health schedule","brief sleep observation","tolerability observation"],"items":[]},
    {"key":"P3","label":"Dose adjustment and titration","purpose":"Collect low-burden multi-informant observations around clinician-recorded dose adjustments.","recordRequirements":["dose event","blood pressure and heart rate","brief sleep observation","tolerability observation"],"items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"weekly","intervalDays":7,"dueOffsetDays":3},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"weekly","intervalDays":7,"dueOffsetDays":3}]},
    {"key":"P4","label":"Treatment stabilisation","purpose":"Confirm an agreed monitoring pattern after the clinician considers treatment stable.","recordRequirements":["clinician stabilisation record","physical health review","sleep and tolerability review","goal review"],"items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"review","dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"review","dueOffsetDays":10}]},
    {"key":"P5","label":"Stable continuing care","purpose":"Use proportionate recurring monitoring with explicit review of burden and relevance.","recordRequirements":["six-month physical health review","sleep and tolerability review","goals and functioning"],"items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"custom","intervalDays":180,"dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"custom","intervalDays":180,"dueOffsetDays":10}]},
    {"key":"P6","label":"Treatment change or discontinuation","purpose":"Preserve the reason, timing and factual measurements around a clinician-authored treatment change or discontinuation.","recordRequirements":["treatment event","physical health review","sleep and tolerability review","transition plan"],"items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"review","dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"review","dueOffsetDays":10}]},
    {"key":"P7","label":"Periodic comprehensive review","purpose":"Bring together current measures, treatment history, physical health, sleep, functioning, goals and distinct family, child and teacher perspectives.","recordRequirements":["structured clinical review","physical health review","sleep and tolerability review","goals","child perspective where enabled","agreed actions and next review"],"items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"review","dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"review","dueOffsetDays":10}]}
  ],
  "optionalSleepLayers":["seven_night_diary","PROMIS Pediatric Sleep Disturbance shell","PROMIS Pediatric Sleep-Related Impairment shell","CSHQ shell"],
  "unavailableConditionalMeasures":["SNAP-5","RCADS-25 Youth and Caregiver","SDQ","WFIRS-P","CGI-S and CGI-I","Pittsburgh Side Effects","PROMIS sleep forms","CSHQ"],
  "substitution":"Interim SWAN is used for synthetic development while SNAP-5 is unavailable. Separate identities, versions, responses and scoring are preserved. No equivalence is implied."
}$profile$::jsonb,true);

create or replace function public.apply_measurement_profile_stage(p_plan_id uuid,p_stage_key text,p_reason text) returns uuid
language plpgsql security definer set search_path='' as $$
declare plan_row public.measurement_plans%rowtype; prior public.measurement_plan_versions%rowtype; profile_row public.measurement_profiles%rowtype; stage jsonb; item jsonb; definition_row public.instrument_definitions%rowtype; next_version integer; next_id uuid; installed_items integer:=0;
begin
  select * into plan_row from public.measurement_plans where id=p_plan_id for update;
  if plan_row.id is null or not private.can_manage_care_team(plan_row.patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if plan_row.status='completed' then raise exception 'completed plan cannot be revised'; end if;
  if btrim(coalesce(p_reason,''))='' then raise exception 'a clinician reason is required'; end if;
  select * into profile_row from public.measurement_profiles where profile_key='paediatric_adhd_demo' and is_active order by version desc limit 1;
  select value into stage from jsonb_array_elements(profile_row.definition->'stages') where value->>'key'=p_stage_key;
  if stage is null then raise exception 'monitoring stage not found'; end if;
  select * into prior from public.measurement_plan_versions where plan_id=plan_row.id and version=plan_row.current_version;
  next_version:=plan_row.current_version+1;
  update public.measurement_plan_versions set effective_to=current_date where id=prior.id and effective_to is null;
  insert into public.measurement_plan_versions(plan_id,patient_id,version,profile_key,profile_version,stage_key,status,effective_from,reason,created_by)
  values(plan_row.id,plan_row.patient_id,next_version,profile_row.profile_key,profile_row.version,p_stage_key,plan_row.status,current_date,btrim(p_reason),auth.uid()) returning id into next_id;
  for item in select value from jsonb_array_elements(stage->'items') loop
    select * into definition_row from public.instrument_definitions where instrument_key=item->>'instrumentKey' and instrument_version=item->>'instrumentVersion' and is_active;
    if definition_row.id is not null then
      insert into public.measurement_plan_items(plan_version_id,instrument_definition_id,informant,cadence,interval_days,due_offset_days)
      values(next_id,definition_row.id,item->>'informant',item->>'cadence',nullif(item->>'intervalDays','')::integer,coalesce((item->>'dueOffsetDays')::integer,7));
      installed_items:=installed_items+1;
    end if;
  end loop;
  update public.measurement_plans set current_version=next_version,updated_at=now() where id=plan_row.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),plan_row.patient_id,'measurement_plan_stage_applied',jsonb_build_object('plan_id',plan_row.id,'version',next_version,'stage_key',p_stage_key,'profile_version',profile_row.version,'questionnaire_items_installed',installed_items,'record_requirements',stage->'recordRequirements','reason',btrim(p_reason),'clinical_status','provisional'));
  return next_id;
end; $$;

update public.report_templates set is_active=false where report_type in ('clinical_review','family_summary','discharge_summary','school_monitoring_summary','primary_care_update');
insert into public.report_templates(template_key,version,report_type,title,audience,sections,optional_appendices,review_status,provisional,is_active) values
('clinical-review',2,'clinical_review','Clinical Review Report','clinician','["history","measurement_context","physical_health","sleep","tolerability","treatment","family_and_child_perspectives","goals","clinician_findings","decisions","agreed_actions","next_review","references"]','["measurement_history","sleep_diary_summary","source_record_index"]','in_review',true,true),
('family-summary',2,'family_summary','Family Review Summary','family','["what_was_discussed","what_matters","sleep_and_daily_life","agreed_actions","responsibilities","next_review"]','["shared_resources"]','in_review',true,true),
('discharge-summary',2,'discharge_summary','Discharge Summary','clinician','["care_period","history","treatment","measurements","physical_health","sleep","current_status","family_and_child_perspectives","agreed_actions","handover"]','["measurement_history","approved_reports","source_record_index"]','in_review',true,true),
('school-monitoring-summary',2,'school_monitoring_summary','School Monitoring Summary','clinician','["purpose","school_context","teacher_contributions","reported_functioning","child_perspective_where_authorised","sleep_context_where_relevant","agreed_supports"]','["teacher_measurement_history"]','in_review',true,true),
('primary-care-update',2,'primary_care_update','GP Progress Report','clinician','["reason_for_update","measurements","physical_health","sleep","treatment","tolerability","family_and_child_perspectives","agreed_actions","next_review"]','["measurement_history","source_record_index"]','in_review',true,true)
on conflict(template_key,version) do update set sections=excluded.sections,optional_appendices=excluded.optional_appendices,review_status=excluded.review_status,provisional=true,is_active=true;

create or replace function private.assign_report_template_identity() returns trigger language plpgsql security definer set search_path='' as $$
declare prior public.review_reports; template public.report_templates;
begin
  if new.supersedes_id is not null then
    select * into prior from public.review_reports where id=new.supersedes_id;
    if prior.id is not null then new.document_type:=prior.document_type;new.template_key:=prior.template_key;new.template_version:=prior.template_version;end if;
  else
    if new.audience='family' and new.document_type='clinical_review' then new.document_type:='family_summary'; end if;
    select * into template from public.report_templates where report_type=new.document_type and is_active order by version desc limit 1;
    if template.id is not null then new.template_key:=template.template_key;new.template_version:=template.version; end if;
  end if;
  return new;
end $$;

insert into public.evidence_features(feature_key,label,description,feature_type) values
('sleep-monitoring','Sleep monitoring','Factual sleep timing, response-state and short diary records with optional rights-gated instrument layers.','product_capability'),
('check-in-burden','Check-in burden','Provisional time budgets and rotation rules that keep validated instruments intact.','protocol'),
('paediatric-vital-references','Paediatric physical references','Server-controlled descriptive comparisons with named paediatric reference sources.','reference_method')
on conflict(feature_key) do update set label=excluded.label,description=excluded.description,feature_type=excluded.feature_type;

insert into public.evidence_references(id,full_citation,publication_title,authors,publication_date,doi,authoritative_url,evidence_category,clinical_topics,relevant_findings,evidence_summary,product_rationale,applicability_limitations,source_version,review_status,reviewed_on,provenance,related_publication_ids,is_active,demo_visible) values
('sung-2008-sleep','Sung V, Hiscock H, Sciberras E, Efron D. Sleep problems in children with ADHD: prevalence and the effect on the child and family. Arch Pediatr Adolesc Med. 2008;162(4):336-342.','Sleep problems in children with ADHD: prevalence and the effect on the child and family',array['Sung V','Hiscock H','Sciberras E','Efron D'],'2008-04-01',null,'https://pubmed.ncbi.nlm.nih.gov/18391142/','published_evidence',array['Sleep','ADHD','UC-16'],'Reports frequent caregiver-observed sleep problems and associations with child and family functioning in an Australian sample.','Cross-sectional caregiver-report study.','Supports recording sleep context as a distinct domain.','Cross-sectional associations do not establish cause or predict an individual child.','goal-d2-sleep-research-v1','in_review',null,'{"source":"Threadline Monitor Paediatric ADHD Sleep Monitoring Research","ownerSupplied":true,"expertReview":"pending"}','{}',true,true),
('cortese-2013-sleep','Cortese S, Brown TE, Corkum P, et al. Assessment and management of sleep problems in youths with ADHD. J Am Acad Child Adolesc Psychiatry. 2013;52(8):784-796.','Assessment and management of sleep problems in youths with ADHD',array['Cortese S','Brown TE','Corkum P'],'2013-08-01','10.1016/j.jaac.2013.06.001','https://doi.org/10.1016/j.jaac.2013.06.001','published_evidence',array['Sleep','ADHD','UC-16','UC-18'],'Consensus review describes baseline sleep evaluation and use of sleep questionnaires and diaries.','Consensus review.','Informs the provisional baseline and short diary workflow.','Consensus guidance is not a validated Monitor protocol.','goal-d2-sleep-research-v1','in_review',null,'{"source":"Threadline Monitor Paediatric ADHD Sleep Monitoring Research","ownerSupplied":true,"expertReview":"pending"}','{}',true,true),
('kidwell-2015-sleep','Kidwell KM, Van Dyk TR, Lundahl A, Nelson TD. Stimulant medications and sleep for youth with ADHD: a meta-analysis. Pediatrics. 2015;136(6):1144-1153.','Stimulant medications and sleep for youth with ADHD: a meta-analysis',array['Kidwell KM','Van Dyk TR','Lundahl A','Nelson TD'],'2015-12-01','10.1542/peds.2015-1708','https://doi.org/10.1542/peds.2015-1708','published_evidence',array['Sleep','Medication','ADHD','UC-17'],'Group-level objective sleep outcomes differed in stimulant trials, including sleep latency.','Meta-analysis of randomised trials.','Supports preserving timing context around medication events.','Group averages do not establish medication causality for an individual child.','goal-d2-sleep-research-v1','in_review',null,'{"source":"Threadline Monitor Paediatric ADHD Sleep Monitoring Research","ownerSupplied":true,"expertReview":"pending"}','{}',true,true),
('forrest-2018-promis-sleep','Forrest CB, Meltzer LJ, Marcus CL, et al. Development and validation of the PROMIS Pediatric Sleep Disturbance and Sleep-Related Impairment item banks. Sleep. 2018;41(6).','Development and validation of the PROMIS Pediatric Sleep Disturbance and Sleep-Related Impairment item banks',array['Forrest CB','Meltzer LJ','Marcus CL'],'2018-06-01','10.1093/sleep/zsy054','https://doi.org/10.1093/sleep/zsy054','instrument_methodology',array['Sleep','PROMIS','UC-19'],'Describes paediatric sleep disturbance and sleep-related impairment item banks and parent-proxy forms.','Instrument development and validation study.','Supports a governed metadata shell and future validation work.','Monitor has not implemented item content, a form definition, scoring, norms or a released score. Rights and clinical approval remain pending.','goal-d2-sleep-research-v1','in_review',null,'{"source":"Threadline Monitor Paediatric ADHD Sleep Monitoring Research","ownerSupplied":true,"expertReview":"pending"}','{}',true,true),
('aap-2017-bp-screening','Flynn JT, Kaelber DC, Baker-Smith CM, et al. Clinical Practice Guideline for Screening and Management of High Blood Pressure in Children and Adolescents. Pediatrics. 2017;140(3):e20171904.','Clinical Practice Guideline for Screening and Management of High Blood Pressure in Children and Adolescents',array['Flynn JT','Kaelber DC','Baker-Smith CM'],'2017-09-01','10.1542/peds.2017-1904','https://publications.aap.org/pediatrics/article/140/3/e20171904/38358/Clinical-Practice-Guideline-for-Screening-and','clinical_guideline',array['Blood pressure','Paediatrics'],'Includes simplified screening values intended to identify readings requiring further evaluation.','Paediatric guideline.','Source for the server-controlled simplified screening comparison.','The simplified table is not a centile table and cannot classify or diagnose hypertension.','goal-d2-authoritative-source-v1','in_review',null,'{"verifiedAgainst":"AAP official publication","verifiedOn":"2026-11-27","expertReview":"pending"}','{}',true,true),
('rch-paediatric-heart-rate','Royal Children''s Hospital Melbourne. Basic Paediatric ECG Interpretation.','Basic Paediatric ECG Interpretation','{}',null,null,'https://www.rch.org.au/clinicalguide/guideline_index/Basic_paediatric_ECG_interpretation/','clinical_guideline',array['Heart rate','Paediatrics'],'Provides age-related heart-rate guide ranges for paediatric ECG interpretation.','Hospital clinical practice guide.','Source for a descriptive nearest-age guide comparison.','The source describes ranges as a guide. They are not standalone diagnostic thresholds.','goal-d2-authoritative-source-v1','in_review',null,'{"verifiedAgainst":"RCH official clinical guideline","verifiedOn":"2026-11-27","expertReview":"pending"}','{}',true,true)
on conflict(id) do update set full_citation=excluded.full_citation,publication_title=excluded.publication_title,authors=excluded.authors,publication_date=excluded.publication_date,doi=excluded.doi,authoritative_url=excluded.authoritative_url,evidence_category=excluded.evidence_category,clinical_topics=excluded.clinical_topics,relevant_findings=excluded.relevant_findings,evidence_summary=excluded.evidence_summary,product_rationale=excluded.product_rationale,applicability_limitations=excluded.applicability_limitations,source_version=excluded.source_version,review_status='in_review',reviewed_on=null,provenance=excluded.provenance,is_active=true,demo_visible=true,updated_at=now();

insert into public.evidence_feature_mappings(reference_id,feature_key,relationship_type,rationale,status,demo_visible) values
('sung-2008-sleep','sleep-monitoring','supports_rationale','Supports recording sleep as contextual information; individual interpretation remains outside the software.','in_review',true),
('cortese-2013-sleep','sleep-monitoring','informs_method','Informs the provisional baseline and bounded diary structure.','in_review',true),
('kidwell-2015-sleep','sleep-monitoring','supports_rationale','Supports recording timing around medication changes without causal attribution.','in_review',true),
('forrest-2018-promis-sleep','sleep-monitoring','instrument_source','Supports metadata readiness only. No content or scoring is implemented.','in_review',true),
('aap-2017-bp-screening','paediatric-vital-references','reference_source','Source for the descriptive simplified screening comparison.','in_review',true),
('rch-paediatric-heart-rate','paediatric-vital-references','reference_source','Source for the descriptive age-guide comparison.','in_review',true)
on conflict(reference_id,feature_key,relationship_type) do update set rationale=excluded.rationale,status='in_review',reviewed_on=null,demo_visible=true,updated_at=now();

insert into public.contextual_explanations(explanation_key,title,concise_rationale,feature_key,reference_ids,audiences,version,review_status,reviewed_on,provenance,use_case_id,contextual_question,detailed_rationale,evidence_status,limitations,design_decisions,must_not_say,interface_locations,demo_visible) values
('uc-16-sleep-baseline','Sleep at baseline','A brief sleep record adds context before treatment and helps later observations retain a clear reference date. It is not a sleep-disorder screen or diagnosis.','sleep-monitoring',array['sung-2008-sleep','cortese-2013-sleep'],array['clinician','family'],1,'in_review',null,'{"source":"Goal D2 owner-supplied sleep research","expertReview":"pending"}','UC-16','Why record sleep before treatment?','Sleep experiences are common and can affect daily life. A dated baseline helps preserve what was reported before a later treatment event. Monitor records the response and source but does not decide its cause or clinical meaning.',array['evidence-informed design','provisional configuration'],array['A single observation may not describe a usual week.','Parent reports reflect what the parent can observe.'],array['Sleep has a dedicated record.','Historical observations are not silently converted to confirmed treatment baselines.'],array['Your child has a sleep disorder.','These answers rule out a sleep condition.','ADHD caused this sleep pattern.'],array['Patient Care: Sleep'],true),
('uc-17-sleep-after-change','Sleep around treatment changes','A repeated sleep observation preserves what was reported near a clinician-recorded medication event. Timing alone does not show that medication caused a change.','sleep-monitoring',array['kidwell-2015-sleep','nice-ng87','aadpa-2022'],array['clinician','family'],1,'in_review',null,'{"source":"Goal D2 owner-supplied sleep research","expertReview":"pending"}','UC-17','Why record sleep again after treatment changes?','Published evidence supports monitoring sleep in ADHD care, including around medication changes. Monitor aligns factual dates and keeps observations separate from clinician interpretation.',array['guideline-aligned monitoring','provisional configuration'],array['Trial averages do not predict an individual response.','Longer-term findings are mixed and context dependent.'],array['The monitoring stage may include a brief sleep observation.','No alert or treatment recommendation is generated.'],array['Medication worsened sleep.','Medication improved sleep.','Change or stop the medicine.'],array['Patient Care: Sleep','Patient Care: Medication history'],true),
('uc-18-sleep-diary','Short sleep diary','A short diary records night-by-night timing and missing nights. Summaries use recorded values only and do not diagnose a sleep condition.','sleep-monitoring',array['cortese-2013-sleep','nice-ng87'],array['clinician','family'],1,'in_review',null,'{"source":"Goal D2 owner-supplied sleep research","expertReview":"pending"}','UC-18','What can a short sleep diary show?','A seven-night diary can show reported bedtime, sleep onset, waking and daytime impact over a bounded period. Medians and ranges are descriptive. Missing nights remain visible and are never filled in.',array['guideline-aligned monitoring','Threadline-authored record'],array['Diary values depend on observation and recall.','They are estimates and are weaker for unobserved night waking.'],array['The diary stops after a bounded period.','Missing data are explicit.'],array['This diary is a diagnostic test.','Your child sleeps less than they should.'],array['Patient Care: Sleep diary'],true),
('uc-19-sleep-instrument-shells','Sleep questionnaire readiness','Monitor contains governed catalogue shells for possible PROMIS sleep and CSHQ forms. No questionnaire items, scoring, norms or patient score are available.','sleep-monitoring',array['forrest-2018-promis-sleep'],array['clinician','administrator'],1,'in_review',null,'{"source":"Goal D2 owner-supplied sleep research","expertReview":"pending"}','UC-19','Which sleep questionnaires are available?','The catalogue records candidate instrument identity, intended informants and unresolved gates. Activation is blocked until authoritative definitions, rights, scoring validation and clinical approval are complete.',array['instrument readiness only'],array['No instrument content or official scoring has been implemented.','Responsiveness in paediatric ADHD medication monitoring is not established.'],array['Metadata-only catalogue entries.','Governed activation rejects unavailable instrument layers.'],array['A PROMIS sleep score is available.','A score above a threshold means a sleep disorder.','The instrument is licensed or clinically approved.'],array['Administrator: Instrument Library','Patient Care: Sleep'],true)
on conflict(explanation_key) do update set title=excluded.title,concise_rationale=excluded.concise_rationale,feature_key=excluded.feature_key,reference_ids=excluded.reference_ids,audiences=excluded.audiences,version=excluded.version,review_status='in_review',reviewed_on=null,provenance=excluded.provenance,use_case_id=excluded.use_case_id,contextual_question=excluded.contextual_question,detailed_rationale=excluded.detailed_rationale,evidence_status=excluded.evidence_status,limitations=excluded.limitations,design_decisions=excluded.design_decisions,must_not_say=excluded.must_not_say,interface_locations=excluded.interface_locations,demo_visible=true,updated_at=now();

update public.contextual_explanations set concise_rationale='Structured tolerability records support consistent discussion over time. Sleep is held in the dedicated sleep record and displayed by reference, not entered twice. Neither record determines cause or clinical significance.',detailed_rationale='Guidelines support reviewing potentially unwanted effects during treatment. Monitor records the observation, informant, date and treatment context. Sleep observations use the dedicated sleep record. The Threadline tolerability check has no validated total score or cut-off. A temporal relationship does not establish that medication caused an observation.',design_decisions=array['Threadline tolerability check is a structured record, not a validated instrument.','Sleep is read from the dedicated sleep record to prevent duplicate entry.'],updated_at=now() where explanation_key='uc-08-treatment-tolerability';

create or replace function private.review_snapshot(p_patient_id uuid) returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object(
    'assembledAt',now(),'patientId',p_patient_id,
    'measurementResultIds',coalesce((select jsonb_agg(id order by observed_on) from public.measurement_results r where r.patient_id=p_patient_id and not exists(select 1 from public.measurement_result_corrections c where c.result_id=r.id)),'[]'::jsonb),
    'measurementRequestIds',coalesce((select jsonb_agg(id) from public.measurement_requests where patient_id=p_patient_id and status in ('issued','pending','in_progress','overdue')),'[]'::jsonb),
    'medicationEventIds',coalesce((select jsonb_agg(id order by occurred_on) from public.medication_events where patient_id=p_patient_id),'[]'::jsonb),
    'interventionEventIds',coalesce((select jsonb_agg(id order by occurred_on) from public.intervention_events where patient_id=p_patient_id),'[]'::jsonb),
    'tolerabilityIds',coalesce((select jsonb_agg(id order by observed_on) from public.tolerability_observations where patient_id=p_patient_id and observation_key<>'sleep'),'[]'::jsonb),
    'sleepObservationIds',coalesce((select jsonb_agg(id order by observed_on) from public.sleep_observations where patient_id=p_patient_id),'[]'::jsonb),
    'sleepDiaryEntryIds',coalesce((select jsonb_agg(id order by diary_date) from public.sleep_diary_entries where patient_id=p_patient_id),'[]'::jsonb),
    'physicalHealthIds',coalesce((select jsonb_agg(id order by observed_on) from public.physical_health_measurements where patient_id=p_patient_id and record_status='active'),'[]'::jsonb),
    'goalIds',coalesce((select jsonb_agg(id) from public.personalised_goals where patient_id=p_patient_id),'[]'::jsonb),
    'observationIds',coalesce((select jsonb_agg(id order by observation_date) from public.everyday_observations where patient_id=p_patient_id),'[]'::jsonb),
    'childContributionIds',coalesce((select jsonb_agg(id order by observed_on) from public.child_structured_contributions where patient_id=p_patient_id),'[]'::jsonb),
    'clinicalInformationIds',coalesce((select jsonb_agg(id order by observed_on) from public.clinical_information_records where patient_id=p_patient_id),'[]'::jsonb),
    'careModeTransitionIds',coalesce((select jsonb_agg(id order by requested_at) from public.care_mode_transitions where patient_id=p_patient_id),'[]'::jsonb),
    'sourcePolicy',jsonb_build_object('informantsRemainDistinct',true,'missingValuesImputed',false,'sleepRecordIsCanonical',true,'causalityInferred',false,'clinicalStatus','provisional')
  );
$$;

create function private.require_canonical_sleep_record() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if new.observation_key='sleep' then raise exception 'sleep observations must be recorded in the dedicated sleep record' using errcode='55000'; end if;
  return new;
end $$;
create trigger tolerability_requires_canonical_sleep before insert on public.tolerability_observations for each row execute function private.require_canonical_sleep_record();
revoke all on function private.require_canonical_sleep_record() from public;
