-- Phase 7.5B independent assurance remediation.
-- This migration preserves synthetic-only operation and keeps specialist policy
-- decisions open while enforcing independently achievable safety boundaries.

create table public.registration_authorisations (
  id uuid primary key default gen_random_uuid(),
  email text not null check (email = lower(btrim(email)) and position('@' in email) > 1),
  account_role text not null check (account_role in ('family','clinician')),
  expires_at timestamptz not null,
  authorised_by uuid not null references public.profiles(id) on delete restrict,
  consumed_by uuid references public.profiles(id) on delete restrict,
  consumed_at timestamptz,
  revoked_at timestamptz,
  reason text not null default '',
  created_at timestamptz not null default now(),
  check (expires_at > created_at)
);
create unique index registration_authorisations_active_email on public.registration_authorisations(email,account_role)
  where consumed_at is null and revoked_at is null;
alter table public.registration_authorisations enable row level security;
create policy registration_authorisations_admin_read on public.registration_authorisations for select to authenticated using (private.is_admin());
revoke all on public.registration_authorisations from public,anon;
grant select on public.registration_authorisations to authenticated;

create table public.teacher_participation_acceptances (
  id uuid primary key default gen_random_uuid(),
  invitation_id uuid not null unique references public.collection_invitations(id) on delete restrict,
  session_id uuid not null unique references public.measurement_sessions(id) on delete restrict,
  notice_key text not null,
  notice_version integer not null check (notice_version > 0),
  notice_content_hash text not null check (notice_content_hash ~ '^[a-f0-9]{64}$'),
  acknowledged_at timestamptz not null default now(),
  acceptance_context jsonb not null default '{}'::jsonb check (jsonb_typeof(acceptance_context)='object')
);
alter table public.teacher_participation_acceptances enable row level security;
create policy teacher_acceptance_clinician_read on public.teacher_participation_acceptances for select to authenticated using (
  exists(select 1 from public.measurement_sessions s where s.id=session_id and private.can_manage_care_team(s.patient_id))
);
revoke all on public.teacher_participation_acceptances from public,anon;
grant select on public.teacher_participation_acceptances to authenticated;

create table public.record_custody_events (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  account_closure_request_id uuid references public.account_closure_requests(id) on delete restrict,
  custody_status text not null check (custody_status in ('active_authorised_user','administrative_hold','specialist_review_required')),
  disposition_status text not null check (disposition_status in ('retained','review_required','lawful_disposition_pending')),
  reason text not null,
  recorded_by uuid not null references public.profiles(id) on delete restrict,
  recorded_at timestamptz not null default now()
);
alter table public.record_custody_events enable row level security;
create policy record_custody_admin_read on public.record_custody_events for select to authenticated using (private.is_admin());
revoke all on public.record_custody_events from public,anon;
grant select on public.record_custody_events to authenticated;

create table public.review_report_approval_snapshots (
  report_id uuid primary key references public.review_reports(id) on delete restrict,
  approver_id uuid not null references public.profiles(id) on delete restrict,
  approver_name text not null,
  approved_at timestamptz not null,
  renderer_version text not null,
  content_sha256 text not null check (content_sha256 ~ '^[a-f0-9]{64}$'),
  source_snapshot_sha256 text not null check (source_snapshot_sha256 ~ '^[a-f0-9]{64}$'),
  created_at timestamptz not null default now()
);
alter table public.review_report_approval_snapshots enable row level security;
create policy report_approval_snapshot_read on public.review_report_approval_snapshots for select to authenticated using (
  exists(select 1 from public.review_reports r where r.id=report_id and private.can_access_patient(r.patient_id))
);
revoke all on public.review_report_approval_snapshots from public,anon;
grant select on public.review_report_approval_snapshots to authenticated;

insert into public.review_report_approval_snapshots(report_id,approver_id,approver_name,approved_at,renderer_version,content_sha256,source_snapshot_sha256)
select r.id,r.approved_by,p.display_name,r.approved_at,'phase5-v1',
  encode(extensions.digest(convert_to(r.content::text,'UTF8'),'sha256'),'hex'),
  encode(extensions.digest(convert_to(r.source_snapshot::text,'UTF8'),'sha256'),'hex')
from public.review_reports r join public.profiles p on p.id=r.approved_by
where r.approved_by is not null and r.approved_at is not null
on conflict(report_id) do nothing;

alter table public.policy_documents add column content_snapshot text not null default '';
update public.policy_documents
set content_snapshot=summary,
    content_hash=encode(extensions.digest(convert_to(summary,'UTF8'),'sha256'),'hex')
where status in ('demonstration_draft','approved');

create or replace function private.is_verified_identity() returns boolean language sql stable security definer set search_path='' as $$
  select exists(
    select 1 from auth.users u where u.id=auth.uid()
      and coalesce((to_jsonb(u)->>'email_confirmed_at')::timestamptz, 'epoch'::timestamptz) > 'epoch'::timestamptz
  );
$$;

create or replace function private.has_current_policy_acceptances(target_user uuid) returns boolean language sql stable security definer set search_path='' as $$
  select not exists(
    select 1 from public.policy_documents d
    join public.profiles p on p.id=target_user
    where d.required_for_access and d.status in ('demonstration_draft','approved') and d.effective_from<=now()
      and ('all'=any(d.audience) or p.role::text=any(d.audience))
      and not exists(select 1 from public.policy_acceptances a where a.policy_document_id=d.id and a.user_id=target_user)
  );
$$;

create or replace function private.can_use_app() returns boolean language sql stable security definer set search_path='' as $$
  select exists(select 1 from public.profiles where id=auth.uid() and
    ((role='clinician' and status='approved') or (role in ('family','admin') and status='active')))
    and private.has_current_policy_acceptances(auth.uid());
$$;

create or replace function private.is_patient_clinician(target uuid) returns boolean language sql stable security definer set search_path='' as $$
  select private.can_use_app() and exists(select 1 from public.care_relationships where patient_id=target and clinician_id=auth.uid() and status='active');
