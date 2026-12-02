-- Phase 7.5F integrity remediation and bounded MBC completion.
-- All records remain synthetic and all release decisions remain governed.

-- A shared, versioned source for the exact notice shown to external participants.
create table public.participation_notices (
  notice_key text not null,
  version integer not null check (version > 0),
  audience text not null check (audience in ('teacher')),
  content text not null check (btrim(content) <> ''),
  content_hash text not null check (content_hash ~ '^[a-f0-9]{64}$'),
  status text not null check (status in ('active','retired')),
  effective_at timestamptz not null,
  created_at timestamptz not null default now(),
  primary key (notice_key, version),
  unique (notice_key, content_hash)
);
create unique index participation_notices_one_active on public.participation_notices(notice_key) where status='active';
alter table public.participation_notices enable row level security;
revoke all on public.participation_notices from public,anon,authenticated;

with notice(content) as (values (
  'Participation is voluntary. This secure link is limited to one synthetic questionnaire. Your responses are attributed to you as a teacher informant. Raw responses are available only to authorised clinicians by default and are not shown to family accounts. Monitor is not continuously monitored. Contact the requesting clinician or the support contact supplied with your invitation if you need help.'::text
))
insert into public.participation_notices(notice_key,version,audience,content,content_hash,status,effective_at)
select 'teacher_participation',1,'teacher',content,encode(extensions.digest(convert_to(content,'UTF8'),'sha256'),'hex'),'active',now() from notice;

create trigger participation_notices_immutable before update or delete on public.participation_notices
for each row execute function private.prevent_governance_history_change();

-- An approved patient record is necessary but not sufficient for report access.
-- Family report access is granted to an individual active guardian at sharing time.
create table public.report_recipient_authorisations (
  id uuid primary key default gen_random_uuid(),
  report_id uuid not null references public.review_reports(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  recipient_user_id uuid not null references public.profiles(id) on delete restrict,
  guardian_relationship_id uuid not null references public.guardian_relationships(id) on delete restrict,
  authorised_by uuid not null references public.profiles(id) on delete restrict,
  authorised_at timestamptz not null default now(),
  revoked_at timestamptz,
  revocation_reason text not null default '',
  unique(report_id,recipient_user_id),
  check ((revoked_at is null and revocation_reason='') or (revoked_at is not null and btrim(revocation_reason)<>''))
);
alter table public.report_recipient_authorisations enable row level security;
revoke all on public.report_recipient_authorisations from public,anon,authenticated;
grant select on public.report_recipient_authorisations to authenticated;

create or replace function private.report_contains_restricted_teacher_material(p_report public.review_reports) returns boolean
language sql immutable set search_path='' as $$
  select p_report.source_snapshot::text ~* '"(informant|respondent|recipientRole)"[[:space:]]*:[[:space:]]*"teacher"'
    or p_report.content::text ~* '"(rawResponses|responseSnapshot|originalResponses)"[[:space:]]*:[[:space:]]*[^]]*teacher';
$$;
revoke all on function private.report_contains_restricted_teacher_material(public.review_reports) from public,anon,authenticated;

create or replace function private.can_read_review_report(p_report_id uuid) returns boolean
language sql stable security definer set search_path='' as $$
  select exists(
    select 1
    from public.review_reports report
    join public.profiles actor on actor.id=auth.uid()
    where report.id=p_report_id
      and ((actor.role='clinician' and actor.status='approved' and private.is_patient_clinician(report.patient_id))
        or (actor.role='family' and actor.status='active'
          and report.audience='family' and report.status='approved' and report.revoked_at is null
          and report.sharing_status='shared' and report.shared_at is not null
          and not private.report_contains_restricted_teacher_material(report)
          and exists(
            select 1 from public.report_recipient_authorisations authorisation
            join public.guardian_relationships relationship on relationship.id=authorisation.guardian_relationship_id
            where authorisation.report_id=report.id
              and authorisation.recipient_user_id=auth.uid()
              and authorisation.patient_id=report.patient_id
              and authorisation.revoked_at is null
              and relationship.patient_id=report.patient_id
              and relationship.guardian_id=auth.uid()
              and relationship.status='active'
          )
        ))
  );
$$;
revoke all on function private.can_read_review_report(uuid) from public,anon;
grant execute on function private.can_read_review_report(uuid) to authenticated;

drop policy if exists review_reports_read on public.review_reports;
create policy review_reports_read on public.review_reports for select to authenticated
using (private.can_read_review_report(id));
drop policy if exists review_report_artifacts_read on public.review_report_artifacts;
create policy review_report_artifacts_read on public.review_report_artifacts for select to authenticated
using (private.can_read_review_report(report_id));
drop policy if exists report_approval_snapshot_read on public.review_report_approval_snapshots;
create policy report_approval_snapshot_read on public.review_report_approval_snapshots for select to authenticated
using (private.can_read_review_report(report_id));
create policy report_recipient_authorisations_self_or_clinician_read on public.report_recipient_authorisations for select to authenticated
using (recipient_user_id=auth.uid() or private.is_patient_clinician(patient_id));

-- Preserve explicit historic family shares, but only for current individual guardians.
insert into public.report_recipient_authorisations(report_id,patient_id,recipient_user_id,guardian_relationship_id,authorised_by,authorised_at)
select report.id,report.patient_id,relationship.guardian_id,relationship.id,report.shared_by,coalesce(report.shared_at,report.updated_at)
from public.review_reports report
join public.guardian_relationships relationship on relationship.patient_id=report.patient_id and relationship.status='active'
where report.audience='family' and report.status='approved' and report.sharing_status='shared'
  and report.shared_by is not null and not private.report_contains_restricted_teacher_material(report)
on conflict(report_id,recipient_user_id) do nothing;

create or replace function public.get_approved_report_artifact(p_report_id uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; artifact public.review_report_artifacts%rowtype; approval public.review_report_approval_snapshots%rowtype;
begin
  select * into report from public.review_reports where id=p_report_id;
  if report.id is null or report.status<>'approved' or report.revoked_at is not null or not private.can_read_review_report(report.id) then
    raise exception 'approved report access required' using errcode='42501';
  end if;
  select * into artifact from public.review_report_artifacts where report_id=p_report_id;
  select * into approval from public.review_report_approval_snapshots where report_id=p_report_id;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),report.patient_id,'approved_report_artifact_accessed',jsonb_build_object('report_id',report.id,'audience',report.audience,'version',report.version,'artifact_available',artifact.report_id is not null));
  return jsonb_build_object('available',artifact.report_id is not null,'pdfBase64',artifact.pdf_base64,'pdfSha256',artifact.pdf_sha256,'byteLength',artifact.byte_length,'rendererVersion',approval.renderer_version,'boundAt',artifact.created_at);
