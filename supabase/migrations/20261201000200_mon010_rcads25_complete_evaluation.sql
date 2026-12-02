-- MON-010 complete RCADS-25 synthetic evaluation workflow.
-- Questionnaire wording and norm tables remain in the controlled definition package outside Git.

alter table public.participation_notices drop constraint if exists participation_notices_audience_check;
alter table public.participation_notices add constraint participation_notices_audience_check check (audience in ('teacher','child'));

with notice(content) as (values (
  'Taking part is your choice. This secure link is limited to one synthetic questionnaire. Your answers are shared with the requesting clinician and authorised clinical care team. They are not automatically included in a family report. You can stop before submitting. Monitor is not continuously watched, so tell a trusted adult if anything is worrying or upsetting you.'::text
))
insert into public.participation_notices(notice_key,version,audience,content,content_hash,status,effective_at)
select 'youth_participation',1,'child',content,encode(extensions.digest(convert_to(content,'UTF8'),'sha256'),'hex'),'active',now() from notice;

alter table public.collection_invitations
  add column participation_context jsonb not null default '{}'::jsonb check (jsonb_typeof(participation_context)='object');

update public.instrument_catalogue set
  technical_status='validated', licensing_status='approved_with_limits', clinical_status='restricted',
  lifecycle_status=case when availability='synthetic_only' then 'synthetic_testing' else 'pending_clinical_review' end,
  outstanding_issues='["Private synthetic expert evaluation only until the general clinical, safety, privacy and regulatory release gates are complete.","Do not add automated interpretation, thresholds or alerts without approved clinical governance."]'::jsonb,
  updated_at=now()
where family_key='rcads25';

update public.instrument_licensing_records set
  permission_status='approved_with_limits',
  approved_products='["Monitor private synthetic expert evaluation"]'::jsonb,
  approved_intended_uses='["Private synthetic expert evaluation","Electronic questionnaire administration","Authoritative scoring and longitudinal display"]'::jsonb,
  digital_reproduction_rights='Authorised for the controlled Monitor synthetic evaluation implementation. Restricted source content remains outside Git and public evidence.',
  scoring_rights='Authoritative UCLA raw-score and published T-score methodology may be used in the controlled synthetic evaluation implementation.',
  outstanding_questions='["Commercial clinical release remains subject to the general Monitor release gates and any use beyond the confirmed permission scope."]'::jsonb,
  responsible_person='Product owner', last_verified_on=current_date, updated_at=now()
where family_key='rcads25';

create function public.configure_measurement_plan_item(
  p_plan_id uuid,p_instrument_definition_id uuid,p_informant text,p_cadence text,
  p_interval_days integer,p_due_offset_days integer,p_reason text
) returns uuid language plpgsql security definer set search_path='' as $$
declare plan_row public.measurement_plans%rowtype; prior_version public.measurement_plan_versions%rowtype;
  definition_row public.instrument_definitions%rowtype; next_version integer; next_version_id uuid;