$$;

create or replace function private.latest_consent_decision(target_patient uuid,target_subject uuid,target_purpose text) returns text
language sql stable security definer set search_path='' as $$
  select decision from public.consent_events
  where patient_id is not distinct from target_patient and subject_user_id is not distinct from target_subject and purpose=target_purpose
  order by occurred_at desc,created_at desc limit 1;
$$;

create or replace function private.patient_has_guardian_authorisation(target_patient uuid,target_purpose text) returns boolean
language sql stable security definer set search_path='' as $$
  select exists(
    select 1 from public.guardian_relationships g
    where g.patient_id=target_patient and g.status='active'
      and private.latest_consent_decision(target_patient,g.guardian_id,target_purpose)='granted'
  );
$$;

revoke all on function private.is_verified_identity(),private.has_current_policy_acceptances(uuid),private.is_patient_clinician(uuid),private.latest_consent_decision(uuid,uuid,text),private.patient_has_guardian_authorisation(uuid,text) from public,anon;
grant execute on function private.is_verified_identity(),private.has_current_policy_acceptances(uuid),private.is_patient_clinician(uuid),private.latest_consent_decision(uuid,uuid,text),private.patient_has_guardian_authorisation(uuid,text) to authenticated;

create or replace function public.authorise_demonstration_registration(p_email text,p_account_role text,p_expires_at timestamptz,p_reason text) returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid; normal_email text:=lower(btrim(p_email));
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_account_role not in ('family','clinician') or position('@' in normal_email)<=1 then raise exception 'valid email and account role required'; end if;
  if p_expires_at<=now() or p_expires_at>now()+interval '30 days' then raise exception 'registration authorisation expiry must be within 30 days'; end if;
  if btrim(coalesce(p_reason,''))='' then raise exception 'authorisation reason required'; end if;
  insert into public.registration_authorisations(email,account_role,expires_at,authorised_by,reason)
  values(normal_email,p_account_role,p_expires_at,auth.uid(),btrim(p_reason))
  on conflict(email,account_role) where consumed_at is null and revoked_at is null
  do update set expires_at=excluded.expires_at,authorised_by=excluded.authorised_by,reason=excluded.reason
  returning id into result;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'demonstration_registration_authorised',jsonb_build_object('authorisation_id',result,'email_mask',left(normal_email,2)||'***@'||split_part(normal_email,'@',2),'role',p_account_role,'expires_at',p_expires_at));
  return result;
end; $$;

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path='' as $$
declare requested text:=coalesce(new.raw_user_meta_data->>'account_type','family'); submitted timestamptz; authorisation_id uuid;
begin
  if requested not in ('family','clinician') then raise exception 'unsupported account type'; end if;
  select id into authorisation_id from public.registration_authorisations
  where email=lower(new.email) and account_role=requested and consumed_at is null and revoked_at is null and expires_at>now()
  order by created_at desc limit 1 for update;
  if authorisation_id is null and not exists(select 1 from public.patient_invitations where invited_email=lower(new.email) and status='pending' and expires_at>now()) then
    raise exception 'registration is not authorised for this private demonstrator' using errcode='42501';
  end if;
  if requested='clinician' and btrim(coalesce(new.raw_user_meta_data->>'professional_title',''))<>'' and btrim(coalesce(new.raw_user_meta_data->>'registration_authority',''))<>'' and btrim(coalesce(new.raw_user_meta_data->>'registration_number',''))<>'' then submitted:=now(); end if;
  insert into public.profiles(id,display_name,role,status,given_name,family_name,phone,professional_title,registration_authority,registration_number,practice_affiliation,professional_details_submitted_at,onboarding_completed_at)
  values(new.id,coalesce(nullif(btrim(new.raw_user_meta_data->>'display_name'),''),'Monitor user'),requested::public.user_role,
    case when requested='clinician' then 'pending'::public.account_status else 'active'::public.account_status end,
    btrim(coalesce(new.raw_user_meta_data->>'given_name','')),btrim(coalesce(new.raw_user_meta_data->>'family_name','')),btrim(coalesce(new.raw_user_meta_data->>'phone','')),btrim(coalesce(new.raw_user_meta_data->>'professional_title','')),btrim(coalesce(new.raw_user_meta_data->>'registration_authority','')),btrim(coalesce(new.raw_user_meta_data->>'registration_number','')),btrim(coalesce(new.raw_user_meta_data->>'practice_affiliation','')),submitted,case when requested='family' then now() else null end);
  if authorisation_id is not null then update public.registration_authorisations set consumed_by=new.id,consumed_at=now() where id=authorisation_id; end if;
  insert into public.audit_events(actor_id,action,detail) values(new.id,'account_registered',jsonb_build_object('role',requested,'registration_authorisation_id',authorisation_id,'professional_details_submitted',submitted is not null));
  return new;
end; $$;

create or replace function public.accept_policy_version(p_policy_document_id uuid,p_context jsonb default '{}'::jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare document public.policy_documents%rowtype; actor public.profiles%rowtype; result uuid;
begin
  select * into actor from public.profiles where id=auth.uid();
  select * into document from public.policy_documents where id=p_policy_document_id;
  if actor.id is null then raise exception 'authenticated profile required' using errcode='42501'; end if;
  if document.id is null or document.status not in ('demonstration_draft','approved') or document.effective_from>now() then raise exception 'current policy document required'; end if;
  if not ('all'=any(document.audience) or actor.role::text=any(document.audience)) then raise exception 'policy document is not applicable to this account'; end if;
  if encode(extensions.digest(convert_to(document.content_snapshot,'UTF8'),'sha256'),'hex')<>document.content_hash then raise exception 'policy content integrity check failed'; end if;
  insert into public.policy_acceptances(policy_document_id,user_id,acceptance_context,acceptance_method,document_snapshot,demonstration_notice_acknowledged)
  values(document.id,auth.uid(),coalesce(p_context,'{}'::jsonb),'authenticated_checkbox',jsonb_build_object('document_id',document.id,'policy_key',document.policy_key,'version',document.version,'title',document.title,'status',document.status,'content_hash',document.content_hash,'content_snapshot',document.content_snapshot,'effective_from',document.effective_from,'audience',document.audience),document.status='demonstration_draft')
  on conflict(policy_document_id,user_id) do nothing returning id into result;
  if result is null then select id into result from public.policy_acceptances where policy_document_id=document.id and user_id=auth.uid(); end if;
  if not exists(select 1 from public.audit_events where actor_id=auth.uid() and action='policy_version_accepted' and detail->>'document_id'=document.id::text) then insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'policy_version_accepted',jsonb_build_object('document_id',document.id,'policy_key',document.policy_key,'version',document.version,'content_hash',document.content_hash)); end if;
  return result;