end; $$;

create or replace function public.generate_review_outputs(p_review_id uuid,p_next_review_date date,p_care_plan jsonb,p_clinician_report jsonb,p_family_summary jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare review public.review_instances%rowtype; care_version integer; clinician_version integer; family_version integer; care_id uuid; clinician_id uuid; family_id uuid; provenance jsonb; family_snapshot jsonb;
begin
  select * into review from public.review_instances where id=p_review_id;
  if review.id is null then raise exception 'review not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(review.patient_id,false);
  if review.reviewer_id<>auth.uid() or review.status in ('approved','shared','superseded','cancelled') then raise exception 'review is not editable' using errcode='42501'; end if;
  if p_care_plan is null or jsonb_typeof(p_care_plan)<>'object' or p_clinician_report is null or jsonb_typeof(p_clinician_report)<>'object' or p_family_summary is null or jsonb_typeof(p_family_summary)<>'object' then raise exception 'structured review output objects are required'; end if;
  select coalesce(max(version),0)+1 into care_version from public.care_plan_versions where patient_id=review.patient_id;
  select coalesce(max(version),0)+1 into clinician_version from public.review_reports where review_id=review.id and audience='clinician';
  select coalesce(max(version),0)+1 into family_version from public.review_reports where review_id=review.id and audience='family';
  provenance:=jsonb_build_object('method','deterministic_structured_synthesis','version','phase75f-v1','externalService',false,'generatedAt',now(),'reviewConfiguration',jsonb_build_object('key',review.configuration_key,'version',review.configuration_version));
  family_snapshot:=jsonb_build_object('reviewId',review.id,'patientId',review.patient_id,'sourceReferences',coalesce(p_family_summary->'sourceReferences','[]'::jsonb),'informationScope','family_approved_selection','restrictedTeacherMaterialIncluded',false);
  insert into public.care_plan_versions(patient_id,review_id,version,status,content,source_snapshot,created_by) values(review.patient_id,review.id,care_version,'draft',p_care_plan,review.preparation_snapshot,auth.uid()) returning id into care_id;
  insert into public.review_reports(review_id,patient_id,audience,version,status,title,content,source_snapshot,generation_provenance,created_by) values(review.id,review.patient_id,'clinician',clinician_version,'draft','Clinical review report',p_clinician_report,review.preparation_snapshot,provenance,auth.uid()) returning id into clinician_id;
  insert into public.review_reports(review_id,patient_id,audience,version,status,title,content,source_snapshot,generation_provenance,created_by) values(review.id,review.patient_id,'family',family_version,'draft','Family review summary',p_family_summary,family_snapshot,provenance||jsonb_build_object('restrictedTeacherMaterialIncluded',false),auth.uid()) returning id into family_id;
  update public.review_instances set status='draft_completed',draft_completed_at=now(),updated_at=now() where id=review.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),review.patient_id,'review_outputs_generated',jsonb_build_object('review_id',review.id,'care_plan_id',care_id,'clinician_report_id',clinician_id,'family_report_id',family_id,'family_source_snapshot_restricted',true));
  return jsonb_build_object('carePlanId',care_id,'clinicianReportId',clinician_id,'familyReportId',family_id,'nextReviewDate',p_next_review_date);
end; $$;

