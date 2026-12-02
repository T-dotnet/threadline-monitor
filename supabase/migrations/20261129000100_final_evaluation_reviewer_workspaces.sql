-- Final evaluation reviewer workspaces.
-- Synthetic expert reviewers receive read-only access to curated presentation
-- records and a separate writable copy of Anika in an isolated practice.

create table public.expert_reviewer_workspaces (
  id uuid primary key default gen_random_uuid(),
  reviewer_id uuid not null references public.profiles(id) on delete restrict,
  practice_id uuid not null references public.practices(id) on delete restrict,
  template_patient_id uuid not null references public.patients(id) on delete restrict,
  writable_patient_id uuid not null references public.patients(id) on delete restrict,
  status text not null default 'active' check (status in ('active','reset','revoked')),
  provisioned_by uuid references public.profiles(id) on delete restrict,
  provisioned_at timestamptz not null default now(),
  ended_at timestamptz,
  reset_reason text not null default '',
  check ((status='active') = (ended_at is null))
);
create unique index expert_reviewer_one_active_workspace
  on public.expert_reviewer_workspaces(reviewer_id) where status='active';

create table public.expert_reviewer_reference_patients (
  workspace_id uuid not null references public.expert_reviewer_workspaces(id) on delete restrict,
  reviewer_id uuid not null references public.profiles(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  created_at timestamptz not null default now(),
  primary key (workspace_id,patient_id)
);

alter table public.expert_reviewer_workspaces enable row level security;
alter table public.expert_reviewer_reference_patients enable row level security;
create policy expert_reviewer_workspace_read on public.expert_reviewer_workspaces for select to authenticated
  using (reviewer_id=auth.uid() or private.is_admin());
create policy expert_reviewer_reference_read on public.expert_reviewer_reference_patients for select to authenticated
  using (reviewer_id=auth.uid() or private.is_admin());
revoke all on public.expert_reviewer_workspaces,public.expert_reviewer_reference_patients from anon;
grant select on public.expert_reviewer_workspaces,public.expert_reviewer_reference_patients to authenticated;

create function private.is_expert_reference_patient(target uuid,target_user uuid default auth.uid()) returns boolean
language sql stable security definer set search_path='' as $$
  select exists(
    select 1 from public.expert_reviewer_reference_patients reference
    join public.expert_reviewer_workspaces workspace on workspace.id=reference.workspace_id and workspace.status='active'
    where reference.patient_id=target and reference.reviewer_id=target_user
  );
$$;
revoke all on function private.is_expert_reference_patient(uuid,uuid) from public,anon;
grant execute on function private.is_expert_reference_patient(uuid,uuid) to authenticated;

create or replace function private.require_patient_writer(p_patient_id uuid,p_allow_family boolean default false) returns public.profiles
language plpgsql stable security definer set search_path='' as $$
declare actor public.profiles%rowtype;
begin
  select * into actor from public.profiles where id=auth.uid();
  if private.is_expert_reference_patient(p_patient_id,auth.uid()) then
    raise exception 'curated expert evaluation records are read-only' using errcode='42501';
  end if;
  if not private.can_access_patient(p_patient_id) then raise exception 'patient access denied' using errcode='42501'; end if;
  if actor.role='clinician' and actor.status='approved' then return actor; end if;
  if p_allow_family and actor.role='family' and actor.status='active' then return actor; end if;
  raise exception 'approved clinician access required' using errcode='42501';
end; $$;

create function private.prevent_expert_reference_change() returns trigger
language plpgsql security definer set search_path='' as $$
declare target uuid;
begin
  target:=coalesce((to_jsonb(new)->>'patient_id')::uuid,(to_jsonb(old)->>'patient_id')::uuid);
  if private.is_expert_reference_patient(target,auth.uid()) then
    raise exception 'curated expert evaluation records are read-only' using errcode='42501';
  end if;
  return coalesce(new,old);
end; $$;

create function private.prevent_expert_reference_patient_change() returns trigger
language plpgsql security definer set search_path='' as $$
declare target uuid;
begin
  target:=coalesce(new.id,old.id);
  if private.is_expert_reference_patient(target,auth.uid()) then
    raise exception 'curated expert evaluation records are read-only' using errcode='42501';
  end if;
  return coalesce(new,old);
end; $$;

create trigger patients_expert_reference_read_only before update or delete on public.patients
for each row execute function private.prevent_expert_reference_patient_change();

do $$
declare item record;
begin
  for item in
    select table_name from information_schema.columns
    where table_schema='public' and column_name='patient_id'
      and table_name not in ('care_relationships','expert_reviewer_reference_patients')
  loop
    execute format('create trigger %I before insert or update or delete on public.%I for each row execute function private.prevent_expert_reference_change()',
      item.table_name||'_expert_reference_read_only',item.table_name);
  end loop;
end $$;

create function public.provision_expert_reviewer_workspace(p_reviewer_id uuid) returns uuid
language plpgsql security definer set search_path='' as $$
declare
  reviewer public.profiles%rowtype;
  template public.patients%rowtype;
  workspace_id uuid:=gen_random_uuid();
  practice_id uuid:=gen_random_uuid();
  writable_id uuid:=gen_random_uuid();
  actor_id uuid:=auth.uid();
  table_name text;
  source_row record;
  new_session uuid;
  new_result uuid;
  original_result uuid;
begin
  if auth.role()<>'service_role' and not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into reviewer from public.profiles where id=p_reviewer_id and role='clinician' and status='approved';
  if reviewer.id is null then raise exception 'approved synthetic clinician reviewer required'; end if;
  if exists(select 1 from public.expert_reviewer_workspaces where reviewer_id=p_reviewer_id and status='active') then
    raise exception 'reviewer already has an active workspace';
  end if;
  select patient.* into template from public.patients patient
  where patient.given_name='Anika' and patient.is_synthetic
    and exists(select 1 from public.audit_events event where event.patient_id=patient.id and event.action='expert_presentation_record_loaded')
  order by patient.created_at limit 1;
  if template.id is null then raise exception 'curated synthetic Anika template not found'; end if;

  insert into public.practices(id,name,created_by) values(practice_id,'Expert evaluation practice - '||reviewer.display_name,p_reviewer_id);
  insert into public.practice_memberships(practice_id,clinician_id,practice_role) values(practice_id,p_reviewer_id,'owner');
  insert into public.patients
    select (jsonb_populate_record(null::public.patients,
      (to_jsonb(template)-'id'-'created_by'-'created_at')||jsonb_build_object(
        'id',writable_id,'given_name','Anika - practice copy','created_by',p_reviewer_id,
        'created_at',clock_timestamp(),'tracking_mode','clinician_connected'
      ))).*;
  insert into public.care_relationships(patient_id,clinician_id,care_role) values(writable_id,p_reviewer_id,'lead_clinician');
  insert into public.expert_reviewer_workspaces(id,reviewer_id,practice_id,template_patient_id,writable_patient_id,provisioned_by)
    values(workspace_id,p_reviewer_id,practice_id,template.id,writable_id,actor_id);

  insert into public.care_relationships(patient_id,clinician_id,care_role)
  select patient.id,p_reviewer_id,'clinician' from public.patients patient
  where exists(select 1 from public.audit_events event where event.patient_id=patient.id and event.action='expert_presentation_record_loaded')
  on conflict(patient_id,clinician_id) do update set status='active',revoked_at=null;
  insert into public.expert_reviewer_reference_patients(workspace_id,reviewer_id,patient_id)
  select workspace_id,p_reviewer_id,patient.id from public.patients patient
  where exists(select 1 from public.audit_events event where event.patient_id=patient.id and event.action='expert_presentation_record_loaded');

  foreach table_name in array array[
    'patient_actions','timeline_events','clinical_reviews','medication_events','intervention_events',
    'tolerability_observations','physical_health_measurements','personalised_goals','strength_reflections','everyday_observations'
  ] loop
    execute format($copy$
      insert into public.%1$I
      select (jsonb_populate_record(null::public.%1$I,
        (to_jsonb(source)-'id'-'patient_id'-'source_record_key')||jsonb_build_object(
          'id',gen_random_uuid(),'patient_id',$2,
          'source_record_key',case when to_jsonb(source)?'source_record_key' then coalesce(to_jsonb(source)->>'source_record_key','record')||':reviewer:'||$3::text else null end
        ))).*
      from public.%1$I source where source.patient_id=$1
    $copy$,table_name) using template.id,writable_id,workspace_id;
  end loop;

  for source_row in select * from public.measurement_sessions where patient_id=template.id order by started_at loop
    new_session:=gen_random_uuid();
    insert into public.measurement_sessions
      select (jsonb_populate_record(null::public.measurement_sessions,
        (to_jsonb(source_row)-'id'-'patient_id'-'request_id'-'invitation_id'-'supersedes_session_id'-'contributor_id')||
        jsonb_build_object('id',new_session,'patient_id',writable_id,'request_id',null,'invitation_id',null,
          'supersedes_session_id',null,'contributor_id',p_reviewer_id,
          'context',coalesce(source_row.context,'{}'::jsonb)||jsonb_build_object('expertWorkspaceId',workspace_id,'copiedFromSessionId',source_row.id)
        ))).*;
    insert into public.measurement_responses
      select (jsonb_populate_record(null::public.measurement_responses,
        (to_jsonb(response)-'id'-'session_id')||jsonb_build_object('id',gen_random_uuid(),'session_id',new_session))).*
      from public.measurement_responses response where response.session_id=source_row.id;
    select id into original_result from public.measurement_results where session_id=source_row.id;
    if original_result is not null then
      new_result:=gen_random_uuid();
      insert into public.measurement_results
        select (jsonb_populate_record(null::public.measurement_results,
          (to_jsonb(result)-'id'-'session_id'-'patient_id')||jsonb_build_object('id',new_result,'session_id',new_session,'patient_id',writable_id))).*
        from public.measurement_results result where result.id=original_result;
      insert into public.measurement_baselines
        select (jsonb_populate_record(null::public.measurement_baselines,
          (to_jsonb(baseline)-'id'-'patient_id'-'result_id'-'measurement_import_id'-'confirmed_by')||
          jsonb_build_object('id',gen_random_uuid(),'patient_id',writable_id,'result_id',new_result,'measurement_import_id',null,'confirmed_by',p_reviewer_id))).*
        from public.measurement_baselines baseline where baseline.result_id=original_result;
    end if;
  end loop;

  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(actor_id,writable_id,'expert_reviewer_workspace_provisioned',jsonb_build_object(
    'workspace_id',workspace_id,'reviewer_id',p_reviewer_id,'template_patient_id',template.id,
    'synthetic_only',true,'reference_records_read_only',true,'external_invitation_sent',false
  ));
  return workspace_id;
end; $$;

create function public.reset_expert_reviewer_workspace(p_reviewer_id uuid,p_reason text) returns uuid
language plpgsql security definer set search_path='' as $$
declare previous public.expert_reviewer_workspaces%rowtype;
begin
  if auth.role()<>'service_role' and not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if btrim(coalesce(p_reason,''))='' then raise exception 'reset reason required'; end if;
  select * into previous from public.expert_reviewer_workspaces where reviewer_id=p_reviewer_id and status='active' for update;
  if previous.id is null then raise exception 'active reviewer workspace not found'; end if;
  update public.expert_reviewer_workspaces set status='reset',ended_at=clock_timestamp(),reset_reason=btrim(p_reason) where id=previous.id;
  update public.care_relationships set status='revoked',revoked_at=clock_timestamp()
    where clinician_id=p_reviewer_id and status='active';
  update public.practice_memberships set status='revoked',revoked_at=clock_timestamp()
    where clinician_id=p_reviewer_id and practice_id=previous.practice_id and status='active';
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),previous.writable_patient_id,'expert_reviewer_workspace_reset',jsonb_build_object('workspace_id',previous.id,'reason',btrim(p_reason),'prior_record_retained_inaccessible',true));
  return public.provision_expert_reviewer_workspace(p_reviewer_id);
