create type public.measurement_session_status as enum ('draft', 'in_progress', 'submitted', 'superseded');
create type public.response_state as enum ('answered', 'nil', 'not_applicable', 'not_collected');
create type public.baseline_type as enum ('historical_reference', 'treatment_baseline');

alter table public.measurement_requests drop constraint measurement_requests_status_check;
alter table public.measurement_requests add constraint measurement_requests_status_check
  check (status in ('requested', 'in_progress', 'submitted', 'cancelled'));

create table public.instrument_definitions (
  id uuid primary key default gen_random_uuid(),
  instrument_key text not null,
  instrument_version text not null,
  display_name text not null,
  content_hash text not null check (content_hash ~ '^[a-f0-9]{64}$'),
  definition jsonb not null check (jsonb_typeof(definition) = 'object'),
  status text not null check (status in ('test', 'interim', 'approved')),
  rights_status text not null check (rights_status in ('private_demo_authorised', 'approved')),
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  unique (instrument_key, instrument_version),
  unique (content_hash)
);

create table public.measurement_sessions (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  request_id uuid references public.measurement_requests(id) on delete restrict,
  instrument_key text not null,
  instrument_version text not null,
  definition_hash text not null check (definition_hash ~ '^[a-f0-9]{64}$'),
  definition_snapshot jsonb not null check (jsonb_typeof(definition_snapshot) = 'object'),
  informant text not null check (informant in ('parent', 'teacher', 'clinician', 'child')),
  contributor_id uuid not null references public.profiles(id) on delete restrict,
  status public.measurement_session_status not null default 'draft',
  context jsonb not null check (jsonb_typeof(context) = 'object'),
  started_at timestamptz not null default now(),
  saved_at timestamptz not null default now(),
  submitted_at timestamptz,
  supersedes_session_id uuid references public.measurement_sessions(id) on delete restrict,
  check ((status = 'submitted') = (submitted_at is not null))
);
create unique index one_open_session_per_request on public.measurement_sessions(request_id)
  where request_id is not null and status in ('draft', 'in_progress');

create table public.measurement_responses (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.measurement_sessions(id) on delete restrict,
  item_key text not null,
  state public.response_state not null,
  raw_value jsonb,
  saved_at timestamptz not null default now(),
  unique (session_id, item_key),
  check ((state = 'answered' and raw_value is not null) or (state <> 'answered' and raw_value is null))
);