end; $$;

create or replace function private.prevent_governance_history_change() returns trigger language plpgsql security definer set search_path='' as $$
begin
  raise exception 'governance history is immutable' using errcode='55000';
end; $$;
drop trigger if exists consent_events_immutable on public.consent_events;
create trigger consent_events_immutable before update or delete on public.consent_events for each row execute function private.prevent_governance_history_change();
drop trigger if exists policy_acceptances_immutable on public.policy_acceptances;
create trigger policy_acceptances_immutable before update or delete on public.policy_acceptances for each row execute function private.prevent_governance_history_change();
drop trigger if exists teacher_acceptances_immutable on public.teacher_participation_acceptances;
create trigger teacher_acceptances_immutable before update or delete on public.teacher_participation_acceptances for each row execute function private.prevent_governance_history_change();

create or replace function public.record_consent_event(
  p_patient_id uuid,p_subject_user_id uuid,p_purpose text,p_decision text,p_authority_basis text,
  p_scope jsonb default '{}'::jsonb,p_policy_document_id uuid default null,p_related_invitation_id uuid default null,p_supersedes_id uuid default null
) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; snapshot jsonb:='{}'::jsonb; actor public.profiles%rowtype; subject_id uuid:=coalesce(p_subject_user_id,auth.uid()); latest_id uuid;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.id is null or not private.can_use_app() then raise exception 'active account access required' using errcode='42501'; end if;
  if p_purpose not in ('account_terms','privacy_collection','family_record_creation','care_team_access','questionnaire_participation','questionnaire_sharing','optional_email','optional_sms','research_contact','data_export') then raise exception 'unsupported consent purpose'; end if;
  if p_decision not in ('granted','declined','withdrawn','not_required') then raise exception 'unsupported consent decision'; end if;
  if p_decision in ('granted','withdrawn') and btrim(coalesce(p_authority_basis,''))='' then raise exception 'authority basis is required'; end if;
  if p_patient_id is null then
    if subject_id<>auth.uid() and not private.is_admin() then raise exception 'own consent record required' using errcode='42501'; end if;
  else
    if actor.role='family' then
      if subject_id<>auth.uid() or not (
        exists(select 1 from public.guardian_relationships where patient_id=p_patient_id and guardian_id=auth.uid() and status='active')
        or (p_purpose='care_team_access' and p_related_invitation_id is not null and private.is_verified_identity() and exists(
          select 1 from public.patient_invitations i where i.id=p_related_invitation_id and i.patient_id=p_patient_id and i.status='pending' and i.expires_at>now() and i.invited_email=lower(coalesce(auth.jwt()->>'email',''))
        ))
      ) then raise exception 'active guardian or verified pending invitation authority required' using errcode='42501'; end if;
    elsif actor.role='clinician' then
      if subject_id<>auth.uid() or not private.is_patient_clinician(p_patient_id) then raise exception 'clinicians cannot record another person consent decision' using errcode='42501'; end if;
    elsif not private.is_admin() then raise exception 'patient authority required' using errcode='42501'; end if;
  end if;
  if p_related_invitation_id is not null and not exists(select 1 from public.patient_invitations where id=p_related_invitation_id and patient_id=p_patient_id) then raise exception 'related invitation does not match patient'; end if;
  select id into latest_id from public.consent_events where patient_id is not distinct from p_patient_id and subject_user_id=subject_id and purpose=p_purpose order by occurred_at desc,created_at desc limit 1;
  if latest_id is not null and p_supersedes_id is distinct from latest_id then raise exception 'the latest consent event must be superseded'; end if;
  if p_policy_document_id is not null then select jsonb_build_object('id',id,'policy_key',policy_key,'version',version,'status',status,'content_hash',content_hash,'content_snapshot',content_snapshot,'effective_from',effective_from) into snapshot from public.policy_documents where id=p_policy_document_id; end if;
  insert into public.consent_events(patient_id,actor_id,subject_user_id,purpose,decision,authority_basis,scope,policy_document_id,policy_snapshot,related_invitation_id,supersedes_id)
  values(p_patient_id,auth.uid(),subject_id,p_purpose,p_decision,btrim(coalesce(p_authority_basis,'')),coalesce(p_scope,'{}'::jsonb),p_policy_document_id,coalesce(snapshot,'{}'::jsonb),p_related_invitation_id,p_supersedes_id) returning id into result;
  if p_patient_id is not null and p_purpose='questionnaire_sharing' and p_decision in ('declined','withdrawn') then
    update public.collection_invitations set revoked_at=coalesce(revoked_at,now()) where patient_id=p_patient_id and recipient_role in ('teacher','child') and used_at is null and revoked_at is null;
    update public.measurement_requests set status='cancelled',completed_at=now() where patient_id=p_patient_id and respondent in ('teacher','child') and status in ('draft','issued','pending','in_progress','overdue');
  end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'consent_event_recorded',jsonb_build_object('consent_event_id',result,'subject_user_id',subject_id,'purpose',p_purpose,'decision',p_decision,'supersedes_id',p_supersedes_id,'future_operations_enforced',p_purpose in ('data_export','questionnaire_sharing')));
  return result;
end; $$;