end; $$;

revoke all on function public.provision_expert_reviewer_workspace(uuid),public.reset_expert_reviewer_workspace(uuid,text) from public,anon;
grant execute on function public.provision_expert_reviewer_workspace(uuid),public.reset_expert_reviewer_workspace(uuid,text) to authenticated,service_role;

create function public.renew_synthetic_integration_credential(p_credential_id uuid,p_expires_at timestamptz,p_reason text) returns void
language plpgsql security definer set search_path='' as $$
declare credential public.integration_credentials%rowtype;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_expires_at<=now()+interval '7 days' or p_expires_at>now()+interval '180 days' then raise exception 'credential renewal must be between 7 and 180 days'; end if;
  if btrim(coalesce(p_reason,''))='' then raise exception 'renewal reason required'; end if;
  select * into credential from public.integration_credentials where id=p_credential_id for update;
  if credential.id is null then raise exception 'credential not found' using errcode='P0002'; end if;
  if credential.status<>'active' then raise exception 'only an active credential can be renewed'; end if;
  update public.integration_credentials set expires_at=p_expires_at where id=credential.id;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'synthetic_integration_credential_renewed',jsonb_build_object(
    'credential_id',credential.id,'partner_id',credential.partner_id,'prior_expires_at',credential.expires_at,
    'expires_at',p_expires_at,'reason',btrim(p_reason),'secret_rotated',false,'synthetic_only',true
  ));
end; $$;
revoke all on function public.renew_synthetic_integration_credential(uuid,timestamptz,text) from public,anon;
grant execute on function public.renew_synthetic_integration_credential(uuid,timestamptz,text) to authenticated;