create or replace function public.share_family_review_report(p_report_id uuid,p_notify boolean default true)
returns jsonb language plpgsql security definer set search_path='' as $$
declare report_row public.review_reports%rowtype; notification_id uuid; delivery_id uuid; recipient_count integer;
begin
  select * into report_row from public.review_reports where id=p_report_id for update;
  if report_row.id is null or report_row.audience<>'family' or report_row.status<>'approved' or report_row.revoked_at is not null then raise exception 'approved family report required'; end if;
  if not private.can_manage_care_team(report_row.patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if private.report_contains_restricted_teacher_material(report_row) then raise exception 'family report contains restricted teacher material and cannot be shared' using errcode='42501'; end if;
  if not exists(select 1 from public.review_report_artifacts where report_id=p_report_id) then raise exception 'immutable approved PDF artifact required before sharing'; end if;
  insert into public.report_recipient_authorisations(report_id,patient_id,recipient_user_id,guardian_relationship_id,authorised_by)
  select p_report_id,report_row.patient_id,relationship.guardian_id,relationship.id,auth.uid()
  from public.guardian_relationships relationship
  where relationship.patient_id=report_row.patient_id and relationship.status='active'
  on conflict(report_id,recipient_user_id) do update set guardian_relationship_id=excluded.guardian_relationship_id,authorised_by=excluded.authorised_by,authorised_at=now(),revoked_at=null,revocation_reason='';
  get diagnostics recipient_count=row_count;
  if recipient_count=0 then raise exception 'an active individual family recipient is required'; end if;
  update public.review_reports set sharing_status='shared',shared_at=now(),shared_by=auth.uid(),updated_at=now() where id=p_report_id;
  insert into public.report_delivery_records(report_id,patient_id,intended_recipient,recipient_organisation,patient_matching_snapshot,status,idempotency_key,delivery_timestamp,created_by)
  values(p_report_id,report_row.patient_id,'Individually authorised linked family accounts','Threadline Monitor',jsonb_build_object('recipientCount',recipient_count),'synthetic_sent','family-share:'||p_report_id::text,now(),auth.uid())
  on conflict(idempotency_key) do update set status=excluded.status,patient_matching_snapshot=excluded.patient_matching_snapshot returning id into delivery_id;
  if p_notify then notification_id:=public.queue_report_availability_notification(p_report_id); end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report_row.patient_id,'family_report_explicitly_shared',jsonb_build_object('report_id',p_report_id,'delivery_id',delivery_id,'notification_event_id',notification_id,'notify',p_notify,'approved_artifact_bound',true,'individual_recipient_count',recipient_count));
  return jsonb_build_object('deliveryId',delivery_id,'notificationEventId',notification_id,'recipientCount',recipient_count);
end; $$;

create or replace function private.revoke_report_recipient_access() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if (new.status='revoked' or new.sharing_status='sharing_revoked') and (old.status is distinct from new.status or old.sharing_status is distinct from new.sharing_status) then
    update public.report_recipient_authorisations set revoked_at=coalesce(revoked_at,now()),revocation_reason=case when new.status='revoked' then 'Report revoked' else 'Family sharing revoked' end where report_id=new.id and revoked_at is null;
  end if;
  return new;
end; $$;
create trigger review_report_recipient_access_revoke after update on public.review_reports for each row execute function private.revoke_report_recipient_access();

-- Teacher information remains clinician-only through every supported submission path.
alter table public.timeline_events add column source_context jsonb not null default '{}'::jsonb check (jsonb_typeof(source_context)='object');
update public.timeline_events set source_context=jsonb_build_object('informationScope',visibility) where source_context='{}'::jsonb;
create or replace function private.enforce_timeline_information_scope() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if new.source_context->>'informant'='teacher' or new.source_context->>'recipientRole'='teacher'
    or new.source_label='Scoped invitation' or lower(new.detail) like '%teacher%' then
    new.visibility:='clinician_only';
    new.source_context:=new.source_context||jsonb_build_object('informationScope','clinician_only');
  end if;
  return new;
end; $$;
create trigger timeline_information_scope before insert or update on public.timeline_events for each row execute function private.enforce_timeline_information_scope();