create table public.measurement_results (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null unique references public.measurement_sessions(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  instrument_key text not null,
  instrument_version text not null,
  informant text not null check (informant in ('parent', 'teacher', 'clinician', 'child')),
  observed_on date not null,
  scoring_key text not null,
  scoring_version text not null,
  values jsonb not null check (jsonb_typeof(values) = 'object'),
  answered_counts jsonb not null check (jsonb_typeof(answered_counts) = 'object'),
  calculation_provenance jsonb not null check (jsonb_typeof(calculation_provenance) = 'object'),
  created_at timestamptz not null default now()
);

create table public.measurement_baselines (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  result_id uuid references public.measurement_results(id) on delete restrict,
  measurement_import_id uuid references public.measurement_imports(id) on delete restrict,
  baseline_type public.baseline_type not null,
  confirmed_by uuid not null references public.profiles(id) on delete restrict,
  confirmed_at timestamptz not null default now(),
  note text not null default '',
  revoked_at timestamptz,
  check ((result_id is not null)::int + (measurement_import_id is not null)::int = 1)
);
create unique index one_active_treatment_baseline on public.measurement_baselines(patient_id)
  where baseline_type = 'treatment_baseline' and revoked_at is null;

alter table public.instrument_definitions enable row level security;
alter table public.measurement_sessions enable row level security;
alter table public.measurement_responses enable row level security;
alter table public.measurement_results enable row level security;
alter table public.measurement_baselines enable row level security;

create policy instrument_definitions_read on public.instrument_definitions for select to authenticated using (private.can_use_app());
create policy measurement_sessions_read on public.measurement_sessions for select to authenticated using (private.can_access_patient(patient_id));
create policy measurement_responses_read on public.measurement_responses for select to authenticated using
  (exists (select 1 from public.measurement_sessions s where s.id = session_id and private.can_access_patient(s.patient_id)));
create policy measurement_results_read on public.measurement_results for select to authenticated using (private.can_access_patient(patient_id));
create policy measurement_baselines_read on public.measurement_baselines for select to authenticated using (private.can_access_patient(patient_id));

revoke all on public.instrument_definitions, public.measurement_sessions, public.measurement_responses,
  public.measurement_results, public.measurement_baselines from anon;
grant select on public.instrument_definitions, public.measurement_sessions, public.measurement_responses,
  public.measurement_results, public.measurement_baselines to authenticated;

create function private.prevent_submitted_measurement_change() returns trigger
language plpgsql security definer set search_path = '' as $$
declare session_status public.measurement_session_status;
begin
  if tg_table_name = 'measurement_sessions' then
    if old.status in ('submitted', 'superseded') then raise exception 'submitted measurements are immutable' using errcode = '55000'; end if;
  else
    select status into session_status from public.measurement_sessions where id = coalesce(old.session_id, new.session_id);
    if session_status in ('submitted', 'superseded') then raise exception 'submitted measurements are immutable' using errcode = '55000'; end if;
  end if;
  return coalesce(new, old);
end; $$;
create trigger measurement_session_immutable before update or delete on public.measurement_sessions
  for each row execute function private.prevent_submitted_measurement_change();
create trigger measurement_response_immutable before update or delete on public.measurement_responses
  for each row execute function private.prevent_submitted_measurement_change();

create function public.start_measurement_session(
  p_patient_id uuid, p_request_id uuid, p_informant text, p_context jsonb default '{}'::jsonb
) returns uuid language plpgsql security definer set search_path = '' as $$
declare result uuid; request_row public.measurement_requests%rowtype; definition_row public.instrument_definitions%rowtype; actor_role public.user_role;
begin
  if not private.can_access_patient(p_patient_id) then raise exception 'patient access denied' using errcode = '42501'; end if;
  select role into actor_role from public.profiles where id = auth.uid();
  select * into request_row from public.measurement_requests where id = p_request_id and patient_id = p_patient_id;
  if request_row.id is null or request_row.status not in ('requested', 'in_progress') then raise exception 'eligible measurement request not found'; end if;
  if request_row.respondent <> p_informant then raise exception 'informant does not match request'; end if;
  if actor_role = 'family' and p_informant <> 'parent' then raise exception 'family accounts can complete parent requests only' using errcode = '42501'; end if;
  select * into definition_row from public.instrument_definitions where instrument_key = request_row.instrument_key and instrument_version = request_row.instrument_version and is_active;
  if definition_row.id is null then raise exception 'active instrument definition not found'; end if;
  if not ((definition_row.definition->'eligibleInformants') ? p_informant) then raise exception 'informant is not eligible for this definition'; end if;
  select id into result from public.measurement_sessions where request_id = p_request_id and status in ('draft', 'in_progress');
  if result is not null then return result; end if;
  insert into public.measurement_sessions(patient_id, request_id, instrument_key, instrument_version, definition_hash, definition_snapshot, informant, contributor_id, context)
    values (p_patient_id, p_request_id, request_row.instrument_key, request_row.instrument_version, definition_row.content_hash, definition_row.definition, p_informant, auth.uid(), p_context || jsonb_build_object('source', 'monitor_questionnaire')) returning id into result;
  update public.measurement_requests set status = 'in_progress' where id = p_request_id;
  insert into public.audit_events(actor_id, patient_id, action, detail) values (auth.uid(), p_patient_id, 'measurement_session_started', jsonb_build_object('session_id', result, 'request_id', p_request_id, 'informant', p_informant));
  return result;
end; $$;

create function public.save_measurement_response(
  p_session_id uuid, p_item_key text, p_state public.response_state, p_raw_value jsonb
) returns void language plpgsql security definer set search_path = '' as $$
declare session_row public.measurement_sessions%rowtype; item jsonb; response_type text; permitted boolean;
begin
  select * into session_row from public.measurement_sessions where id = p_session_id for update;
  if session_row.id is null or not private.can_access_patient(session_row.patient_id) or session_row.contributor_id <> auth.uid() then raise exception 'measurement session access denied' using errcode = '42501'; end if;
  if session_row.status not in ('draft', 'in_progress') then raise exception 'measurement session is immutable'; end if;
  select value into item from jsonb_array_elements(session_row.definition_snapshot->'items') where value->>'key' = p_item_key;
  if item is null then raise exception 'item is outside the frozen definition'; end if;
  if (p_state = 'answered') <> (p_raw_value is not null) then raise exception 'answered state and value do not agree'; end if;
  response_type := item->>'responseType';
  if p_state = 'answered' then
    if response_type = 'single_choice' then select exists(select 1 from jsonb_array_elements(item->'options') where value->'value' = p_raw_value) into permitted;
    elsif response_type = 'number' then permitted := jsonb_typeof(p_raw_value) = 'number';
    elsif response_type = 'boolean' then permitted := jsonb_typeof(p_raw_value) = 'boolean';
    elsif response_type = 'text' then permitted := jsonb_typeof(p_raw_value) = 'string';
    else permitted := false; end if;
    if not permitted then raise exception 'response value is invalid for the frozen item'; end if;
  end if;
  insert into public.measurement_responses(session_id, item_key, state, raw_value) values (p_session_id, p_item_key, p_state, p_raw_value)
    on conflict (session_id, item_key) do update set state = excluded.state, raw_value = excluded.raw_value, saved_at = now();
  update public.measurement_sessions set status = 'in_progress', saved_at = now() where id = p_session_id;
end; $$;

create function public.submit_measurement_session(p_session_id uuid, p_observed_on date) returns uuid
language plpgsql security definer set search_path = '' as $$
declare session_row public.measurement_sessions%rowtype; missing_count integer; result_id uuid; domain jsonb; domain_key text; domain_label text;
  item_count integer; answer_count integer; domain_mean numeric; result_values jsonb := '{}'::jsonb; result_counts jsonb := '{}'::jsonb;
begin
  select * into session_row from public.measurement_sessions where id = p_session_id for update;
  if session_row.id is null or not private.can_access_patient(session_row.patient_id) or session_row.contributor_id <> auth.uid() then raise exception 'measurement session access denied' using errcode = '42501'; end if;
  if session_row.status not in ('draft', 'in_progress') then raise exception 'measurement session cannot be submitted'; end if;
  select count(*) into missing_count from jsonb_array_elements(session_row.definition_snapshot->'items') item
    where not exists (select 1 from public.measurement_responses r where r.session_id = p_session_id and r.item_key = item->>'key')
      or ((item->>'required')::boolean and not exists (select 1 from public.measurement_responses r where r.session_id = p_session_id and r.item_key = item->>'key' and r.state = 'answered'));
  if missing_count > 0 then raise exception 'all required responses must be answered; missing responses are never scored as zero'; end if;
  if session_row.definition_snapshot#>>'{scoring,method}' <> 'domain_mean' then raise exception 'definition has no supported scoring methodology'; end if;
  for domain in select value from jsonb_array_elements(session_row.definition_snapshot->'domains') loop
    domain_key := domain->>'key'; domain_label := domain->>'label';
    select count(*), count(r.id), avg((r.raw_value#>>'{}')::numeric) into item_count, answer_count, domain_mean
      from jsonb_array_elements(session_row.definition_snapshot->'items') item
      left join public.measurement_responses r on r.session_id = p_session_id and r.item_key = item->>'key' and r.state = 'answered'
      where item->>'domainKey' = domain_key;
    if answer_count < coalesce((session_row.definition_snapshot#>>'{scoring,minimumAnsweredPerDomain}')::integer, item_count) then raise exception '% does not contain enough answered items to score', domain_label; end if;
    result_values := result_values || jsonb_build_object(domain_key, round(domain_mean, (session_row.definition_snapshot#>>'{scoring,decimals}')::integer));
    result_counts := result_counts || jsonb_build_object(domain_key, answer_count);
  end loop;
  insert into public.measurement_results(session_id, patient_id, instrument_key, instrument_version, informant, observed_on, scoring_key, scoring_version, values, answered_counts, calculation_provenance)
    values (p_session_id, session_row.patient_id, session_row.instrument_key, session_row.instrument_version, session_row.informant, p_observed_on,
      session_row.definition_snapshot#>>'{scoring,key}', session_row.definition_snapshot#>>'{scoring,version}', result_values, result_counts,
      jsonb_build_object('method', 'domain_mean', 'definition_hash', session_row.definition_hash, 'session_id', p_session_id, 'calculated_at', now(), 'missing_as_zero', false)) returning id into result_id;
  update public.measurement_sessions set status = 'submitted', submitted_at = now(), saved_at = now(), context = context || jsonb_build_object('observedOn', p_observed_on) where id = p_session_id;
  update public.measurement_requests set status = 'submitted' where id = session_row.request_id;
  insert into public.timeline_events(patient_id, occurred_at, title, detail, source_label) values (session_row.patient_id, now(), 'Measurement submitted', session_row.instrument_key || ' response submitted by ' || session_row.informant || '.', 'Threadline Monitor');
  insert into public.audit_events(actor_id, patient_id, action, detail) values (auth.uid(), session_row.patient_id, 'measurement_session_submitted', jsonb_build_object('session_id', p_session_id, 'result_id', result_id, 'definition_hash', session_row.definition_hash));
  return result_id;
end; $$;

create function public.confirm_measurement_baseline(
  p_patient_id uuid, p_result_id uuid default null, p_measurement_import_id uuid default null,
  p_baseline_type public.baseline_type default 'treatment_baseline', p_note text default ''
) returns uuid language plpgsql security definer set search_path = '' as $$
declare result uuid;
begin
  if not private.can_manage_care_team(p_patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  if (p_result_id is not null)::int + (p_measurement_import_id is not null)::int <> 1 then raise exception 'select exactly one measurement source'; end if;
  if p_result_id is not null and not exists (select 1 from public.measurement_results where id = p_result_id and patient_id = p_patient_id) then raise exception 'measurement result does not match patient'; end if;
  if p_measurement_import_id is not null and not exists (select 1 from public.measurement_imports where id = p_measurement_import_id and patient_id = p_patient_id) then raise exception 'historical measurement does not match patient'; end if;
  if p_baseline_type = 'treatment_baseline' then update public.measurement_baselines set revoked_at = now() where patient_id = p_patient_id and baseline_type = 'treatment_baseline' and revoked_at is null; end if;
  insert into public.measurement_baselines(patient_id, result_id, measurement_import_id, baseline_type, confirmed_by, note)
    values (p_patient_id, p_result_id, p_measurement_import_id, p_baseline_type, auth.uid(), btrim(p_note)) returning id into result;
  insert into public.audit_events(actor_id, patient_id, action, detail) values (auth.uid(), p_patient_id, 'measurement_baseline_confirmed', jsonb_build_object('baseline_id', result, 'baseline_type', p_baseline_type, 'result_id', p_result_id, 'measurement_import_id', p_measurement_import_id));
  return result;
end; $$;

revoke all on function public.start_measurement_session(uuid, uuid, text, jsonb), public.save_measurement_response(uuid, text, public.response_state, jsonb),
  public.submit_measurement_session(uuid, date), public.confirm_measurement_baseline(uuid, uuid, uuid, public.baseline_type, text) from public, anon;
grant execute on function public.start_measurement_session(uuid, uuid, text, jsonb), public.save_measurement_response(uuid, text, public.response_state, jsonb),
  public.submit_measurement_session(uuid, date), public.confirm_measurement_baseline(uuid, uuid, uuid, public.baseline_type, text) to authenticated;

insert into public.instrument_definitions(instrument_key, instrument_version, display_name, content_hash, status, rights_status, is_active, definition)
values ('swan', 'phenx-px121502', 'SWAN Rating Scale', 'de0b805c121089661c98ecf5148a04cfff89d1364fd748dbf8920d873aea93e0', 'interim', 'private_demo_authorised', true,
$definition${
  "schemaVersion":"1.0","key":"swan","version":"phenx-px121502","status":"interim","displayName":"SWAN Rating Scale",
  "description":"Interim parent or teacher questionnaire for the private synthetic demonstrator.",
  "sourceCitation":"SWAN Rating Scale, © Dr. James Swanson. Source: PhenX Toolkit protocol 121502.","rightsStatus":"private_demo_authorised",
  "eligibleInformants":["parent","teacher"],"instructions":["For each item, compare this child with other children of the same age.","Select the best rating based on your observations over the past month."],
  "domains":[{"key":"inattention","label":"Inattention"},{"key":"hyperactivity_impulsivity","label":"Hyperactivity-impulsivity"}],
  "items":[
    {"key":"swan_01","domainKey":"inattention","prompt":"Give close attention to detail and avoid careless mistakes","responseType":"single_choice","required":true},
    {"key":"swan_02","domainKey":"inattention","prompt":"Sustain attention on tasks or play activities","responseType":"single_choice","required":true},
    {"key":"swan_03","domainKey":"inattention","prompt":"Listen when spoken to directly","responseType":"single_choice","required":true},
    {"key":"swan_04","domainKey":"inattention","prompt":"Follow through on instructions & finish school work/chores","responseType":"single_choice","required":true},
    {"key":"swan_05","domainKey":"inattention","prompt":"Organize tasks and activities","responseType":"single_choice","required":true},
    {"key":"swan_06","domainKey":"inattention","prompt":"Engage in tasks that require sustained mental effort","responseType":"single_choice","required":true},
    {"key":"swan_07","domainKey":"inattention","prompt":"Keep track of things necessary for activities","responseType":"single_choice","required":true},
    {"key":"swan_08","domainKey":"inattention","prompt":"Ignore extraneous stimuli","responseType":"single_choice","required":true},
    {"key":"swan_09","domainKey":"inattention","prompt":"Remember daily activities","responseType":"single_choice","required":true},
    {"key":"swan_10","domainKey":"hyperactivity_impulsivity","prompt":"Sit still (control movement of hands/feet or control squirming)","responseType":"single_choice","required":true},
    {"key":"swan_11","domainKey":"hyperactivity_impulsivity","prompt":"Stay seated (when required by class rules/social conventions)","responseType":"single_choice","required":true},
    {"key":"swan_12","domainKey":"hyperactivity_impulsivity","prompt":"Modulate motor activity (inhibit inappropriate running/climbing)","responseType":"single_choice","required":true},
    {"key":"swan_13","domainKey":"hyperactivity_impulsivity","prompt":"Play quietly (keep noise level reasonable)","responseType":"single_choice","required":true},
    {"key":"swan_14","domainKey":"hyperactivity_impulsivity","prompt":"Settle down and rest (control constant activity)","responseType":"single_choice","required":true},
    {"key":"swan_15","domainKey":"hyperactivity_impulsivity","prompt":"Modulate verbal activity (control excess talking)","responseType":"single_choice","required":true},
    {"key":"swan_16","domainKey":"hyperactivity_impulsivity","prompt":"Reflect on questions (control blurting out answers)","responseType":"single_choice","required":true},
    {"key":"swan_17","domainKey":"hyperactivity_impulsivity","prompt":"Await turn (stand in line and take turns)","responseType":"single_choice","required":true},
    {"key":"swan_18","domainKey":"hyperactivity_impulsivity","prompt":"Enter into conversation & games (control interrupting/intruding)","responseType":"single_choice","required":true}
  ],
  "scoring":{"key":"swan_domain_mean","version":"phenx-px121502-domain-mean-v1","method":"domain_mean","decimals":2,"minimumAnsweredPerDomain":9}
}$definition$::jsonb);

update public.instrument_definitions d set definition = jsonb_set(d.definition, '{items}', (
  select jsonb_agg(item || jsonb_build_object('options', '[{"key":"far_below","label":"Far below average","value":3},{"key":"below","label":"Below average","value":2},{"key":"slightly_below","label":"Slightly below average","value":1},{"key":"average","label":"Average for age","value":0},{"key":"slightly_above","label":"Slightly above average","value":-1},{"key":"above","label":"Above average","value":-2},{"key":"far_above","label":"Far above average","value":-3}]'::jsonb))
  from jsonb_array_elements(d.definition->'items') item
)) where instrument_key = 'swan' and instrument_version = 'phenx-px121502';
