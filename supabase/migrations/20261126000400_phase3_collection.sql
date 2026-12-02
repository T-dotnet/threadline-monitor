create table public.measurement_profiles (
  id uuid primary key default gen_random_uuid(),
  profile_key text not null,
  version integer not null check (version > 0),
  name text not null check (btrim(name) <> ''),
  description text not null default '',
  provisional boolean not null default true,
  definition jsonb not null check (jsonb_typeof(definition) = 'object'),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (profile_key, version)
);

create table public.measurement_plans (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  name text not null check (btrim(name) <> ''),
  status text not null default 'active' check (status in ('active', 'suspended', 'completed')),
  current_version integer not null default 1 check (current_version > 0),
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create unique index one_active_measurement_plan_per_patient on public.measurement_plans(patient_id)
  where status = 'active';

create table public.measurement_plan_versions (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references public.measurement_plans(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  version integer not null check (version > 0),
  profile_key text,
  profile_version integer,
  status text not null check (status in ('active', 'suspended', 'completed')),
  effective_from date not null,
  effective_to date,
  reason text not null default '',
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  unique (plan_id, version),
  check (effective_to is null or effective_to >= effective_from)
);

create table public.measurement_plan_items (
  id uuid primary key default gen_random_uuid(),
  plan_version_id uuid not null references public.measurement_plan_versions(id) on delete restrict,
  instrument_definition_id uuid not null references public.instrument_definitions(id) on delete restrict,
  informant text not null check (informant in ('parent', 'teacher', 'clinician', 'child')),
  cadence text not null check (cadence in ('ad_hoc', 'review', 'weekly', 'monthly', 'quarterly', 'custom')),
  interval_days integer check (interval_days is null or interval_days > 0),
  due_offset_days integer not null default 7 check (due_offset_days between 0 and 365),
  is_enabled boolean not null default true,
  unique (plan_version_id, instrument_definition_id, informant)
);

alter table public.measurement_requests drop constraint measurement_requests_status_check;
update public.measurement_requests set status = 'pending' where status = 'requested';
update public.measurement_requests set status = 'completed' where status = 'submitted';
alter table public.measurement_requests add column plan_version_id uuid references public.measurement_plan_versions(id) on delete restrict;
alter table public.measurement_requests add column instrument_definition_id uuid references public.instrument_definitions(id) on delete restrict;
alter table public.measurement_requests add column request_kind text not null default 'ad_hoc' check (request_kind in ('plan', 'ad_hoc', 'review', 'family_initiated'));
alter table public.measurement_requests add column issued_at timestamptz;
alter table public.measurement_requests add column completed_at timestamptz;
alter table public.measurement_requests add column cancelled_at timestamptz;
alter table public.measurement_requests add column expired_at timestamptz;
alter table public.measurement_requests add column created_by uuid references public.profiles(id) on delete restrict;
alter table public.measurement_requests add constraint measurement_requests_status_check
  check (status in ('draft', 'issued', 'pending', 'in_progress', 'completed', 'overdue', 'cancelled', 'expired'));
update public.measurement_requests r set instrument_definition_id = d.id
from public.instrument_definitions d where d.instrument_key = r.instrument_key and d.instrument_version = r.instrument_version;
update public.measurement_requests set issued_at = created_at where status in ('pending', 'in_progress', 'completed');
update public.measurement_requests set completed_at = created_at where status = 'completed';
create unique index no_duplicate_active_measurement_request on public.measurement_requests(patient_id, instrument_key, instrument_version, respondent)
  where status in ('draft', 'issued', 'pending', 'in_progress', 'overdue');

create table public.collection_invitations (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.measurement_requests(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  recipient_role text not null check (recipient_role in ('teacher', 'child')),
  token_hash text not null unique check (token_hash ~ '^[a-f0-9]{64}$'),
  token_hint text not null check (length(token_hint) = 8),
  expires_at timestamptz not null,
  revoked_at timestamptz,
  used_at timestamptz,
  use_count integer not null default 0 check (use_count >= 0),
  last_accessed_at timestamptz,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  check (expires_at > created_at)
);
create unique index one_open_invitation_per_request on public.collection_invitations(request_id)
  where revoked_at is null and used_at is null;

alter table public.measurement_sessions alter column contributor_id drop not null;
alter table public.measurement_sessions add column invitation_id uuid references public.collection_invitations(id) on delete restrict;
alter table public.measurement_sessions add column contributor_label text;
alter table public.measurement_sessions add column assistance jsonb not null default '{}'::jsonb check (jsonb_typeof(assistance) = 'object');
alter table public.measurement_sessions add constraint measurement_session_contributor_check
  check ((contributor_id is not null)::integer + (invitation_id is not null)::integer = 1);

create table public.reminder_preferences (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  user_id uuid not null references public.profiles(id) on delete restrict,
  channel text not null default 'in_app' check (channel in ('in_app', 'synthetic_email')),
  upcoming_days integer not null default 3 check (upcoming_days between 0 and 30),
  overdue_enabled boolean not null default true,
  is_enabled boolean not null default true,
  updated_at timestamptz not null default now(),
  unique (patient_id, user_id, channel)
);

create table public.reminder_deliveries (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.measurement_requests(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  recipient_role text not null check (recipient_role in ('parent', 'teacher', 'clinician', 'child')),
  reminder_kind text not null check (reminder_kind in ('upcoming', 'overdue')),
  channel text not null check (channel in ('in_app', 'synthetic_email')),
  status text not null default 'simulated_delivered' check (status in ('queued', 'simulated_delivered', 'cancelled')),
  scheduled_for date not null,
  delivered_at timestamptz,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  unique (request_id, reminder_kind, channel, scheduled_for)
);

alter table public.measurement_profiles enable row level security;
alter table public.measurement_plans enable row level security;
alter table public.measurement_plan_versions enable row level security;
alter table public.measurement_plan_items enable row level security;
alter table public.collection_invitations enable row level security;
alter table public.reminder_preferences enable row level security;
alter table public.reminder_deliveries enable row level security;

create policy measurement_profiles_read on public.measurement_profiles for select to authenticated using (private.can_use_app());
create policy measurement_plans_read on public.measurement_plans for select to authenticated using (private.can_access_patient(patient_id));
create policy measurement_plan_versions_read on public.measurement_plan_versions for select to authenticated using (private.can_access_patient(patient_id));
create policy measurement_plan_items_read on public.measurement_plan_items for select to authenticated using
  (exists (select 1 from public.measurement_plan_versions v where v.id = plan_version_id and private.can_access_patient(v.patient_id)));
create policy reminder_preferences_read on public.reminder_preferences for select to authenticated using (user_id = auth.uid() and private.can_access_patient(patient_id));
create policy reminder_deliveries_read on public.reminder_deliveries for select to authenticated using (private.can_access_patient(patient_id));

revoke all on public.measurement_profiles, public.measurement_plans, public.measurement_plan_versions,
  public.measurement_plan_items, public.collection_invitations, public.reminder_preferences, public.reminder_deliveries from anon;
revoke all on public.collection_invitations from authenticated;
grant select on public.measurement_profiles, public.measurement_plans, public.measurement_plan_versions,
  public.measurement_plan_items, public.reminder_preferences, public.reminder_deliveries to authenticated;

insert into public.measurement_profiles(profile_key, version, name, description, provisional, definition)
values ('paediatric_adhd_demo', 1, 'Paediatric ADHD monitoring', 'Provisional synthetic demonstration profile. A clinician must confirm and customise the schedule.', true,
  '{"items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"monthly","intervalDays":30,"dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"quarterly","intervalDays":90,"dueOffsetDays":10}]}'::jsonb);

create function public.create_measurement_plan(
  p_patient_id uuid, p_name text, p_profile_key text, p_items jsonb, p_effective_from date, p_reason text
) returns uuid language plpgsql security definer set search_path = '' as $$
declare result uuid; version_id uuid; selected_items jsonb; profile_row public.measurement_profiles%rowtype; item jsonb; definition_row public.instrument_definitions%rowtype;
begin
  if not private.can_manage_care_team(p_patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  if btrim(p_name) = '' then raise exception 'measurement plan name is required'; end if;
  if p_profile_key is not null then
    select * into profile_row from public.measurement_profiles where profile_key = p_profile_key and is_active order by version desc limit 1;
    if profile_row.id is null then raise exception 'active measurement profile not found'; end if;
  end if;
  selected_items := coalesce(p_items, profile_row.definition->'items');
  if selected_items is null or jsonb_typeof(selected_items) <> 'array' or jsonb_array_length(selected_items) = 0 then raise exception 'measurement plan requires at least one item'; end if;
  insert into public.measurement_plans(patient_id, name, created_by) values (p_patient_id, btrim(p_name), auth.uid()) returning id into result;
  insert into public.measurement_plan_versions(plan_id, patient_id, version, profile_key, profile_version, status, effective_from, reason, created_by)
    values (result, p_patient_id, 1, profile_row.profile_key, profile_row.version, 'active', coalesce(p_effective_from, current_date), btrim(coalesce(p_reason, '')), auth.uid()) returning id into version_id;
  for item in select value from jsonb_array_elements(selected_items) loop
    select * into definition_row from public.instrument_definitions where instrument_key = item->>'instrumentKey' and instrument_version = item->>'instrumentVersion' and is_active;
    if definition_row.id is null then raise exception 'active definition not found for plan item'; end if;
    if not ((definition_row.definition->'eligibleInformants') ? (item->>'informant')) then raise exception 'informant is not eligible for plan item'; end if;
    insert into public.measurement_plan_items(plan_version_id, instrument_definition_id, informant, cadence, interval_days, due_offset_days)
      values (version_id, definition_row.id, item->>'informant', item->>'cadence', nullif(item->>'intervalDays', '')::integer, coalesce((item->>'dueOffsetDays')::integer, 7));
  end loop;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), p_patient_id, 'measurement_plan_created', jsonb_build_object('plan_id', result, 'version', 1, 'profile_key', profile_row.profile_key, 'reason', btrim(coalesce(p_reason, ''))));
  return result;
end; $$;

create function public.set_measurement_plan_status(p_plan_id uuid, p_status text, p_reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare plan_row public.measurement_plans%rowtype; prior_version public.measurement_plan_versions%rowtype; next_version integer; next_version_id uuid;
begin
  select * into plan_row from public.measurement_plans where id = p_plan_id for update;
  if plan_row.id is null or not private.can_manage_care_team(plan_row.patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  if p_status not in ('active', 'suspended', 'completed') then raise exception 'invalid measurement plan status'; end if;
  if plan_row.status = p_status then return; end if;
  select * into prior_version from public.measurement_plan_versions where plan_id = p_plan_id and version = plan_row.current_version;
  next_version := plan_row.current_version + 1;
  update public.measurement_plan_versions set effective_to = current_date where id = prior_version.id and effective_to is null;
  insert into public.measurement_plan_versions(plan_id, patient_id, version, profile_key, profile_version, status, effective_from, reason, created_by)
    values (p_plan_id, plan_row.patient_id, next_version, prior_version.profile_key, prior_version.profile_version, p_status, current_date, btrim(p_reason), auth.uid()) returning id into next_version_id;
  insert into public.measurement_plan_items(plan_version_id, instrument_definition_id, informant, cadence, interval_days, due_offset_days, is_enabled)
    select next_version_id, instrument_definition_id, informant, cadence, interval_days, due_offset_days, is_enabled from public.measurement_plan_items where plan_version_id = prior_version.id;
  update public.measurement_plans set status = p_status, current_version = next_version, updated_at = now() where id = p_plan_id;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), plan_row.patient_id, 'measurement_plan_status_changed', jsonb_build_object('plan_id', p_plan_id, 'from', plan_row.status, 'to', p_status, 'version', next_version, 'reason', btrim(p_reason)));
end; $$;

create function public.revise_measurement_plan_item(
  p_plan_id uuid, p_instrument_definition_id uuid, p_informant text, p_cadence text, p_interval_days integer, p_due_offset_days integer, p_reason text
) returns uuid language plpgsql security definer set search_path = '' as $$
declare plan_row public.measurement_plans%rowtype; prior_version public.measurement_plan_versions%rowtype; next_version integer; next_version_id uuid; changed integer;
begin
  select * into plan_row from public.measurement_plans where id = p_plan_id for update;
  if plan_row.id is null or not private.can_manage_care_team(plan_row.patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  if plan_row.status = 'completed' then raise exception 'completed measurement plans cannot be revised'; end if;
  if p_cadence not in ('ad_hoc', 'review', 'weekly', 'monthly', 'quarterly', 'custom') then raise exception 'invalid collection cadence'; end if;
  if p_interval_days is not null and p_interval_days <= 0 then raise exception 'interval must be positive'; end if;
  if p_due_offset_days not between 0 and 365 then raise exception 'due offset is outside the supported range'; end if;
  select * into prior_version from public.measurement_plan_versions where plan_id = p_plan_id and version = plan_row.current_version;
  next_version := plan_row.current_version + 1;
  update public.measurement_plan_versions set effective_to = current_date where id = prior_version.id and effective_to is null;
  insert into public.measurement_plan_versions(plan_id, patient_id, version, profile_key, profile_version, status, effective_from, reason, created_by)
    values (p_plan_id, plan_row.patient_id, next_version, prior_version.profile_key, prior_version.profile_version, plan_row.status, current_date, btrim(p_reason), auth.uid()) returning id into next_version_id;
  insert into public.measurement_plan_items(plan_version_id, instrument_definition_id, informant, cadence, interval_days, due_offset_days, is_enabled)
    select next_version_id, instrument_definition_id, informant, cadence, interval_days, due_offset_days, is_enabled from public.measurement_plan_items where plan_version_id = prior_version.id;
  update public.measurement_plan_items set cadence = p_cadence, interval_days = p_interval_days, due_offset_days = p_due_offset_days
    where plan_version_id = next_version_id and instrument_definition_id = p_instrument_definition_id and informant = p_informant;
  get diagnostics changed = row_count;
  if changed <> 1 then raise exception 'measurement plan item not found'; end if;
  update public.measurement_plans set current_version = next_version, updated_at = now() where id = p_plan_id;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), plan_row.patient_id, 'measurement_plan_item_revised', jsonb_build_object('plan_id', p_plan_id, 'version', next_version, 'definition_id', p_instrument_definition_id, 'informant', p_informant, 'cadence', p_cadence, 'interval_days', p_interval_days, 'due_offset_days', p_due_offset_days, 'reason', btrim(p_reason)));
  return next_version_id;
end; $$;

create function public.issue_measurement_request(
  p_patient_id uuid, p_instrument_definition_id uuid, p_informant text, p_due_date date,
  p_request_kind text, p_plan_version_id uuid, p_issue boolean
) returns uuid language plpgsql security definer set search_path = '' as $$
declare definition_row public.instrument_definitions%rowtype; result uuid; next_status text;
begin
  if not private.can_manage_care_team(p_patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  select * into definition_row from public.instrument_definitions where id = p_instrument_definition_id and is_active;
  if definition_row.id is null then raise exception 'active instrument definition not found'; end if;
  if not ((definition_row.definition->'eligibleInformants') ? p_informant) then raise exception 'informant is not eligible for this instrument'; end if;
  if p_request_kind not in ('plan', 'ad_hoc', 'review') then raise exception 'invalid request kind'; end if;
  if p_due_date is not null and p_due_date < current_date then raise exception 'due date cannot be in the past'; end if;
  if p_plan_version_id is not null and not exists (
    select 1 from public.measurement_plan_versions v
    join public.measurement_plans p on p.id = v.plan_id
    where v.id = p_plan_version_id and v.patient_id = p_patient_id and p.status = 'active'
      and exists (select 1 from public.measurement_plan_items i where i.plan_version_id = v.id and i.instrument_definition_id = p_instrument_definition_id and i.informant = p_informant and i.is_enabled)
  ) then raise exception 'measurement plan item does not match this request'; end if;
  if exists (select 1 from public.measurement_requests where patient_id = p_patient_id and instrument_key = definition_row.instrument_key and instrument_version = definition_row.instrument_version and respondent = p_informant and status in ('draft', 'issued', 'pending', 'in_progress', 'overdue')) then raise exception 'an active request already exists for this instrument and informant'; end if;
  next_status := case when p_issue then 'pending' else 'draft' end;
  insert into public.measurement_requests(patient_id, instrument_key, instrument_version, display_name, respondent, status, due_date,
    plan_version_id, instrument_definition_id, request_kind, issued_at, created_by)
    values (p_patient_id, definition_row.instrument_key, definition_row.instrument_version, definition_row.display_name, p_informant, next_status, p_due_date,
      p_plan_version_id, definition_row.id, p_request_kind, case when p_issue then now() else null end, auth.uid()) returning id into result;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), p_patient_id, 'measurement_request_created', jsonb_build_object('request_id', result, 'informant', p_informant, 'kind', p_request_kind, 'issued', p_issue, 'due_date', p_due_date));
  return result;
end; $$;

create function public.family_start_measurement(p_patient_id uuid, p_instrument_definition_id uuid)
returns uuid language plpgsql security definer set search_path = '' as $$
declare definition_row public.instrument_definitions%rowtype; result uuid;
begin
  if not exists (select 1 from public.guardian_relationships where patient_id = p_patient_id and guardian_id = auth.uid() and status = 'active') then raise exception 'active family relationship required' using errcode = '42501'; end if;
  select * into definition_row from public.instrument_definitions where id = p_instrument_definition_id and is_active;
  if definition_row.id is null or not ((definition_row.definition->'eligibleInformants') ? 'parent') then raise exception 'family-facing definition is unavailable'; end if;
  select id into result from public.measurement_requests where patient_id = p_patient_id and instrument_key = definition_row.instrument_key and instrument_version = definition_row.instrument_version and respondent = 'parent' and status in ('draft', 'issued', 'pending', 'in_progress', 'overdue');
  if result is not null then return result; end if;
  insert into public.measurement_requests(patient_id, instrument_key, instrument_version, display_name, respondent, status, due_date,
    instrument_definition_id, request_kind, issued_at, created_by)
    values (p_patient_id, definition_row.instrument_key, definition_row.instrument_version, definition_row.display_name, 'parent', 'pending', current_date + 7,
      definition_row.id, 'family_initiated', now(), auth.uid()) returning id into result;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), p_patient_id, 'family_measurement_started', jsonb_build_object('request_id', result, 'definition_id', definition_row.id));
  return result;