-- Replace the invitation view so the displayed notice, version and hash come from one source.
create or replace function public.get_collection_invitation(p_token text) returns jsonb
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; request_row public.measurement_requests%rowtype; session_row public.measurement_sessions%rowtype; definition_row public.instrument_definitions%rowtype; patient_name text; requester_name text; response_rows jsonb; notice_row public.participation_notices%rowtype;
begin
  invitation_row:=private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null then raise exception 'invitation is invalid or unavailable' using errcode='42501'; end if;
  if invitation_row.used_at is not null then raise exception 'invitation has already been used' using errcode='42501'; end if;
  select * into request_row from public.measurement_requests where id=invitation_row.request_id;
  if invitation_row.expires_at<=now() then raise exception 'invitation has expired' using errcode='42501'; end if;
  if request_row.status in ('cancelled','expired') then raise exception 'invitation is no longer available' using errcode='42501'; end if;
  select * into definition_row from public.instrument_definitions where id=request_row.instrument_definition_id;
  select given_name into patient_name from public.patients where id=request_row.patient_id;
  select display_name into requester_name from public.profiles where id=invitation_row.created_by;
  select * into session_row from public.measurement_sessions where invitation_id=invitation_row.id order by started_at desc limit 1;
  select coalesce(jsonb_agg(jsonb_build_object('itemKey',response.item_key,'state',response.state,'rawValue',response.raw_value,'savedAt',response.saved_at) order by response.saved_at),'[]'::jsonb) into response_rows from public.measurement_responses response where response.session_id=session_row.id;
  if invitation_row.recipient_role='teacher' then select * into notice_row from public.participation_notices where notice_key='teacher_participation' and status='active'; end if;
  update public.collection_invitations set last_accessed_at=now() where id=invitation_row.id;
  return jsonb_build_object('invitationId',invitation_row.id,'requestId',request_row.id,'patientGivenName',patient_name,'requestedBy',requester_name,'recipientRole',invitation_row.recipient_role,'recipientDescription','The requesting clinician and authorised care team','expiresAt',invitation_row.expires_at,'status',request_row.status,'definition',definition_row.definition,'sessionId',session_row.id,'sessionStatus',session_row.status,'savedAt',session_row.saved_at,'responses',response_rows,'participationNotice',case when notice_row.notice_key is null then null else jsonb_build_object('key',notice_row.notice_key,'version',notice_row.version,'content',notice_row.content,'contentHash',notice_row.content_hash) end);
end; $$;

