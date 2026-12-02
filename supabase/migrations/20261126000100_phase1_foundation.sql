create schema if not exists private;
create extension if not exists pgcrypto with schema extensions;

create type public.user_role as enum ('family', 'clinician', 'admin');
create type public.account_status as enum ('active', 'pending', 'approved', 'rejected', 'suspended');
create type public.relationship_status as enum ('active', 'revoked');
create type public.care_role as enum ('lead_clinician', 'clinician');
create type public.practice_role as enum ('owner', 'member');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete restrict,
  display_name text not null check (btrim(display_name) <> ''),
  role public.user_role not null,
  status public.account_status not null,
  status_reason text,
  reviewed_by uuid references public.profiles(id) on delete restrict,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((role = 'clinician' and status in ('pending', 'approved', 'rejected', 'suspended'))
    or (role in ('family', 'admin') and status in ('active', 'suspended')))
);

create table public.practices (
  id uuid primary key default gen_random_uuid(),
  name text not null check (btrim(name) <> ''),
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now()
);
create table public.practice_memberships (
  id uuid primary key default gen_random_uuid(),
  practice_id uuid not null references public.practices(id) on delete restrict,
  clinician_id uuid not null references public.profiles(id) on delete restrict,
  practice_role public.practice_role not null default 'member',
  status public.relationship_status not null default 'active',
  created_at timestamptz not null default now(),
  revoked_at timestamptz,
  unique (practice_id, clinician_id),
  check ((status = 'revoked') = (revoked_at is not null))
);

create table public.patients (
  id uuid primary key default gen_random_uuid(),
  given_name text not null check (btrim(given_name) <> ''),
  birth_year smallint not null check (birth_year between 2008 and 2026),
  is_synthetic boolean not null default true check (is_synthetic),
  tracking_mode text not null check (tracking_mode in ('clinician_connected', 'family_independent')),
  next_review_date date,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now()
);
create table public.guardian_relationships (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  guardian_id uuid not null references public.profiles(id) on delete restrict,
  authority text not null check (authority in ('guardian', 'authorised_family')),
  status public.relationship_status not null default 'active',
  created_at timestamptz not null default now(),
  revoked_at timestamptz,
  unique (patient_id, guardian_id),
  check ((status = 'revoked') = (revoked_at is not null))
);
create table public.care_relationships (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  clinician_id uuid not null references public.profiles(id) on delete restrict,
  care_role public.care_role not null,
  status public.relationship_status not null default 'active',
  created_at timestamptz not null default now(),
  revoked_at timestamptz,
  unique (patient_id, clinician_id),
  check ((status = 'revoked') = (revoked_at is not null))
);
create unique index one_active_lead on public.care_relationships(patient_id)
  where care_role = 'lead_clinician' and status = 'active';

create table public.patient_actions (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id),
  title text not null, detail text not null default '', due_date date,
  status text not null default 'open' check (status in ('open', 'complete')),
  audience public.user_role not null check (audience in ('clinician', 'family')),
  created_at timestamptz not null default now(), completed_at timestamptz
);
create table public.timeline_events (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id),
  occurred_at timestamptz not null, title text not null, detail text not null default '',
  source_label text not null, created_at timestamptz not null default now()
);
create table public.measurement_requests (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id),
  instrument_key text not null, instrument_version text not null, display_name text not null,
  respondent text not null check (respondent in ('parent', 'teacher', 'clinician', 'child')),
  status text not null default 'requested' check (status in ('requested', 'submitted', 'cancelled')),
  due_date date, created_at timestamptz not null default now()
);
create table public.evidence_imports (
  id uuid primary key default gen_random_uuid(), package_id uuid not null,
  patient_id uuid not null references public.patients(id), source_system text not null,
  source_record_id text not null, source_version text not null, schema_version text not null,
  checksum text not null check (checksum ~ '^[a-f0-9]{64}$'), original_package jsonb not null,
  imported_by uuid not null references public.profiles(id), imported_at timestamptz not null default now(),
  unique (source_system, source_record_id, source_version)
);
create table public.measurement_imports (
  id uuid primary key default gen_random_uuid(), import_id uuid not null unique,
  patient_id uuid not null references public.patients(id), source_system text not null,
  source_record_id text not null, source_version text not null, schema_version text not null,
  instrument_key text not null, instrument_version text not null, respondent text not null,
  checksum text not null check (checksum ~ '^[a-f0-9]{64}$'), original_import jsonb not null,
  imported_by uuid not null references public.profiles(id), imported_at timestamptz not null default now(),
  unique (source_system, source_record_id, source_version)
);
create table public.audit_events (
  id uuid primary key default gen_random_uuid(), occurred_at timestamptz not null default clock_timestamp(),
  actor_id uuid references public.profiles(id), patient_id uuid references public.patients(id),
  action text not null, detail jsonb not null default '{}'::jsonb check (jsonb_typeof(detail) = 'object')
);