end; $$;

create function public.create_collection_invitation(p_request_id uuid, p_expires_at timestamptz)
returns text language plpgsql security definer set search_path = '' as $$
declare request_row public.measurement_requests%rowtype; token text; result uuid;
begin
  select * into request_row from public.measurement_requests where id = p_request_id for update;
  if request_row.id is null or not private.can_manage_care_team(request_row.patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  if request_row.respondent not in ('teacher', 'child') then raise exception 'scoped invitation is only available for teacher or child requests'; end if;
  if request_row.status not in ('issued', 'pending', 'in_progress', 'overdue') then raise exception 'request is not open for invitation'; end if;
  if p_expires_at <= now() or p_expires_at > now() + interval '30 days' then raise exception 'invitation expiry must be within 30 days'; end if;
  if exists (select 1 from public.collection_invitations where request_id = p_request_id and revoked_at is null and used_at is null) then raise exception 'an active invitation already exists'; end if;
  token := encode(extensions.gen_random_bytes(32), 'hex');
  insert into public.collection_invitations(request_id, patient_id, recipient_role, token_hash, token_hint, expires_at, created_by)
    values (p_request_id, request_row.patient_id, request_row.respondent, encode(extensions.digest(token, 'sha256'), 'hex'), left(token, 8), p_expires_at, auth.uid()) returning id into result;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), request_row.patient_id, 'collection_invitation_created', jsonb_build_object('invitation_id', result, 'request_id', p_request_id, 'recipient_role', request_row.respondent, 'expires_at', p_expires_at));
  return token;
