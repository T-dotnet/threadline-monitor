-- Product Completion Programme Goal B.
-- All content remains provisional, synthetic and non-prescriptive.

alter table public.contextual_explanations
  add column plain_language_rationale text not null default '';

update public.contextual_explanations set plain_language_rationale = case explanation_key
  when 'uc-01-weight-tracking' then 'Recording physical measurements over time helps the care team see the original values together. Monitor does not decide whether a value is healthy or recommend treatment.'
  when 'uc-05-parent-and-teacher-comparisons' then 'Parents, teachers and young people may notice different things in different settings. Their responses stay separate so the care team can understand who reported each observation.'
  when 'uc-12-personalised-goals' then 'Goals record what matters to the child and family. Progress notes describe what was reported and do not prove that a treatment caused a change.'
  when 'uc-15-structured-clinical-reviews' then 'A structured review helps the clinician bring measurements, goals and reported changes into one conversation. The clinician remains responsible for every finding and decision.'
  else concise_rationale
end
where explanation_key in ('uc-01-weight-tracking','uc-05-parent-and-teacher-comparisons','uc-12-personalised-goals','uc-15-structured-clinical-reviews');

update public.contextual_explanations set audiences=array(select distinct value from unnest(audiences||array['family']) value)
where explanation_key in ('uc-01-weight-tracking','uc-05-parent-and-teacher-comparisons','uc-12-personalised-goals','uc-15-structured-clinical-reviews');

create table public.care_communication_threads (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete cascade,
  subject text not null check (char_length(btrim(subject)) between 1 and 160),
  communication_type text not null check (communication_type in ('information_request','observation_clarification','administrative','care_coordination')),
  status text not null default 'open' check (status in ('open','closed')),
  created_by uuid not null references public.profiles(id),
  closed_by uuid references public.profiles(id),
  closed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.care_communication_entries (
  id uuid primary key default gen_random_uuid(),
  thread_id uuid not null references public.care_communication_threads(id) on delete cascade,
  patient_id uuid not null references public.patients(id) on delete cascade,
  author_id uuid not null references public.profiles(id),
  author_role text not null check (author_role in ('clinician','family')),
  body text not null check (char_length(btrim(body)) between 1 and 2000),
  created_at timestamptz not null default now()
);

create index care_communication_threads_patient_idx on public.care_communication_threads(patient_id,updated_at desc);
create index care_communication_entries_thread_idx on public.care_communication_entries(thread_id,created_at);

alter table public.care_communication_threads enable row level security;
alter table public.care_communication_entries enable row level security;
create policy care_communication_threads_read on public.care_communication_threads for select to authenticated using (private.can_access_patient(patient_id));
create policy care_communication_entries_read on public.care_communication_entries for select to authenticated using (private.can_access_patient(patient_id));
revoke all on public.care_communication_threads,public.care_communication_entries from public,anon,authenticated;
grant select on public.care_communication_threads,public.care_communication_entries to authenticated;

create function public.create_care_communication(p_patient_id uuid,p_type text,p_subject text,p_body text) returns uuid
language plpgsql security definer set search_path='' as $$
declare actor public.profiles; thread_id uuid;
begin
  actor:=private.require_patient_writer(p_patient_id,true);
  if actor.role not in ('clinician','family') then raise exception 'care communication access denied' using errcode='42501'; end if;
  if p_type not in ('information_request','observation_clarification','administrative','care_coordination') then raise exception 'unsupported communication type'; end if;
  if char_length(btrim(coalesce(p_subject,''))) not between 1 and 160 or char_length(btrim(coalesce(p_body,''))) not between 1 and 2000 then raise exception 'subject or message length is invalid'; end if;
  insert into public.care_communication_threads(patient_id,subject,communication_type,created_by)
  values(p_patient_id,btrim(p_subject),p_type,auth.uid()) returning id into thread_id;
  insert into public.care_communication_entries(thread_id,patient_id,author_id,author_role,body)
  values(thread_id,p_patient_id,auth.uid(),actor.role::text,btrim(p_body));
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),p_patient_id,'care_communication_created',jsonb_build_object('thread_id',thread_id,'type',p_type,'delivery','in_app_only','triage',false));
  return thread_id;
end $$;