begin
  select * into plan_row from public.measurement_plans where id=p_plan_id for update;
  if plan_row.id is null or not private.can_manage_care_team(plan_row.patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if plan_row.status='completed' then raise exception 'completed measurement plans cannot be revised'; end if;
  select * into definition_row from public.instrument_definitions where id=p_instrument_definition_id and is_active and availability_scope='synthetic_only';
  if definition_row.id is null then raise exception 'active synthetic evaluation definition required'; end if;
  if not ((definition_row.definition->'eligibleInformants')?p_informant) then raise exception 'informant is not eligible for this definition'; end if;
  if p_cadence not in ('ad_hoc','review','monthly','quarterly') then raise exception 'unsupported evaluation cadence'; end if;
  if p_interval_days is not null and p_interval_days<=0 then raise exception 'interval must be positive'; end if;
  if p_due_offset_days not between 0 and 365 then raise exception 'due offset is outside the supported range'; end if;
  if btrim(coalesce(p_reason,''))='' then raise exception 'a plan change reason is required'; end if;
  select * into prior_version from public.measurement_plan_versions where plan_id=p_plan_id and version=plan_row.current_version;
  next_version:=plan_row.current_version+1;
  update public.measurement_plan_versions set effective_to=current_date where id=prior_version.id and effective_to is null;
  insert into public.measurement_plan_versions(plan_id,patient_id,version,profile_key,profile_version,status,effective_from,reason,created_by,stage_key)
  values(p_plan_id,plan_row.patient_id,next_version,prior_version.profile_key,prior_version.profile_version,plan_row.status,current_date,btrim(p_reason),auth.uid(),prior_version.stage_key)
  returning id into next_version_id;
  insert into public.measurement_plan_items(plan_version_id,instrument_definition_id,informant,cadence,interval_days,due_offset_days,is_enabled)
    select next_version_id,instrument_definition_id,informant,cadence,interval_days,due_offset_days,is_enabled
    from public.measurement_plan_items where plan_version_id=prior_version.id;
  insert into public.measurement_plan_items(plan_version_id,instrument_definition_id,informant,cadence,interval_days,due_offset_days,is_enabled)
  values(next_version_id,p_instrument_definition_id,p_informant,p_cadence,p_interval_days,p_due_offset_days,true)
  on conflict(plan_version_id,instrument_definition_id,informant) do update set
    cadence=excluded.cadence,interval_days=excluded.interval_days,due_offset_days=excluded.due_offset_days,is_enabled=true;
  update public.measurement_plans set current_version=next_version,updated_at=now() where id=p_plan_id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),plan_row.patient_id,'measurement_plan_item_configured',jsonb_build_object(
    'plan_id',p_plan_id,'version',next_version,'definition_id',p_instrument_definition_id,'instrument_key',definition_row.instrument_key,
    'instrument_version',definition_row.instrument_version,'informant',p_informant,'cadence',p_cadence,'interval_days',p_interval_days,
    'due_offset_days',p_due_offset_days,'reason',btrim(p_reason),'synthetic_evaluation',true));
  return next_version_id;
end $$;

create function public.create_child_collection_invitation(
  p_request_id uuid,p_expires_at timestamptz,p_grade_band text,p_norm_gender text,
  p_guardian_consent_reference text,p_reason text
) returns text language plpgsql security definer set search_path='' as $$
declare request_row public.measurement_requests%rowtype; definition_row public.instrument_definitions%rowtype;
  patient_is_synthetic boolean; token text; result uuid;
