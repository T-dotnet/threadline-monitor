alter table public.profiles
  add column given_name text not null default '',
  add column family_name text not null default '',
  add column phone text not null default '',
  add column professional_title text not null default '',
  add column registration_authority text not null default '',
  add column registration_number text not null default '',
  add column practice_affiliation text not null default '',
  add column professional_details_submitted_at timestamptz,
  add column onboarding_completed_at timestamptz;

create table public.patient_invitations (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  invited_email text not null check (invited_email = lower(btrim(invited_email)) and position('@' in invited_email) > 1),
  invited_display_name text not null default '',
  relationship_role text not null check (relationship_role in ('guardian','clinician')),
  status text not null default 'pending' check (status in ('pending','accepted','cancelled','expired')),
  expires_at timestamptz not null,
  created_by uuid not null references public.profiles(id) on delete restrict,
  accepted_by uuid references public.profiles(id) on delete restrict,
  accepted_at timestamptz,
  cancelled_at timestamptz,
  cancellation_reason text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((status = 'accepted') = (accepted_at is not null)),
  check ((status = 'cancelled') = (cancelled_at is not null))
);
create unique index patient_invitations_one_pending
  on public.patient_invitations(patient_id, invited_email, relationship_role)
  where status = 'pending';

create table public.account_closure_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete restrict,
  status text not null default 'pending' check (status in ('pending','cancelled','completed','declined')),
  reason text not null default '',
  requested_at timestamptz not null default now(),
  resolved_at timestamptz,
  resolved_by uuid references public.profiles(id) on delete restrict,
  resolution_note text not null default ''
);
create unique index account_closure_one_pending on public.account_closure_requests(user_id) where status = 'pending';

create table public.policy_documents (
  id uuid primary key default gen_random_uuid(),
  policy_key text not null,
  version integer not null check (version > 0),
  title text not null,
  status text not null check (status in ('draft_placeholder','approved','retired')),
  content_hash text,
  effective_from timestamptz,
  created_at timestamptz not null default now(),
  unique (policy_key, version),
  check (status <> 'approved' or (content_hash ~ '^[a-f0-9]{64}$' and effective_from is not null))
);
create table public.policy_acceptances (
  id uuid primary key default gen_random_uuid(),
  policy_document_id uuid not null references public.policy_documents(id) on delete restrict,
  user_id uuid not null references public.profiles(id) on delete restrict,
  accepted_at timestamptz not null default now(),
  acceptance_context jsonb not null default '{}'::jsonb check (jsonb_typeof(acceptance_context) = 'object'),
  unique (policy_document_id, user_id)
);

insert into public.policy_documents(policy_key,version,title,status) values
  ('terms_of_use',1,'Terms of use placeholder','draft_placeholder'),
  ('privacy_notice',1,'Privacy notice placeholder','draft_placeholder');

alter table public.patient_invitations enable row level security;
alter table public.account_closure_requests enable row level security;
alter table public.policy_documents enable row level security;
alter table public.policy_acceptances enable row level security;

create policy patient_invitations_scoped_read on public.patient_invitations for select to authenticated using (
  created_by = auth.uid() or private.can_manage_care_team(patient_id) or private.is_admin()
  or (invited_email = lower(coalesce(auth.jwt()->>'email','')) and status = 'pending')
);
create policy account_closure_scoped_read on public.account_closure_requests for select to authenticated using (user_id = auth.uid() or private.is_admin());
create policy policy_documents_read on public.policy_documents for select to authenticated using (true);
create policy policy_acceptances_scoped_read on public.policy_acceptances for select to authenticated using (user_id = auth.uid() or private.is_admin());