create function public.reply_care_communication(p_thread_id uuid,p_body text) returns uuid
language plpgsql security definer set search_path='' as $$
declare actor public.profiles; thread public.care_communication_threads; result uuid;
begin
  select * into thread from public.care_communication_threads where id=p_thread_id;
  if thread.id is null then raise exception 'communication thread not found'; end if;
  actor:=private.require_patient_writer(thread.patient_id,true);
  if thread.status<>'open' then raise exception 'communication thread is closed'; end if;
  if actor.role not in ('clinician','family') then raise exception 'care communication access denied' using errcode='42501'; end if;
  if char_length(btrim(coalesce(p_body,''))) not between 1 and 2000 then raise exception 'message length is invalid'; end if;
  insert into public.care_communication_entries(thread_id,patient_id,author_id,author_role,body)
  values(thread.id,thread.patient_id,auth.uid(),actor.role::text,btrim(p_body)) returning id into result;
  update public.care_communication_threads set updated_at=now() where id=thread.id;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),thread.patient_id,'care_communication_replied',jsonb_build_object('thread_id',thread.id,'entry_id',result,'delivery','in_app_only'));
  return result;
end $$;

create function public.close_care_communication(p_thread_id uuid) returns void
language plpgsql security definer set search_path='' as $$
declare actor public.profiles; thread public.care_communication_threads;
begin
  select * into thread from public.care_communication_threads where id=p_thread_id;
  if thread.id is null then raise exception 'communication thread not found'; end if;
  actor:=private.require_patient_writer(thread.patient_id,true);
  if actor.role not in ('clinician','family') then raise exception 'care communication access denied' using errcode='42501'; end if;
  update public.care_communication_threads set status='closed',closed_by=auth.uid(),closed_at=now(),updated_at=now() where id=thread.id and status='open';
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),thread.patient_id,'care_communication_closed',jsonb_build_object('thread_id',thread.id));
end $$;

create table public.clinical_resources (
  id uuid primary key default gen_random_uuid(),
  resource_key text not null,
  version integer not null check (version>0),
  title text not null,
  description text not null,
  audience text[] not null,
  authoritative_source text not null,
  authoritative_url text not null,
  applicability text not null,
  sharing_permission text not null check (sharing_permission in ('link_only','approved_copy')),
  evidence_reference_ids text[] not null default '{}',
  review_status text not null check (review_status in ('draft','in_review','reviewed','superseded','inactive')),
  review_due_on date,
  provisional boolean not null default true,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(resource_key,version)
);

create table public.resource_shares (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete cascade,
  resource_id uuid not null references public.clinical_resources(id) on delete restrict,
  shared_by uuid not null references public.profiles(id),
  note text not null default '' check (char_length(note)<=1000),
  status text not null default 'shared' check (status in ('shared','withdrawn')),
  shared_at timestamptz not null default now(),
  withdrawn_at timestamptz,
  unique(patient_id,resource_id)
);

insert into public.evidence_features(feature_key,label,description,feature_type,is_active)
values('governed-resource-library','Governed resource library','Versioned source-linked general information shared by an authorised clinician.','product_capability',true)
on conflict(feature_key) do nothing;

insert into public.evidence_references(id,full_citation,publication_title,authors,authoritative_url,evidence_category,clinical_topics,relevant_findings,evidence_summary,product_rationale,applicability_limitations,source_version,review_status,provenance,is_active)
values
('healthdirect-adhd-overview','Healthdirect Australia. Attention deficit hyperactivity disorder (ADHD).','Attention deficit hyperactivity disorder (ADHD)',array['Healthdirect Australia'],'https://www.healthdirect.gov.au/conditions/disability-and-developmental-disorders/attention-deficit-disorder-add-or-adhd','product_rationale',array['adhd','family_information'],'Official Australian general health information.','General information about ADHD and pathways for support.','Supports a source-linked resource rather than reproducing third-party content.','Not a patient-specific recommendation. Content and link require clinical review.','accessed-2026-11-27','in_review',jsonb_build_object('source','authoritative_web_resource','capturedFor','goal-b'),true),
('healthdirect-adhd-medicines','Healthdirect Australia. ADHD medicines for children and adults.','ADHD medicines for children and adults',array['Healthdirect Australia'],'https://www.healthdirect.gov.au/medicines/adhd-medicine','product_rationale',array['medicines','adhd','family_information'],'Official general medicines information.','General information about ADHD medicines and consumer medicine information.','Supports medicines literacy without a patient-specific recommendation.','Not prescribing advice and not a recommendation to start, stop or change a medicine. Content and link require clinical review.','accessed-2026-11-27','in_review',jsonb_build_object('source','authoritative_web_resource','capturedFor','goal-b'),true),
('healthdirect-mental-health-resources','Healthdirect Australia. Mental health resources.','Mental health resources',array['Healthdirect Australia'],'https://www.healthdirect.gov.au/healthcare-and-services/mental-health/mental-health-resources','product_rationale',array['mental_health','family_information'],'Official Australian general health information.','General pathways for mental health information and support.','Supports a governed external resource link.','Monitor does not monitor this link or provide urgent support. Content and link require clinical review.','accessed-2026-11-27','in_review',jsonb_build_object('source','authoritative_web_resource','capturedFor','goal-b'),true)
on conflict(id) do nothing;