begin
  select * into request_row from public.measurement_requests where id=p_request_id for update;
  if request_row.id is null or not private.can_manage_care_team(request_row.patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if request_row.respondent<>'child' then raise exception 'a child measurement request is required'; end if;
  select is_synthetic into patient_is_synthetic from public.patients where id=request_row.patient_id;
  if patient_is_synthetic is not true then raise exception 'youth participation is restricted to synthetic evaluation records' using errcode='42501'; end if;
  if private.patient_has_guardian_authorisation(request_row.patient_id,'questionnaire_sharing') is not true then raise exception 'current guardian questionnaire sharing authorisation is required' using errcode='42501'; end if;
  if btrim(coalesce(p_guardian_consent_reference,''))='' then raise exception 'guardian consent record reference is required'; end if;
  if btrim(coalesce(p_reason,''))='' then raise exception 'participation reason is required'; end if;
  if request_row.status not in ('issued','pending','in_progress','overdue') then raise exception 'request is not open for invitation'; end if;
  if p_expires_at<=now() or p_expires_at>now()+interval '30 days' then raise exception 'invitation expiry must be within 30 days'; end if;
  if exists(select 1 from public.collection_invitations where request_id=p_request_id and revoked_at is null and used_at is null) then raise exception 'an active invitation already exists'; end if;
  select * into definition_row from public.instrument_definitions where id=request_row.instrument_definition_id and is_active and availability_scope='synthetic_only';
  if definition_row.id is null or not ((definition_row.definition->'eligibleInformants')?'child') then raise exception 'active youth definition is unavailable'; end if;
  if definition_row.definition#>>'{scoring,method}'='rcads25_raw_tscore' and (p_grade_band not in ('3-4','5-6','7-8','9-10','11-12') or p_norm_gender not in ('boys','girls')) then raise exception 'RCADS-25 requires a governed norm reference selection'; end if;
  token:=encode(extensions.gen_random_bytes(32),'hex');
  insert into public.collection_invitations(request_id,patient_id,recipient_role,token_hash,token_hint,expires_at,created_by,participation_context)
  values(p_request_id,request_row.patient_id,'child',encode(extensions.digest(token,'sha256'),'hex'),left(token,8),p_expires_at,auth.uid(),jsonb_build_object(
    'evaluationScope','private_synthetic','rcads25Norm',jsonb_build_object('gradeBand',p_grade_band,'normGender',p_norm_gender),
    'guardianConsentReference',btrim(p_guardian_consent_reference),'createdReason',btrim(p_reason),'informationScope','clinician_only'))
  returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),request_row.patient_id,'child_collection_invitation_created',jsonb_build_object(
    'invitation_id',result,'request_id',p_request_id,'recipient_role','child','expires_at',p_expires_at,'sharing_authorisation_checked',true,
    'guardian_consent_reference',btrim(p_guardian_consent_reference),'norm_reference_recorded',definition_row.definition#>>'{scoring,method}'='rcads25_raw_tscore','synthetic_evaluation',true));
  return token;
end $$;

create or replace function public.get_collection_invitation(p_token text) returns jsonb
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; request_row public.measurement_requests%rowtype;
  session_row public.measurement_sessions%rowtype; definition_row public.instrument_definitions%rowtype;
  patient_name text; requester_name text; response_rows jsonb; notice_row public.participation_notices%rowtype;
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
  select coalesce(jsonb_agg(jsonb_build_object('itemKey',response.item_key,'state',response.state,'rawValue',response.raw_value,'savedAt',response.saved_at) order by response.saved_at),'[]'::jsonb)
  into response_rows from public.measurement_responses response where response.session_id=session_row.id;
  if invitation_row.recipient_role='teacher' then select * into notice_row from public.participation_notices where notice_key='teacher_participation' and status='active'; end if;
  if invitation_row.recipient_role='child' then select * into notice_row from public.participation_notices where notice_key='youth_participation' and status='active'; end if;
  update public.collection_invitations set last_accessed_at=now() where id=invitation_row.id;
  return jsonb_build_object('invitationId',invitation_row.id,'requestId',request_row.id,'patientGivenName',patient_name,'requestedBy',requester_name,
    'recipientRole',invitation_row.recipient_role,'recipientDescription','The requesting clinician and authorised clinical care team','expiresAt',invitation_row.expires_at,
    'status',request_row.status,'definition',definition_row.definition,'sessionId',session_row.id,'sessionStatus',session_row.status,'savedAt',session_row.saved_at,
    'responses',response_rows,'participationNotice',case when notice_row.notice_key is null then null else jsonb_build_object('key',notice_row.notice_key,'version',notice_row.version,'content',notice_row.content,'contentHash',notice_row.content_hash) end);
end $$;

create or replace function public.start_invited_measurement_session(p_token text,p_assistance jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; request_row public.measurement_requests%rowtype;
  definition_row public.instrument_definitions%rowtype; informant_row public.external_informants%rowtype;
  notice_row public.participation_notices%rowtype; patient_is_synthetic boolean; result uuid; completion_mode text; entered_by text;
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
  select * into request_row from public.measurement_requests where id=invitation_row.request_id for update;
  select is_synthetic into patient_is_synthetic from public.patients where id=request_row.patient_id;
  if patient_is_synthetic is not true then raise exception 'external evaluation collection is restricted to synthetic records' using errcode='42501'; end if;
  if private.patient_has_guardian_authorisation(request_row.patient_id,'questionnaire_sharing') is not true then raise exception 'questionnaire sharing authorisation is no longer current' using errcode='42501'; end if;
  if request_row.status not in ('issued','pending','in_progress','overdue') then raise exception 'request is not open'; end if;
  if invitation_row.recipient_role='teacher' then
    select * into notice_row from public.participation_notices where notice_key='teacher_participation' and status='active';
    if notice_row.notice_key is null or coalesce((p_assistance->>'participationNoticeAcknowledged')::boolean,false) is not true
      or (p_assistance->>'participationNoticeVersion')::integer is distinct from notice_row.version
      or p_assistance->>'participationNoticeHash' is distinct from notice_row.content_hash then raise exception 'current teacher participation notice acknowledgement is required' using errcode='42501'; end if;
    select * into informant_row from public.external_informants where id=invitation_row.external_informant_id and patient_id=invitation_row.patient_id and status='active';
    if informant_row.id is null then raise exception 'active scoped teacher identity is required' using errcode='42501'; end if;
  elsif invitation_row.recipient_role='child' then
    select * into notice_row from public.participation_notices where notice_key='youth_participation' and status='active';
    if notice_row.notice_key is null or invitation_row.participation_context->>'evaluationScope'<>'private_synthetic'
      or coalesce((p_assistance->>'assentConfirmed')::boolean,false) is not true
      or coalesce((p_assistance->>'sharingAcknowledged')::boolean,false) is not true
      or coalesce((p_assistance->>'participationNoticeAcknowledged')::boolean,false) is not true
      or (p_assistance->>'participationNoticeVersion')::integer is distinct from notice_row.version
      or p_assistance->>'participationNoticeHash' is distinct from notice_row.content_hash then raise exception 'current youth assent and participation acknowledgement are required' using errcode='42501'; end if;
  else raise exception 'unsupported invitation role' using errcode='42501'; end if;
  select id into result from public.measurement_sessions where invitation_id=invitation_row.id and status in ('draft','in_progress');
  if result is not null then return result; end if;
  select * into definition_row from public.instrument_definitions where id=request_row.instrument_definition_id and is_active and availability_scope='synthetic_only';
  if definition_row.id is null or not ((definition_row.definition->'eligibleInformants')?invitation_row.recipient_role) then raise exception 'active eligible definition not found'; end if;
  if definition_row.definition#>>'{scoring,method}'='rcads25_raw_tscore' and (
    invitation_row.participation_context#>>'{rcads25Norm,gradeBand}' not in ('3-4','5-6','7-8','9-10','11-12')
    or invitation_row.participation_context#>>'{rcads25Norm,normGender}' not in ('boys','girls')) then raise exception 'governed RCADS-25 norm reference is required'; end if;
  insert into public.measurement_sessions(patient_id,request_id,instrument_key,instrument_version,definition_hash,definition_snapshot,informant,contributor_id,invitation_id,external_informant_id,contributor_label,assistance,context)
  values(request_row.patient_id,request_row.id,request_row.instrument_key,request_row.instrument_version,definition_row.content_hash,definition_row.definition,
    invitation_row.recipient_role,null,invitation_row.id,informant_row.id,case when invitation_row.recipient_role='child' then 'Youth self-report' else informant_row.display_label end,
    p_assistance,invitation_row.participation_context||jsonb_build_object('source','scoped_invitation','purpose',request_row.request_kind,'externalInformantId',informant_row.id,'informationScope','clinician_only','completionMode',completion_mode)) returning id into result;
  if invitation_row.recipient_role='teacher' then
    insert into public.teacher_participation_acceptances(invitation_id,session_id,notice_key,notice_version,notice_content_hash,acceptance_context)
    values(invitation_row.id,result,notice_row.notice_key,notice_row.version,notice_row.content_hash,p_assistance);
  end if;
  update public.measurement_requests set status='in_progress' where id=request_row.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(null,request_row.patient_id,'invited_measurement_started',jsonb_build_object(
    'invitation_id',invitation_row.id,'session_id',result,'recipient_role',invitation_row.recipient_role,'external_informant_id',informant_row.id,
    'notice_key',notice_row.notice_key,'notice_version',notice_row.version,'notice_content_hash',notice_row.content_hash,'completion_mode',completion_mode,
    'responses_entered_by',entered_by,'assistant_role',p_assistance->>'assistantRole','assistance_type',p_assistance->>'assistanceType','wording_unchanged',true,
    'assent_confirmed',case when invitation_row.recipient_role='child' then true else null end,'synthetic_evaluation',true));
  return result;
end $$;

create or replace function public.submit_invited_measurement_session(p_token text,p_observed_on date) returns uuid
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; session_row public.measurement_sessions%rowtype;
  request_row public.measurement_requests%rowtype; patient_dob date; missing_count integer; result_id uuid; score jsonb; method text;
begin
  invitation_row:=private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at<=now() then raise exception 'invitation is invalid or unavailable' using errcode='42501'; end if;
  select * into session_row from public.measurement_sessions where invitation_id=invitation_row.id for update;
  select * into request_row from public.measurement_requests where id=invitation_row.request_id;
  select date_of_birth into patient_dob from public.patients where id=session_row.patient_id;
  if session_row.id is null or session_row.status not in ('draft','in_progress') then raise exception 'invited session cannot be submitted'; end if;
  if p_observed_on is null or p_observed_on>current_date or (patient_dob is not null and p_observed_on<patient_dob) or p_observed_on<coalesce(request_row.issued_at::date,invitation_row.created_at::date)-30 then raise exception 'measurement date is outside the permitted collection period'; end if;
  if session_row.informant='teacher' and not exists(select 1 from public.teacher_participation_acceptances where session_id=session_row.id) then raise exception 'teacher participation acceptance evidence is required'; end if;
  method:=session_row.definition_snapshot#>>'{scoring,method}';
  if method='rcads25_raw_tscore' then
    select count(*) into missing_count from jsonb_array_elements(session_row.definition_snapshot->'items') item where not exists(
      select 1 from public.measurement_responses response where response.session_id=session_row.id and response.item_key=item->>'key' and response.state in ('answered','nil','not_collected'));
  else
    select count(*) into missing_count from jsonb_array_elements(session_row.definition_snapshot->'items') item where not exists(select 1 from public.measurement_responses response where response.session_id=session_row.id and response.item_key=item->>'key') or ((item->>'required')::boolean and not exists(select 1 from public.measurement_responses response where response.session_id=session_row.id and response.item_key=item->>'key' and response.state='answered'));
  end if;
  if missing_count>0 then raise exception 'all items require an answer or an explicit permitted missing-response state; missing responses are never scored as zero'; end if;
  score:=private.calculate_measurement_score(session_row.id);
  insert into public.measurement_results(session_id,patient_id,instrument_key,instrument_version,informant,observed_on,scoring_key,scoring_version,values,answered_counts,calculation_provenance)
  values(session_row.id,session_row.patient_id,session_row.instrument_key,session_row.instrument_version,session_row.informant,p_observed_on,
    session_row.definition_snapshot#>>'{scoring,key}',session_row.definition_snapshot#>>'{scoring,version}',score->'values',score->'counts',
    jsonb_build_object('method',score->>'method','definition_hash',session_row.definition_hash,'session_id',session_row.id,'calculated_at',now(),'missing_as_zero',false,'source','scoped_invitation','date_validated_server_side',true,'information_scope','clinician_only')||coalesce(score->'provenance','{}'::jsonb)) returning id into result_id;
  update public.measurement_sessions set status='submitted',submitted_at=now(),saved_at=now(),context=context||jsonb_build_object('observedOn',p_observed_on,'informationScope','clinician_only') where id=session_row.id;
  update public.measurement_requests set status='completed',completed_at=now() where id=session_row.request_id;
  update public.collection_invitations set used_at=now(),use_count=use_count+1 where id=invitation_row.id;
  insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label,visibility,source_context)
  values(session_row.patient_id,now(),'Measurement submitted',session_row.instrument_key||' response submitted by '||session_row.informant||'.','Scoped invitation','clinician_only',jsonb_build_object('sessionId',session_row.id,'resultId',result_id,'informant',session_row.informant,'informationScope','clinician_only'));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(null,session_row.patient_id,'invited_measurement_submitted',jsonb_build_object(
    'invitation_id',invitation_row.id,'session_id',session_row.id,'result_id',result_id,'recipient_role',session_row.informant,'definition_hash',session_row.definition_hash,
    'scoring_method',method,'date_validated_server_side',true,'information_scope','clinician_only','synthetic_evaluation',true));
  return result_id;
end $$;

create or replace function private.enforce_rcads25_collection_boundary() returns trigger
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; patient_is_synthetic boolean;
begin
  if new.invitation_id is not null and new.definition_snapshot#>>'{scoring,method}'='rcads25_raw_tscore' then
    select * into invitation_row from public.collection_invitations where id=new.invitation_id;
    select is_synthetic into patient_is_synthetic from public.patients where id=new.patient_id;
    if patient_is_synthetic is not true or invitation_row.recipient_role<>'child' or invitation_row.participation_context->>'evaluationScope'<>'private_synthetic'
      or invitation_row.participation_context#>>'{rcads25Norm,gradeBand}' not in ('3-4','5-6','7-8','9-10','11-12')
      or invitation_row.participation_context#>>'{rcads25Norm,normGender}' not in ('boys','girls') then
      raise exception 'invited RCADS-25 collection requires the governed synthetic youth pathway' using errcode='42501';
    end if;
  end if;
  return new;
end $$;

drop policy if exists measurement_sessions_read on public.measurement_sessions;
create policy measurement_sessions_read on public.measurement_sessions for select to authenticated using (
  private.is_patient_clinician(patient_id) or (informant not in ('teacher','child') and private.can_access_patient(patient_id))
);
drop policy if exists measurement_responses_read on public.measurement_responses;
create policy measurement_responses_read on public.measurement_responses for select to authenticated using (
  exists(select 1 from public.measurement_sessions session where session.id=session_id and (private.is_patient_clinician(session.patient_id) or (session.informant not in ('teacher','child') and private.can_access_patient(session.patient_id))))
);
drop policy if exists measurement_results_read on public.measurement_results;
create policy measurement_results_read on public.measurement_results for select to authenticated using (
  private.is_patient_clinician(patient_id) or (informant not in ('teacher','child') and private.can_access_patient(patient_id))
);

revoke all on function public.configure_measurement_plan_item(uuid,uuid,text,text,integer,integer,text),
  public.create_child_collection_invitation(uuid,timestamptz,text,text,text,text),
  public.get_collection_invitation(text),public.start_invited_measurement_session(text,jsonb),public.submit_invited_measurement_session(text,date)
from public,anon;
grant execute on function public.configure_measurement_plan_item(uuid,uuid,text,text,integer,integer,text),
  public.create_child_collection_invitation(uuid,timestamptz,text,text,text,text) to authenticated;
grant execute on function public.get_collection_invitation(text),public.start_invited_measurement_session(text,jsonb),public.submit_invited_measurement_session(text,date) to anon,authenticated;

comment on function public.create_child_collection_invitation(uuid,timestamptz,text,text,text,text) is
  'Creates a one-use synthetic youth questionnaire link after clinician authority, guardian sharing authorisation and governed norm context checks. It does not enable real-patient collection.';
