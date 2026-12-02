alter table public.practices
  add column if not exists status text not null default 'active' check (status in ('active','offboarding','offboarded')),
  add column if not exists configuration jsonb not null default '{"defaultTimezone":"Australia/Sydney","patientAccessModel":"explicit_relationship_only"}'::jsonb check (jsonb_typeof(configuration)='object'),
  add column if not exists updated_at timestamptz not null default now(),
  add column if not exists offboarded_at timestamptz;

alter table public.practice_memberships
  add column if not exists approved_by uuid references public.profiles(id) on delete restrict,
  add column if not exists updated_at timestamptz not null default now(),
  add column if not exists withdrawal_reason text not null default '';

create table public.organisation_invitations (
  id uuid primary key default gen_random_uuid(),
  practice_id uuid not null references public.practices(id) on delete restrict,
  invited_email text not null check (invited_email=lower(btrim(invited_email)) and position('@' in invited_email)>1),
  invited_role public.practice_role not null default 'member',
  status text not null default 'pending' check (status in ('pending','accepted','declined','cancelled','expired')),
  expires_at timestamptz not null,
  created_by uuid not null references public.profiles(id) on delete restrict,
  accepted_by uuid references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  resolved_at timestamptz,
  check (expires_at>created_at)
);
create unique index organisation_invitation_one_pending on public.organisation_invitations(practice_id,invited_email) where status='pending';

create table public.app_session_controls (
  session_id text primary key check (length(session_id) between 8 and 200),
  user_id uuid not null references public.profiles(id) on delete restrict,
  device_label text not null default 'Browser session' check (length(device_label) between 1 and 120),
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  revoked_at timestamptz,
  revoked_by uuid references public.profiles(id) on delete restrict,
  revocation_reason text not null default '',
  check ((revoked_at is null and revoked_by is null) or (revoked_at is not null and revoked_by is not null))
);
create index app_session_controls_user on public.app_session_controls(user_id,last_seen_at desc);

create table public.identity_provider_configurations (
  id uuid primary key default gen_random_uuid(),
  provider_key text not null unique check (provider_key ~ '^[a-z0-9][a-z0-9_-]{2,63}$'),
  display_name text not null check (btrim(display_name)<>''),
  protocol text not null default 'oidc' check (protocol='oidc'),
  issuer_url text,
  discovery_url text,
  client_id text not null default '',
  requested_scopes text[] not null default array['openid','profile','email']::text[],
  pkce_required boolean not null default true check (pkce_required),
  status text not null default 'disabled' check (status in ('disabled','configured','locally_validated','provider_verified')),
  secret_storage_status text not null default 'not_configured' check (secret_storage_status in ('not_configured','external_secret_required','configured_outside_database')),
  last_validated_at timestamptz,
  updated_by uuid references public.profiles(id) on delete restrict,
  updated_at timestamptz not null default now(),
  check ((issuer_url is null and discovery_url is null) or (issuer_url ~ '^https://' and discovery_url ~ '^https://'))
);

create table public.operational_events (
  id uuid primary key default gen_random_uuid(),
  event_key text not null check (event_key ~ '^[a-z0-9][a-z0-9_.-]{2,79}$'),
  actor_role text not null check (actor_role in ('clinician','family','admin','external','system')),
  outcome text not null check (outcome in ('started','completed','failed','cancelled','suppressed')),
  duration_ms integer check (duration_ms is null or duration_ms between 0 and 3600000),
  dimensions jsonb not null default '{}'::jsonb check (jsonb_typeof(dimensions)='object'),
  occurred_at timestamptz not null default clock_timestamp(),
  check (not (dimensions ?| array['patient_id','patientId','email','name','response','clinical_content','free_text']))
);
create index operational_events_rollup on public.operational_events(event_key,outcome,occurred_at desc);

create table public.operational_health_snapshots (
  id uuid primary key default gen_random_uuid(),
  component text not null check (component in ('application','database','background_processing','communications','integrations','storage','configuration')),
  status text not null check (status in ('healthy','degraded','unavailable','not_configured','not_verified')),
  check_kind text not null default 'local',
  safe_detail jsonb not null default '{}'::jsonb check (jsonb_typeof(safe_detail)='object' and not (safe_detail ?| array['secret','token','password','credential','connection_string'])),
  checked_at timestamptz not null default clock_timestamp(),
  recorded_by uuid references public.profiles(id) on delete restrict
);
create index operational_health_latest on public.operational_health_snapshots(component,checked_at desc);