insert into public.evidence_feature_mappings(reference_id,feature_key,relationship_type,rationale,status)
values
('healthdirect-adhd-overview','governed-resource-library','supports_rationale','Supports source-linked general ADHD information.','in_review'),
('healthdirect-adhd-medicines','governed-resource-library','supports_rationale','Supports source-linked general medicines information.','in_review'),
('healthdirect-mental-health-resources','governed-resource-library','supports_rationale','Supports source-linked general mental health information.','in_review')
on conflict(reference_id,feature_key,relationship_type) do nothing;

insert into public.clinical_resources(resource_key,version,title,description,audience,authoritative_source,authoritative_url,applicability,sharing_permission,evidence_reference_ids,review_status,review_due_on)
values
('healthdirect-adhd-overview',1,'ADHD overview','Plain-language general information about ADHD and available support.',array['family','clinician'],'Healthdirect Australia','https://www.healthdirect.gov.au/conditions/disability-and-developmental-disorders/attention-deficit-disorder-add-or-adhd','General Australian health information. It is not a patient-specific recommendation.','link_only',array['healthdirect-adhd-overview'],'in_review','2027-05-27'),
('healthdirect-adhd-medicines',1,'Understanding ADHD medicines','General information about ADHD medicines and finding approved consumer medicine information.',array['family','clinician'],'Healthdirect Australia','https://www.healthdirect.gov.au/medicines/adhd-medicine','General medicines literacy only. It does not advise whether a person should start, stop or change a medicine.','link_only',array['healthdirect-adhd-medicines'],'in_review','2027-05-27'),
('healthdirect-mental-health-resources',1,'Mental health resources','General Australian pathways for finding mental health information and support.',array['family','clinician'],'Healthdirect Australia','https://www.healthdirect.gov.au/healthcare-and-services/mental-health/mental-health-resources','General information only. Monitor does not monitor this link or provide urgent support.','link_only',array['healthdirect-mental-health-resources'],'in_review','2027-05-27');

alter table public.clinical_resources enable row level security;
alter table public.resource_shares enable row level security;
create policy clinical_resources_read on public.clinical_resources for select to authenticated using ((private.can_use_app() and is_active) or private.is_admin());
create policy resource_shares_read on public.resource_shares for select to authenticated using (private.can_access_patient(patient_id));
revoke all on public.clinical_resources,public.resource_shares from public,anon,authenticated;
grant select on public.clinical_resources,public.resource_shares to authenticated;

create function public.share_clinical_resource(p_patient_id uuid,p_resource_id uuid,p_note text default '') returns uuid
language plpgsql security definer set search_path='' as $$
declare actor public.profiles; resource public.clinical_resources; result uuid;
begin
  actor:=private.require_patient_writer(p_patient_id,false);
  select * into resource from public.clinical_resources where id=p_resource_id and is_active;
  if resource.id is null then raise exception 'active resource not found'; end if;
  insert into public.resource_shares(patient_id,resource_id,shared_by,note,status,shared_at,withdrawn_at)
  values(p_patient_id,resource.id,auth.uid(),coalesce(p_note,''),'shared',now(),null)
  on conflict(patient_id,resource_id) do update set shared_by=auth.uid(),note=excluded.note,status='shared',shared_at=now(),withdrawn_at=null
  returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),p_patient_id,'clinical_resource_shared',jsonb_build_object('share_id',result,'resource_id',resource.id,'resource_key',resource.resource_key,'version',resource.version,'sharing_permission',resource.sharing_permission));
  return result;
end $$;

