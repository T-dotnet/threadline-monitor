-- Phase 7.5D final independent assurance remediation.
-- This migration keeps all operation synthetic-only and does not resolve pending
-- clinical, legal or regulatory release decisions.

create table public.external_informants (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  informant_role text not null check (informant_role = 'teacher'),
  identity_hash text not null check (identity_hash ~ '^[a-f0-9]{64}$'),
  display_label text not null check (btrim(display_label) <> ''),
  status text not null default 'active' check (status in ('active','retired')),
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (patient_id, informant_role, identity_hash)
);
alter table public.external_informants enable row level security;
create policy external_informants_clinician_read on public.external_informants for select to authenticated using (
  private.is_patient_clinician(patient_id)
);
revoke all on public.external_informants from public, anon, authenticated;
grant select on public.external_informants to authenticated;

alter table public.collection_invitations
  add column external_informant_id uuid references public.external_informants(id) on delete restrict;
alter table public.measurement_sessions
  add column external_informant_id uuid references public.external_informants(id) on delete restrict;
alter table public.guardian_relationships
  add column source_invitation_id uuid references public.patient_invitations(id) on delete restrict;

create or replace function private.current_user_role() returns text language sql stable security definer set search_path='' as $$
  select role::text from public.profiles where id=auth.uid();
$$;
revoke all on function private.current_user_role() from public,anon;
grant execute on function private.current_user_role() to authenticated;

-- The Phase 1 email-link function is retained as a denied compatibility stub so
-- stale callers fail safely rather than creating an unverified relationship.
create or replace function public.link_family_to_patient(p_patient_id uuid,p_email text) returns uuid
language plpgsql security definer set search_path='' as $$
begin
  raise exception 'direct family linking is disabled; use a patient-scoped invitation, verified sign-in, consent and acceptance' using errcode='42501';
end; $$;
revoke all on function public.link_family_to_patient(uuid,text) from public,anon,authenticated;

create or replace function public.accept_patient_invitation(p_invitation_id uuid) returns void language plpgsql security definer set search_path='' as $$
declare invitation public.patient_invitations%rowtype; actor public.profiles%rowtype; actor_email text;
begin
  select * into invitation from public.patient_invitations where id=p_invitation_id for update;
  select * into actor from public.profiles where id=auth.uid();
  select lower(email) into actor_email from auth.users where id=auth.uid();
  if invitation.id is null or invitation.status<>'pending' then raise exception 'pending invitation not found'; end if;
  if invitation.expires_at<=now() then update public.patient_invitations set status='expired',updated_at=now() where id=p_invitation_id; raise exception 'invitation has expired'; end if;
  if not private.is_verified_identity() then raise exception 'verified email identity required' using errcode='42501'; end if;
  if actor_email is distinct from invitation.invited_email then raise exception 'invitation email does not match this account' using errcode='42501'; end if;
  if not private.has_current_policy_acceptances(auth.uid()) then raise exception 'current policy acceptance required' using errcode='42501'; end if;
  if invitation.relationship_role='guardian' then
    if actor.role<>'family' or actor.status<>'active' then raise exception 'active family account required' using errcode='42501'; end if;
    if private.latest_consent_decision(invitation.patient_id,auth.uid(),'care_team_access') is distinct from 'granted' then raise exception 'patient-scoped care relationship authorisation is required' using errcode='42501'; end if;
    insert into public.guardian_relationships(patient_id,guardian_id,authority,source_invitation_id)
    values(invitation.patient_id,auth.uid(),'guardian',invitation.id)
    on conflict(patient_id,guardian_id) do update set status='active',revoked_at=null,source_invitation_id=excluded.source_invitation_id;
  else
    if actor.role<>'clinician' or actor.status<>'approved' then raise exception 'approved clinician account required' using errcode='42501'; end if;
    insert into public.care_relationships(patient_id,clinician_id,care_role) values(invitation.patient_id,auth.uid(),'clinician') on conflict(patient_id,clinician_id) do update set status='active',revoked_at=null,care_role='clinician';
  end if;
  update public.patient_invitations set status='accepted',accepted_by=auth.uid(),accepted_at=now(),updated_at=now() where id=p_invitation_id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),invitation.patient_id,'patient_invitation_accepted',jsonb_build_object('invitation_id',p_invitation_id,'relationship_role',invitation.relationship_role,'verified_identity',true,'policy_acceptance_checked',true,'consent_checked',invitation.relationship_role='guardian'));
end; $$;