drop policy if exists patient_invitations_scoped_read on public.patient_invitations;
create policy patient_invitations_scoped_read on public.patient_invitations for select to authenticated using (
  created_by=auth.uid() or private.can_manage_care_team(patient_id) or private.is_admin()
  or (private.is_verified_identity() and invited_email=lower(coalesce(auth.jwt()->>'email','')) and status='pending')
  or accepted_by=auth.uid()
);

create or replace function public.accept_patient_invitation(p_invitation_id uuid) returns void language plpgsql security definer set search_path='' as $$
declare invitation public.patient_invitations%rowtype; actor public.profiles%rowtype; actor_email text;
begin
  select * into invitation from public.patient_invitations where id=p_invitation_id for update;
  select * into actor from public.profiles where id=auth.uid();
  select lower(email) into actor_email from auth.users where id=auth.uid();
  if invitation.id is null or invitation.status<>'pending' then raise exception 'pending invitation not found'; end if;
  if invitation.expires_at<=now() then update public.patient_invitations set status='expired',updated_at=now() where id=p_invitation_id; raise exception 'invitation has expired'; end if;
  if not private.is_verified_identity() then raise exception 'verified email identity required' using errcode='42501'; end if;
  if actor_email<>invitation.invited_email then raise exception 'invitation email does not match this account' using errcode='42501'; end if;
  if not private.has_current_policy_acceptances(auth.uid()) then raise exception 'current policy acceptance required' using errcode='42501'; end if;
  if invitation.relationship_role='guardian' then
    if actor.role<>'family' or actor.status<>'active' then raise exception 'active family account required' using errcode='42501'; end if;
    if private.latest_consent_decision(invitation.patient_id,auth.uid(),'care_team_access')<>'granted' then raise exception 'patient-scoped care relationship authorisation is required' using errcode='42501'; end if;
    insert into public.guardian_relationships(patient_id,guardian_id,authority) values(invitation.patient_id,auth.uid(),'guardian') on conflict(patient_id,guardian_id) do update set status='active',revoked_at=null;
  else
    if actor.role<>'clinician' or actor.status<>'approved' then raise exception 'approved clinician account required' using errcode='42501'; end if;
    insert into public.care_relationships(patient_id,clinician_id,care_role) values(invitation.patient_id,auth.uid(),'clinician') on conflict(patient_id,clinician_id) do update set status='active',revoked_at=null,care_role='clinician';
  end if;
  update public.patient_invitations set status='accepted',accepted_by=auth.uid(),accepted_at=now(),updated_at=now() where id=p_invitation_id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),invitation.patient_id,'patient_invitation_accepted',jsonb_build_object('invitation_id',p_invitation_id,'relationship_role',invitation.relationship_role,'verified_identity',true,'replay_prevented',true));
end; $$;

drop policy if exists measurement_sessions_read on public.measurement_sessions;
create policy measurement_sessions_read on public.measurement_sessions for select to authenticated using (
  private.is_patient_clinician(patient_id) or (informant<>'teacher' and private.can_access_patient(patient_id))
);
drop policy if exists measurement_responses_read on public.measurement_responses;
create policy measurement_responses_read on public.measurement_responses for select to authenticated using (
  exists(select 1 from public.measurement_sessions s where s.id=session_id and (private.is_patient_clinician(s.patient_id) or (s.informant<>'teacher' and private.can_access_patient(s.patient_id))))
);
drop policy if exists measurement_results_read on public.measurement_results;
create policy measurement_results_read on public.measurement_results for select to authenticated using (
  private.is_patient_clinician(patient_id) or (informant<>'teacher' and private.can_access_patient(patient_id))
);

create or replace function public.create_collection_invitation(p_request_id uuid,p_expires_at timestamptz) returns text
language plpgsql security definer set search_path='' as $$
declare request_row public.measurement_requests%rowtype; token text; result uuid;
begin
  select * into request_row from public.measurement_requests where id=p_request_id for update;
  if request_row.id is null or not private.can_manage_care_team(request_row.patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if request_row.respondent not in ('teacher','child') then raise exception 'scoped invitation is only available for teacher or child requests'; end if;
  if not private.patient_has_guardian_authorisation(request_row.patient_id,'questionnaire_sharing') then raise exception 'current guardian questionnaire sharing authorisation is required' using errcode='42501'; end if;
  if request_row.status not in ('issued','pending','in_progress','overdue') then raise exception 'request is not open for invitation'; end if;
  if p_expires_at<=now() or p_expires_at>now()+interval '30 days' then raise exception 'invitation expiry must be within 30 days'; end if;
  if exists(select 1 from public.collection_invitations where request_id=p_request_id and revoked_at is null and used_at is null) then raise exception 'an active invitation already exists'; end if;
  token:=encode(extensions.gen_random_bytes(32),'hex');
  insert into public.collection_invitations(request_id,patient_id,recipient_role,token_hash,token_hint,expires_at,created_by)
  values(p_request_id,request_row.patient_id,request_row.respondent,encode(extensions.digest(token,'sha256'),'hex'),left(token,8),p_expires_at,auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),request_row.patient_id,'collection_invitation_created',jsonb_build_object('invitation_id',result,'request_id',p_request_id,'recipient_role',request_row.respondent,'expires_at',p_expires_at,'sharing_authorisation_checked',true));
  return token;
end; $$;