revoke all on public.patient_invitations, public.account_closure_requests, public.policy_documents, public.policy_acceptances from public, anon;
grant select on public.patient_invitations, public.account_closure_requests, public.policy_documents, public.policy_acceptances to authenticated;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy) values
  ('care_team_invitation','email',1,'Care team invitation','Invite an authorised clinician','You have been invited to a Threadline care team','You have been invited to join a synthetic patient care team in Threadline Monitor. Sign in with the invited email address to review and accept the invitation. No clinical details are included.\n\n{{action_url}}','<h1>Care team invitation</h1><p>Sign in with the invited email address to review and accept this invitation.</p><p><a href="{{action_url}}">Review invitation</a></p><p>No clinical details are included.</p>',true,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('account_closure_requested','email',1,'Account closure requested','Confirm an account closure request','Your Threadline account closure request','A request to close your Threadline Monitor account has been recorded. Access remains unchanged while the request is reviewed. Sign in directly or contact Threadline support if you did not request this.','<h1>Account closure requested</h1><p>Your request has been recorded. Access remains unchanged while it is reviewed.</p><p>Contact Threadline support if you did not request this.</p>',true,'{"clinical_content":false,"single_action":false}'::jsonb)
on conflict (template_key,channel,version) do nothing;

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path = '' as $$
declare requested text := coalesce(new.raw_user_meta_data->>'account_type', 'family');
  submitted timestamptz;
begin
  if requested not in ('family','clinician') then requested := 'family'; end if;
  if requested = 'clinician'
    and btrim(coalesce(new.raw_user_meta_data->>'professional_title','')) <> ''
    and btrim(coalesce(new.raw_user_meta_data->>'registration_authority','')) <> ''
    and btrim(coalesce(new.raw_user_meta_data->>'registration_number','')) <> '' then submitted := now(); end if;
  insert into public.profiles(id,display_name,role,status,given_name,family_name,phone,professional_title,registration_authority,registration_number,practice_affiliation,professional_details_submitted_at,onboarding_completed_at)
  values(new.id,coalesce(nullif(btrim(new.raw_user_meta_data->>'display_name'),''),'Monitor user'),requested::public.user_role,
    case when requested='clinician' then 'pending'::public.account_status else 'active'::public.account_status end,
    btrim(coalesce(new.raw_user_meta_data->>'given_name','')),btrim(coalesce(new.raw_user_meta_data->>'family_name','')),
    btrim(coalesce(new.raw_user_meta_data->>'phone','')),btrim(coalesce(new.raw_user_meta_data->>'professional_title','')),
    btrim(coalesce(new.raw_user_meta_data->>'registration_authority','')),btrim(coalesce(new.raw_user_meta_data->>'registration_number','')),
    btrim(coalesce(new.raw_user_meta_data->>'practice_affiliation','')),submitted,
    case when requested='family' then now() else null end);
  insert into public.audit_events(actor_id,action,detail) values(new.id,'account_registered',jsonb_build_object('role',requested,'professional_details_submitted',submitted is not null));
  return new;
end; $$;

create function public.update_own_profile(
  p_display_name text, p_phone text, p_professional_title text default '', p_registration_authority text default '',
  p_registration_number text default '', p_practice_affiliation text default ''
) returns void language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype;
begin
  select * into actor from public.profiles where id=auth.uid() for update;
  if actor.id is null then raise exception 'authenticated profile required' using errcode='42501'; end if;
  if btrim(p_display_name)='' then raise exception 'display name is required'; end if;
  update public.profiles set display_name=btrim(p_display_name),phone=btrim(coalesce(p_phone,'')),
    professional_title=case when role='clinician' then btrim(coalesce(p_professional_title,'')) else professional_title end,
    registration_authority=case when role='clinician' then btrim(coalesce(p_registration_authority,'')) else registration_authority end,
    registration_number=case when role='clinician' then btrim(coalesce(p_registration_number,'')) else registration_number end,
    practice_affiliation=case when role='clinician' then btrim(coalesce(p_practice_affiliation,'')) else practice_affiliation end,
    updated_at=now() where id=auth.uid();
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'profile_updated',jsonb_build_object('role',actor.role));
end; $$;

create function public.submit_clinician_access_request() returns void language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; event_id uuid;
begin
  select * into actor from public.profiles where id=auth.uid() for update;
  if actor.role <> 'clinician' then raise exception 'clinician account required' using errcode='42501'; end if;
  if actor.status='suspended' then raise exception 'suspended accounts cannot submit access requests' using errcode='42501'; end if;
  if btrim(actor.professional_title)='' or btrim(actor.registration_authority)='' or btrim(actor.registration_number)='' then raise exception 'professional title, registration authority and registration number are required'; end if;
  update public.profiles set status='pending',professional_details_submitted_at=now(),onboarding_completed_at=now(),status_reason='Awaiting administrative review',updated_at=now() where id=auth.uid();
  event_id := private.queue_communication('clinician_access_request','email','account',auth.uid()::text,null,auth.uid(),'clinician',now(),'{}'::jsonb,auth.uid()::text||':clinician_access_request:'||extract(epoch from now())::bigint::text,false,auth.uid());
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'clinician_access_request_submitted',jsonb_build_object('communication_event_id',event_id,'professional_registration_verified',false));
end; $$;