create or replace function public.record_consent_event(
  p_patient_id uuid,p_subject_user_id uuid,p_purpose text,p_decision text,p_authority_basis text,
  p_scope jsonb default '{}'::jsonb,p_policy_document_id uuid default null,p_related_invitation_id uuid default null,p_supersedes_id uuid default null
) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; snapshot jsonb:='{}'::jsonb; actor public.profiles%rowtype; subject_id uuid:=coalesce(p_subject_user_id,auth.uid()); latest_id uuid;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.id is null or not private.can_use_app() then raise exception 'active account access required' using errcode='42501'; end if;
  if actor.role='admin' then raise exception 'administrators cannot record consent for users' using errcode='42501'; end if;
  if subject_id is distinct from auth.uid() then raise exception 'only the subject can record this consent decision' using errcode='42501'; end if;
  if p_purpose not in ('account_terms','privacy_collection','family_record_creation','care_team_access','questionnaire_participation','questionnaire_sharing','optional_email','optional_sms','research_contact','data_export') then raise exception 'unsupported consent purpose'; end if;
  if p_decision not in ('granted','declined','withdrawn','not_required') then raise exception 'unsupported consent decision'; end if;
  if p_decision in ('granted','withdrawn') and btrim(coalesce(p_authority_basis,''))='' then raise exception 'authority basis is required'; end if;
  if p_patient_id is not null then
    if actor.role='family' then
      if not (
        exists(select 1 from public.guardian_relationships where patient_id=p_patient_id and guardian_id=auth.uid() and status='active')
        or (p_purpose='care_team_access' and p_related_invitation_id is not null and private.is_verified_identity() and exists(
          select 1 from public.patient_invitations i where i.id=p_related_invitation_id and i.patient_id=p_patient_id and i.status='pending' and i.expires_at>now() and i.invited_email=lower(coalesce(auth.jwt()->>'email',''))
        ))
      ) then raise exception 'active guardian or verified pending invitation authority required' using errcode='42501'; end if;
    elsif actor.role='clinician' then
      if not private.is_patient_clinician(p_patient_id) then raise exception 'clinician patient relationship required' using errcode='42501'; end if;
    else
      raise exception 'patient authority required' using errcode='42501';
    end if;
  end if;
  if p_related_invitation_id is not null and not exists(select 1 from public.patient_invitations where id=p_related_invitation_id and patient_id=p_patient_id) then raise exception 'related invitation does not match patient'; end if;
  select id into latest_id from public.consent_events where patient_id is not distinct from p_patient_id and subject_user_id=subject_id and purpose=p_purpose order by occurred_at desc,created_at desc limit 1;
  if latest_id is not null and p_supersedes_id is distinct from latest_id then raise exception 'the latest consent event must be superseded'; end if;
  if p_policy_document_id is not null then select jsonb_build_object('id',id,'policy_key',policy_key,'version',version,'status',status,'content_hash',content_hash,'content_snapshot',content_snapshot,'effective_from',effective_from) into snapshot from public.policy_documents where id=p_policy_document_id; end if;
  insert into public.consent_events(patient_id,actor_id,subject_user_id,purpose,decision,authority_basis,scope,policy_document_id,policy_snapshot,related_invitation_id,supersedes_id)
  values(p_patient_id,auth.uid(),subject_id,p_purpose,p_decision,btrim(coalesce(p_authority_basis,'')),coalesce(p_scope,'{}'::jsonb),p_policy_document_id,coalesce(snapshot,'{}'::jsonb),p_related_invitation_id,p_supersedes_id) returning id into result;
  if p_patient_id is not null and p_purpose='questionnaire_sharing' and p_decision in ('declined','withdrawn') then
    update public.collection_invitations set revoked_at=coalesce(revoked_at,now()) where patient_id=p_patient_id and recipient_role in ('teacher','child') and used_at is null and revoked_at is null;
    update public.measurement_requests set status='cancelled',cancelled_at=coalesce(cancelled_at,now()) where patient_id=p_patient_id and respondent in ('teacher','child') and status in ('draft','issued','pending','in_progress','overdue');
  end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'consent_event_recorded',jsonb_build_object('consent_event_id',result,'subject_user_id',subject_id,'purpose',p_purpose,'decision',p_decision,'supersedes_id',p_supersedes_id,'actor_role',actor.role,'future_operations_enforced',p_purpose in ('data_export','questionnaire_sharing')));
  return result;
end; $$;

create or replace function public.create_family_synthetic_patient_with_authority(p_given_name text,p_age smallint,p_authority_basis text) returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid; actor public.profiles%rowtype;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.role<>'family' or actor.status<>'active' or not private.has_current_policy_acceptances(auth.uid()) then raise exception 'active family access and current policy acceptance required' using errcode='42501'; end if;
  if btrim(p_given_name)='' or p_age not between 1 and 17 then raise exception 'invalid synthetic child input'; end if;
  if btrim(coalesce(p_authority_basis,''))='' then raise exception 'authority declaration is required'; end if;
  insert into public.patients(given_name,birth_year,tracking_mode,created_by) values(btrim(p_given_name),extract(year from current_date)::smallint-p_age,'family_independent',auth.uid()) returning id into result;
  insert into public.guardian_relationships(patient_id,guardian_id,authority) values(result,auth.uid(),'guardian');
  insert into public.consent_events(patient_id,actor_id,subject_user_id,purpose,decision,authority_basis,scope) values(result,auth.uid(),auth.uid(),'family_record_creation','granted',btrim(p_authority_basis),jsonb_build_object('synthetic_only',true,'tracking_mode','family_independent'));
  insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label) values(result,now(),'Independent synthetic record created','A family-managed synthetic monitoring record was created.','System record');
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),result,'family_synthetic_patient_created',jsonb_build_object('age',p_age,'tracking_mode','family_independent','authority_declaration_recorded',true,'policy_acceptance_checked',true));
  return result;