create or replace function public.start_invited_measurement_session(p_token text,p_assistance jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; request_row public.measurement_requests%rowtype; definition_row public.instrument_definitions%rowtype; result uuid; notice_hash text;
begin
  invitation_row:=private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at<=now() then raise exception 'invitation is invalid or unavailable' using errcode='42501'; end if;
  if p_assistance is null or jsonb_typeof(p_assistance)<>'object' then raise exception 'participation context must be an object'; end if;
  if invitation_row.recipient_role='teacher' then
    if coalesce((p_assistance->>'participationNoticeAcknowledged')::boolean,false) is not true or p_assistance->>'participationNoticeVersion'<>'teacher-participation-v1' then raise exception 'current teacher participation notice acknowledgement is required' using errcode='42501'; end if;
    notice_hash:=encode(extensions.digest(convert_to('Voluntary synthetic questionnaire. Raw teacher responses are available only to authorised clinicians by default. Monitor is not continuously monitored.','UTF8'),'sha256'),'hex');
  end if;
  if invitation_row.recipient_role='child' then raise exception 'child collection is not enabled pending specialist approval' using errcode='42501'; end if;
  select * into request_row from public.measurement_requests where id=invitation_row.request_id for update;
  if not private.patient_has_guardian_authorisation(request_row.patient_id,'questionnaire_sharing') then raise exception 'questionnaire sharing authorisation is no longer current' using errcode='42501'; end if;
  if request_row.status not in ('issued','pending','in_progress','overdue') then raise exception 'request is not open'; end if;
  select id into result from public.measurement_sessions where invitation_id=invitation_row.id and status in ('draft','in_progress');
  if result is not null then return result; end if;
  select * into definition_row from public.instrument_definitions where id=request_row.instrument_definition_id and is_active;
  if definition_row.id is null or not ((definition_row.definition->'eligibleInformants')?invitation_row.recipient_role) then raise exception 'active eligible definition not found'; end if;
  insert into public.measurement_sessions(patient_id,request_id,instrument_key,instrument_version,definition_hash,definition_snapshot,informant,contributor_id,invitation_id,contributor_label,assistance,context)
  values(request_row.patient_id,request_row.id,request_row.instrument_key,request_row.instrument_version,definition_row.content_hash,definition_row.definition,invitation_row.recipient_role,null,invitation_row.id,'Invited '||invitation_row.recipient_role,p_assistance,jsonb_build_object('source','scoped_invitation','purpose',request_row.request_kind)) returning id into result;
  insert into public.teacher_participation_acceptances(invitation_id,session_id,notice_key,notice_version,notice_content_hash,acceptance_context)
  values(invitation_row.id,result,'teacher_participation',1,notice_hash,p_assistance);
  update public.measurement_requests set status='in_progress' where id=request_row.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(null,request_row.patient_id,'invited_measurement_started',jsonb_build_object('invitation_id',invitation_row.id,'session_id',result,'recipient_role',invitation_row.recipient_role,'notice_version','teacher-participation-v1'));
  return result;
end; $$;

create or replace function public.submit_invited_measurement_session(p_token text,p_observed_on date) returns uuid
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; session_row public.measurement_sessions%rowtype; request_row public.measurement_requests%rowtype; patient_dob date; missing_count integer; result_id uuid; score jsonb;
begin
  invitation_row:=private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at<=now() then raise exception 'invitation is invalid or unavailable' using errcode='42501'; end if;
  select * into session_row from public.measurement_sessions where invitation_id=invitation_row.id for update;
  select * into request_row from public.measurement_requests where id=invitation_row.request_id;
  select date_of_birth into patient_dob from public.patients where id=session_row.patient_id;
  if session_row.id is null or session_row.status not in ('draft','in_progress') then raise exception 'invited session cannot be submitted'; end if;
  if p_observed_on is null or p_observed_on>current_date or (patient_dob is not null and p_observed_on<patient_dob) or p_observed_on<coalesce(request_row.issued_at::date,invitation_row.created_at::date)-30 then raise exception 'measurement date is outside the permitted collection period'; end if;
  if session_row.informant='teacher' and not exists(select 1 from public.teacher_participation_acceptances where session_id=session_row.id) then raise exception 'teacher participation acceptance evidence is required'; end if;
  select count(*) into missing_count from jsonb_array_elements(session_row.definition_snapshot->'items') item where not exists(select 1 from public.measurement_responses r where r.session_id=session_row.id and r.item_key=item->>'key') or ((item->>'required')::boolean and not exists(select 1 from public.measurement_responses r where r.session_id=session_row.id and r.item_key=item->>'key' and r.state='answered'));
  if missing_count>0 then raise exception 'all required responses must be answered; missing responses are never scored as zero'; end if;
  score:=private.calculate_measurement_score(session_row.id);
  insert into public.measurement_results(session_id,patient_id,instrument_key,instrument_version,informant,observed_on,scoring_key,scoring_version,values,answered_counts,calculation_provenance)
  values(session_row.id,session_row.patient_id,session_row.instrument_key,session_row.instrument_version,session_row.informant,p_observed_on,session_row.definition_snapshot#>>'{scoring,key}',session_row.definition_snapshot#>>'{scoring,version}',score->'values',score->'counts',jsonb_build_object('method',score->>'method','definition_hash',session_row.definition_hash,'session_id',session_row.id,'calculated_at',now(),'missing_as_zero',false,'source','scoped_invitation','date_validated_server_side',true)) returning id into result_id;
  update public.measurement_sessions set status='submitted',submitted_at=now(),saved_at=now(),context=context||jsonb_build_object('observedOn',p_observed_on) where id=session_row.id;
  update public.measurement_requests set status='completed',completed_at=now() where id=session_row.request_id;
  update public.collection_invitations set used_at=now(),use_count=use_count+1 where id=invitation_row.id;
  insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label) values(session_row.patient_id,now(),'Measurement submitted',session_row.instrument_key||' response submitted by '||session_row.informant||'.','Scoped invitation');
  insert into public.audit_events(actor_id,patient_id,action,detail) values(null,session_row.patient_id,'invited_measurement_submitted',jsonb_build_object('invitation_id',invitation_row.id,'session_id',session_row.id,'result_id',result_id,'definition_hash',session_row.definition_hash,'date_validated_server_side',true));
  return result_id;
end; $$;

create or replace function public.record_physical_health(p_patient_id uuid,p_observed_on date,p_height_cm numeric default null,p_weight_kg numeric default null,p_systolic_bp smallint default null,p_diastolic_bp smallint default null,p_heart_rate smallint default null,p_context text default '',p_growth jsonb default '{}'::jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid; actor public.profiles%rowtype; calculated_bmi numeric; calculated_age numeric; snapshot jsonb; patient_row public.patients%rowtype; calculation_status text;
begin
  actor:=private.require_patient_writer(p_patient_id,false); select * into patient_row from public.patients where id=p_patient_id;
  if p_observed_on is null or p_observed_on>current_date or (patient_row.date_of_birth is not null and p_observed_on<patient_row.date_of_birth) then raise exception 'physical health date is invalid'; end if;
  if p_height_cm is not null and p_height_cm<=0 or p_weight_kg is not null and p_weight_kg<=0 or p_heart_rate is not null and p_heart_rate<=0 then raise exception 'physical measurements must be positive'; end if;
  if (p_systolic_bp is null)<>(p_diastolic_bp is null) then raise exception 'both blood pressure values are required together'; end if;
  if p_systolic_bp is not null and (p_systolic_bp<=0 or p_diastolic_bp<=0) then raise exception 'blood pressure values must be positive'; end if;
  if p_height_cm is null and p_weight_kg is null and p_systolic_bp is null and p_heart_rate is null then raise exception 'at least one physical measurement is required'; end if;
  if p_height_cm is not null and p_weight_kg is not null then calculated_bmi:=round(p_weight_kg/power(p_height_cm/100,2),2); end if;
  if patient_row.date_of_birth is not null then calculated_age:=round((p_observed_on-patient_row.date_of_birth)::numeric/30.4375,3); end if;
  calculation_status:=case when calculated_age is null or patient_row.growth_reference_sex is null then 'reference_not_eligible' when calculated_age<24 or calculated_age>=240 then 'reference_age_out_of_range' else 'server_reference_service_pending' end;
  snapshot:=jsonb_build_object('observedOn',p_observed_on,'heightCm',p_height_cm,'weightKg',p_weight_kg,'systolicBp',p_systolic_bp,'diastolicBp',p_diastolic_bp,'heartRate',p_heart_rate,'context',coalesce(p_context,''),'clientDerivedValuesIgnored',p_growth<>'{}'::jsonb);
  insert into public.physical_health_measurements(patient_id,observed_on,height_cm,weight_kg,systolic_bp,diastolic_bp,heart_rate,bmi,age_months,height_z,height_percentile,weight_z,weight_percentile,bmi_z,bmi_percentile,calculation_provenance,growth_reference,context,contributor_id,source_kind,source_record_key,source_snapshot)
  values(p_patient_id,p_observed_on,p_height_cm,p_weight_kg,p_systolic_bp,p_diastolic_bp,p_heart_rate,calculated_bmi,calculated_age,null,null,null,null,null,null,jsonb_build_object('bmiMethod',case when calculated_bmi is null then 'not_calculated' else 'weight_kg / height_m^2' end,'ageMethod','days / 30.4375','derivedAt',now(),'authority','database','clientDerivedValuesTrusted',false,'growthReferenceStatus',calculation_status,'interpretation','none'),jsonb_build_object('status',calculation_status,'clientSubmittedDerivedValuesIgnored',p_growth<>'{}'::jsonb),coalesce(p_context,''),auth.uid(),'clinician_entry',gen_random_uuid()::text,snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'physical_health_recorded',jsonb_build_object('record_id',result,'server_calculated_age_months',calculated_age,'server_calculated_bmi',calculated_bmi,'growth_reference_status',calculation_status,'client_derived_values_ignored',p_growth<>'{}'::jsonb));
  return result;
end; $$;

alter function public.create_patient_data_export(uuid) set schema private;
revoke all on function private.create_patient_data_export(uuid) from public,anon,authenticated;
create function public.create_patient_data_export(p_patient_id uuid) returns jsonb language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; payload jsonb; filtered_sessions jsonb; filtered_results jsonb; manifest jsonb; checksum_value text; export_id uuid;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.id is null or not private.can_access_patient(p_patient_id) then raise exception 'patient export access denied' using errcode='42501'; end if;
  if actor.role='family' and private.latest_consent_decision(p_patient_id,auth.uid(),'data_export')<>'granted' then raise exception 'current structured export authorisation is required' using errcode='42501'; end if;
  if actor.role='clinician' and not private.patient_has_guardian_authorisation(p_patient_id,'data_export') then raise exception 'current guardian structured export authorisation is required' using errcode='42501'; end if;
  payload:=private.create_patient_data_export(p_patient_id);
  if actor.role='family' then
    select coalesce(jsonb_agg(item),'[]'::jsonb) into filtered_sessions from jsonb_array_elements(payload->'measurementSessions') item where item->>'informant'<>'teacher';
    select coalesce(jsonb_agg(item),'[]'::jsonb) into filtered_results from jsonb_array_elements(payload->'measurementResults') item where item->>'informant'<>'teacher';
    payload:=jsonb_set(jsonb_set(payload,'{measurementSessions}',filtered_sessions),'{measurementResults}',filtered_results);
    payload:=payload||jsonb_build_object('restrictedInformation',jsonb_build_object('teacherResponsesIncluded',false,'reason','Raw teacher contributions are restricted to authorised clinicians by default'));
  end if;
  manifest:=coalesce(payload->'manifest','{}'::jsonb)||jsonb_build_object('measurementSessions',jsonb_array_length(payload->'measurementSessions'),'measurementResults',jsonb_array_length(payload->'measurementResults'));
  payload:=jsonb_set(payload,'{manifest}',manifest);
  export_id:=(payload->>'exportId')::uuid;
  checksum_value:=encode(extensions.digest(convert_to((payload-'exportId'-'checksum')::text,'UTF8'),'sha256'),'hex');
  update public.data_export_records set manifest=manifest,checksum=checksum_value where id=export_id and requested_by=auth.uid();
  payload:=payload||jsonb_build_object('checksum',checksum_value);
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'patient_data_export_authority_enforced',jsonb_build_object('requester_role',actor.role,'teacher_responses_included',actor.role='clinician'));
  return payload;
end; $$;

alter function public.resolve_account_closure_request(uuid,text,text) set schema private;
revoke all on function private.resolve_account_closure_request(uuid,text,text) from public,anon,authenticated;
create function public.resolve_account_closure_request(p_request_id uuid,p_resolution text,p_note text default '') returns void
language plpgsql security definer set search_path='' as $$
declare item public.account_closure_requests%rowtype; subject_patient uuid; has_holder boolean;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into item from public.account_closure_requests where id=p_request_id and status='pending';
  if item.id is null then raise exception 'pending closure request not found'; end if;
  perform private.resolve_account_closure_request(p_request_id,p_resolution,p_note);
  if p_resolution='completed' then
    for subject_patient in select id from public.patients where created_by=item.user_id loop
      select exists(select 1 from public.guardian_relationships where patient_id=subject_patient and status='active') or exists(select 1 from public.care_relationships where patient_id=subject_patient and status='active') into has_holder;
      insert into public.record_custody_events(patient_id,account_closure_request_id,custody_status,disposition_status,reason,recorded_by)
      values(subject_patient,item.id,case when has_holder then 'active_authorised_user' else 'administrative_hold' end,case when has_holder then 'retained' else 'review_required' end,case when has_holder then 'Record retained with another active authorised user.' else 'No active authorised user remains. Record retained under administrative hold pending specialist custody and retention review.' end,auth.uid());
    end loop;
  end if;
end; $$;

create or replace function public.approve_review_report(p_report_id uuid,p_next_review_date date default null) returns void
language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; review public.review_instances%rowtype; remaining integer; approver public.profiles%rowtype; approved_time timestamptz:=now();
begin
  select * into report from public.review_reports where id=p_report_id;
  if report.id is null then raise exception 'report not found' using errcode='P0002'; end if;
  select * into review from public.review_instances where id=report.review_id;
  select * into approver from public.profiles where id=auth.uid();
  perform private.require_patient_writer(report.patient_id,false);
  if review.reviewer_id<>auth.uid() or report.status<>'draft' then raise exception 'draft report approval required' using errcode='42501'; end if;
  update public.review_reports set status='approved',approved_by=auth.uid(),approved_at=approved_time,updated_at=approved_time where id=report.id;
  insert into public.review_report_approval_snapshots(report_id,approver_id,approver_name,approved_at,renderer_version,content_sha256,source_snapshot_sha256)
  values(report.id,auth.uid(),approver.display_name,approved_time,'phase75b-v2',encode(extensions.digest(convert_to(report.content::text,'UTF8'),'sha256'),'hex'),encode(extensions.digest(convert_to(report.source_snapshot::text,'UTF8'),'sha256'),'hex'));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'review_report_approved',jsonb_build_object('report_id',report.id,'review_id',review.id,'audience',report.audience,'version',report.version,'approver_id',auth.uid(),'approved_at',approved_time,'renderer_version','phase75b-v2'));
  select count(*) into remaining from public.review_reports where review_id=review.id and status='draft';
  if remaining=0 then
    update public.care_plan_versions set status='approved',approved_by=auth.uid(),approved_at=approved_time where review_id=review.id and status='draft';
    update public.review_instances set status='approved',approved_at=approved_time,updated_at=approved_time where id=review.id;
    if p_next_review_date is not null then update public.patients set next_review_date=p_next_review_date where id=review.patient_id; end if;
    insert into public.clinical_reviews(patient_id,reviewed_on,summary,contributor_id,source_kind,source_record_key,source_snapshot) values(review.patient_id,current_date,'Phase 5 structured clinical review approved.',auth.uid(),'clinical_review_workflow',review.id::text,jsonb_build_object('reviewId',review.id,'reviewType',review.review_type,'approvedAt',approved_time));
    insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label) values(review.patient_id,approved_time,'Clinical review approved','The clinician approved the review, care plan and audience-specific reports.','Threadline Monitor review workflow');
    update public.patient_actions set status='complete',completed_at=approved_time where patient_id=review.patient_id and audience='clinician' and status='open';
    if p_next_review_date is not null then insert into public.patient_actions(patient_id,title,detail,due_date,audience) values(review.patient_id,'Prepare the next review','Review measurement completeness and relevant changes before the appointment.',p_next_review_date,'clinician'); end if;
    insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),review.patient_id,'clinical_review_approved',jsonb_build_object('review_id',review.id,'approved_at',approved_time));
  end if;