create table public.operational_incidents (
  id uuid primary key default gen_random_uuid(),
  reference text not null unique,
  component text not null,
  severity text not null check (severity in ('low','moderate','high','critical')),
  status text not null default 'open' check (status in ('open','investigating','contained','resolved','closed')),
  summary text not null check (btrim(summary)<>''),
  contains_patient_data boolean not null default false check (not contains_patient_data),
  detected_at timestamptz not null default clock_timestamp(),
  resolved_at timestamptz,
  created_by uuid not null references public.profiles(id) on delete restrict,
  updated_at timestamptz not null default now()
);

create table public.support_requests (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references public.profiles(id) on delete restrict,
  category text not null check (category in ('account_access','technical','measurement_completion','report_generation','information_sharing','communication_delivery','clinical_content','privacy','safety','other')),
  urgency text not null default 'routine' check (urgency in ('routine','priority')),
  subject text not null check (length(btrim(subject)) between 3 and 160),
  description text not null default '' check (length(description)<=2000),
  status text not null default 'open' check (status in ('open','acknowledged','in_progress','resolved','closed')),
  assigned_owner text not null default 'Unassigned',
  resolution_note text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  resolved_at timestamptz
);

create table public.data_governance_configuration (
  id boolean primary key default true check (id),
  retention_mode text not null default 'configured_no_automatic_deletion' check (retention_mode='configured_no_automatic_deletion'),
  retention_rules jsonb not null default '{}'::jsonb check (jsonb_typeof(retention_rules)='object'),
  processor_locations jsonb not null default '[]'::jsonb check (jsonb_typeof(processor_locations)='array'),
  automatic_deletion_enabled boolean not null default false check (not automatic_deletion_enabled),
  updated_by uuid references public.profiles(id) on delete restrict,
  updated_at timestamptz not null default now()
);

create table public.data_correction_requests (
  id uuid primary key default gen_random_uuid(),
  requested_by uuid not null references public.profiles(id) on delete restrict,
  patient_id uuid references public.patients(id) on delete restrict,
  record_type text not null check (record_type ~ '^[a-z][a-z0-9_]{2,63}$'),
  record_reference text not null check (length(btrim(record_reference)) between 1 and 160),
  requested_correction text not null check (length(btrim(requested_correction)) between 3 and 2000),
  status text not null default 'requested' check (status in ('requested','under_review','completed','declined')),
  resolution_note text not null default '',
  requested_at timestamptz not null default now(),
  resolved_at timestamptz,
  resolved_by uuid references public.profiles(id) on delete restrict
);

create table public.platform_entitlements (
  id uuid primary key default gen_random_uuid(),
  subject_type text not null check (subject_type in ('account','organisation')),
  user_id uuid references public.profiles(id) on delete restrict,
  practice_id uuid references public.practices(id) on delete restrict,
  status text not null check (status in ('evaluation','active','suspended','expired')),
  feature_keys text[] not null default array['core_monitoring']::text[],
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  commercial_model text not null default 'unassigned' check (commercial_model in ('unassigned','evaluation','future_subscription','future_enterprise')),
  payment_collection_enabled boolean not null default false check (not payment_collection_enabled),
  note text not null default '',
  created_by uuid not null references public.profiles(id) on delete restrict,
  updated_at timestamptz not null default now(),
  check ((subject_type='account' and user_id is not null and practice_id is null) or (subject_type='organisation' and practice_id is not null and user_id is null)),
  check (ends_at is null or ends_at>starts_at)
);
create unique index platform_entitlement_account on public.platform_entitlements(user_id) where subject_type='account';
create unique index platform_entitlement_organisation on public.platform_entitlements(practice_id) where subject_type='organisation';

create table public.recovery_verification_records (
  id uuid primary key default gen_random_uuid(),
  verification_key text not null unique,
  environment text not null check (environment in ('isolated_local','provider_managed_test')),
  backup_sha256 text not null check (backup_sha256 ~ '^[a-f0-9]{64}$'),
  migration_count integer not null check (migration_count>0),
  table_count integer not null check (table_count>0),
  audit_count bigint not null check (audit_count>=0),
  artifact_count bigint not null check (artifact_count>=0),
  assertions_passed integer not null check (assertions_passed>0),
  result_snapshot jsonb not null check (jsonb_typeof(result_snapshot)='object'),
  verified_at timestamptz not null,
  recorded_by uuid references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now()
);