end; $$;

create or replace function public.create_family_synthetic_patient(p_given_name text,p_age smallint) returns uuid
language plpgsql security definer set search_path='' as $$
begin
  raise exception 'an explicit authority declaration is required; use create_family_synthetic_patient_with_authority' using errcode='42501';
end; $$;
revoke all on function public.create_family_synthetic_patient(text,smallint) from public,anon,authenticated;

create or replace function public.update_own_profile(
  p_display_name text,p_phone text,p_professional_title text default '',p_registration_authority text default '',
  p_registration_number text default '',p_practice_affiliation text default ''
) returns void language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; confirmed_review public.professional_verification_reviews%rowtype;
begin
  select * into actor from public.profiles where id=auth.uid() for update;
  if actor.id is null then raise exception 'authenticated profile required' using errcode='42501'; end if;
  if (actor.role='clinician' and actor.status not in ('pending','approved')) or (actor.role in ('family','admin') and actor.status<>'active') then raise exception 'active account access required' using errcode='42501'; end if;
  if not private.has_current_policy_acceptances(auth.uid()) then raise exception 'current policy acceptance required' using errcode='42501'; end if;
  if btrim(p_display_name)='' then raise exception 'display name is required'; end if;
  if actor.role='clinician' then
    select * into confirmed_review from public.professional_verification_reviews where clinician_id=auth.uid() and status='confirmed' order by created_at desc limit 1;
    if confirmed_review.id is not null and (btrim(coalesce(p_registration_authority,''))<>confirmed_review.checked_registration_authority or btrim(coalesce(p_registration_number,''))<>confirmed_review.checked_registration_number) then raise exception 'registration details cannot change while a confirmed verification snapshot is current; administrative re-verification is required' using errcode='42501'; end if;
  end if;
  update public.profiles set display_name=btrim(p_display_name),phone=btrim(coalesce(p_phone,'')),professional_title=case when role='clinician' then btrim(coalesce(p_professional_title,'')) else professional_title end,registration_authority=case when role='clinician' then btrim(coalesce(p_registration_authority,'')) else registration_authority end,registration_number=case when role='clinician' then btrim(coalesce(p_registration_number,'')) else registration_number end,practice_affiliation=case when role='clinician' then btrim(coalesce(p_practice_affiliation,'')) else practice_affiliation end,updated_at=now() where id=auth.uid();
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'profile_updated',jsonb_build_object('role',actor.role,'professional_verification_snapshot_preserved',confirmed_review.id is not null));
end; $$;

drop policy if exists measurement_read on public.measurement_imports;
create policy measurement_read on public.measurement_imports for select to authenticated using (
  private.is_patient_clinician(patient_id) or (respondent<>'teacher' and private.can_access_patient(patient_id))
);
drop policy if exists requests_read on public.measurement_requests;
create policy requests_read on public.measurement_requests for select to authenticated using (
  private.is_patient_clinician(patient_id) or (respondent<>'teacher' and private.can_access_patient(patient_id))
);
drop policy if exists reminder_deliveries_read on public.reminder_deliveries;
create policy reminder_deliveries_read on public.reminder_deliveries for select to authenticated using (
  private.is_patient_clinician(patient_id) or (recipient_role<>'teacher' and private.can_access_patient(patient_id))
);
drop policy if exists tolerability_observations_read on public.tolerability_observations;
create policy tolerability_observations_read on public.tolerability_observations for select to authenticated using (
  private.is_patient_clinician(patient_id) or (informant<>'teacher' and private.can_access_patient(patient_id))
);
drop policy if exists strength_reflections_read on public.strength_reflections;
create policy strength_reflections_read on public.strength_reflections for select to authenticated using (
  private.is_patient_clinician(patient_id) or (informant<>'teacher' and private.can_access_patient(patient_id))
);
drop policy if exists everyday_observations_read on public.everyday_observations;
create policy everyday_observations_read on public.everyday_observations for select to authenticated using (
  private.is_patient_clinician(patient_id) or (informant<>'teacher' and private.can_access_patient(patient_id))
);

