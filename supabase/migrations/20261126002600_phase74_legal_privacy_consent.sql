alter table public.policy_documents
  drop constraint policy_documents_status_check,
  add column audience text[] not null default array['all']::text[],
  add column required_for_access boolean not null default false,
  add column material_change boolean not null default false,
  add column reacceptance_required boolean not null default false,
  add column summary text not null default '',
  add column document_path text not null default '';

alter table public.policy_documents
  add constraint policy_documents_status_check check (status in ('draft_placeholder','demonstration_draft','approved','retired')),
  add constraint policy_documents_audience_check check (cardinality(audience) > 0 and audience <@ array['all','clinician','family','admin','teacher','child']::text[]),
  add constraint policy_documents_content_check check (status not in ('demonstration_draft','approved') or (content_hash ~ '^[a-f0-9]{64}$' and effective_from is not null));

alter table public.policy_acceptances
  add column acceptance_method text not null default 'authenticated_checkbox',
  add column document_snapshot jsonb not null default '{}'::jsonb,
  add column demonstration_notice_acknowledged boolean not null default false;

create table public.consent_events (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid references public.patients(id) on delete restrict,
  actor_id uuid not null references public.profiles(id) on delete restrict,
  subject_user_id uuid references public.profiles(id) on delete restrict,
  purpose text not null check (purpose in ('account_terms','privacy_collection','family_record_creation','care_team_access','questionnaire_participation','questionnaire_sharing','optional_email','optional_sms','research_contact','data_export')),
  decision text not null check (decision in ('granted','declined','withdrawn','not_required')),
  authority_basis text not null default '',
  scope jsonb not null default '{}'::jsonb check (jsonb_typeof(scope) = 'object'),
  policy_document_id uuid references public.policy_documents(id) on delete restrict,
  policy_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(policy_snapshot) = 'object'),
  related_invitation_id uuid references public.patient_invitations(id) on delete restrict,
  supersedes_id uuid references public.consent_events(id) on delete restrict,
  occurred_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);
create index consent_events_patient_purpose_time on public.consent_events(patient_id,purpose,occurred_at desc);
create index consent_events_actor_time on public.consent_events(actor_id,occurred_at desc);

create table public.professional_verification_reviews (
  id uuid primary key default gen_random_uuid(),
  clinician_id uuid not null references public.profiles(id) on delete restrict,
  status text not null check (status in ('not_checked','manual_check_pending','confirmed','unable_to_confirm','expired')),
  source_name text not null default '',
  source_reference text not null default '',
  checked_at timestamptz,
  checked_by uuid not null references public.profiles(id) on delete restrict,
  expires_at timestamptz,
  note text not null default '',
  created_at timestamptz not null default now(),
  check (status not in ('confirmed','unable_to_confirm') or checked_at is not null)
);
create index professional_verification_reviews_clinician_time on public.professional_verification_reviews(clinician_id,created_at desc);

alter table public.consent_events enable row level security;
alter table public.professional_verification_reviews enable row level security;

create policy consent_events_scoped_read on public.consent_events for select to authenticated using (
  actor_id=auth.uid() or subject_user_id=auth.uid() or private.is_admin()
  or (patient_id is not null and private.can_access_patient(patient_id))
);
create policy professional_verification_reviews_admin_read on public.professional_verification_reviews for select to authenticated using (private.is_admin());
create policy professional_verification_reviews_own_read on public.professional_verification_reviews for select to authenticated using (clinician_id=auth.uid());

revoke all on public.consent_events, public.professional_verification_reviews from public, anon;
grant select on public.consent_events, public.professional_verification_reviews to authenticated;

update public.policy_documents set status='retired' where status='draft_placeholder';