insert into public.identity_provider_configurations(provider_key,display_name,status,secret_storage_status)
values('standards_oidc','Standards-compatible OpenID Connect','disabled','external_secret_required')
on conflict(provider_key) do nothing;

insert into public.data_governance_configuration(id,retention_rules,processor_locations)
values(true,
  '{"policyStatus":"not_approved","automaticDeletion":"disabled","auditPreservation":"required","clinicalRecordDeletion":"requires_authorised_review"}'::jsonb,
  '[{"component":"Supabase database, authentication and storage","configuredRegion":"Sydney, Australia","assurance":"provider_configuration_requires_contract_review"},{"component":"Cloudflare Worker and edge delivery","configuredRegion":"global edge network","assurance":"not Australian-only processing"},{"component":"SMTP2GO restricted delivery","configuredRegion":"Australia where provider configuration applies","assurance":"external delivery remains locked"}]'::jsonb)
on conflict(id) do nothing;

alter table public.organisation_invitations enable row level security;
alter table public.app_session_controls enable row level security;
alter table public.identity_provider_configurations enable row level security;
alter table public.operational_events enable row level security;
alter table public.operational_health_snapshots enable row level security;
alter table public.operational_incidents enable row level security;
alter table public.support_requests enable row level security;
alter table public.data_governance_configuration enable row level security;
alter table public.data_correction_requests enable row level security;
alter table public.platform_entitlements enable row level security;
alter table public.recovery_verification_records enable row level security;

create function private.is_practice_member(target uuid) returns boolean language sql stable security definer set search_path='' as $$
  select exists(select 1 from public.practice_memberships where practice_id=target and clinician_id=auth.uid() and status='active');
$$;
create function private.can_manage_practice(target uuid) returns boolean language sql stable security definer set search_path='' as $$
  select private.is_admin() or exists(select 1 from public.practice_memberships where practice_id=target and clinician_id=auth.uid() and practice_role='owner' and status='active');
$$;
revoke all on function private.is_practice_member(uuid),private.can_manage_practice(uuid) from public;
grant execute on function private.is_practice_member(uuid),private.can_manage_practice(uuid) to authenticated;

drop policy if exists practices_read on public.practices;
create policy practices_read on public.practices for select to authenticated using
  (private.is_admin() or private.is_practice_member(id));
drop policy if exists memberships_read on public.practice_memberships;
create policy memberships_read on public.practice_memberships for select to authenticated using
  (private.is_admin() or clinician_id=auth.uid() or private.can_manage_practice(practice_id));

create policy organisation_invitations_read on public.organisation_invitations for select to authenticated using
  (private.is_admin() or invited_email=lower(coalesce(auth.jwt()->>'email','')) or private.can_manage_practice(practice_id));
create policy app_sessions_read on public.app_session_controls for select to authenticated using (user_id=auth.uid() or private.is_admin());
create policy identity_provider_admin_read on public.identity_provider_configurations for select to authenticated using (private.is_admin());
create policy operational_events_admin_read on public.operational_events for select to authenticated using (private.is_admin());
create policy operational_health_admin_read on public.operational_health_snapshots for select to authenticated using (private.is_admin());
create policy operational_incidents_admin_read on public.operational_incidents for select to authenticated using (private.is_admin());
create policy support_requests_scoped_read on public.support_requests for select to authenticated using (created_by=auth.uid() or private.is_admin());
create policy data_governance_authenticated_read on public.data_governance_configuration for select to authenticated using (private.can_use_app());
create policy data_correction_scoped_read on public.data_correction_requests for select to authenticated using (requested_by=auth.uid() or private.is_admin() or (patient_id is not null and private.can_manage_care_team(patient_id)));
create policy platform_entitlements_scoped_read on public.platform_entitlements for select to authenticated using
  (private.is_admin() or user_id=auth.uid() or (practice_id is not null and exists(select 1 from public.practice_memberships m where m.practice_id=platform_entitlements.practice_id and m.clinician_id=auth.uid() and m.status='active')));