create function public.withdraw_clinical_resource(p_patient_id uuid,p_resource_id uuid) returns void
language plpgsql security definer set search_path='' as $$
begin
  perform private.require_patient_writer(p_patient_id,false);
  update public.resource_shares set status='withdrawn',withdrawn_at=now() where patient_id=p_patient_id and resource_id=p_resource_id and status='shared';
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'clinical_resource_withdrawn',jsonb_build_object('resource_id',p_resource_id));
end $$;

create table public.report_templates (
  id uuid primary key default gen_random_uuid(),
  template_key text not null,
  version integer not null check (version>0),
  report_type text not null check (report_type in ('clinical_review','family_summary','discharge_summary','school_monitoring_summary','diagnostic_background_summary','primary_care_update')),
  title text not null,
  audience public.review_audience not null,
  sections jsonb not null check (jsonb_typeof(sections)='array'),
  optional_appendices jsonb not null default '[]'::jsonb check (jsonb_typeof(optional_appendices)='array'),
  review_status text not null check (review_status in ('draft','in_review','approved','inactive')),
  provisional boolean not null default true,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(template_key,version)
);

insert into public.report_templates(template_key,version,report_type,title,audience,sections,optional_appendices,review_status)
values
('clinical-review',1,'clinical_review','Clinical Review Report','clinician','["history","physical_health","treatment","goals","findings","decisions","actions","references"]','["measurement_history","source_record_index"]','in_review'),
('family-summary',1,'family_summary','Family Review Summary','family','["what_was_discussed","agreed_actions","next_review"]','["shared_resources"]','in_review'),
('discharge-summary',1,'discharge_summary','Discharge Summary','clinician','["care_period","history","treatment","measurements","current_status","agreed_actions","handover"]','["measurement_history","approved_reports"]','in_review'),
('school-monitoring-summary',1,'school_monitoring_summary','School Monitoring Summary','clinician','["purpose","school_context","teacher_contributions","reported_functioning","agreed_supports"]','["teacher_measurement_history"]','in_review'),
('diagnostic-background-summary',1,'diagnostic_background_summary','Diagnostic Background Summary','clinician','["reported_history","assessment_coverage","diagnosis_history","cooccurring_information","source_limitations"]','["source_record_index"]','in_review'),
('primary-care-update',1,'primary_care_update','Primary Care Update','clinician','["reason_for_update","measurements","physical_health","treatment","tolerability","agreed_actions"]','["measurement_history"]','in_review');

alter table public.report_templates enable row level security;
create policy report_templates_read on public.report_templates for select to authenticated using ((private.can_use_app() and is_active) or private.is_admin());
revoke all on public.report_templates from public,anon,authenticated;
grant select on public.report_templates to authenticated;

alter table public.review_reports
  add column document_type text not null default 'clinical_review',
  add column template_key text not null default 'clinical-review',
  add column template_version integer not null default 1;

-- This one-time metadata backfill must also cover approved historical reports.
-- The enclosing migration transaction restores the immutable trigger if any
-- statement fails, and no report content, approval or artifact is changed.
alter table public.review_reports disable trigger review_report_approved_immutable;
update public.review_reports set
  document_type=case when audience='family' then 'family_summary' else 'clinical_review' end,
  template_key=case when audience='family' then 'family-summary' else 'clinical-review' end;
alter table public.review_reports enable trigger review_report_approved_immutable;

create function private.assign_report_template_identity() returns trigger language plpgsql security definer set search_path='' as $$
declare prior public.review_reports;
begin
  if new.supersedes_id is not null then
    select * into prior from public.review_reports where id=new.supersedes_id;
    if prior.id is not null then new.document_type:=prior.document_type;new.template_key:=prior.template_key;new.template_version:=prior.template_version;end if;
  elsif new.audience='family' and new.document_type='clinical_review' and new.template_key='clinical-review' then
    new.document_type:='family_summary';new.template_key:='family-summary';new.template_version:=1;
  end if;
  return new;
end $$;
create trigger review_reports_template_identity before insert on public.review_reports for each row execute function private.assign_report_template_identity();
revoke all on function private.assign_report_template_identity() from public;

