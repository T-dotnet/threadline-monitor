-- Phase 7.5G final corrections and demonstrator freeze preparation.
-- Synthetic data only. This migration does not alter approved report artifacts.

-- Keep entered-in-error physical records for provenance while excluding them from
-- current clinical views and future review snapshots.
alter table public.physical_health_measurements
  add column record_status text not null default 'active'
    check (record_status in ('active','entered_in_error')),
  add column correction_reason text not null default '',
  add column corrected_at timestamptz,
  add column corrected_by uuid references public.profiles(id) on delete restrict,
  add constraint physical_health_correction_complete check (
    (record_status='active' and correction_reason='' and corrected_at is null and corrected_by is null)
    or (record_status='entered_in_error' and btrim(correction_reason)<>'' and corrected_at is not null)
  );

alter table public.physical_health_measurements disable trigger physical_health_measurements_immutable;
with priya as (
  select id from public.patients where given_name='Priya' and is_synthetic=true
), targets as (
  select measurement.id,measurement.patient_id
  from public.physical_health_measurements measurement
  join priya on priya.id=measurement.patient_id
  where measurement.weight_kg=90 and measurement.record_status='active'
), corrected as (
  update public.physical_health_measurements measurement
  set record_status='entered_in_error',
      correction_reason='Phase 7.5G demonstrator correction: repeated synthetic QA weight entry excluded from current clinical views.',
      corrected_at=now(),
      corrected_by=null
  from targets
  where measurement.id=targets.id
  returning measurement.id,measurement.patient_id
)
insert into public.audit_events(actor_id,patient_id,action,detail)
select null,patient_id,'physical_health_record_marked_entered_in_error',
  jsonb_build_object('record_id',id,'reason','Repeated synthetic QA weight entry','source_record_retained',true,'approved_artifacts_unchanged',true)
from corrected;
alter table public.physical_health_measurements enable trigger physical_health_measurements_immutable;

create or replace function private.review_snapshot(p_patient_id uuid) returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object(
    'assembledAt',now(),'patientId',p_patient_id,
    'measurementResultIds',coalesce((select jsonb_agg(id order by observed_on) from public.measurement_results r where r.patient_id=p_patient_id and not exists(select 1 from public.measurement_result_corrections c where c.result_id=r.id)),'[]'::jsonb),
    'measurementRequestIds',coalesce((select jsonb_agg(id) from public.measurement_requests where patient_id=p_patient_id and status in ('issued','pending','in_progress','overdue')),'[]'::jsonb),
    'medicationEventIds',coalesce((select jsonb_agg(id order by occurred_on) from public.medication_events where patient_id=p_patient_id),'[]'::jsonb),
    'interventionEventIds',coalesce((select jsonb_agg(id order by occurred_on) from public.intervention_events where patient_id=p_patient_id),'[]'::jsonb),
    'tolerabilityIds',coalesce((select jsonb_agg(id order by observed_on) from public.tolerability_observations where patient_id=p_patient_id),'[]'::jsonb),
    'physicalHealthIds',coalesce((select jsonb_agg(id order by observed_on) from public.physical_health_measurements where patient_id=p_patient_id and record_status='active'),'[]'::jsonb),
    'goalIds',coalesce((select jsonb_agg(id) from public.personalised_goals where patient_id=p_patient_id),'[]'::jsonb),
    'observationIds',coalesce((select jsonb_agg(id order by observation_date) from public.everyday_observations where patient_id=p_patient_id),'[]'::jsonb)
  );
$$;

-- Withdrawal ends the active relationship and future recipient authority. The
-- accepted invitation remains an immutable historical fact and is not recast as
-- a cancelled invitation.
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
    if actor.role='family' and not (
      exists(select 1 from public.guardian_relationships where patient_id=p_patient_id and guardian_id=auth.uid() and status='active')
      or (p_purpose='care_team_access' and p_related_invitation_id is not null and private.is_verified_identity() and exists(
        select 1 from public.patient_invitations invitation where invitation.id=p_related_invitation_id and invitation.patient_id=p_patient_id and invitation.status='pending' and invitation.expires_at>now() and invitation.invited_email=lower(coalesce(auth.jwt()->>'email',''))
      ))
    ) then raise exception 'active guardian or verified pending invitation authority required' using errcode='42501';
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
  end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'consent_event_recorded',jsonb_build_object('consent_event_id',result,'subject_user_id',subject_id,'purpose',p_purpose,'decision',p_decision,'supersedes_id',p_supersedes_id,'actor_role',actor.role,'future_operations_enforced',p_purpose in ('data_export','questionnaire_sharing','care_team_access'),'relationships_revoked',affected_relationships,'accepted_invitation_history_retained',p_purpose='care_team_access' and p_decision in ('declined','withdrawn'),'retention_unaffected',true));
  return result;
end; $$;

insert into public.audit_events(actor_id,patient_id,action,detail)
select id,null,'phase75g_final_corrections_applied',jsonb_build_object('synthetic_only',true,'care_team_withdrawal_fixed',true,'entered_in_error_records_retained',true,'accepted_invitation_history_retained',true,'private_demonstrator_freeze',true)
from public.profiles where role='admin' order by created_at limit 1;
