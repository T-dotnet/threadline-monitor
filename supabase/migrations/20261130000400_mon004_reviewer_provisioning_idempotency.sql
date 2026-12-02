-- MON-004 reviewer provisioning reconciliation.
-- Repeated and concurrent provisioning returns the existing active workspace,
-- restores only its required access relationships and retains all records.

alter function public.provision_expert_reviewer_workspace(uuid)
  rename to provision_expert_reviewer_workspace_once;

revoke all on function public.provision_expert_reviewer_workspace_once(uuid)
  from public, anon, authenticated, service_role;

create function public.provision_expert_reviewer_workspace(p_reviewer_id uuid) returns uuid
language plpgsql security definer set search_path='' as $$
declare
  reviewer public.profiles%rowtype;
  workspace public.expert_reviewer_workspaces%rowtype;
  actor_id uuid:=auth.uid();
begin
  if auth.role()<>'service_role' and not private.is_admin() then
    raise exception 'administrator access required' using errcode='42501';
  end if;

  select * into reviewer
  from public.profiles
  where id=p_reviewer_id and role='clinician' and status='approved';
  if reviewer.id is null then
    raise exception 'approved synthetic clinician reviewer required';
  end if;

  perform pg_advisory_xact_lock(hashtextextended(
    'expert_reviewer_workspace:'||p_reviewer_id::text,
    0
  ));

  select * into workspace
  from public.expert_reviewer_workspaces
  where reviewer_id=p_reviewer_id and status='active'
  for update;

  if workspace.id is null then
    return public.provision_expert_reviewer_workspace_once(p_reviewer_id);
  end if;

  insert into public.practice_memberships(practice_id,clinician_id,practice_role,status,revoked_at)
  values(workspace.practice_id,p_reviewer_id,'owner','active',null)
  on conflict(practice_id,clinician_id) do update
  set practice_role='owner',status='active',revoked_at=null;

  insert into public.care_relationships(patient_id,clinician_id,care_role,status,revoked_at)
  values(workspace.writable_patient_id,p_reviewer_id,'lead_clinician','active',null)
  on conflict(patient_id,clinician_id) do update
  set care_role='lead_clinician',status='active',revoked_at=null;

  insert into public.care_relationships(patient_id,clinician_id,care_role,status,revoked_at)
  select patient.id,p_reviewer_id,'clinician','active',null
  from public.patients patient
  where exists(
    select 1 from public.audit_events event
    where event.patient_id=patient.id and event.action='expert_presentation_record_loaded'
  )
  on conflict(patient_id,clinician_id) do update
  set care_role='clinician',status='active',revoked_at=null;

  insert into public.expert_reviewer_reference_patients(workspace_id,reviewer_id,patient_id)
  select workspace.id,p_reviewer_id,patient.id
  from public.patients patient
  where exists(
    select 1 from public.audit_events event
    where event.patient_id=patient.id and event.action='expert_presentation_record_loaded'
  )
  on conflict(workspace_id,patient_id) do nothing;

  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(actor_id,workspace.writable_patient_id,'expert_reviewer_workspace_reconciled',jsonb_build_object(
    'workspace_id',workspace.id,
    'reviewer_id',p_reviewer_id,
    'practice_id',workspace.practice_id,
    'writable_patient_id',workspace.writable_patient_id,
    'records_retained',true,
    'duplicate_workspace_created',false,
    'external_invitation_sent',false,
    'synthetic_only',true
  ));

  return workspace.id;
end; $$;

revoke all on function public.provision_expert_reviewer_workspace(uuid)
  from public, anon;
grant execute on function public.provision_expert_reviewer_workspace(uuid)
  to authenticated, service_role;