create function public.prepare_additional_review_report(p_review_id uuid,p_report_type text) returns uuid
language plpgsql security definer set search_path='' as $$
declare review public.review_instances; template public.report_templates; result uuid; next_version integer; section_snapshot jsonb;
begin
  select * into review from public.review_instances where id=p_review_id;
  if review.id is null then raise exception 'review not found'; end if;
  perform private.require_patient_writer(review.patient_id,false);
  if p_report_type not in ('discharge_summary','school_monitoring_summary','diagnostic_background_summary','primary_care_update') then raise exception 'unsupported additional report type'; end if;
  select * into template from public.report_templates where report_type=p_report_type and is_active order by version desc limit 1;
  if template.id is null then raise exception 'active report template not found'; end if;
  select coalesce(jsonb_object_agg(section_key,content),'{}'::jsonb) into section_snapshot from public.review_sections where review_id=review.id;
  select coalesce(max(version),0)+1 into next_version from public.review_reports where review_id=review.id and audience=template.audience;
  insert into public.review_reports(review_id,patient_id,audience,version,status,title,content,source_snapshot,generation_provenance,created_by,reviewer_id,author_id,document_type,template_key,template_version)
  values(review.id,review.patient_id,template.audience,next_version,'draft',template.title,
    jsonb_build_object('summary','','sections',section_snapshot,'templateSections',template.sections,'optionalAppendices',template.optional_appendices,'scopeBoundary','factual clinician-authored MBC document; not a diagnostic assessment or autonomous recommendation'),
    review.preparation_snapshot,jsonb_build_object('method','controlled_template_preparation','version','goal-b-v1','externalService',false,'generatedAt',now(),'templateKey',template.template_key,'templateVersion',template.version,'clinicalApproval',template.review_status),
    auth.uid(),review.reviewer_id,auth.uid(),template.report_type,template.template_key,template.version) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),review.patient_id,'additional_review_report_prepared',jsonb_build_object('report_id',result,'review_id',review.id,'report_type',template.report_type,'template_key',template.template_key,'template_version',template.version));
  return result;
end $$;

alter table public.review_configurations
  add column applicable_review_types text[] not null default array['baseline','treatment_initiation','treatment_optimisation','continuing_care','ad_hoc'];

insert into public.review_configurations(configuration_key,version,name,provisional,sections,checklist,source_references,is_active,applicable_review_types)
values('focused_follow_up',1,'Provisional focused follow-up',true,
  '[{"key":"preparation","label":"Review preparation"},{"key":"symptoms","label":"Symptoms and functioning"},{"key":"treatment","label":"Treatment and tolerability"},{"key":"goals","label":"Goals and priorities"},{"key":"findings","label":"Clinical findings and decisions"},{"key":"actions","label":"Agreed actions and next review"},{"key":"report","label":"Review and approve report"}]',
  '[{"key":"measurement_received","label":"Measurement received"},{"key":"information_missing","label":"Information not available"}]',
  '["Provisional clinician-led workflow; clinical approval pending"]',true,array['treatment_optimisation','continuing_care','ad_hoc']);

create function public.start_clinical_review_with_configuration(p_patient_id uuid,p_review_type public.review_kind,p_configuration_key text,p_scheduled_on date default null) returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid; config public.review_configurations; prior uuid;
begin
  perform private.require_patient_writer(p_patient_id,false);
  select * into config from public.review_configurations where configuration_key=p_configuration_key and is_active and p_review_type::text=any(applicable_review_types) order by version desc limit 1;
  if config.id is null then raise exception 'active applicable review configuration not found'; end if;
  select id into prior from public.review_instances where patient_id=p_patient_id and status in ('approved','shared') order by approved_at desc nulls last limit 1;
  insert into public.review_instances(patient_id,reviewer_id,review_type,status,configuration_key,configuration_version,scheduled_on,started_at,previous_review_id,preparation_snapshot)
  values(p_patient_id,auth.uid(),p_review_type,'preparing',config.configuration_key,config.version,p_scheduled_on,now(),prior,private.review_snapshot(p_patient_id)) returning id into result;
  insert into public.review_operational_events(review_id,patient_id,event_key,actor_id) values(result,p_patient_id,'review_started',auth.uid());
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'clinical_review_started',jsonb_build_object('review_id',result,'review_type',p_review_type,'configuration_key',config.configuration_key,'configuration_version',config.version,'clinical_approval','provisional'));
  return result;
end $$;

revoke all on function public.create_care_communication(uuid,text,text,text),public.reply_care_communication(uuid,text),public.close_care_communication(uuid),public.share_clinical_resource(uuid,uuid,text),public.withdraw_clinical_resource(uuid,uuid),public.prepare_additional_review_report(uuid,text),public.start_clinical_review_with_configuration(uuid,public.review_kind,text,date) from public,anon;
grant execute on function public.create_care_communication(uuid,text,text,text),public.reply_care_communication(uuid,text),public.close_care_communication(uuid),public.share_clinical_resource(uuid,uuid,text),public.withdraw_clinical_resource(uuid,uuid),public.prepare_additional_review_report(uuid,text),public.start_clinical_review_with_configuration(uuid,public.review_kind,text,date) to authenticated;