end; $$;

revoke all on function public.authorise_demonstration_registration(text,text,timestamptz,text),public.accept_policy_version(uuid,jsonb),public.record_consent_event(uuid,uuid,text,text,text,jsonb,uuid,uuid,uuid),public.accept_patient_invitation(uuid),public.create_collection_invitation(uuid,timestamptz),public.start_invited_measurement_session(text,jsonb),public.submit_invited_measurement_session(text,date),public.record_physical_health(uuid,date,numeric,numeric,smallint,smallint,smallint,text,jsonb),public.create_patient_data_export(uuid),public.resolve_account_closure_request(uuid,text,text),public.approve_review_report(uuid,date) from public,anon;
grant execute on function public.authorise_demonstration_registration(text,text,timestamptz,text),public.accept_policy_version(uuid,jsonb),public.record_consent_event(uuid,uuid,text,text,text,jsonb,uuid,uuid,uuid),public.accept_patient_invitation(uuid),public.create_collection_invitation(uuid,timestamptz),public.record_physical_health(uuid,date,numeric,numeric,smallint,smallint,smallint,text,jsonb),public.create_patient_data_export(uuid),public.resolve_account_closure_request(uuid,text,text),public.approve_review_report(uuid,date) to authenticated;
grant execute on function public.start_invited_measurement_session(text,jsonb),public.submit_invited_measurement_session(text,date) to anon,authenticated;