create function private.is_admin() returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin' and status = 'active');
$$;
create function private.can_use_app() returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and
    ((role = 'clinician' and status = 'approved') or (role in ('family', 'admin') and status = 'active')));
$$;
create function private.can_access_patient(target uuid) returns boolean language sql stable security definer set search_path = '' as $$
  select private.can_use_app() and (exists (select 1 from public.guardian_relationships where patient_id = target and guardian_id = auth.uid() and status = 'active')
    or exists (select 1 from public.care_relationships where patient_id = target and clinician_id = auth.uid() and status = 'active'));
$$;
create function private.can_manage_care_team(target uuid) returns boolean language sql stable security definer set search_path = '' as $$
  select private.can_use_app() and exists (select 1 from public.care_relationships where patient_id = target
    and clinician_id = auth.uid() and status = 'active' and care_role = 'lead_clinician');
$$;
revoke all on function private.is_admin(), private.can_use_app(), private.can_access_patient(uuid), private.can_manage_care_team(uuid) from public;
grant execute on function private.is_admin(), private.can_use_app(), private.can_access_patient(uuid), private.can_manage_care_team(uuid) to authenticated;

alter table public.profiles enable row level security;
alter table public.practices enable row level security;
alter table public.practice_memberships enable row level security;
alter table public.patients enable row level security;
alter table public.guardian_relationships enable row level security;
alter table public.care_relationships enable row level security;
alter table public.patient_actions enable row level security;
alter table public.timeline_events enable row level security;
alter table public.measurement_requests enable row level security;
alter table public.evidence_imports enable row level security;
alter table public.measurement_imports enable row level security;
alter table public.audit_events enable row level security;

create policy profiles_read on public.profiles for select to authenticated using (id = auth.uid() or private.is_admin());
create policy practices_read on public.practices for select to authenticated using
  (exists (select 1 from public.practice_memberships where practice_id = id and clinician_id = auth.uid() and status = 'active'));
create policy memberships_read on public.practice_memberships for select to authenticated using (clinician_id = auth.uid());
create policy patients_read on public.patients for select to authenticated using (private.can_access_patient(id));
create policy guardians_read on public.guardian_relationships for select to authenticated using (private.can_access_patient(patient_id));
create policy care_read on public.care_relationships for select to authenticated using (private.can_access_patient(patient_id));
create policy actions_read on public.patient_actions for select to authenticated using (private.can_access_patient(patient_id));
create policy timeline_read on public.timeline_events for select to authenticated using (private.can_access_patient(patient_id));
create policy requests_read on public.measurement_requests for select to authenticated using (private.can_access_patient(patient_id));
create policy evidence_read on public.evidence_imports for select to authenticated using (private.can_access_patient(patient_id));
create policy measurement_read on public.measurement_imports for select to authenticated using (private.can_access_patient(patient_id));
create policy audit_read on public.audit_events for select to authenticated using
  (actor_id = auth.uid() or (patient_id is not null and private.can_access_patient(patient_id)) or (patient_id is null and private.is_admin()));

revoke all on all tables in schema public from anon;
grant select on public.profiles, public.practices, public.practice_memberships, public.patients,
  public.guardian_relationships, public.care_relationships, public.patient_actions, public.timeline_events,
  public.measurement_requests, public.evidence_imports, public.measurement_imports, public.audit_events to authenticated;