comment on table public.care_communication_threads is 'Bounded patient-scoped in-app communication. It is not emergency messaging, triage or continuously monitored care.';
comment on table public.clinical_resources is 'Governed resource metadata linked to authoritative sources. Provisional does not mean clinically endorsed.';
comment on table public.report_templates is 'Code-controlled versioned report structures. This is not an unrestricted report authoring interface.';

create or replace function public.start_invited_measurement_session(p_token text,p_assistance jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; request_row public.measurement_requests%rowtype; definition_row public.instrument_definitions%rowtype; informant_row public.external_informants%rowtype; notice_row public.participation_notices%rowtype; result uuid; completion_mode text; entered_by text;
begin
  invitation_row:=private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at<=now() then raise exception 'invitation is invalid or unavailable' using errcode='42501'; end if;
  if p_assistance is null or jsonb_typeof(p_assistance)<>'object' then raise exception 'participation context must be an object'; end if;
  completion_mode:=p_assistance->>'completionMode'; entered_by:=p_assistance->>'responsesEnteredBy';
  if completion_mode not in ('independent','with_help') then raise exception 'completion mode is required'; end if;
  if entered_by not in ('respondent','assistant') then raise exception 'response entry attribution is required'; end if;
  if coalesce((p_assistance->>'wordingUnchanged')::boolean,false) is not true then raise exception 'approved questionnaire wording must remain unchanged'; end if;
  if completion_mode='independent' and entered_by<>'respondent' then raise exception 'independent responses must be entered by the respondent'; end if;
  if completion_mode='with_help' and (p_assistance->>'assistantRole' not in ('caregiver','educator','other') or p_assistance->>'assistanceType' not in ('reading','navigation','data_entry','other')) then raise exception 'assistance role and type are required'; end if;
  if invitation_row.recipient_role='teacher' then
    select * into notice_row from public.participation_notices where notice_key='teacher_participation' and status='active';
    if notice_row.notice_key is null or coalesce((p_assistance->>'participationNoticeAcknowledged')::boolean,false) is not true
      or (p_assistance->>'participationNoticeVersion')::integer is distinct from notice_row.version
      or p_assistance->>'participationNoticeHash' is distinct from notice_row.content_hash then
      raise exception 'current teacher participation notice acknowledgement is required' using errcode='42501';
    end if;
    select * into informant_row from public.external_informants where id=invitation_row.external_informant_id and patient_id=invitation_row.patient_id and status='active';
    if informant_row.id is null then raise exception 'active scoped teacher identity is required' using errcode='42501'; end if;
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
  values(request_row.patient_id,request_row.id,request_row.instrument_key,request_row.instrument_version,definition_row.content_hash,definition_row.definition,invitation_row.recipient_role,null,invitation_row.id,informant_row.id,informant_row.display_label,p_assistance,jsonb_build_object('source','scoped_invitation','purpose',request_row.request_kind,'externalInformantId',informant_row.id,'informationScope','clinician_only','completionMode',completion_mode)) returning id into result;
  insert into public.teacher_participation_acceptances(invitation_id,session_id,notice_key,notice_version,notice_content_hash,acceptance_context)
  values(invitation_row.id,result,notice_row.notice_key,notice_row.version,notice_row.content_hash,p_assistance);
  update public.measurement_requests set status='in_progress' where id=request_row.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(null,request_row.patient_id,'invited_measurement_started',jsonb_build_object('invitation_id',invitation_row.id,'session_id',result,'recipient_role',invitation_row.recipient_role,'external_informant_id',informant_row.id,'notice_key',notice_row.notice_key,'notice_version',notice_row.version,'notice_content_hash',notice_row.content_hash,'completion_mode',completion_mode,'responses_entered_by',entered_by,'assistant_role',p_assistance->>'assistantRole','assistance_type',p_assistance->>'assistanceType','wording_unchanged',true));
  return result;
end $$;

revoke all on function public.start_invited_measurement_session(text,jsonb) from public;
grant execute on function public.start_invited_measurement_session(text,jsonb) to anon,authenticated;