create or replace function public.start_invited_measurement_session(p_token text,p_assistance jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; request_row public.measurement_requests%rowtype; definition_row public.instrument_definitions%rowtype; informant_row public.external_informants%rowtype; notice_row public.participation_notices%rowtype; result uuid;
begin
  invitation_row:=private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at<=now() then raise exception 'invitation is invalid or unavailable' using errcode='42501'; end if;
  if p_assistance is null or jsonb_typeof(p_assistance)<>'object' then raise exception 'participation context must be an object'; end if;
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
  values(request_row.patient_id,request_row.id,request_row.instrument_key,request_row.instrument_version,definition_row.content_hash,definition_row.definition,invitation_row.recipient_role,null,invitation_row.id,informant_row.id,informant_row.display_label,p_assistance,jsonb_build_object('source','scoped_invitation','purpose',request_row.request_kind,'externalInformantId',informant_row.id,'informationScope','clinician_only')) returning id into result;
  insert into public.teacher_participation_acceptances(invitation_id,session_id,notice_key,notice_version,notice_content_hash,acceptance_context)
  values(invitation_row.id,result,notice_row.notice_key,notice_row.version,notice_row.content_hash,p_assistance);
  update public.measurement_requests set status='in_progress' where id=request_row.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(null,request_row.patient_id,'invited_measurement_started',jsonb_build_object('invitation_id',invitation_row.id,'session_id',result,'recipient_role',invitation_row.recipient_role,'external_informant_id',informant_row.id,'notice_key',notice_row.notice_key,'notice_version',notice_row.version,'notice_content_hash',notice_row.content_hash));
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
  select count(*) into missing_count from jsonb_array_elements(session_row.definition_snapshot->'items') item where not exists(select 1 from public.measurement_responses response where response.session_id=session_row.id and response.item_key=item->>'key') or ((item->>'required')::boolean and not exists(select 1 from public.measurement_responses response where response.session_id=session_row.id and response.item_key=item->>'key' and response.state='answered'));
  if missing_count>0 then raise exception 'all required responses must be answered; missing responses are never scored as zero'; end if;
  score:=private.calculate_measurement_score(session_row.id);
  insert into public.measurement_results(session_id,patient_id,instrument_key,instrument_version,informant,observed_on,scoring_key,scoring_version,values,answered_counts,calculation_provenance)
  values(session_row.id,session_row.patient_id,session_row.instrument_key,session_row.instrument_version,session_row.informant,p_observed_on,session_row.definition_snapshot#>>'{scoring,key}',session_row.definition_snapshot#>>'{scoring,version}',score->'values',score->'counts',jsonb_build_object('method',score->>'method','definition_hash',session_row.definition_hash,'session_id',session_row.id,'calculated_at',now(),'missing_as_zero',false,'source','scoped_invitation','date_validated_server_side',true,'information_scope','clinician_only')) returning id into result_id;
  update public.measurement_sessions set status='submitted',submitted_at=now(),saved_at=now(),context=context||jsonb_build_object('observedOn',p_observed_on,'informationScope','clinician_only') where id=session_row.id;
  update public.measurement_requests set status='completed',completed_at=now() where id=session_row.request_id;
  update public.collection_invitations set used_at=now(),use_count=use_count+1 where id=invitation_row.id;
  insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label,visibility,source_context)
  values(session_row.patient_id,now(),'Measurement submitted',session_row.instrument_key||' response submitted by '||session_row.informant||'.','Scoped invitation','clinician_only',jsonb_build_object('sessionId',session_row.id,'resultId',result_id,'informant',session_row.informant,'informationScope','clinician_only'));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(null,session_row.patient_id,'invited_measurement_submitted',jsonb_build_object('invitation_id',invitation_row.id,'session_id',session_row.id,'result_id',result_id,'recipient_role',session_row.informant,'definition_hash',session_row.definition_hash,'date_validated_server_side',true,'information_scope','clinician_only'));
  return result_id;
end; $$;

-- Care-team withdrawal has a conservative and enforceable synthetic meaning:
-- it ends this invited guardian relationship and all future sharing through it.
create or replace function public.record_consent_event(
  p_patient_id uuid,p_subject_user_id uuid,p_purpose text,p_decision text,p_authority_basis text,
  p_scope jsonb default '{}'::jsonb,p_policy_document_id uuid default null,p_related_invitation_id uuid default null,p_supersedes_id uuid default null
) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; snapshot jsonb:='{}'::jsonb; actor public.profiles%rowtype; subject_id uuid:=coalesce(p_subject_user_id,auth.uid()); latest_id uuid; affected_relationships integer:=0;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.id is null or not private.can_use_app() then raise exception 'active account access required' using errcode='42501'; end if;
  if actor.role='admin' then raise exception 'administrators cannot record consent for users' using errcode='42501'; end if;
  if subject_id is distinct from auth.uid() then raise exception 'only the subject can record this consent decision' using errcode='42501'; end if;
  if p_purpose not in ('account_terms','privacy_collection','family_record_creation','care_team_access','questionnaire_participation','questionnaire_sharing','optional_email','optional_sms','research_contact','data_export') then raise exception 'unsupported consent purpose'; end if;
  if p_decision not in ('granted','declined','withdrawn','not_required') then raise exception 'unsupported consent decision'; end if;
  if p_decision in ('granted','withdrawn') and btrim(coalesce(p_authority_basis,''))='' then raise exception 'authority basis is required'; end if;
  if p_patient_id is not null then
    if actor.role='family' and not (exists(select 1 from public.guardian_relationships where patient_id=p_patient_id and guardian_id=auth.uid() and status='active') or (p_purpose='care_team_access' and p_related_invitation_id is not null and private.is_verified_identity() and exists(select 1 from public.patient_invitations invitation where invitation.id=p_related_invitation_id and invitation.patient_id=p_patient_id and invitation.status='pending' and invitation.expires_at>now() and invitation.invited_email=lower(coalesce(auth.jwt()->>'email',''))))) then raise exception 'active guardian or verified pending invitation authority required' using errcode='42501';
    elsif actor.role='clinician' and not private.is_patient_clinician(p_patient_id) then raise exception 'clinician patient relationship required' using errcode='42501';
    elsif actor.role not in ('family','clinician') then raise exception 'patient authority required' using errcode='42501'; end if;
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
  if p_patient_id is not null and actor.role='family' and p_purpose='care_team_access' and p_decision in ('declined','withdrawn') then
    update public.guardian_relationships set status='revoked',revoked_at=now() where patient_id=p_patient_id and guardian_id=auth.uid() and status='active';
    get diagnostics affected_relationships=row_count;
    update public.report_recipient_authorisations set revoked_at=coalesce(revoked_at,now()),revocation_reason='Care-team relationship withdrawn' where patient_id=p_patient_id and recipient_user_id=auth.uid() and revoked_at is null;
    update public.patient_invitations set status='cancelled',updated_at=now() where patient_id=p_patient_id and accepted_by=auth.uid() and status='accepted';
  end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'consent_event_recorded',jsonb_build_object('consent_event_id',result,'subject_user_id',subject_id,'purpose',p_purpose,'decision',p_decision,'supersedes_id',p_supersedes_id,'actor_role',actor.role,'future_operations_enforced',p_purpose in ('data_export','questionnaire_sharing','care_team_access'),'relationships_revoked',affected_relationships,'retention_unaffected',true));
  return result;
end; $$;

-- Proportionate, structured records for the remaining bounded care journey items.
create table public.care_activity_records (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  activity_type text not null check (activity_type in ('other_service','school_holiday','literacy_support','psychoeducation','parent_training')),
  title text not null check (btrim(title)<>''), status text not null check (status in ('planned','offered','in_progress','completed','declined','not_applicable')),
  occurred_on date not null, ended_on date, reported_by public.longitudinal_informant not null,
  detail text not null default '', contributor_id uuid not null references public.profiles(id) on delete restrict,
  source_kind text not null, source_record_key text not null unique, source_snapshot jsonb not null check (jsonb_typeof(source_snapshot)='object'),
  created_at timestamptz not null default now(), check (ended_on is null or ended_on>=occurred_on)
);
alter table public.care_activity_records enable row level security;
create policy care_activity_records_read on public.care_activity_records for select to authenticated using (
  private.is_patient_clinician(patient_id) or (reported_by<>'teacher' and private.can_access_patient(patient_id))
);
create trigger care_activity_records_immutable before update or delete on public.care_activity_records for each row execute function private.prevent_longitudinal_change();
revoke all on public.care_activity_records from public,anon,authenticated;
grant select on public.care_activity_records to authenticated;