alter table public.timeline_events add column visibility text not null default 'care_team' check (visibility in ('care_team','clinician_only'));
update public.timeline_events set visibility='clinician_only' where source_label='Scoped invitation' or lower(detail) like '%teacher%';
drop policy if exists timeline_read on public.timeline_events;
create policy timeline_read on public.timeline_events for select to authenticated using (
  private.is_patient_clinician(patient_id) or (visibility='care_team' and private.can_access_patient(patient_id))
);
drop policy if exists audit_read on public.audit_events;
create policy audit_read on public.audit_events for select to authenticated using (
  actor_id=auth.uid() or private.is_admin() or (
    patient_id is not null and private.can_access_patient(patient_id) and private.current_user_role()<>'family'
  ) or (
    patient_id is not null and private.can_access_patient(patient_id) and private.current_user_role()='family'
    and coalesce(detail->>'recipient_role','')<>'teacher'
    and action not in ('collection_invitation_created','invited_measurement_started','invited_measurement_submitted','teacher_participation_recorded')
  )
);

drop policy if exists review_instances_read on public.review_instances;
create policy review_instances_read on public.review_instances for select to authenticated using (private.is_patient_clinician(patient_id));
drop policy if exists care_plan_versions_read on public.care_plan_versions;
create policy care_plan_versions_read on public.care_plan_versions for select to authenticated using (private.is_patient_clinician(patient_id));

create function public.create_collection_invitation(
  p_request_id uuid,p_expires_at timestamptz,p_informant_email text,p_informant_label text
) returns text language plpgsql security definer set search_path='' as $$
declare request_row public.measurement_requests%rowtype; token text; result uuid; informant_id uuid; normal_identity text:=lower(btrim(p_informant_email)); identity_digest text;
begin
  select * into request_row from public.measurement_requests where id=p_request_id for update;
  if request_row.id is null or not private.can_manage_care_team(request_row.patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if request_row.respondent<>'teacher' then raise exception 'persistent external identity is required for teacher collection'; end if;
  if position('@' in normal_identity)<=1 or btrim(coalesce(p_informant_label,''))='' then raise exception 'teacher email and display label are required'; end if;
  if private.patient_has_guardian_authorisation(request_row.patient_id,'questionnaire_sharing') is not true then raise exception 'current guardian questionnaire sharing authorisation is required' using errcode='42501'; end if;
  if request_row.status not in ('issued','pending','in_progress','overdue') then raise exception 'request is not open for invitation'; end if;
  if p_expires_at<=now() or p_expires_at>now()+interval '30 days' then raise exception 'invitation expiry must be within 30 days'; end if;
  if exists(select 1 from public.collection_invitations where request_id=p_request_id and revoked_at is null and used_at is null) then raise exception 'an active invitation already exists'; end if;
  identity_digest:=encode(extensions.digest(convert_to(request_row.patient_id::text||':teacher:'||normal_identity,'UTF8'),'sha256'),'hex');
  insert into public.external_informants(patient_id,informant_role,identity_hash,display_label,created_by)
  values(request_row.patient_id,'teacher',identity_digest,btrim(p_informant_label),auth.uid())
  on conflict(patient_id,informant_role,identity_hash) do update set display_label=excluded.display_label,status='active',updated_at=now()
  returning id into informant_id;
  token:=encode(extensions.gen_random_bytes(32),'hex');
  insert into public.collection_invitations(request_id,patient_id,recipient_role,token_hash,token_hint,expires_at,created_by,external_informant_id)
  values(p_request_id,request_row.patient_id,'teacher',encode(extensions.digest(token,'sha256'),'hex'),left(token,8),p_expires_at,auth.uid(),informant_id) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),request_row.patient_id,'collection_invitation_created',jsonb_build_object('invitation_id',result,'request_id',p_request_id,'recipient_role','teacher','external_informant_id',informant_id,'expires_at',p_expires_at,'sharing_authorisation_checked',true));
  return token;
end; $$;

create or replace function public.create_collection_invitation(p_request_id uuid,p_expires_at timestamptz) returns text
language plpgsql security definer set search_path='' as $$
begin
  raise exception 'teacher identity is required; use the scoped teacher invitation function' using errcode='42501';
end; $$;