create function public.create_synthetic_patient(p_given_name text, p_age smallint) returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype;
begin
  select * into actor from public.profiles where id = auth.uid();
  if actor.role <> 'clinician' or actor.status <> 'approved' then raise exception 'approved clinician access required' using errcode = '42501'; end if;
  if btrim(p_given_name) = '' or p_age not between 1 and 17 then raise exception 'invalid synthetic patient input'; end if;
  insert into public.patients(given_name, birth_year, tracking_mode, created_by, next_review_date)
    values (btrim(p_given_name), extract(year from current_date)::smallint - p_age, 'clinician_connected', auth.uid(), current_date + 14) returning id into result;
  insert into public.care_relationships(patient_id, clinician_id, care_role) values (result, auth.uid(), 'lead_clinician');
  insert into public.patient_actions(patient_id, title, detail, due_date, audience) values
    (result, 'Prepare the next review', 'Check outstanding responses before the review.', current_date + 14, 'clinician');
  insert into public.timeline_events(patient_id, occurred_at, title, detail, source_label) values
    (result, now(), 'Synthetic record created', 'A synthetic patient record and lead clinician relationship were created.', 'System record');
  insert into public.measurement_requests(patient_id, instrument_key, instrument_version, display_name, respondent, due_date) values
    (result, 'swan', 'phenx-px121502', 'SWAN Rating Scale', 'parent', current_date + 5),
    (result, 'swan', 'phenx-px121502', 'SWAN Rating Scale', 'teacher', current_date + 5);
  insert into public.audit_events(actor_id, patient_id, action, detail) values (auth.uid(), result, 'synthetic_patient_created', jsonb_build_object('age', p_age));
  return result;
end; $$;

create function public.create_practice(p_name text) returns uuid language plpgsql security definer set search_path = '' as $$
declare result uuid;
begin
  if not exists (select 1 from public.profiles where id = auth.uid() and role = 'clinician' and status = 'approved') then raise exception 'approved clinician access required' using errcode = '42501'; end if;
  insert into public.practices(name, created_by) values (btrim(p_name), auth.uid()) returning id into result;
  insert into public.practice_memberships(practice_id, clinician_id, practice_role) values (result, auth.uid(), 'owner');
  insert into public.audit_events(actor_id, action, detail) values (auth.uid(), 'practice_created', jsonb_build_object('practice_id', result));
  return result;
end; $$;