create function public.create_family_synthetic_patient(p_given_name text,p_age smallint) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; actor public.profiles%rowtype;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.role <> 'family' or actor.status <> 'active' then raise exception 'active family access required' using errcode='42501'; end if;
  if btrim(p_given_name)='' or p_age not between 1 and 17 then raise exception 'invalid synthetic child input'; end if;
  insert into public.patients(given_name,birth_year,tracking_mode,created_by)
    values(btrim(p_given_name),extract(year from current_date)::smallint-p_age,'family_independent',auth.uid()) returning id into result;
  insert into public.guardian_relationships(patient_id,guardian_id,authority) values(result,auth.uid(),'guardian');
  insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label) values(result,now(),'Independent synthetic record created','A family-managed synthetic monitoring record was created.','System record');
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),result,'family_synthetic_patient_created',jsonb_build_object('age',p_age,'tracking_mode','family_independent'));
  return result;
end; $$;

create function public.create_patient_invitation(p_patient_id uuid,p_email text,p_display_name text,p_relationship_role text,p_expires_at timestamptz) returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid; recipient_id uuid; event_id uuid; key text; normal_email text := lower(btrim(p_email));
begin
  if not private.can_manage_care_team(p_patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if p_relationship_role not in ('guardian','clinician') or position('@' in normal_email) <= 1 then raise exception 'valid invitation role and email required'; end if;
  if p_expires_at <= now()+interval '1 hour' or p_expires_at > now()+interval '30 days' then raise exception 'invitation expiry must be between one hour and 30 days'; end if;
  update public.patient_invitations set status='expired',updated_at=now() where patient_id=p_patient_id and invited_email=normal_email and relationship_role=p_relationship_role and status='pending' and expires_at<=now();
  select id into result from public.patient_invitations where patient_id=p_patient_id and invited_email=normal_email and relationship_role=p_relationship_role and status='pending';
  if result is null then
    insert into public.patient_invitations(patient_id,invited_email,invited_display_name,relationship_role,expires_at,created_by)
      values(p_patient_id,normal_email,btrim(coalesce(p_display_name,'')),p_relationship_role,p_expires_at,auth.uid()) returning id into result;
  else
    update public.patient_invitations set invited_display_name=btrim(coalesce(p_display_name,'')),expires_at=p_expires_at,updated_at=now() where id=result;
  end if;
  select u.id into recipient_id from auth.users u join public.profiles p on p.id=u.id where lower(u.email)=normal_email and ((p_relationship_role='guardian' and p.role='family') or (p_relationship_role='clinician' and p.role='clinician'));
  key := case when p_relationship_role='guardian' then 'family_invitation' else 'care_team_invitation' end;
  event_id := private.queue_communication(key,'email','patient_invitation',result::text,p_patient_id,recipient_id,p_relationship_role,now(),jsonb_build_object('action_url','/?patient-invitation='||result::text),result::text||':created:email',false,auth.uid());
  update public.communication_events set recipient_mask=private.mask_email(normal_email) where id=event_id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'patient_invitation_created',jsonb_build_object('invitation_id',result,'relationship_role',p_relationship_role,'expires_at',p_expires_at,'communication_event_id',event_id));
  return result;
end; $$;