insert into public.policy_documents(policy_key,version,title,status,content_hash,effective_from,audience,required_for_access,material_change,reacceptance_required,summary,document_path) values
  ('terms_of_use',2,'Threadline Monitor terms of use, demonstration draft','demonstration_draft','9c9ce3f2b7de34dc9227be21540dc722f8cb1a3afabf7c0e21f353ba274849b0',now(),array['all'],true,true,true,'Account responsibilities, service limits and permitted use for the private synthetic demonstrator.','docs/legal/LEGAL_DOCUMENT_SUITE_WORKING_DRAFT.md'),
  ('privacy_notice',2,'Threadline Monitor privacy policy, demonstration draft','demonstration_draft','65b48784f5c0e9a9042e96fc74bc239ba92ed4da89b742bc535a43fcd30770d7',now(),array['all'],true,true,true,'How Monitor collects, uses, discloses, protects and retains information.','docs/legal/PRIVACY_POLICY_WORKING_DRAFT.md'),
  ('clinician_collection_notice',1,'Clinician collection notice, demonstration draft','demonstration_draft','63ca9f1d6a877586a23c761ea01f36f79343feaed864de265226b7e140ea4755',now(),array['clinician'],true,true,true,'Collection purposes, professional information and clinician account boundaries.','docs/legal/LEGAL_DOCUMENT_SUITE_WORKING_DRAFT.md'),
  ('family_collection_notice',1,'Family collection notice, demonstration draft','demonstration_draft','679079fd716284393081e3e6d489477d1f1a799c4532ec1fdcf34bf5a09a1dd8',now(),array['family'],true,true,true,'Collection purposes, guardian authority and family account boundaries.','docs/legal/LEGAL_DOCUMENT_SUITE_WORKING_DRAFT.md'),
  ('acceptable_use',1,'Acceptable use policy, demonstration draft','demonstration_draft','e1550ff9a42a6a0ef65071ff01a90465efb2469aa5d7911b07415a2580dfb717',now(),array['all'],true,true,true,'Synthetic data, lawful access and prohibited use conditions.','docs/legal/LEGAL_DOCUMENT_SUITE_WORKING_DRAFT.md')
on conflict (policy_key,version) do nothing;

create or replace function public.accept_policy_version(p_policy_document_id uuid,p_context jsonb default '{}'::jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare document public.policy_documents%rowtype; actor public.profiles%rowtype; result uuid;
begin
  select * into actor from public.profiles where id=auth.uid();
  select * into document from public.policy_documents where id=p_policy_document_id;
  if actor.id is null then raise exception 'authenticated profile required' using errcode='42501'; end if;
  if document.id is null or document.status not in ('demonstration_draft','approved') or document.effective_from>now() then raise exception 'current policy document required'; end if;
  if not ('all'=any(document.audience) or actor.role::text=any(document.audience)) then raise exception 'policy document is not applicable to this account'; end if;
  insert into public.policy_acceptances(policy_document_id,user_id,acceptance_context,acceptance_method,document_snapshot,demonstration_notice_acknowledged)
  values(document.id,auth.uid(),coalesce(p_context,'{}'::jsonb),'authenticated_checkbox',jsonb_build_object('policy_key',document.policy_key,'version',document.version,'title',document.title,'status',document.status,'content_hash',document.content_hash,'effective_from',document.effective_from),document.status='demonstration_draft')
  on conflict(policy_document_id,user_id) do update set acceptance_context=excluded.acceptance_context returning id into result;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'policy_version_accepted',jsonb_build_object('policy_key',document.policy_key,'version',document.version,'status',document.status));
  return result;
end; $$;

create function public.record_consent_event(
  p_patient_id uuid, p_subject_user_id uuid, p_purpose text, p_decision text, p_authority_basis text,
  p_scope jsonb default '{}'::jsonb, p_policy_document_id uuid default null, p_related_invitation_id uuid default null, p_supersedes_id uuid default null
) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; snapshot jsonb := '{}'::jsonb;
begin
  if p_purpose not in ('account_terms','privacy_collection','family_record_creation','care_team_access','questionnaire_participation','questionnaire_sharing','optional_email','optional_sms','research_contact','data_export') then raise exception 'unsupported consent purpose'; end if;
  if p_decision not in ('granted','declined','withdrawn','not_required') then raise exception 'unsupported consent decision'; end if;
  if p_patient_id is not null and not private.can_access_patient(p_patient_id) then raise exception 'patient access required' using errcode='42501'; end if;
  if p_patient_id is null and coalesce(p_subject_user_id,auth.uid())<>auth.uid() and not private.is_admin() then raise exception 'own consent record required' using errcode='42501'; end if;
  if p_policy_document_id is not null then select jsonb_build_object('id',id,'policy_key',policy_key,'version',version,'status',status,'content_hash',content_hash,'effective_from',effective_from) into snapshot from public.policy_documents where id=p_policy_document_id; end if;
  if p_supersedes_id is not null and not exists(select 1 from public.consent_events where id=p_supersedes_id and purpose=p_purpose and patient_id is not distinct from p_patient_id) then raise exception 'superseded consent record does not match'; end if;
  insert into public.consent_events(patient_id,actor_id,subject_user_id,purpose,decision,authority_basis,scope,policy_document_id,policy_snapshot,related_invitation_id,supersedes_id)
  values(p_patient_id,auth.uid(),coalesce(p_subject_user_id,auth.uid()),p_purpose,p_decision,btrim(coalesce(p_authority_basis,'')),coalesce(p_scope,'{}'::jsonb),p_policy_document_id,coalesce(snapshot,'{}'::jsonb),p_related_invitation_id,p_supersedes_id) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'consent_event_recorded',jsonb_build_object('consent_event_id',result,'purpose',p_purpose,'decision',p_decision));
  return result;