create policy recovery_verification_admin_read on public.recovery_verification_records for select to authenticated using (private.is_admin());

revoke all on public.organisation_invitations,public.app_session_controls,public.identity_provider_configurations,public.operational_events,
  public.operational_health_snapshots,public.operational_incidents,public.support_requests,public.data_governance_configuration,
  public.data_correction_requests,public.platform_entitlements,public.recovery_verification_records from public,anon;
grant select on public.organisation_invitations,public.app_session_controls,public.identity_provider_configurations,public.operational_events,
  public.operational_health_snapshots,public.operational_incidents,public.support_requests,public.data_governance_configuration,
  public.data_correction_requests,public.platform_entitlements,public.recovery_verification_records to authenticated;

create or replace function private.can_use_app() returns boolean language sql stable security definer set search_path='' as $$
  select exists(select 1 from public.profiles where id=auth.uid() and
    ((role='clinician' and status='approved') or (role in ('family','admin') and status='active')))
    and private.has_current_policy_acceptances(auth.uid())
    and not exists(select 1 from public.app_session_controls s where s.user_id=auth.uid() and s.session_id=coalesce(auth.jwt()->>'session_id','') and s.revoked_at is not null);
$$;

create function public.register_current_app_session(p_device_label text default 'Browser session') returns text language plpgsql security definer set search_path='' as $$
declare sid text:=coalesce(auth.jwt()->>'session_id','');
begin
  if auth.uid() is null or sid='' then raise exception 'authenticated session identifier required' using errcode='42501'; end if;
  insert into public.app_session_controls(session_id,user_id,device_label) values(sid,auth.uid(),left(coalesce(nullif(btrim(p_device_label),''),'Browser session'),120))
  on conflict(session_id) do update set last_seen_at=now(),device_label=excluded.device_label
    where public.app_session_controls.user_id=auth.uid() and public.app_session_controls.revoked_at is null;
  return sid;
end; $$;

create function public.revoke_app_session(p_session_id text,p_reason text) returns void language plpgsql security definer set search_path='' as $$
declare target public.app_session_controls%rowtype;
begin
  select * into target from public.app_session_controls where session_id=p_session_id for update;
  if target.session_id is null or (target.user_id<>auth.uid() and not private.is_admin()) then raise exception 'session access denied' using errcode='42501'; end if;
  update public.app_session_controls set revoked_at=coalesce(revoked_at,now()),revoked_by=coalesce(revoked_by,auth.uid()),revocation_reason=case when revoked_at is null then left(btrim(p_reason),500) else revocation_reason end where session_id=p_session_id;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'application_session_revoked',jsonb_build_object('session_id_sha256',encode(extensions.digest(p_session_id,'sha256'),'hex'),'subject_user_id',target.user_id,'reason',left(btrim(p_reason),500)));
end; $$;

create function public.invite_organisation_member(p_practice_id uuid,p_email text,p_role public.practice_role default 'member',p_expires_at timestamptz default now()+interval '7 days') returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; normal_email text:=lower(btrim(p_email));
begin
  if not (private.is_admin() or exists(select 1 from public.practice_memberships where practice_id=p_practice_id and clinician_id=auth.uid() and practice_role='owner' and status='active')) then raise exception 'organisation owner access required' using errcode='42501'; end if;
  if p_expires_at<=now() or position('@' in normal_email)<=1 then raise exception 'valid invitation details required'; end if;
  update public.organisation_invitations set status='expired',resolved_at=now() where practice_id=p_practice_id and invited_email=normal_email and status='pending' and expires_at<=now();
  insert into public.organisation_invitations(practice_id,invited_email,invited_role,expires_at,created_by)
  values(p_practice_id,normal_email,p_role,p_expires_at,auth.uid())
  on conflict(practice_id,invited_email) where status='pending' do update set invited_role=excluded.invited_role,expires_at=excluded.expires_at,created_by=excluded.created_by,created_at=now()
  returning id into result;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'organisation_member_invited',jsonb_build_object('practice_id',p_practice_id,'invitation_id',result,'role',p_role));
  return result;
end; $$;