create function public.record_care_activity(p_patient_id uuid,p_activity_type text,p_title text,p_status text,p_occurred_on date,p_ended_on date,p_reported_by public.longitudinal_informant,p_detail text default '') returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid; actor public.profiles%rowtype; snapshot jsonb;
begin
  actor:=private.require_patient_writer(p_patient_id,true);
  if actor.role='family' and p_reported_by<>'parent' then raise exception 'family entries must use parent informant' using errcode='42501'; end if;
  if p_occurred_on is null or p_occurred_on>current_date or btrim(coalesce(p_title,''))='' then raise exception 'valid care activity title and date required'; end if;
  snapshot:=jsonb_build_object('activityType',p_activity_type,'title',btrim(p_title),'status',p_status,'occurredOn',p_occurred_on,'endedOn',p_ended_on,'reportedBy',p_reported_by,'detail',coalesce(p_detail,''));
  insert into public.care_activity_records(patient_id,activity_type,title,status,occurred_on,ended_on,reported_by,detail,contributor_id,source_kind,source_record_key,source_snapshot)
  values(p_patient_id,p_activity_type,btrim(p_title),p_status,p_occurred_on,p_ended_on,p_reported_by,coalesce(p_detail,''),auth.uid(),case when actor.role='family' then 'family_entry' else 'clinician_entry' end,gen_random_uuid()::text,snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'care_activity_recorded',jsonb_build_object('record_id',result,'activity_type',p_activity_type,'status',p_status,'reported_by',p_reported_by));
  return result;
end; $$;

create table public.physical_monitoring_requirements (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  measurement_key text not null check (measurement_key in ('height','weight','blood_pressure','heart_rate')),
  schedule_status text not null check (schedule_status in ('scheduled','not_scheduled')),
  due_on date, rationale text not null default '', configured_by uuid not null references public.profiles(id) on delete restrict,
  configured_at timestamptz not null default now(), superseded_at timestamptz,
  check ((schedule_status='scheduled' and due_on is not null) or (schedule_status='not_scheduled' and due_on is null))
);
create unique index physical_monitoring_requirements_current on public.physical_monitoring_requirements(patient_id,measurement_key) where superseded_at is null;
alter table public.physical_monitoring_requirements enable row level security;
create policy physical_monitoring_requirements_read on public.physical_monitoring_requirements for select to authenticated using (private.can_access_patient(patient_id));
revoke all on public.physical_monitoring_requirements from public,anon,authenticated;
grant select on public.physical_monitoring_requirements to authenticated;

create function public.configure_physical_monitoring_requirement(p_patient_id uuid,p_measurement_key text,p_schedule_status text,p_due_on date,p_rationale text default '') returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid;
begin
  perform private.require_patient_writer(p_patient_id,false);
  update public.physical_monitoring_requirements set superseded_at=now() where patient_id=p_patient_id and measurement_key=p_measurement_key and superseded_at is null;
  insert into public.physical_monitoring_requirements(patient_id,measurement_key,schedule_status,due_on,rationale,configured_by)
  values(p_patient_id,p_measurement_key,p_schedule_status,p_due_on,btrim(coalesce(p_rationale,'')),auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'physical_monitoring_requirement_configured',jsonb_build_object('record_id',result,'measurement_key',p_measurement_key,'schedule_status',p_schedule_status,'due_on',p_due_on));
  return result;
end; $$;

create table public.patient_documents (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  title text not null check (btrim(title)<>''), classification text not null check (classification in ('source_evidence','clinical_correspondence','school_document','family_document','other')),
  mime_type text not null check (mime_type in ('application/pdf','text/plain')),
  original_filename text not null check (btrim(original_filename)<>''), content_base64 text not null check (octet_length(content_base64) between 4 and 3000000),
  content_sha256 text not null check (content_sha256 ~ '^[a-f0-9]{64}$'), byte_length integer not null check (byte_length between 1 and 2000000),
  source_date date, provenance jsonb not null check (jsonb_typeof(provenance)='object'), preserved_by uuid not null references public.profiles(id) on delete restrict,
  preserved_at timestamptz not null default now(), unique(patient_id,content_sha256)
);
alter table public.patient_documents enable row level security;
create policy patient_documents_clinician_read on public.patient_documents for select to authenticated using (private.is_patient_clinician(patient_id));
create trigger patient_documents_immutable before update or delete on public.patient_documents for each row execute function private.prevent_governance_history_change();
revoke all on public.patient_documents from public,anon,authenticated;
grant select(id,patient_id,title,classification,mime_type,original_filename,content_sha256,byte_length,source_date,provenance,preserved_by,preserved_at) on public.patient_documents to authenticated;