end; $$;

create function public.record_professional_verification_review(
  p_clinician_id uuid,p_status text,p_source_name text,p_source_reference text,p_note text default '',p_expires_at timestamptz default null
) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_status not in ('not_checked','manual_check_pending','confirmed','unable_to_confirm','expired') then raise exception 'unsupported verification status'; end if;
  if not exists(select 1 from public.profiles where id=p_clinician_id and role='clinician') then raise exception 'clinician account required'; end if;
  insert into public.professional_verification_reviews(clinician_id,status,source_name,source_reference,checked_at,checked_by,expires_at,note)
  values(p_clinician_id,p_status,btrim(coalesce(p_source_name,'')),btrim(coalesce(p_source_reference,'')),case when p_status in ('confirmed','unable_to_confirm') then now() else null end,auth.uid(),p_expires_at,btrim(coalesce(p_note,''))) returning id into result;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'professional_verification_review_recorded',jsonb_build_object('review_id',result,'clinician_id',p_clinician_id,'status',p_status,'account_access_approval_changed',false));
  return result;
end; $$;

create function public.create_family_synthetic_patient_with_authority(p_given_name text,p_age smallint,p_authority_basis text) returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid; actor public.profiles%rowtype;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.role <> 'family' or actor.status <> 'active' then raise exception 'active family access required' using errcode='42501'; end if;
  if btrim(p_given_name)='' or p_age not between 1 and 17 then raise exception 'invalid synthetic child input'; end if;
  if btrim(coalesce(p_authority_basis,''))='' then raise exception 'authority declaration is required'; end if;
  insert into public.patients(given_name,birth_year,tracking_mode,created_by)
    values(btrim(p_given_name),extract(year from current_date)::smallint-p_age,'family_independent',auth.uid()) returning id into result;
  insert into public.guardian_relationships(patient_id,guardian_id,authority) values(result,auth.uid(),'guardian');
  insert into public.consent_events(patient_id,actor_id,subject_user_id,purpose,decision,authority_basis,scope)
    values(result,auth.uid(),auth.uid(),'family_record_creation','granted',btrim(p_authority_basis),jsonb_build_object('synthetic_only',true,'tracking_mode','family_independent'));
  insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label) values(result,now(),'Independent synthetic record created','A family-managed synthetic monitoring record was created.','System record');
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),result,'family_synthetic_patient_created',jsonb_build_object('age',p_age,'tracking_mode','family_independent','authority_declaration_recorded',true));
  return result;
end; $$;

revoke all on function public.accept_policy_version(uuid,jsonb), public.record_consent_event(uuid,uuid,text,text,text,jsonb,uuid,uuid,uuid), public.record_professional_verification_review(uuid,text,text,text,text,timestamptz), public.create_family_synthetic_patient_with_authority(text,smallint,text) from public, anon;
grant execute on function public.accept_policy_version(uuid,jsonb), public.record_consent_event(uuid,uuid,text,text,text,jsonb,uuid,uuid,uuid), public.record_professional_verification_review(uuid,text,text,text,text,timestamptz), public.create_family_synthetic_patient_with_authority(text,smallint,text) to authenticated;

insert into public.audit_events(actor_id,action,detail)
select id,'phase74_policy_bootstrap_recorded',jsonb_build_object('synthetic_account',true,'accepted',false,'requires_authenticated_acceptance',true)
from public.profiles where role in ('admin','clinician','family');