create function public.link_family_to_patient(p_patient_id uuid, p_email text) returns uuid language plpgsql security definer set search_path = '' as $$
declare family_id uuid; result uuid;
begin
  if not private.can_manage_care_team(p_patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  select u.id into family_id from auth.users u join public.profiles p on p.id = u.id
    where lower(u.email) = lower(btrim(p_email)) and p.role = 'family' and p.status = 'active';
  if family_id is null then raise exception 'eligible family account not found' using errcode = 'P0002'; end if;
  insert into public.guardian_relationships(patient_id, guardian_id, authority) values (p_patient_id, family_id, 'guardian')
    on conflict (patient_id, guardian_id) do update set status = 'active', revoked_at = null returning id into result;
  insert into public.audit_events(actor_id, patient_id, action, detail) values (auth.uid(), p_patient_id, 'family_relationship_activated', jsonb_build_object('relationship_id', result));
  return result;
end; $$;

create function public.complete_patient_action(p_action_id uuid) returns void language plpgsql security definer set search_path = '' as $$
declare item public.patient_actions%rowtype; actor public.profiles%rowtype;
begin
  select * into item from public.patient_actions where id = p_action_id;
  select * into actor from public.profiles where id = auth.uid();
  if item.id is null or not private.can_access_patient(item.patient_id) or actor.role::text <> item.audience::text then raise exception 'action access denied' using errcode = '42501'; end if;
  update public.patient_actions set status = 'complete', completed_at = now() where id = p_action_id and status = 'open';
  insert into public.audit_events(actor_id, patient_id, action, detail) values (auth.uid(), item.patient_id, 'patient_action_completed', jsonb_build_object('action_id', p_action_id));
end; $$;

create function public.set_clinician_status(p_clinician_id uuid, p_status public.account_status, p_reason text default null) returns void
language plpgsql security definer set search_path = '' as $$
declare prior public.account_status;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode = '42501'; end if;
  if p_status not in ('approved', 'rejected', 'suspended', 'pending') then raise exception 'invalid clinician status'; end if;
  select status into prior from public.profiles where id = p_clinician_id and role = 'clinician' for update;
  if prior is null then raise exception 'clinician not found' using errcode = 'P0002'; end if;
  update public.profiles set status = p_status, status_reason = nullif(btrim(p_reason), ''), reviewed_by = auth.uid(), reviewed_at = now(), updated_at = now() where id = p_clinician_id;
  insert into public.audit_events(actor_id, action, detail) values (auth.uid(), 'clinician_status_changed', jsonb_build_object('clinician_id', p_clinician_id, 'from', prior, 'to', p_status, 'reason', p_reason));
end; $$;

create function public.import_evidence_package(p_patient_id uuid, p_package jsonb) returns uuid language plpgsql security definer set search_path = '' as $$
declare result uuid;
begin
  if not private.can_manage_care_team(p_patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  if p_package->>'schemaVersion' <> '0.1' or p_package#>>'{subject,externalId}' <> p_patient_id::text or p_package#>>'{manifest,algorithm}' <> 'sha256' or not ((p_package#>'{consent,scope}') ? 'evidence.import') then raise exception 'invalid or mismatched Evidence Package'; end if;
  insert into public.evidence_imports(package_id, patient_id, source_system, source_record_id, source_version, schema_version, checksum, original_package, imported_by)
    values ((p_package->>'packageId')::uuid, p_patient_id, p_package->>'sourceSystem', p_package->>'sourceRecordId', p_package->>'sourceVersion', p_package->>'schemaVersion', p_package#>>'{manifest,checksum}', p_package, auth.uid())
    on conflict (source_system, source_record_id, source_version) do update set source_system = excluded.source_system returning id into result;
  insert into public.audit_events(actor_id, patient_id, action, detail) values (auth.uid(), p_patient_id, 'evidence_package_imported', jsonb_build_object('import_id', result));
  return result;
end; $$;

create function public.import_measurement(p_patient_id uuid, p_import jsonb) returns uuid language plpgsql security definer set search_path = '' as $$
declare result uuid;
begin
  if not private.can_manage_care_team(p_patient_id) then raise exception 'lead clinician access required' using errcode = '42501'; end if;
  if p_import->>'schemaVersion' <> '0.1' or p_import#>>'{subject,externalId}' <> p_patient_id::text or p_import#>>'{manifest,algorithm}' <> 'sha256' then raise exception 'invalid or mismatched measurement import'; end if;
  insert into public.measurement_imports(import_id, patient_id, source_system, source_record_id, source_version, schema_version, instrument_key, instrument_version, respondent, checksum, original_import, imported_by)
    values ((p_import->>'importId')::uuid, p_patient_id, p_import->>'sourceSystem', p_import->>'sourceRecordId', p_import->>'sourceVersion', p_import->>'schemaVersion', p_import#>>'{instrument,key}', p_import#>>'{instrument,version}', p_import->>'respondent', p_import#>>'{manifest,checksum}', p_import, auth.uid())
    on conflict (source_system, source_record_id, source_version) do update set source_system = excluded.source_system returning id into result;
  insert into public.audit_events(actor_id, patient_id, action, detail) values (auth.uid(), p_patient_id, 'measurement_imported', jsonb_build_object('import_id', result));
  return result;
end; $$;

revoke all on function public.create_synthetic_patient(text, smallint), public.create_practice(text),
  public.link_family_to_patient(uuid, text), public.complete_patient_action(uuid),
  public.set_clinician_status(uuid, public.account_status, text), public.import_evidence_package(uuid, jsonb),
  public.import_measurement(uuid, jsonb) from public, anon;
grant execute on function public.create_synthetic_patient(text, smallint), public.create_practice(text),
  public.link_family_to_patient(uuid, text), public.complete_patient_action(uuid),
  public.set_clinician_status(uuid, public.account_status, text), public.import_evidence_package(uuid, jsonb),
  public.import_measurement(uuid, jsonb) to authenticated;

create function public.handle_new_user() returns trigger language plpgsql security definer set search_path = '' as $$
declare requested public.user_role;
begin
  requested := case when new.raw_user_meta_data->>'account_type' = 'clinician' then 'clinician'::public.user_role else 'family'::public.user_role end;
  insert into public.profiles(id, display_name, role, status) values
    (new.id, coalesce(nullif(btrim(new.raw_user_meta_data->>'display_name'), ''), 'Monitor user'), requested,
     case when requested = 'clinician' then 'pending'::public.account_status else 'active'::public.account_status end);
  insert into public.audit_events(actor_id, action, detail) values (new.id, 'account_registered', jsonb_build_object('role', requested));
  return new;
end; $$;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

create function public.bootstrap_admin(p_user_id uuid) returns void language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from public.profiles where role = 'admin') then raise exception 'administrator already exists'; end if;
  update public.profiles set role = 'admin', status = 'active', reviewed_at = now() where id = p_user_id;
  if not found then raise exception 'profile not found'; end if;
  insert into public.audit_events(actor_id, action) values (p_user_id, 'administrator_bootstrapped');
end; $$;
revoke all on function public.bootstrap_admin(uuid) from public, anon, authenticated;