create function public.respond_to_organisation_invitation(p_invitation_id uuid,p_accept boolean) returns void language plpgsql security definer set search_path='' as $$
declare item public.organisation_invitations%rowtype; actor_email text:=lower(coalesce(auth.jwt()->>'email',''));
begin
  select * into item from public.organisation_invitations where id=p_invitation_id and status='pending' for update;
  if item.id is null or item.expires_at<=now() or actor_email<>item.invited_email or not exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved') then raise exception 'eligible organisation invitation not found' using errcode='42501'; end if;
  update public.organisation_invitations set status=case when p_accept then 'accepted' else 'declined' end,accepted_by=auth.uid(),resolved_at=now() where id=item.id;
  if p_accept then
    insert into public.practice_memberships(practice_id,clinician_id,practice_role,status,approved_by,updated_at) values(item.practice_id,auth.uid(),item.invited_role,'active',item.created_by,now())
    on conflict(practice_id,clinician_id) do update set practice_role=excluded.practice_role,status='active',revoked_at=null,approved_by=excluded.approved_by,updated_at=now(),withdrawal_reason='';
  end if;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'organisation_invitation_resolved',jsonb_build_object('invitation_id',item.id,'practice_id',item.practice_id,'decision',case when p_accept then 'accepted' else 'declined' end));
end; $$;

create function public.set_organisation_membership(p_membership_id uuid,p_role public.practice_role,p_active boolean,p_reason text default '') returns void language plpgsql security definer set search_path='' as $$
declare item public.practice_memberships%rowtype; active_owners integer;
begin
  select * into item from public.practice_memberships where id=p_membership_id for update;
  if item.id is null or not (private.is_admin() or exists(select 1 from public.practice_memberships where practice_id=item.practice_id and clinician_id=auth.uid() and practice_role='owner' and status='active')) then raise exception 'organisation owner access required' using errcode='42501'; end if;
  select count(*) into active_owners from public.practice_memberships where practice_id=item.practice_id and practice_role='owner' and status='active';
  if item.practice_role='owner' and item.status='active' and (not p_active or p_role<>'owner') and active_owners<=1 then raise exception 'organisation must retain an active owner'; end if;
  update public.practice_memberships set practice_role=p_role,status=case when p_active then 'active'::public.relationship_status else 'revoked'::public.relationship_status end,
    revoked_at=case when p_active then null else now() end,withdrawal_reason=case when p_active then '' else left(btrim(p_reason),500) end,updated_at=now(),approved_by=case when p_active then auth.uid() else approved_by end where id=item.id;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'organisation_membership_changed',jsonb_build_object('membership_id',item.id,'practice_id',item.practice_id,'role',p_role,'active',p_active,'reason',left(btrim(p_reason),500)));
end; $$;

create function public.withdraw_organisation_membership(p_membership_id uuid,p_reason text) returns void language plpgsql security definer set search_path='' as $$
declare item public.practice_memberships%rowtype;
begin
  select * into item from public.practice_memberships where id=p_membership_id for update;
  if item.id is null or (item.clinician_id<>auth.uid() and not private.is_admin()) then raise exception 'membership access denied' using errcode='42501'; end if;
  perform public.set_organisation_membership(item.id,item.practice_role,false,p_reason);
end; $$;

create function public.update_organisation_configuration(p_practice_id uuid,p_configuration jsonb) returns void language plpgsql security definer set search_path='' as $$
begin
  if jsonb_typeof(p_configuration)<>'object' or p_configuration ?| array['patientIds','credentials','secrets'] then raise exception 'invalid organisation configuration'; end if;
  if not (private.is_admin() or exists(select 1 from public.practice_memberships where practice_id=p_practice_id and clinician_id=auth.uid() and practice_role='owner' and status='active')) then raise exception 'organisation owner access required' using errcode='42501'; end if;
  update public.practices set configuration=p_configuration||jsonb_build_object('patientAccessModel','explicit_relationship_only'),updated_at=now() where id=p_practice_id and status='active';
  if not found then raise exception 'active organisation not found'; end if;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'organisation_configuration_updated',jsonb_build_object('practice_id',p_practice_id,'keys',(select jsonb_agg(key) from jsonb_object_keys(p_configuration) key)));
end; $$;