create or replace function public.start_invited_measurement_session(p_token text,p_assistance jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; request_row public.measurement_requests%rowtype; definition_row public.instrument_definitions%rowtype; informant_row public.external_informants%rowtype; result uuid; notice_hash text;
begin
  invitation_row:=private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at<=now() then raise exception 'invitation is invalid or unavailable' using errcode='42501'; end if;
  if p_assistance is null or jsonb_typeof(p_assistance)<>'object' then raise exception 'participation context must be an object'; end if;
  if invitation_row.recipient_role='teacher' then
    if coalesce((p_assistance->>'participationNoticeAcknowledged')::boolean,false) is not true or p_assistance->>'participationNoticeVersion' is distinct from 'teacher-participation-v1' then raise exception 'current teacher participation notice acknowledgement is required' using errcode='42501'; end if;
    if invitation_row.external_informant_id is null then raise exception 'persistent teacher identity is required' using errcode='42501'; end if;
    select * into informant_row from public.external_informants where id=invitation_row.external_informant_id and patient_id=invitation_row.patient_id and status='active';
    if informant_row.id is null then raise exception 'active scoped teacher identity is required' using errcode='42501'; end if;
    notice_hash:=encode(extensions.digest(convert_to('Voluntary synthetic questionnaire. Raw teacher responses are available only to authorised clinicians by default. Monitor is not continuously monitored.','UTF8'),'sha256'),'hex');
  end if;
  if invitation_row.recipient_role='child' then raise exception 'child collection is not enabled pending specialist approval' using errcode='42501'; end if;
  select * into request_row from public.measurement_requests where id=invitation_row.request_id for update;
  if private.patient_has_guardian_authorisation(request_row.patient_id,'questionnaire_sharing') is not true then raise exception 'questionnaire sharing authorisation is no longer current' using errcode='42501'; end if;
  if request_row.status not in ('issued','pending','in_progress','overdue') then raise exception 'request is not open'; end if;
  select id into result from public.measurement_sessions where invitation_id=invitation_row.id and status in ('draft','in_progress');
  if result is not null then return result; end if;
  select * into definition_row from public.instrument_definitions where id=request_row.instrument_definition_id and is_active;
  if definition_row.id is null or not ((definition_row.definition->'eligibleInformants')?invitation_row.recipient_role) then raise exception 'active eligible definition not found'; end if;
  insert into public.measurement_sessions(patient_id,request_id,instrument_key,instrument_version,definition_hash,definition_snapshot,informant,contributor_id,invitation_id,external_informant_id,contributor_label,assistance,context)
  values(request_row.patient_id,request_row.id,request_row.instrument_key,request_row.instrument_version,definition_row.content_hash,definition_row.definition,invitation_row.recipient_role,null,invitation_row.id,informant_row.id,informant_row.display_label,p_assistance,jsonb_build_object('source','scoped_invitation','purpose',request_row.request_kind,'externalInformantId',informant_row.id)) returning id into result;
  insert into public.teacher_participation_acceptances(invitation_id,session_id,notice_key,notice_version,notice_content_hash,acceptance_context) values(invitation_row.id,result,'teacher_participation',1,notice_hash,p_assistance);
  update public.measurement_requests set status='in_progress' where id=request_row.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(null,request_row.patient_id,'invited_measurement_started',jsonb_build_object('invitation_id',invitation_row.id,'session_id',result,'recipient_role',invitation_row.recipient_role,'external_informant_id',informant_row.id,'notice_version','teacher-participation-v1'));
  return result;
end; $$;

create or replace function public.create_patient_data_export(p_patient_id uuid) returns jsonb language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; payload jsonb; filtered_sessions jsonb; filtered_results jsonb; filtered_imports jsonb; manifest_value jsonb; checksum_value text; export_id uuid;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.id is null or not private.can_access_patient(p_patient_id) then raise exception 'patient export access denied' using errcode='42501'; end if;
  if actor.role='family' and private.latest_consent_decision(p_patient_id,auth.uid(),'data_export') is distinct from 'granted' then raise exception 'current requester structured export authorisation is required' using errcode='42501'; end if;
  if actor.role='clinician' and private.patient_has_guardian_authorisation(p_patient_id,'data_export') is not true then raise exception 'current guardian structured export authorisation is required' using errcode='42501'; end if;
  payload:=private.create_patient_data_export(p_patient_id);
  if actor.role='family' then
    select coalesce(jsonb_agg(item),'[]'::jsonb) into filtered_sessions from jsonb_array_elements(payload->'measurementSessions') item where item->>'informant'<>'teacher';
    select coalesce(jsonb_agg(item),'[]'::jsonb) into filtered_results from jsonb_array_elements(payload->'measurementResults') item where item->>'informant'<>'teacher';
    select coalesce(jsonb_agg(item),'[]'::jsonb) into filtered_imports from jsonb_array_elements(payload->'measurementImports') item where item->>'respondent'<>'teacher';
    payload:=jsonb_set(jsonb_set(jsonb_set(payload,'{measurementSessions}',filtered_sessions),'{measurementResults}',filtered_results),'{measurementImports}',filtered_imports);
    payload:=payload||jsonb_build_object('restrictedInformation',jsonb_build_object('teacherResponsesIncluded',false,'teacherImportsIncluded',false,'reason','Raw teacher contributions are restricted to authorised clinicians by default'));
  end if;
  manifest_value:=coalesce(payload->'manifest','{}'::jsonb)||jsonb_build_object('measurementSessions',jsonb_array_length(payload->'measurementSessions'),'measurementResults',jsonb_array_length(payload->'measurementResults'),'measurementImports',jsonb_array_length(payload->'measurementImports'));
  payload:=jsonb_set(payload,'{manifest}',manifest_value);
  export_id:=(payload->>'exportId')::uuid;
  checksum_value:=encode(extensions.digest(convert_to((payload-'exportId'-'checksum')::text,'UTF8'),'sha256'),'hex');
  update public.data_export_records record set manifest=manifest_value,checksum=checksum_value where record.id=export_id and record.requested_by=auth.uid();
  payload:=payload||jsonb_build_object('checksum',checksum_value);
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'patient_data_export_authority_enforced',jsonb_build_object('requester_role',actor.role,'requester_authorisation_checked',actor.role='family','guardian_authorisation_checked',actor.role='clinician','teacher_responses_included',actor.role='clinician'));
  return payload;
