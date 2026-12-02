-- Goal D4C bounded feature closure. Existing report artifacts and approved bytes remain immutable.

alter table public.resource_shares
  add column completed_at timestamptz,
  add column completed_by uuid references public.profiles(id) on delete restrict,
  add constraint resource_share_completion_paired check ((completed_at is null)=(completed_by is null));

create or replace function public.share_clinical_resource(p_patient_id uuid,p_resource_id uuid,p_note text default '') returns uuid
language plpgsql security definer set search_path='' as $$
declare actor public.profiles; resource public.clinical_resources; result uuid;
begin
  actor:=private.require_patient_writer(p_patient_id,false);
  select * into resource from public.clinical_resources where id=p_resource_id and is_active;
  if resource.id is null then raise exception 'active resource not found'; end if;
  insert into public.resource_shares(patient_id,resource_id,shared_by,note,status,shared_at,withdrawn_at,completed_at,completed_by)
  values(p_patient_id,resource.id,auth.uid(),coalesce(p_note,''),'shared',now(),null,null,null)
  on conflict(patient_id,resource_id) do update set shared_by=auth.uid(),note=excluded.note,status='shared',shared_at=now(),withdrawn_at=null,completed_at=null,completed_by=null
  returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),p_patient_id,'clinical_resource_shared',jsonb_build_object('share_id',result,'resource_id',resource.id,'resource_key',resource.resource_key,'version',resource.version,'sharing_permission',resource.sharing_permission));
  return result;
end $$;

create function public.complete_shared_clinical_resource(p_share_id uuid) returns void
language plpgsql security definer set search_path='' as $$
declare share public.resource_shares%rowtype; actor public.profiles;
begin
  select * into share from public.resource_shares where id=p_share_id for update;
  if share.id is null or share.status<>'shared' then raise exception 'active resource share not found'; end if;
  actor:=private.require_patient_writer(share.patient_id,true);
  if actor.role<>'family' then raise exception 'family access required' using errcode='42501'; end if;
  if share.completed_at is null then
    update public.resource_shares set completed_at=now(),completed_by=auth.uid() where id=share.id;
    insert into public.audit_events(actor_id,patient_id,action,detail)
    values(auth.uid(),share.patient_id,'clinical_resource_completed',jsonb_build_object('share_id',share.id,'resource_id',share.resource_id,'recorded_as','reviewed'));
  end if;
end $$;

revoke all on function public.complete_shared_clinical_resource(uuid) from public,anon;
grant execute on function public.complete_shared_clinical_resource(uuid) to authenticated;

-- E-06 changes the title of future report versions only. Internal report identifiers are retained.
update public.report_templates set is_active=false where report_type='school_monitoring_summary';
insert into public.report_templates(template_key,version,report_type,title,audience,sections,optional_appendices,review_status,provisional,is_active)
select template_key,3,report_type,'School Progress Summary',audience,sections,optional_appendices,review_status,provisional,true
from public.report_templates where report_type='school_monitoring_summary' order by version desc limit 1;

create function public.save_invited_teacher_school_supports(p_token text,p_supports text) returns void
language plpgsql security definer set search_path='' as $$
declare invitation_row public.collection_invitations%rowtype; session_row public.measurement_sessions%rowtype; cleaned text:=btrim(coalesce(p_supports,''));
begin
  invitation_row:=private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.recipient_role<>'teacher' or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at<=now() then raise exception 'teacher invitation is invalid or unavailable' using errcode='42501'; end if;
  if char_length(cleaned)>2000 then raise exception 'school supports must not exceed 2000 characters'; end if;
  select * into session_row from public.measurement_sessions where invitation_id=invitation_row.id and status in ('draft','in_progress') for update;
  if session_row.id is null then raise exception 'active invited session not found'; end if;
  update public.measurement_sessions set assistance=(assistance-'schoolSupports'-'schoolSupportsRecordedAt')||case when cleaned='' then '{}'::jsonb else jsonb_build_object('schoolSupports',cleaned,'schoolSupportsRecordedAt',now()) end,saved_at=now() where id=session_row.id;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(null,session_row.patient_id,'teacher_school_supports_recorded',jsonb_build_object('invitation_id',invitation_row.id,'session_id',session_row.id,'has_supports',cleaned<>'','information_scope','clinician_only'));
end $$;

revoke all on function public.save_invited_teacher_school_supports(text,text) from public;
grant execute on function public.save_invited_teacher_school_supports(text,text) to anon,authenticated;

create table public.availability_alerts (
  id uuid primary key default gen_random_uuid(),
  component text not null check (component in ('application','database','background_processing')),
  status text not null check (status in ('open','resolved')),
  safe_reason text not null check (safe_reason ~ '^[a-z0-9_]{2,80}$'),
  transport_mode text not null default 'synthetic' check (transport_mode='synthetic'),
  delivery_status text not null default 'recorded' check (delivery_status='recorded'),
  opened_at timestamptz not null default now(),
  last_detected_at timestamptz not null default now(),
  resolved_at timestamptz,
  check (resolved_at is null or status='resolved')
);
create unique index availability_alert_one_open_per_component on public.availability_alerts(component) where status='open';
alter table public.availability_alerts enable row level security;
create policy availability_alert_admin_read on public.availability_alerts for select to authenticated using (private.is_admin());
revoke all on public.availability_alerts from public,anon,authenticated;
grant select on public.availability_alerts to authenticated;

create function public.record_scheduled_availability(p_component text,p_status text,p_safe_reason text) returns jsonb
language plpgsql security definer set search_path='' as $$
declare current_alert public.availability_alerts%rowtype; result_action text:='none';
begin
  if coalesce(current_setting('request.jwt.claim.role',true),'')<>'service_role' then raise exception 'service role required' using errcode='42501'; end if;
  if p_component not in ('application','database','background_processing') or p_status not in ('healthy','unavailable') or p_safe_reason !~ '^[a-z0-9_]{2,80}$' then raise exception 'invalid availability result'; end if;
  insert into public.operational_health_snapshots(component,status,check_kind,safe_detail,recorded_by)
  values(p_component,p_status,'scheduled_availability',jsonb_build_object('reason',p_safe_reason,'contains_patient_data',false),null);
  select * into current_alert from public.availability_alerts where component=p_component and status='open' for update;
  if p_status='unavailable' and current_alert.id is null then
    insert into public.availability_alerts(component,status,safe_reason) values(p_component,'open',p_safe_reason);
    result_action:='opened';
  elsif p_status='unavailable' then
    update public.availability_alerts set last_detected_at=now(),safe_reason=p_safe_reason where id=current_alert.id;
    result_action:='deduplicated';
  elsif current_alert.id is not null then
    update public.availability_alerts set status='resolved',resolved_at=now() where id=current_alert.id;
    result_action:='resolved';
  end if;
  return jsonb_build_object('action',result_action,'transport','synthetic','containsPatientData',false);
end $$;
revoke all on function public.record_scheduled_availability(text,text,text) from public,anon,authenticated;
grant execute on function public.record_scheduled_availability(text,text,text) to service_role;