create function public.offboard_organisation(p_practice_id uuid,p_reason text) returns void language plpgsql security definer set search_path='' as $$
begin
  if not (private.is_admin() or exists(select 1 from public.practice_memberships where practice_id=p_practice_id and clinician_id=auth.uid() and practice_role='owner' and status='active')) then raise exception 'organisation owner access required' using errcode='42501'; end if;
  update public.practices set status='offboarded',offboarded_at=now(),updated_at=now() where id=p_practice_id and status<>'offboarded';
  update public.practice_memberships set status='revoked',revoked_at=coalesce(revoked_at,now()),withdrawal_reason=left(btrim(p_reason),500),updated_at=now() where practice_id=p_practice_id and status='active';
  update public.organisation_invitations set status='cancelled',resolved_at=now() where practice_id=p_practice_id and status='pending';
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'organisation_offboarded',jsonb_build_object('practice_id',p_practice_id,'reason',left(btrim(p_reason),500),'patient_access_unchanged','Patient access remains controlled only by explicit care relationships'));
end; $$;

create function public.record_operational_event(p_event_key text,p_outcome text,p_duration_ms integer default null,p_dimensions jsonb default '{}'::jsonb) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; actor_role text;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  if jsonb_typeof(p_dimensions)<>'object' or p_dimensions ?| array['patient_id','patientId','email','name','response','clinical_content','free_text'] then raise exception 'identifiable or clinical analytics dimensions are prohibited'; end if;
  select role::text into actor_role from public.profiles where id=auth.uid();
  insert into public.operational_events(event_key,actor_role,outcome,duration_ms,dimensions) values(p_event_key,actor_role,p_outcome,p_duration_ms,p_dimensions) returning id into result;
  return result;
end; $$;

create function public.get_operational_metric_summary(p_since timestamptz default now()-interval '30 days') returns table(event_key text,completed_count bigint,failed_count bigint,median_duration_ms numeric,last_seen_at timestamptz) language sql stable security definer set search_path='' as $$
  select e.event_key,count(*) filter(where e.outcome='completed'),count(*) filter(where e.outcome='failed'),percentile_cont(0.5) within group(order by e.duration_ms) filter(where e.duration_ms is not null),max(e.occurred_at)
  from public.operational_events e where private.is_admin() and e.occurred_at>=p_since group by e.event_key order by e.event_key;
$$;

create function public.create_support_request(p_category text,p_urgency text,p_subject text,p_description text default '') returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  insert into public.support_requests(created_by,category,urgency,subject,description) values(auth.uid(),p_category,p_urgency,btrim(p_subject),btrim(p_description)) returning id into result;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'support_request_created',jsonb_build_object('support_request_id',result,'category',p_category,'urgency',p_urgency));
  return result;
end; $$;

create function public.update_support_request(p_request_id uuid,p_status text,p_owner text,p_resolution_note text default '') returns void language plpgsql security definer set search_path='' as $$
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  update public.support_requests set status=p_status,assigned_owner=left(btrim(p_owner),120),resolution_note=left(btrim(p_resolution_note),2000),updated_at=now(),resolved_at=case when p_status in ('resolved','closed') then coalesce(resolved_at,now()) else null end where id=p_request_id;
  if not found then raise exception 'support request not found'; end if;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'support_request_updated',jsonb_build_object('support_request_id',p_request_id,'status',p_status,'assigned_owner',left(btrim(p_owner),120)));
end; $$;

create function public.request_data_correction(p_patient_id uuid,p_record_type text,p_record_reference text,p_requested_correction text) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid;
begin
  if not private.can_use_app() or (p_patient_id is not null and not private.can_access_patient(p_patient_id)) then raise exception 'record access denied' using errcode='42501'; end if;
  insert into public.data_correction_requests(requested_by,patient_id,record_type,record_reference,requested_correction) values(auth.uid(),p_patient_id,p_record_type,btrim(p_record_reference),btrim(p_requested_correction)) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'data_correction_requested',jsonb_build_object('request_id',result,'record_type',p_record_type,'record_reference',left(btrim(p_record_reference),160)));
  return result;
end; $$;