create function public.accept_patient_invitation(p_invitation_id uuid) returns void language plpgsql security definer set search_path='' as $$
declare invitation public.patient_invitations%rowtype; actor public.profiles%rowtype; actor_email text;
begin
  select * into invitation from public.patient_invitations where id=p_invitation_id for update;
  select * into actor from public.profiles where id=auth.uid();
  select lower(email) into actor_email from auth.users where id=auth.uid();
  if invitation.id is null or invitation.status <> 'pending' then raise exception 'pending invitation not found'; end if;
  if invitation.expires_at<=now() then update public.patient_invitations set status='expired',updated_at=now() where id=p_invitation_id; raise exception 'invitation has expired'; end if;
  if actor_email<>invitation.invited_email then raise exception 'invitation email does not match this account' using errcode='42501'; end if;
  if invitation.relationship_role='guardian' then
    if actor.role<>'family' or actor.status<>'active' then raise exception 'active family account required' using errcode='42501'; end if;
    insert into public.guardian_relationships(patient_id,guardian_id,authority) values(invitation.patient_id,auth.uid(),'guardian')
      on conflict(patient_id,guardian_id) do update set status='active',revoked_at=null;
  else
    if actor.role<>'clinician' or actor.status<>'approved' then raise exception 'approved clinician account required' using errcode='42501'; end if;
    insert into public.care_relationships(patient_id,clinician_id,care_role) values(invitation.patient_id,auth.uid(),'clinician')
      on conflict(patient_id,clinician_id) do update set status='active',revoked_at=null,care_role='clinician';
  end if;
  update public.patient_invitations set status='accepted',accepted_by=auth.uid(),accepted_at=now(),updated_at=now() where id=p_invitation_id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),invitation.patient_id,'patient_invitation_accepted',jsonb_build_object('invitation_id',p_invitation_id,'relationship_role',invitation.relationship_role));
end; $$;

create function public.cancel_patient_invitation(p_invitation_id uuid,p_reason text) returns void language plpgsql security definer set search_path='' as $$
declare invitation public.patient_invitations%rowtype;
begin
  select * into invitation from public.patient_invitations where id=p_invitation_id for update;
  if invitation.id is null or not private.can_manage_care_team(invitation.patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if invitation.status<>'pending' then raise exception 'only pending invitations can be cancelled'; end if;
  update public.patient_invitations set status='cancelled',cancelled_at=now(),cancellation_reason=btrim(coalesce(p_reason,'')),updated_at=now() where id=p_invitation_id;
  update public.communication_events set status='cancelled',cancelled_at=now(),failure_reason='invitation_cancelled',updated_at=now() where workflow_type='patient_invitation' and workflow_reference=p_invitation_id::text and status='queued';
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),invitation.patient_id,'patient_invitation_cancelled',jsonb_build_object('invitation_id',p_invitation_id,'reason',p_reason));
end; $$;

create function public.revoke_patient_relationship(p_patient_id uuid,p_user_id uuid,p_reason text) returns void language plpgsql security definer set search_path='' as $$
declare affected integer := 0; event_id uuid;
begin
  if not private.can_manage_care_team(p_patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  update public.guardian_relationships set status='revoked',revoked_at=now() where patient_id=p_patient_id and guardian_id=p_user_id and status='active';
  get diagnostics affected = row_count;
  if affected=0 then
    update public.care_relationships set status='revoked',revoked_at=now() where patient_id=p_patient_id and clinician_id=p_user_id and care_role='clinician' and status='active';
    get diagnostics affected = row_count;
  end if;
  if affected=0 then raise exception 'revocable relationship not found'; end if;
  event_id := private.queue_communication('account_security_notice','email','relationship_revocation',p_patient_id::text,p_patient_id,p_user_id,'account_holder',now(),'{}'::jsonb,p_patient_id::text||':'||p_user_id::text||':revoked:'||extract(epoch from now())::bigint::text,false,auth.uid());
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'patient_relationship_revoked',jsonb_build_object('user_id',p_user_id,'reason',p_reason,'communication_event_id',event_id));
end; $$;

create function public.request_account_closure(p_reason text) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; event_id uuid;
begin
  if auth.uid() is null then raise exception 'authenticated account required' using errcode='42501'; end if;
  select id into result from public.account_closure_requests where user_id=auth.uid() and status='pending';
  if result is null then insert into public.account_closure_requests(user_id,reason) values(auth.uid(),btrim(coalesce(p_reason,''))) returning id into result; end if;
  event_id := private.queue_communication('account_closure_requested','email','account_closure',result::text,null,auth.uid(),'account_holder',now(),'{}'::jsonb,result::text||':requested:email',false,auth.uid());
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'account_closure_requested',jsonb_build_object('request_id',result,'communication_event_id',event_id));
  return result;