end; $$;

-- Exact approved PDF artifacts are bound to approval in the same transaction.
-- Historical approvals remain untouched and are never regenerated silently.
create table public.review_report_artifacts (
  report_id uuid primary key references public.review_reports(id) on delete restrict,
  pdf_base64 text not null check (octet_length(pdf_base64) between 16 and 7000000),
  pdf_sha256 text not null check (pdf_sha256 ~ '^[a-f0-9]{64}$'),
  byte_length integer not null check (byte_length between 8 and 5000000),
  renderer_version text not null,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now()
);
alter table public.review_report_artifacts enable row level security;
create policy review_report_artifacts_read on public.review_report_artifacts for select to authenticated using (
  exists(select 1 from public.review_reports report where report.id=report_id and private.can_access_patient(report.patient_id))
);
create trigger review_report_artifacts_immutable before update or delete on public.review_report_artifacts for each row execute function private.prevent_governance_history_change();
revoke all on public.review_report_artifacts from public,anon,authenticated;
grant select on public.review_report_artifacts to authenticated;

create or replace function public.approve_review_report(p_report_id uuid,p_next_review_date date default null) returns void
language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; review public.review_instances%rowtype; remaining integer; approver public.profiles%rowtype; approved_time timestamptz:=now(); first_review_approval boolean;
begin
  select * into report from public.review_reports where id=p_report_id;
  if report.id is null then raise exception 'report not found' using errcode='P0002'; end if;
  select * into review from public.review_instances where id=report.review_id;
  select * into approver from public.profiles where id=auth.uid();
  perform private.require_patient_writer(report.patient_id,false);
  if review.reviewer_id<>auth.uid() or report.status<>'draft' then raise exception 'draft report approval required' using errcode='42501'; end if;
  update public.review_reports set status='approved',approved_by=auth.uid(),approved_at=approved_time,updated_at=approved_time where id=report.id;
  insert into public.review_report_approval_snapshots(report_id,approver_id,approver_name,approved_at,renderer_version,content_sha256,source_snapshot_sha256)
  values(report.id,auth.uid(),approver.display_name,approved_time,'phase75d-v1',encode(extensions.digest(convert_to(report.content::text,'UTF8'),'sha256'),'hex'),encode(extensions.digest(convert_to(report.source_snapshot::text,'UTF8'),'sha256'),'hex'));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'review_report_approved',jsonb_build_object('report_id',report.id,'review_id',review.id,'audience',report.audience,'version',report.version,'approver_id',auth.uid(),'approved_at',approved_time,'renderer_version','phase75d-v1','amendment',report.supersedes_id is not null));
  select count(*) into remaining from public.review_reports where review_id=review.id and status='draft';
  if remaining=0 then
    select not exists(select 1 from public.clinical_reviews where source_kind='clinical_review_workflow' and source_record_key=review.id::text) into first_review_approval;
    update public.care_plan_versions set status='approved',approved_by=auth.uid(),approved_at=approved_time where review_id=review.id and status='draft';
    update public.review_instances set status='approved',approved_at=approved_time,updated_at=approved_time where id=review.id;
    if p_next_review_date is not null then update public.patients set next_review_date=p_next_review_date where id=review.patient_id; end if;
    if first_review_approval then
      insert into public.clinical_reviews(patient_id,reviewed_on,summary,contributor_id,source_kind,source_record_key,source_snapshot) values(review.patient_id,current_date,'Phase 5 structured clinical review approved.',auth.uid(),'clinical_review_workflow',review.id::text,jsonb_build_object('reviewId',review.id,'reviewType',review.review_type,'approvedAt',approved_time));
      insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label) values(review.patient_id,approved_time,'Clinical review approved','The clinician approved the review, care plan and audience-specific reports.','Threadline Monitor review workflow');
      update public.patient_actions set status='complete',completed_at=approved_time where patient_id=review.patient_id and audience='clinician' and status='open';
      if p_next_review_date is not null then insert into public.patient_actions(patient_id,title,detail,due_date,audience) values(review.patient_id,'Prepare the next review','Review measurement completeness and relevant changes before the appointment.',p_next_review_date,'clinician'); end if;
    end if;
    insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),review.patient_id,case when first_review_approval then 'clinical_review_approved' else 'clinical_review_amendment_approved' end,jsonb_build_object('review_id',review.id,'approved_at',approved_time,'report_id',report.id));
  end if;