create function public.set_platform_entitlement(p_subject_type text,p_user_id uuid,p_practice_id uuid,p_status text,p_feature_keys text[],p_ends_at timestamptz,p_note text default '') returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_subject_type='account' then
    insert into public.platform_entitlements(subject_type,user_id,status,feature_keys,ends_at,commercial_model,note,created_by) values('account',p_user_id,p_status,p_feature_keys,p_ends_at,case when p_status='evaluation' then 'evaluation' else 'unassigned' end,left(btrim(p_note),1000),auth.uid())
    on conflict(user_id) where subject_type='account' do update set status=excluded.status,feature_keys=excluded.feature_keys,ends_at=excluded.ends_at,note=excluded.note,updated_at=now() returning id into result;
  elsif p_subject_type='organisation' then
    insert into public.platform_entitlements(subject_type,practice_id,status,feature_keys,ends_at,commercial_model,note,created_by) values('organisation',p_practice_id,p_status,p_feature_keys,p_ends_at,case when p_status='evaluation' then 'evaluation' else 'unassigned' end,left(btrim(p_note),1000),auth.uid())
    on conflict(practice_id) where subject_type='organisation' do update set status=excluded.status,feature_keys=excluded.feature_keys,ends_at=excluded.ends_at,note=excluded.note,updated_at=now() returning id into result;
  else raise exception 'invalid entitlement subject'; end if;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'platform_entitlement_changed',jsonb_build_object('entitlement_id',result,'subject_type',p_subject_type,'status',p_status,'payment_collection_enabled',false));
  return result;
end; $$;

create function public.record_operational_health(p_component text,p_status text,p_check_kind text,p_safe_detail jsonb default '{}'::jsonb) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  insert into public.operational_health_snapshots(component,status,check_kind,safe_detail,recorded_by) values(p_component,p_status,left(btrim(p_check_kind),80),p_safe_detail,auth.uid()) returning id into result;
  return result;
end; $$;

create function public.record_recovery_verification(p_verification_key text,p_environment text,p_backup_sha256 text,p_migration_count integer,p_table_count integer,p_audit_count bigint,p_artifact_count bigint,p_assertions_passed integer,p_result_snapshot jsonb) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  insert into public.recovery_verification_records(verification_key,environment,backup_sha256,migration_count,table_count,audit_count,artifact_count,assertions_passed,result_snapshot,verified_at,recorded_by)
  values(p_verification_key,p_environment,p_backup_sha256,p_migration_count,p_table_count,p_audit_count,p_artifact_count,p_assertions_passed,p_result_snapshot,now(),auth.uid()) returning id into result;
  return result;
end; $$;

revoke all on function public.register_current_app_session(text),public.revoke_app_session(text,text),
  public.invite_organisation_member(uuid,text,public.practice_role,timestamptz),public.respond_to_organisation_invitation(uuid,boolean),
  public.set_organisation_membership(uuid,public.practice_role,boolean,text),public.withdraw_organisation_membership(uuid,text),
  public.update_organisation_configuration(uuid,jsonb),public.offboard_organisation(uuid,text),
  public.record_operational_event(text,text,integer,jsonb),public.get_operational_metric_summary(timestamptz),
  public.create_support_request(text,text,text,text),public.update_support_request(uuid,text,text,text),
  public.request_data_correction(uuid,text,text,text),public.set_platform_entitlement(text,uuid,uuid,text,text[],timestamptz,text),
  public.record_operational_health(text,text,text,jsonb),public.record_recovery_verification(text,text,text,integer,integer,bigint,bigint,integer,jsonb)
from public,anon;
grant execute on function public.register_current_app_session(text),public.revoke_app_session(text,text),
  public.invite_organisation_member(uuid,text,public.practice_role,timestamptz),public.respond_to_organisation_invitation(uuid,boolean),
  public.set_organisation_membership(uuid,public.practice_role,boolean,text),public.withdraw_organisation_membership(uuid,text),
  public.update_organisation_configuration(uuid,jsonb),public.offboard_organisation(uuid,text),
  public.record_operational_event(text,text,integer,jsonb),public.get_operational_metric_summary(timestamptz),
  public.create_support_request(text,text,text,text),public.update_support_request(uuid,text,text,text),
  public.request_data_correction(uuid,text,text,text),public.set_platform_entitlement(text,uuid,uuid,text,text[],timestamptz,text),
  public.record_operational_health(text,text,text,jsonb),public.record_recovery_verification(text,text,text,integer,integer,bigint,bigint,integer,jsonb)
to authenticated;