end; $$;

create function public.revoke_collection_invitation(p_invitation_id uuid, p_reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare invitation_row public.collection_invitations%rowtype;
begin
  select * into invitation_row from public.collection_invitations where id = p_invitation_id for update;
  if invitation_row.id is null or not private.can_manage_care_team(invitation_row.patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  update public.collection_invitations set revoked_at = now() where id = p_invitation_id and revoked_at is null;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), invitation_row.patient_id, 'collection_invitation_revoked', jsonb_build_object('invitation_id', p_invitation_id, 'reason', btrim(p_reason)));
end; $$;

create function private.invitation_for_token(p_token text) returns public.collection_invitations
language sql stable security definer set search_path = '' as $$
  select i from public.collection_invitations i where i.token_hash = encode(extensions.digest(p_token, 'sha256'), 'hex') limit 1;
$$;
revoke all on function private.invitation_for_token(text) from public, anon, authenticated;

create function public.get_collection_invitation(p_token text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare invitation_row public.collection_invitations%rowtype; request_row public.measurement_requests%rowtype; session_row public.measurement_sessions%rowtype; definition_row public.instrument_definitions%rowtype; patient_name text; requester_name text; response_rows jsonb;
begin
  invitation_row := private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null then raise exception 'invitation is invalid or unavailable' using errcode = '42501'; end if;
  if invitation_row.used_at is not null then raise exception 'invitation has already been used' using errcode = '42501'; end if;
  select * into request_row from public.measurement_requests where id = invitation_row.request_id;
  if invitation_row.expires_at <= now() and request_row.status not in ('completed', 'cancelled') then
    raise exception 'invitation has expired' using errcode = '42501';
  end if;
  if request_row.status in ('cancelled', 'expired') then raise exception 'invitation is no longer available' using errcode = '42501'; end if;
  select * into definition_row from public.instrument_definitions where id = request_row.instrument_definition_id;
  select given_name into patient_name from public.patients where id = request_row.patient_id;
  select display_name into requester_name from public.profiles where id = invitation_row.created_by;
  select * into session_row from public.measurement_sessions where invitation_id = invitation_row.id order by started_at desc limit 1;
  select coalesce(jsonb_agg(jsonb_build_object('itemKey', r.item_key, 'state', r.state, 'rawValue', r.raw_value, 'savedAt', r.saved_at) order by r.saved_at), '[]'::jsonb)
    into response_rows from public.measurement_responses r where r.session_id = session_row.id;
  update public.collection_invitations set last_accessed_at = now() where id = invitation_row.id;
  return jsonb_build_object('invitationId', invitation_row.id, 'requestId', request_row.id, 'patientGivenName', patient_name,
    'requestedBy', requester_name, 'recipientRole', invitation_row.recipient_role, 'recipientDescription', 'The requesting clinician and authorised care team',
    'expiresAt', invitation_row.expires_at, 'status', request_row.status, 'definition', definition_row.definition,
    'sessionId', session_row.id, 'sessionStatus', session_row.status, 'savedAt', session_row.saved_at, 'responses', response_rows);
end; $$;

create function public.start_invited_measurement_session(p_token text, p_assistance jsonb) returns uuid
language plpgsql security definer set search_path = '' as $$
declare invitation_row public.collection_invitations%rowtype; request_row public.measurement_requests%rowtype; definition_row public.instrument_definitions%rowtype; result uuid;
begin
  invitation_row := private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at <= now() then raise exception 'invitation is invalid or unavailable' using errcode = '42501'; end if;
  if p_assistance is null or jsonb_typeof(p_assistance) <> 'object' then raise exception 'participation context must be an object'; end if;
  if invitation_row.recipient_role = 'child' and (
    coalesce((p_assistance->>'assentConfirmed')::boolean, false) is not true
    or coalesce((p_assistance->>'sharingAcknowledged')::boolean, false) is not true
    or coalesce(jsonb_typeof(p_assistance->'assistanceProvided'), '') <> 'boolean'
  ) then raise exception 'child assent, sharing acknowledgement and assistance status are required'; end if;
  select * into request_row from public.measurement_requests where id = invitation_row.request_id for update;
  if request_row.status not in ('issued', 'pending', 'in_progress', 'overdue') then raise exception 'request is not open'; end if;
  select id into result from public.measurement_sessions where invitation_id = invitation_row.id and status in ('draft', 'in_progress');
  if result is not null then return result; end if;
  select * into definition_row from public.instrument_definitions where id = request_row.instrument_definition_id and is_active;
  if definition_row.id is null or not ((definition_row.definition->'eligibleInformants') ? invitation_row.recipient_role) then raise exception 'active eligible definition not found'; end if;
  insert into public.measurement_sessions(patient_id, request_id, instrument_key, instrument_version, definition_hash, definition_snapshot,
    informant, contributor_id, invitation_id, contributor_label, assistance, context)
    values (request_row.patient_id, request_row.id, request_row.instrument_key, request_row.instrument_version, definition_row.content_hash, definition_row.definition,
      invitation_row.recipient_role, null, invitation_row.id, 'Invited ' || invitation_row.recipient_role, p_assistance, jsonb_build_object('source', 'scoped_invitation', 'purpose', request_row.request_kind)) returning id into result;
  update public.measurement_requests set status = 'in_progress' where id = request_row.id;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (null, request_row.patient_id, 'invited_measurement_started', jsonb_build_object('invitation_id', invitation_row.id, 'session_id', result, 'recipient_role', invitation_row.recipient_role));
  return result;
end; $$;

create function public.save_invited_measurement_response(p_token text, p_item_key text, p_state public.response_state, p_raw_value jsonb)
returns void language plpgsql security definer set search_path = '' as $$
declare invitation_row public.collection_invitations%rowtype; session_row public.measurement_sessions%rowtype; item jsonb; response_type text; permitted boolean;
begin
  invitation_row := private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at <= now() then raise exception 'invitation is invalid or unavailable' using errcode = '42501'; end if;
  select * into session_row from public.measurement_sessions where invitation_id = invitation_row.id for update;
  if session_row.id is null or session_row.status not in ('draft', 'in_progress') then raise exception 'invited session is unavailable'; end if;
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
  insert into public.measurement_responses(session_id, item_key, state, raw_value) values (session_row.id, p_item_key, p_state, p_raw_value)
    on conflict (session_id, item_key) do update set state = excluded.state, raw_value = excluded.raw_value, saved_at = now();
  update public.measurement_sessions set status = 'in_progress', saved_at = now() where id = session_row.id;
end; $$;

create function public.submit_invited_measurement_session(p_token text, p_observed_on date) returns uuid
language plpgsql security definer set search_path = '' as $$
declare invitation_row public.collection_invitations%rowtype; session_row public.measurement_sessions%rowtype; missing_count integer; result_id uuid; domain jsonb; domain_key text; domain_label text;
  item_count integer; answer_count integer; domain_mean numeric; result_values jsonb := '{}'::jsonb; result_counts jsonb := '{}'::jsonb;
begin
  invitation_row := private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at <= now() then raise exception 'invitation is invalid or unavailable' using errcode = '42501'; end if;
  select * into session_row from public.measurement_sessions where invitation_id = invitation_row.id for update;
  if session_row.id is null or session_row.status not in ('draft', 'in_progress') then raise exception 'invited session cannot be submitted'; end if;
  select count(*) into missing_count from jsonb_array_elements(session_row.definition_snapshot->'items') item
    where not exists (select 1 from public.measurement_responses r where r.session_id = session_row.id and r.item_key = item->>'key')
      or ((item->>'required')::boolean and not exists (select 1 from public.measurement_responses r where r.session_id = session_row.id and r.item_key = item->>'key' and r.state = 'answered'));
  if missing_count > 0 then raise exception 'all required responses must be answered; missing responses are never scored as zero'; end if;
  if session_row.definition_snapshot#>>'{scoring,method}' <> 'domain_mean' then raise exception 'definition has no supported scoring methodology'; end if;
  for domain in select value from jsonb_array_elements(session_row.definition_snapshot->'domains') loop
    domain_key := domain->>'key'; domain_label := domain->>'label';
    select count(*), count(r.id), avg((r.raw_value#>>'{}')::numeric) into item_count, answer_count, domain_mean
      from jsonb_array_elements(session_row.definition_snapshot->'items') item
      left join public.measurement_responses r on r.session_id = session_row.id and r.item_key = item->>'key' and r.state = 'answered'
      where item->>'domainKey' = domain_key;
    if answer_count < coalesce((session_row.definition_snapshot#>>'{scoring,minimumAnsweredPerDomain}')::integer, item_count) then raise exception '% does not contain enough answered items to score', domain_label; end if;
    result_values := result_values || jsonb_build_object(domain_key, round(domain_mean, (session_row.definition_snapshot#>>'{scoring,decimals}')::integer));
    result_counts := result_counts || jsonb_build_object(domain_key, answer_count);
  end loop;
  insert into public.measurement_results(session_id, patient_id, instrument_key, instrument_version, informant, observed_on, scoring_key, scoring_version, values, answered_counts, calculation_provenance)
    values (session_row.id, session_row.patient_id, session_row.instrument_key, session_row.instrument_version, session_row.informant, p_observed_on,
      session_row.definition_snapshot#>>'{scoring,key}', session_row.definition_snapshot#>>'{scoring,version}', result_values, result_counts,
      jsonb_build_object('method', 'domain_mean', 'definition_hash', session_row.definition_hash, 'session_id', session_row.id, 'calculated_at', now(), 'missing_as_zero', false, 'source', 'scoped_invitation')) returning id into result_id;
  update public.measurement_sessions set status = 'submitted', submitted_at = now(), saved_at = now(), context = context || jsonb_build_object('observedOn', p_observed_on) where id = session_row.id;
  update public.measurement_requests set status = 'completed', completed_at = now() where id = session_row.request_id;
  update public.collection_invitations set used_at = now(), use_count = use_count + 1 where id = invitation_row.id;
  insert into public.timeline_events(patient_id, occurred_at, title, detail, source_label) values
    (session_row.patient_id, now(), 'Measurement submitted', session_row.instrument_key || ' response submitted by ' || session_row.informant || '.', 'Scoped invitation');
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (null, session_row.patient_id, 'invited_measurement_submitted', jsonb_build_object('invitation_id', invitation_row.id, 'session_id', session_row.id, 'result_id', result_id, 'definition_hash', session_row.definition_hash));
  return result_id;
end; $$;

create function public.cancel_measurement_request(p_request_id uuid, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
declare request_row public.measurement_requests%rowtype;
begin
  select * into request_row from public.measurement_requests where id = p_request_id for update;
  if request_row.id is null or not private.can_manage_care_team(request_row.patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  if request_row.status in ('completed', 'cancelled', 'expired') then raise exception 'request is already closed'; end if;
  update public.measurement_requests set status = 'cancelled', cancelled_at = now() where id = p_request_id;
  update public.collection_invitations set revoked_at = coalesce(revoked_at, now()) where request_id = p_request_id and used_at is null;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), request_row.patient_id, 'measurement_request_cancelled', jsonb_build_object('request_id', p_request_id, 'reason', btrim(p_reason)));
end; $$;

create function public.reschedule_measurement_request(p_request_id uuid, p_due_date date, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
declare request_row public.measurement_requests%rowtype;
begin
  select * into request_row from public.measurement_requests where id = p_request_id for update;
  if request_row.id is null or not private.can_manage_care_team(request_row.patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  if request_row.status in ('completed', 'cancelled', 'expired') then raise exception 'closed request cannot be rescheduled'; end if;
  if p_due_date < current_date then raise exception 'due date cannot be in the past'; end if;
  update public.measurement_requests set due_date = p_due_date, status = case when status = 'overdue' then 'pending' else status end where id = p_request_id;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), request_row.patient_id, 'measurement_request_rescheduled', jsonb_build_object('request_id', p_request_id, 'from', request_row.due_date, 'to', p_due_date, 'reason', btrim(p_reason)));
end; $$;

create function public.queue_synthetic_reminder(p_request_id uuid, p_reminder_kind text, p_channel text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare request_row public.measurement_requests%rowtype; result uuid;
begin
  select * into request_row from public.measurement_requests where id = p_request_id;
  if request_row.id is null or not private.can_access_patient(request_row.patient_id) then raise exception 'request access denied' using errcode = '42501'; end if;
  if p_reminder_kind not in ('upcoming', 'overdue') or p_channel not in ('in_app', 'synthetic_email') then raise exception 'invalid reminder input'; end if;
  if request_row.status in ('completed', 'cancelled', 'expired') then raise exception 'closed request cannot receive reminders'; end if;
  insert into public.reminder_deliveries(request_id, patient_id, recipient_role, reminder_kind, channel, status, scheduled_for, delivered_at, created_by)
    values (request_row.id, request_row.patient_id, request_row.respondent, p_reminder_kind, p_channel, 'simulated_delivered', current_date, now(), auth.uid())
    on conflict (request_id, reminder_kind, channel, scheduled_for) do update set delivered_at = excluded.delivered_at returning id into result;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), request_row.patient_id, 'synthetic_reminder_recorded', jsonb_build_object('reminder_id', result, 'request_id', request_row.id, 'kind', p_reminder_kind, 'channel', p_channel));
  return result;
end; $$;

create function public.set_reminder_preference(p_patient_id uuid, p_channel text, p_enabled boolean, p_upcoming_days integer, p_overdue_enabled boolean)
returns uuid language plpgsql security definer set search_path = '' as $$
declare result uuid;
begin
  if not private.can_access_patient(p_patient_id) then raise exception 'patient access denied' using errcode = '42501'; end if;
  if p_channel not in ('in_app', 'synthetic_email') then raise exception 'unsupported reminder channel'; end if;
  if p_upcoming_days not between 0 and 30 then raise exception 'upcoming reminder interval is outside the supported range'; end if;
  insert into public.reminder_preferences(patient_id, user_id, channel, upcoming_days, overdue_enabled, is_enabled, updated_at)
    values (p_patient_id, auth.uid(), p_channel, p_upcoming_days, p_overdue_enabled, p_enabled, now())
    on conflict (patient_id, user_id, channel) do update set upcoming_days = excluded.upcoming_days, overdue_enabled = excluded.overdue_enabled, is_enabled = excluded.is_enabled, updated_at = now()
    returning id into result;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), p_patient_id, 'reminder_preference_changed', jsonb_build_object('preference_id', result, 'channel', p_channel, 'enabled', p_enabled, 'upcoming_days', p_upcoming_days, 'overdue_enabled', p_overdue_enabled));
  return result;
end; $$;

create function public.refresh_measurement_request_states() returns integer
language plpgsql security definer set search_path = '' as $$
declare changed integer; expired_count integer;
begin
  update public.measurement_requests r set status = 'expired', expired_at = now()
    where r.status in ('issued', 'pending', 'in_progress', 'overdue') and private.can_access_patient(r.patient_id)
      and exists (select 1 from public.collection_invitations i where i.request_id = r.id and i.expires_at <= now() and i.used_at is null and i.revoked_at is null);
  get diagnostics expired_count = row_count;
  update public.measurement_requests set status = 'overdue'
    where due_date < current_date and status in ('issued', 'pending', 'in_progress') and private.can_access_patient(patient_id);
  get diagnostics changed = row_count;
  return changed + expired_count;
end; $$;

create function public.materialise_due_measurement_requests() returns integer
language plpgsql security definer set search_path = '' as $$
declare plan_item record; last_completion date; next_issue date; created_count integer := 0; request_id uuid;
begin
  for plan_item in
    select p.id as plan_id, p.patient_id, p.created_by, v.id as plan_version_id, v.effective_from,
      i.instrument_definition_id, i.informant, i.interval_days, i.due_offset_days,
      d.instrument_key, d.instrument_version, d.display_name
    from public.measurement_plans p
    join public.measurement_plan_versions v on v.plan_id = p.id and v.version = p.current_version
    join public.measurement_plan_items i on i.plan_version_id = v.id and i.is_enabled
    join public.instrument_definitions d on d.id = i.instrument_definition_id and d.is_active
    where p.status = 'active' and i.interval_days is not null and private.can_manage_care_team(p.patient_id)
  loop
    select max(completed_at)::date into last_completion from public.measurement_requests
      where patient_id = plan_item.patient_id and instrument_definition_id = plan_item.instrument_definition_id
        and respondent = plan_item.informant and status = 'completed';
    next_issue := coalesce(last_completion + plan_item.interval_days, plan_item.effective_from);
    if next_issue <= current_date and not exists (
      select 1 from public.measurement_requests where patient_id = plan_item.patient_id
        and instrument_definition_id = plan_item.instrument_definition_id and respondent = plan_item.informant
        and status in ('draft', 'issued', 'pending', 'in_progress', 'overdue')
    ) then
      insert into public.measurement_requests(patient_id, instrument_key, instrument_version, display_name, respondent, status, due_date,
        plan_version_id, instrument_definition_id, request_kind, issued_at, created_by)
        values (plan_item.patient_id, plan_item.instrument_key, plan_item.instrument_version, plan_item.display_name, plan_item.informant, 'pending', current_date + plan_item.due_offset_days,
          plan_item.plan_version_id, plan_item.instrument_definition_id, 'plan', now(), plan_item.created_by) returning id into request_id;
      insert into public.audit_events(actor_id, patient_id, action, detail) values
        (auth.uid(), plan_item.patient_id, 'scheduled_measurement_request_created', jsonb_build_object('request_id', request_id, 'plan_id', plan_item.plan_id, 'plan_version_id', plan_item.plan_version_id, 'informant', plan_item.informant));
      created_count := created_count + 1;
    end if;
  end loop;
  return created_count;
end; $$;

create or replace function public.start_measurement_session(
  p_patient_id uuid, p_request_id uuid, p_informant text, p_context jsonb default '{}'::jsonb
) returns uuid language plpgsql security definer set search_path = '' as $$
declare result uuid; request_row public.measurement_requests%rowtype; definition_row public.instrument_definitions%rowtype; actor_role public.user_role;
begin
  if not private.can_access_patient(p_patient_id) then raise exception 'patient access denied' using errcode = '42501'; end if;
  select role into actor_role from public.profiles where id = auth.uid();
  select * into request_row from public.measurement_requests where id = p_request_id and patient_id = p_patient_id;
  if request_row.id is null or request_row.status not in ('issued', 'pending', 'in_progress', 'overdue') then raise exception 'eligible measurement request not found'; end if;
  if request_row.respondent <> p_informant then raise exception 'informant does not match request'; end if;
  if actor_role = 'family' and p_informant <> 'parent' then raise exception 'family accounts can complete parent requests only' using errcode = '42501'; end if;
  if actor_role = 'admin' then raise exception 'administrators cannot contribute patient measurements' using errcode = '42501'; end if;
  select * into definition_row from public.instrument_definitions where id = request_row.instrument_definition_id and is_active;
  if definition_row.id is null then raise exception 'active instrument definition not found'; end if;
  if not ((definition_row.definition->'eligibleInformants') ? p_informant) then raise exception 'informant is not eligible for this definition'; end if;
  select id into result from public.measurement_sessions where request_id = p_request_id and status in ('draft', 'in_progress');
  if result is not null then
    if not exists (select 1 from public.measurement_sessions where id = result and contributor_id = auth.uid() and invitation_id is null) then raise exception 'open session belongs to another contributor' using errcode = '42501'; end if;
    return result;
  end if;
  insert into public.measurement_sessions(patient_id, request_id, instrument_key, instrument_version, definition_hash, definition_snapshot, informant, contributor_id, context)
    values (p_patient_id, p_request_id, request_row.instrument_key, request_row.instrument_version, definition_row.content_hash, definition_row.definition, p_informant, auth.uid(), p_context || jsonb_build_object('source', 'monitor_questionnaire')) returning id into result;
  update public.measurement_requests set status = 'in_progress' where id = p_request_id;
  insert into public.audit_events(actor_id, patient_id, action, detail) values (auth.uid(), p_patient_id, 'measurement_session_started', jsonb_build_object('session_id', result, 'request_id', p_request_id, 'informant', p_informant));
  return result;
end; $$;

create or replace function public.save_measurement_response(
  p_session_id uuid, p_item_key text, p_state public.response_state, p_raw_value jsonb
) returns void language plpgsql security definer set search_path = '' as $$
declare session_row public.measurement_sessions%rowtype; item jsonb; response_type text; permitted boolean;
begin
  select * into session_row from public.measurement_sessions where id = p_session_id for update;
  if session_row.id is null or session_row.invitation_id is not null or not private.can_access_patient(session_row.patient_id) or session_row.contributor_id is distinct from auth.uid() then raise exception 'measurement session access denied' using errcode = '42501'; end if;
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

create or replace function public.submit_measurement_session(p_session_id uuid, p_observed_on date) returns uuid
language plpgsql security definer set search_path = '' as $$
declare session_row public.measurement_sessions%rowtype; missing_count integer; result_id uuid; domain jsonb; domain_key text; domain_label text;
  item_count integer; answer_count integer; domain_mean numeric; result_values jsonb := '{}'::jsonb; result_counts jsonb := '{}'::jsonb;
begin
  select * into session_row from public.measurement_sessions where id = p_session_id for update;
  if session_row.id is null or session_row.invitation_id is not null or not private.can_access_patient(session_row.patient_id) or session_row.contributor_id is distinct from auth.uid() then raise exception 'measurement session access denied' using errcode = '42501'; end if;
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
  update public.measurement_requests set status = 'completed', completed_at = now() where id = session_row.request_id;
  insert into public.timeline_events(patient_id, occurred_at, title, detail, source_label) values (session_row.patient_id, now(), 'Measurement submitted', session_row.instrument_key || ' response submitted by ' || session_row.informant || '.', 'Threadline Monitor');
  insert into public.audit_events(actor_id, patient_id, action, detail) values (auth.uid(), session_row.patient_id, 'measurement_session_submitted', jsonb_build_object('session_id', p_session_id, 'result_id', result_id, 'definition_hash', session_row.definition_hash));
  return result_id;
end; $$;

revoke all on function public.create_measurement_plan(uuid, text, text, jsonb, date, text), public.set_measurement_plan_status(uuid, text, text),
  public.revise_measurement_plan_item(uuid, uuid, text, text, integer, integer, text),
  public.issue_measurement_request(uuid, uuid, text, date, text, uuid, boolean), public.family_start_measurement(uuid, uuid),
  public.create_collection_invitation(uuid, timestamptz), public.revoke_collection_invitation(uuid, text), public.cancel_measurement_request(uuid, text),
  public.reschedule_measurement_request(uuid, date, text), public.queue_synthetic_reminder(uuid, text, text), public.refresh_measurement_request_states(),
  public.materialise_due_measurement_requests(),
  public.set_reminder_preference(uuid, text, boolean, integer, boolean),
  public.start_measurement_session(uuid, uuid, text, jsonb), public.save_measurement_response(uuid, text, public.response_state, jsonb),
  public.submit_measurement_session(uuid, date) from public, anon;
grant execute on function public.create_measurement_plan(uuid, text, text, jsonb, date, text), public.set_measurement_plan_status(uuid, text, text),
  public.revise_measurement_plan_item(uuid, uuid, text, text, integer, integer, text),
  public.issue_measurement_request(uuid, uuid, text, date, text, uuid, boolean), public.family_start_measurement(uuid, uuid),
  public.create_collection_invitation(uuid, timestamptz), public.revoke_collection_invitation(uuid, text), public.cancel_measurement_request(uuid, text),
  public.reschedule_measurement_request(uuid, date, text), public.queue_synthetic_reminder(uuid, text, text), public.refresh_measurement_request_states(),
  public.materialise_due_measurement_requests(),
  public.set_reminder_preference(uuid, text, boolean, integer, boolean),
  public.start_measurement_session(uuid, uuid, text, jsonb), public.save_measurement_response(uuid, text, public.response_state, jsonb),
  public.submit_measurement_session(uuid, date) to authenticated;

revoke all on function public.get_collection_invitation(text), public.start_invited_measurement_session(text, jsonb),
  public.save_invited_measurement_response(text, text, public.response_state, jsonb), public.submit_invited_measurement_session(text, date) from public;
grant execute on function public.get_collection_invitation(text), public.start_invited_measurement_session(text, jsonb),
  public.save_invited_measurement_response(text, text, public.response_state, jsonb), public.submit_invited_measurement_session(text, date) to anon, authenticated;