end; $$;

create function private.store_approved_report_artifact(p_report_id uuid,p_pdf_base64 text,p_renderer_version text) returns text
language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; approval public.review_report_approval_snapshots%rowtype; decoded bytea; digest text;
begin
  select * into report from public.review_reports where id=p_report_id;
  select * into approval from public.review_report_approval_snapshots where report_id=p_report_id;
  if report.id is null or report.status<>'approved' or report.approved_by<>auth.uid() then raise exception 'approved report and approving clinician required' using errcode='42501'; end if;
  if approval.renderer_version is distinct from p_renderer_version or p_renderer_version<>'phase75d-v1' then raise exception 'approved renderer version does not match artifact'; end if;
  begin decoded:=decode(p_pdf_base64,'base64'); exception when others then raise exception 'invalid PDF artifact encoding'; end;
  if octet_length(decoded) not between 8 and 5000000 or substring(decoded from 1 for 5)<>convert_to('%PDF-','UTF8') or position(convert_to('%%EOF','UTF8') in decoded)=0 then raise exception 'valid PDF artifact required'; end if;
  digest:=encode(extensions.digest(decoded,'sha256'),'hex');
  insert into public.review_report_artifacts(report_id,pdf_base64,pdf_sha256,byte_length,renderer_version,created_by)
  values(p_report_id,p_pdf_base64,digest,octet_length(decoded),p_renderer_version,auth.uid());
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'approved_report_artifact_bound',jsonb_build_object('report_id',p_report_id,'renderer_version',p_renderer_version,'pdf_sha256',digest,'byte_length',octet_length(decoded)));
  return digest;
end; $$;

create function public.approve_review_report_with_artifact(p_report_id uuid,p_next_review_date date,p_pdf_base64 text,p_renderer_version text) returns text
language plpgsql security definer set search_path='' as $$
declare digest text;
begin
  perform public.approve_review_report(p_report_id,p_next_review_date);
  digest:=private.store_approved_report_artifact(p_report_id,p_pdf_base64,p_renderer_version);
  return digest;
end; $$;