create function public.preserve_synthetic_patient_document(p_patient_id uuid,p_title text,p_classification text,p_mime_type text,p_original_filename text,p_content_base64 text,p_source_date date,p_provenance jsonb default '{}'::jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid; decoded bytea; digest text;
begin
  perform private.require_patient_writer(p_patient_id,false);
  if not exists(select 1 from public.patients where id=p_patient_id and is_synthetic) then raise exception 'document preservation is restricted to synthetic records' using errcode='42501'; end if;
  begin decoded:=decode(p_content_base64,'base64'); exception when others then raise exception 'valid base64 document content required'; end;
  if octet_length(decoded)<1 or octet_length(decoded)>2000000 then raise exception 'document size must be between 1 byte and 2 MB'; end if;
  if p_mime_type='application/pdf' and substring(decoded from 1 for 5)<>convert_to('%PDF-','UTF8') then raise exception 'PDF signature required'; end if;
  digest:=encode(extensions.digest(decoded,'sha256'),'hex');
  insert into public.patient_documents(patient_id,title,classification,mime_type,original_filename,content_base64,content_sha256,byte_length,source_date,provenance,preserved_by)
  values(p_patient_id,btrim(p_title),p_classification,p_mime_type,btrim(p_original_filename),p_content_base64,digest,octet_length(decoded),p_source_date,coalesce(p_provenance,'{}'::jsonb)||jsonb_build_object('syntheticOnly',true,'preservationMethod','immutable_database_artifact'),auth.uid())
  on conflict(patient_id,content_sha256) do nothing returning id into result;
  if result is null then raise exception 'duplicate document content'; end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'patient_document_preserved',jsonb_build_object('document_id',result,'classification',p_classification,'mime_type',p_mime_type,'content_sha256',digest,'byte_length',octet_length(decoded)));
  return result;
end; $$;

create function public.get_synthetic_patient_document(p_document_id uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare document public.patient_documents%rowtype;
begin
  select * into document from public.patient_documents where id=p_document_id;
  if document.id is null or not private.is_patient_clinician(document.patient_id) then raise exception 'document access denied' using errcode='42501'; end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),document.patient_id,'patient_document_downloaded',jsonb_build_object('document_id',document.id,'content_sha256',document.content_sha256));
  return jsonb_build_object('id',document.id,'title',document.title,'classification',document.classification,'mimeType',document.mime_type,'originalFilename',document.original_filename,'contentBase64',document.content_base64,'contentSha256',document.content_sha256,'byteLength',document.byte_length);
end; $$;

-- Account offboarding records custody for every patient relationship held by the account,
-- not only records originally created by that account.
create or replace function public.resolve_account_closure_request(p_request_id uuid,p_resolution text,p_note text default '') returns void
language plpgsql security definer set search_path='' as $$
declare item public.account_closure_requests%rowtype; subject_patient uuid; has_holder boolean; patient_ids uuid[];
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into item from public.account_closure_requests where id=p_request_id and status='pending';
  if item.id is null then raise exception 'pending closure request not found'; end if;
  select coalesce(array_agg(distinct patient_id),'{}'::uuid[]) into patient_ids from (
    select id as patient_id from public.patients where created_by=item.user_id
    union select patient_id from public.guardian_relationships where guardian_id=item.user_id
    union select patient_id from public.care_relationships where clinician_id=item.user_id
  ) affected;
  perform private.resolve_account_closure_request(p_request_id,p_resolution,p_note);
  if p_resolution='completed' then
    foreach subject_patient in array patient_ids loop
      select exists(select 1 from public.guardian_relationships where patient_id=subject_patient and status='active') or exists(select 1 from public.care_relationships where patient_id=subject_patient and status='active') into has_holder;
      insert into public.record_custody_events(patient_id,account_closure_request_id,custody_status,disposition_status,reason,recorded_by)
      values(subject_patient,item.id,case when has_holder then 'active_authorised_user' else 'administrative_hold' end,case when has_holder then 'retained' else 'lawful_disposition_pending' end,case when has_holder then 'Record retained with another active authorised user.' else 'No active authorised user remains. Record retained under administrative hold pending specialist custody, retention and lawful disposition review.' end,auth.uid());
    end loop;
    update public.report_recipient_authorisations set revoked_at=coalesce(revoked_at,now()),revocation_reason='Recipient account closed' where recipient_user_id=item.user_id and revoked_at is null;
  end if;
end; $$;

-- Bind approvals and immutable PDF artifacts to the current report renderer.
-- This function intentionally preserves the established review completion workflow.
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
  values(report.id,auth.uid(),approver.display_name,approved_time,'phase75f-v1',encode(extensions.digest(convert_to(report.content::text,'UTF8'),'sha256'),'hex'),encode(extensions.digest(convert_to(report.source_snapshot::text,'UTF8'),'sha256'),'hex'));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'review_report_approved',jsonb_build_object('report_id',report.id,'review_id',review.id,'audience',report.audience,'version',report.version,'approver_id',auth.uid(),'approved_at',approved_time,'renderer_version','phase75f-v1','amendment',report.supersedes_id is not null));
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