end; $$;

create function public.cancel_account_closure_request(p_request_id uuid) returns void language plpgsql security definer set search_path='' as $$
begin
  update public.account_closure_requests set status='cancelled',resolved_at=now(),resolved_by=auth.uid(),resolution_note='Cancelled by account holder' where id=p_request_id and user_id=auth.uid() and status='pending';
  if not found then raise exception 'pending closure request not found'; end if;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'account_closure_request_cancelled',jsonb_build_object('request_id',p_request_id));
end; $$;

create function public.accept_policy_version(p_policy_document_id uuid,p_context jsonb default '{}'::jsonb) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid;
begin
  if not exists(select 1 from public.policy_documents where id=p_policy_document_id and status='approved' and effective_from<=now()) then raise exception 'approved policy document required'; end if;
  insert into public.policy_acceptances(policy_document_id,user_id,acceptance_context) values(p_policy_document_id,auth.uid(),coalesce(p_context,'{}'::jsonb))
    on conflict(policy_document_id,user_id) do update set accepted_at=now(),acceptance_context=excluded.acceptance_context returning id into result;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'policy_version_accepted',jsonb_build_object('policy_document_id',p_policy_document_id));
  return result;
end; $$;

revoke all on function public.update_own_profile(text,text,text,text,text,text), public.submit_clinician_access_request(),
  public.create_family_synthetic_patient(text,smallint), public.create_patient_invitation(uuid,text,text,text,timestamptz),
  public.accept_patient_invitation(uuid), public.cancel_patient_invitation(uuid,text), public.revoke_patient_relationship(uuid,uuid,text),
  public.request_account_closure(text), public.cancel_account_closure_request(uuid), public.accept_policy_version(uuid,jsonb) from public,anon;
grant execute on function public.update_own_profile(text,text,text,text,text,text), public.submit_clinician_access_request(),
  public.create_family_synthetic_patient(text,smallint), public.create_patient_invitation(uuid,text,text,text,timestamptz),
  public.accept_patient_invitation(uuid), public.cancel_patient_invitation(uuid,text), public.revoke_patient_relationship(uuid,uuid,text),
  public.request_account_closure(text), public.cancel_account_closure_request(uuid), public.accept_policy_version(uuid,jsonb) to authenticated;

create function public.resolve_account_closure_request(p_request_id uuid,p_resolution text,p_note text default '') returns void
language plpgsql security definer set search_path='' as $$
declare item public.account_closure_requests%rowtype; event_id uuid;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_resolution not in ('completed','declined') then raise exception 'invalid closure resolution'; end if;
  select * into item from public.account_closure_requests where id=p_request_id and status='pending' for update;
  if item.id is null then raise exception 'pending closure request not found'; end if;
  update public.account_closure_requests set status=p_resolution,resolved_at=now(),resolved_by=auth.uid(),resolution_note=btrim(coalesce(p_note,'')) where id=p_request_id;
  if p_resolution='completed' then
    update public.profiles set status='suspended',status_reason='Account closure completed',reviewed_by=auth.uid(),reviewed_at=now(),updated_at=now() where id=item.user_id;
    update public.guardian_relationships set status='revoked',revoked_at=now() where guardian_id=item.user_id and status='active';
    update public.care_relationships set status='revoked',revoked_at=now() where clinician_id=item.user_id and status='active';
    update public.practice_memberships set status='revoked',revoked_at=now() where clinician_id=item.user_id and status='active';
    update public.notification_preferences set suspended=true,updated_at=now() where user_id=item.user_id;
  end if;
  event_id := private.queue_communication('account_security_notice','email','account_closure',item.id::text,null,item.user_id,'account_holder',now(),'{}'::jsonb,item.id::text||':'||p_resolution||':email',false,auth.uid());
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'account_closure_resolved',jsonb_build_object('request_id',item.id,'resolution',p_resolution,'subject_user_id',item.user_id,'communication_event_id',event_id));
end; $$;
revoke all on function public.resolve_account_closure_request(uuid,text,text) from public,anon;
grant execute on function public.resolve_account_closure_request(uuid,text,text) to authenticated;