alter function public.import_measurement(uuid,jsonb) set schema private;
revoke all on function private.import_measurement(uuid,jsonb) from public,anon,authenticated;
create function public.import_measurement(p_patient_id uuid,p_import jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare response_payload text; actual_checksum text; definition_row public.instrument_definitions%rowtype; temp_session uuid; response jsonb; calculated jsonb; supplied_values jsonb; verified boolean:=false; enriched jsonb:=p_import; result uuid;
begin
  perform private.require_patient_writer(p_patient_id,false);
  -- jsonb_build_object key order is not the exchange wire order, so construct the exact
  -- versioned response payload used by the v1 browser contract.
  select '['||coalesce(string_agg(
    '{"itemKey":'||to_jsonb(entry->>'itemKey')::text||',"state":'||to_jsonb(entry->>'state')::text||',"rawValue":'||coalesce((entry->'rawValue')::text,'null')||'}',',' order by ordinal
  ),'')||']' into response_payload
  from jsonb_array_elements(coalesce(p_import->'responses','[]'::jsonb)) with ordinality source(entry,ordinal);
  actual_checksum:=encode(extensions.digest(convert_to(response_payload,'UTF8'),'sha256'),'hex');
  if actual_checksum is distinct from p_import#>>'{manifest,checksum}' then raise exception 'measurement import checksum does not match responses'; end if;
  if not private.patient_has_guardian_authorisation(p_patient_id,'questionnaire_sharing') then raise exception 'current Monitor questionnaire sharing authorisation is required' using errcode='42501'; end if;
  if p_import->>'schemaVersion'='1.0' then
    select * into definition_row from public.instrument_definitions where instrument_key=p_import#>>'{instrument,key}' and instrument_version=p_import#>>'{instrument,version}' and content_hash=p_import#>>'{instrument,definitionHash}';
    if definition_row.id is not null then
      insert into public.measurement_sessions(patient_id,instrument_key,instrument_version,definition_hash,definition_snapshot,informant,contributor_id,status,context)
      values(p_patient_id,definition_row.instrument_key,definition_row.instrument_version,definition_row.content_hash,definition_row.definition,p_import#>>'{informant,role}',auth.uid(),'draft','{"purpose":"server_import_validation","temporary":true}'::jsonb) returning id into temp_session;
      for response in select value from jsonb_array_elements(p_import->'responses') loop
        perform public.save_measurement_response(temp_session,response->>'itemKey',(response->>'state')::public.response_state,response->'rawValue');
      end loop;
      calculated:=private.calculate_measurement_score(temp_session);
      supplied_values:=coalesce(p_import#>'{scoring,values}','{}'::jsonb);
      if calculated->'values'<>supplied_values then raise exception 'imported scores do not match authoritative stored responses'; end if;
      verified:=true;
      delete from public.measurement_responses where session_id=temp_session;
      delete from public.measurement_sessions where id=temp_session;
    end if;
  end if;
  enriched:=jsonb_set(enriched,'{scoring,calculationProvenance}',coalesce(enriched#>'{scoring,calculationProvenance}','{}'::jsonb)||jsonb_build_object('monitorServerVerified',verified,'verifiedAt',now(),'verificationMethod',case when verified then 'production_database_scorer' else 'source_reported_unverified' end),true);
  result:=private.import_measurement(p_patient_id,enriched);
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'measurement_import_integrity_verified',jsonb_build_object('import_id',result,'checksum_verified',true,'score_verified',verified,'definition_available',definition_row.id is not null));
  return result;
exception when others then
  if temp_session is not null then
    delete from public.measurement_responses where session_id=temp_session;
    delete from public.measurement_sessions where id=temp_session;
  end if;
  raise;
end; $$;
revoke all on function public.import_measurement(uuid,jsonb) from public,anon;
grant execute on function public.import_measurement(uuid,jsonb) to authenticated;

create function public.verify_measurement_scoring(p_patient_id uuid,p_definition_id uuid,p_informant text,p_responses jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare definition_row public.instrument_definitions%rowtype; temp_session uuid; response jsonb; calculated jsonb;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if not exists(select 1 from public.patients where id=p_patient_id and is_synthetic) then raise exception 'synthetic patient required'; end if;
  select * into definition_row from public.instrument_definitions where id=p_definition_id;
  if definition_row.id is null then raise exception 'instrument definition required'; end if;
  if p_informant not in ('parent','teacher','clinician','child') or not ((definition_row.definition->'eligibleInformants')?p_informant) then raise exception 'eligible informant required'; end if;
  if jsonb_typeof(p_responses)<>'array' then raise exception 'response array required'; end if;
  insert into public.measurement_sessions(patient_id,instrument_key,instrument_version,definition_hash,definition_snapshot,informant,contributor_id,status,context)
  values(p_patient_id,definition_row.instrument_key,definition_row.instrument_version,definition_row.content_hash,definition_row.definition,p_informant,auth.uid(),'draft','{"purpose":"admin_score_verification","temporary":true}'::jsonb) returning id into temp_session;
  for response in select value from jsonb_array_elements(p_responses) loop
    perform public.save_measurement_response(temp_session,response->>'itemKey',(response->>'state')::public.response_state,response->'rawValue');
  end loop;
  calculated:=private.calculate_measurement_score(temp_session);
  delete from public.measurement_responses where session_id=temp_session;
  delete from public.measurement_sessions where id=temp_session;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'measurement_scoring_vector_verified',jsonb_build_object('definition_id',p_definition_id,'definition_hash',definition_row.content_hash,'response_count',jsonb_array_length(p_responses),'calculated',calculated));
  return calculated;
exception when others then
  if temp_session is not null then
    delete from public.measurement_responses where session_id=temp_session;
    delete from public.measurement_sessions where id=temp_session;
  end if;
  raise;
end; $$;
revoke all on function public.verify_measurement_scoring(uuid,uuid,text,jsonb) from public,anon;
grant execute on function public.verify_measurement_scoring(uuid,uuid,text,jsonb) to authenticated;

insert into public.audit_events(actor_id,action,detail)
select id,'phase75b_assurance_controls_applied',jsonb_build_object('synthetic_only',true,'independent_reverification_required',true)
from public.profiles where role='admin';