create or replace function private.store_approved_report_artifact(p_report_id uuid,p_pdf_base64 text,p_renderer_version text) returns text
language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; approval public.review_report_approval_snapshots%rowtype; decoded bytea; digest text;
begin
  select * into report from public.review_reports where id=p_report_id;
  select * into approval from public.review_report_approval_snapshots where report_id=p_report_id;
  if report.id is null or report.status<>'approved' or report.approved_by<>auth.uid() then raise exception 'approved report and approving clinician required' using errcode='42501'; end if;
  if approval.renderer_version is distinct from p_renderer_version or p_renderer_version<>'phase75f-v1' then raise exception 'approved renderer version does not match artifact'; end if;
  begin decoded:=decode(p_pdf_base64,'base64'); exception when others then raise exception 'invalid PDF artifact encoding'; end;
  if octet_length(decoded) not between 8 and 5000000 or substring(decoded from 1 for 5)<>convert_to('%PDF-','UTF8') or position(convert_to('%%EOF','UTF8') in decoded)=0 then raise exception 'valid PDF artifact required'; end if;
  digest:=encode(extensions.digest(decoded,'sha256'),'hex');
  insert into public.review_report_artifacts(report_id,pdf_base64,pdf_sha256,byte_length,renderer_version,created_by)
  values(p_report_id,p_pdf_base64,digest,octet_length(decoded),p_renderer_version,auth.uid());
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'approved_report_artifact_bound',jsonb_build_object('report_id',p_report_id,'renderer_version',p_renderer_version,'pdf_sha256',digest,'byte_length',octet_length(decoded)));
  return digest;
end; $$;

-- Final privileges remain RPC based.
revoke all on function public.get_approved_report_artifact(uuid),public.share_family_review_report(uuid,boolean),public.generate_review_outputs(uuid,date,jsonb,jsonb,jsonb),public.get_collection_invitation(text),public.start_invited_measurement_session(text,jsonb),public.submit_invited_measurement_session(text,date),public.record_consent_event(uuid,uuid,text,text,text,jsonb,uuid,uuid,uuid),public.record_care_activity(uuid,text,text,text,date,date,public.longitudinal_informant,text),public.configure_physical_monitoring_requirement(uuid,text,text,date,text),public.preserve_synthetic_patient_document(uuid,text,text,text,text,text,date,jsonb),public.get_synthetic_patient_document(uuid),public.resolve_account_closure_request(uuid,text,text) from public,anon,authenticated;
grant execute on function public.get_collection_invitation(text),public.start_invited_measurement_session(text,jsonb),public.submit_invited_measurement_session(text,date) to anon,authenticated;
grant execute on function public.get_approved_report_artifact(uuid),public.share_family_review_report(uuid,boolean),public.generate_review_outputs(uuid,date,jsonb,jsonb,jsonb),public.record_consent_event(uuid,uuid,text,text,text,jsonb,uuid,uuid,uuid),public.record_care_activity(uuid,text,text,text,date,date,public.longitudinal_informant,text),public.configure_physical_monitoring_requirement(uuid,text,text,date,text),public.preserve_synthetic_patient_document(uuid,text,text,text,text,text,date,jsonb),public.get_synthetic_patient_document(uuid),public.resolve_account_closure_request(uuid,text,text) to authenticated;

-- Keep the 15 contextual explanations accurate as the longitudinal interface evolves.
-- Review status remains in_review and no patient-specific interpretation is added.
update public.contextual_explanations set
  detailed_rationale='Repeated raw measurements provide longitudinal context. Monitor withholds historical centiles unless a verified server-controlled calculation and provenance record is available. A clinician-confirmed compatible measurement baseline may be displayed separately, but the software does not determine whether an individual change is clinically significant. Group-level findings do not predict an individual child''s course.',
  design_decisions=array['Compatible clinician-confirmed measurement baselines are labelled separately.','Unverified historical browser-calculated centiles are withheld.','Missing measurements are shown as not recorded, never assumed not due.']::text[],
  interface_locations=array['Physical health panel: dated raw weight records and provenance. Clinical review report, physical health section.']::text[]
where explanation_key='uc-01-weight-tracking';

update public.contextual_explanations set
  detailed_rationale='Guidelines recommend recording cardiovascular measurements before and during treatment. Monitor stores dated raw values and factual treatment context, identifies records captured before the first recorded medication start, and can display systolic and diastolic history. It does not classify readings, infer medication effects or determine clinical significance.',
  interface_locations=array['Physical health panel: dated blood pressure and heart rate records, pre-treatment context and factual blood pressure history. Clinical review report.']::text[]
where explanation_key='uc-03-blood-pressure-and-heart-rate';

update public.contextual_explanations set
  detailed_rationale='Longitudinal views can help a clinician review what was recorded before and after treatment events. Monitor keeps instruments, versions, scoring methods, informants and individual raters distinct and displays medication context for each observation date. It does not calculate treatment efficacy, attribute causality or recommend a medication decision.',
  design_decisions=array['Medication context is available for each compatible measurement point.','Treatment initiation, dose-change and cessation remain factual source-linked events.']::text[]
where explanation_key='uc-11-medication-history-and-outcome-charts';

insert into public.audit_events(actor_id,action,detail)
select id,'phase75f_integrity_boundary_applied',jsonb_build_object('synthetic_only',true,'report_recipient_authorisation',true,'teacher_notice_common_source',true,'care_team_withdrawal_enforced',true,'document_preservation_bounded',true)
from public.profiles where role='admin';