create function public.approve_review_bundle_with_artifacts(p_review_id uuid,p_approve_family boolean,p_next_review_date date,p_clinician_pdf_base64 text,p_family_pdf_base64 text,p_renderer_version text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare clinician_id uuid; family_id uuid; clinician_sha text; family_sha text;
begin
  select id into clinician_id from public.review_reports where review_id=p_review_id and audience='clinician' and status='draft' order by version desc limit 1;
  select id into family_id from public.review_reports where review_id=p_review_id and audience='family' and status='draft' order by version desc limit 1;
  if clinician_id is null then raise exception 'draft clinical report required'; end if;
  clinician_sha:=public.approve_review_report_with_artifact(clinician_id,p_next_review_date,p_clinician_pdf_base64,p_renderer_version);
  if p_approve_family then
    if family_id is null or coalesce(p_family_pdf_base64,'')='' then raise exception 'draft family summary artifact required'; end if;
    family_sha:=public.approve_review_report_with_artifact(family_id,p_next_review_date,p_family_pdf_base64,p_renderer_version);
  end if;
  insert into public.audit_events(actor_id,patient_id,action,detail)
    select auth.uid(),patient_id,'review_bundle_approval_completed',jsonb_build_object('review_id',p_review_id,'clinical_report_id',clinician_id,'clinical_pdf_sha256',clinician_sha,'family_report_id',case when p_approve_family then family_id else null end,'family_pdf_sha256',family_sha,'family_deferred',not p_approve_family,'renderer_version',p_renderer_version)
    from public.review_instances where id=p_review_id;
  return jsonb_build_object('clinicalReportId',clinician_id,'familyReportId',case when p_approve_family then family_id else null end,'familyDeferred',not p_approve_family);
end; $$;

create function public.get_approved_report_artifact(p_report_id uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; artifact public.review_report_artifacts%rowtype; approval public.review_report_approval_snapshots%rowtype;
begin
  select * into report from public.review_reports where id=p_report_id;
  if report.id is null or report.status<>'approved' or not private.can_access_patient(report.patient_id) then raise exception 'approved report access required' using errcode='42501'; end if;
  select * into artifact from public.review_report_artifacts where report_id=p_report_id;
  select * into approval from public.review_report_approval_snapshots where report_id=p_report_id;
  return jsonb_build_object('available',artifact.report_id is not null,'pdfBase64',artifact.pdf_base64,'pdfSha256',artifact.pdf_sha256,'byteLength',artifact.byte_length,'rendererVersion',approval.renderer_version,'boundAt',artifact.created_at);
end; $$;

create or replace function public.approve_review_bundle(p_review_id uuid,p_approve_family boolean,p_next_review_date date default null) returns jsonb
language plpgsql security definer set search_path='' as $$ begin raise exception 'approved PDF artifacts are required; use approve_review_bundle_with_artifacts' using errcode='42501'; end; $$;

create or replace function public.share_family_review_report(p_report_id uuid,p_notify boolean default true)
returns jsonb language plpgsql security definer set search_path='' as $$
declare report_row public.review_reports%rowtype; notification_id uuid; delivery_id uuid;
begin
  select * into report_row from public.review_reports where id=p_report_id;
  if report_row.id is null or report_row.audience<>'family' or report_row.status<>'approved' then raise exception 'approved family report required'; end if;
  if not private.can_manage_care_team(report_row.patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if not exists(select 1 from public.review_report_artifacts where report_id=p_report_id) then raise exception 'immutable approved PDF artifact required before sharing'; end if;
  update public.review_reports set sharing_status='shared',shared_at=now(),shared_by=auth.uid(),updated_at=now() where id=p_report_id;
  insert into public.report_delivery_records(report_id,patient_id,intended_recipient,recipient_organisation,patient_matching_snapshot,status,idempotency_key,delivery_timestamp,created_by)
  values(p_report_id,report_row.patient_id,'Linked family account','Threadline Monitor','{}'::jsonb,'synthetic_sent','family-share:'||p_report_id::text,now(),auth.uid())
  on conflict(idempotency_key) do update set status=excluded.status returning id into delivery_id;
  if p_notify then notification_id:=public.queue_report_availability_notification(p_report_id); end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report_row.patient_id,'family_report_explicitly_shared',jsonb_build_object('report_id',p_report_id,'delivery_id',delivery_id,'notification_event_id',notification_id,'notify',p_notify,'approved_artifact_bound',true));
  return jsonb_build_object('deliveryId',delivery_id,'notificationEventId',notification_id);
end; $$;

-- Client roles use security-definer RPCs for mutations. Remove Supabase default
-- DML grants so RLS cannot accidentally become an alternate write API.
do $$ declare relation record; begin
  for relation in select schemaname,tablename from pg_tables where schemaname='public' loop
    execute format('revoke insert, update, delete, truncate, references, trigger on table %I.%I from anon, authenticated',relation.schemaname,relation.tablename);
  end loop;
end $$;

revoke all on function public.correct_duplicate_measurement_result(uuid,uuid,text),public.create_report_amendment(uuid),public.generate_review_outputs(uuid,date,jsonb,jsonb,jsonb),public.handle_new_user(),public.record_synthetic_report_delivery(uuid,text,text,text,text),public.save_review_section(uuid,text,public.review_section_status,jsonb,jsonb,text),public.start_clinical_review(uuid,public.review_kind,date) from public,anon;
revoke all on function public.create_collection_invitation(uuid,timestamptz),public.create_collection_invitation(uuid,timestamptz,text,text),public.accept_patient_invitation(uuid),public.record_consent_event(uuid,uuid,text,text,text,jsonb,uuid,uuid,uuid),public.create_family_synthetic_patient_with_authority(text,smallint,text),public.update_own_profile(text,text,text,text,text,text),public.create_patient_data_export(uuid) from public,anon;
grant execute on function public.create_collection_invitation(uuid,timestamptz,text,text),public.accept_patient_invitation(uuid),public.record_consent_event(uuid,uuid,text,text,text,jsonb,uuid,uuid,uuid),public.create_family_synthetic_patient_with_authority(text,smallint,text),public.update_own_profile(text,text,text,text,text,text),public.create_patient_data_export(uuid) to authenticated;
revoke all on function public.start_invited_measurement_session(text,jsonb) from public;
grant execute on function public.start_invited_measurement_session(text,jsonb) to anon,authenticated;
revoke all on function public.approve_review_report(uuid,date),public.approve_review_bundle(uuid,boolean,date),public.approve_review_report_with_artifact(uuid,date,text,text),public.approve_review_bundle_with_artifacts(uuid,boolean,date,text,text,text),public.get_approved_report_artifact(uuid),public.share_family_review_report(uuid,boolean) from public,anon,authenticated;
grant execute on function public.approve_review_report_with_artifact(uuid,date,text,text),public.approve_review_bundle_with_artifacts(uuid,boolean,date,text,text,text),public.get_approved_report_artifact(uuid),public.share_family_review_report(uuid,boolean) to authenticated;

insert into public.audit_events(actor_id,action,detail)
select id,'phase75d_assurance_boundary_applied',jsonb_build_object('synthetic_only',true,'direct_family_link_disabled',true,'teacher_identity_scoped',true,'client_dml_revoked',true)
from public.profiles where role='admin';
