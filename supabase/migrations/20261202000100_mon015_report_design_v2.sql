create table public.report_sharing_authorisations (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  purpose text not null check (purpose='school_progress_summary'),
  recipient_name text not null check (btrim(recipient_name)<>''),
  granted_by_name text not null check (btrim(granted_by_name)<>''),
  scope text[] not null check ('school_progress_summary'=any(scope)),
  include_social_functioning boolean not null default false,
  status text not null check (status in ('granted','revoked')),
  supersedes_id uuid references public.report_sharing_authorisations(id) on delete restrict,
  recorded_by uuid not null references public.profiles(id) on delete restrict,
  recorded_at timestamptz not null default now(),
  expires_at timestamptz,
  reason text not null default '',
  check (expires_at is null or expires_at>recorded_at)
);
create index report_sharing_authorisations_current_idx on public.report_sharing_authorisations(patient_id,purpose,recorded_at desc);
alter table public.report_sharing_authorisations enable row level security;
create policy report_sharing_authorisations_read on public.report_sharing_authorisations for select to authenticated using (private.can_access_patient(patient_id));
revoke all on public.report_sharing_authorisations from public,anon,authenticated;
grant select on public.report_sharing_authorisations to authenticated;

create function public.record_school_report_authorisation(
  p_patient_id uuid,p_recipient_name text,p_granted_by_name text,p_include_social_functioning boolean,
  p_expires_at timestamptz default null,p_reason text default ''
) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; prior uuid;
begin
  perform private.require_patient_writer(p_patient_id,false);
  if btrim(p_recipient_name)='' or btrim(p_granted_by_name)='' then raise exception 'school and authorising family member are required'; end if;
  select id into prior from public.report_sharing_authorisations where patient_id=p_patient_id and purpose='school_progress_summary' order by recorded_at desc limit 1;
  insert into public.report_sharing_authorisations(patient_id,purpose,recipient_name,granted_by_name,scope,include_social_functioning,status,supersedes_id,recorded_by,expires_at,reason)
  values(p_patient_id,'school_progress_summary',btrim(p_recipient_name),btrim(p_granted_by_name),array['school_progress_summary'],coalesce(p_include_social_functioning,false),'granted',prior,auth.uid(),p_expires_at,btrim(coalesce(p_reason,''))) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'school_report_authorisation_recorded',jsonb_build_object('authorisation_id',result,'recipient_name',btrim(p_recipient_name),'include_social_functioning',coalesce(p_include_social_functioning,false),'expires_at',p_expires_at));
  return result;
end $$;

create function public.revoke_school_report_authorisation(p_authorisation_id uuid,p_reason text) returns uuid
language plpgsql security definer set search_path='' as $$
declare source public.report_sharing_authorisations%rowtype; result uuid;
begin
  select * into source from public.report_sharing_authorisations where id=p_authorisation_id;
  if source.id is null then raise exception 'school report authorisation not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(source.patient_id,false);
  if btrim(coalesce(p_reason,''))='' then raise exception 'revocation reason required'; end if;
  insert into public.report_sharing_authorisations(patient_id,purpose,recipient_name,granted_by_name,scope,include_social_functioning,status,supersedes_id,recorded_by,reason)
  values(source.patient_id,source.purpose,source.recipient_name,source.granted_by_name,source.scope,source.include_social_functioning,'revoked',source.id,auth.uid(),btrim(p_reason)) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),source.patient_id,'school_report_authorisation_revoked',jsonb_build_object('authorisation_id',source.id,'revocation_event_id',result,'reason',btrim(p_reason)));
  return result;
end $$;

create function private.validate_mon015_report(report public.review_reports) returns void
language plpgsql security definer set search_path='' as $$
declare auth_row public.report_sharing_authorisations%rowtype; auth_id uuid; latest_id uuid;
begin
  if report.document_type='primary_care_update' then
    if btrim(coalesce(report.content#>>'{practice,name}',''))='' or btrim(coalesce(report.content#>>'{gp,name}',''))='' or btrim(coalesce(report.content#>>'{gp,address}',''))='' or btrim(coalesce(report.content->>'gpSummary',''))='' then
      raise exception 'GP progress report requires practice, GP addressee and clinician-authored GP summary';
    end if;
  elsif report.document_type='discharge_summary' then
    if btrim(coalesce(report.content#>>'{transfer,receivingClinician}',''))='' or btrim(coalesce(report.content#>>'{transfer,receivingService}',''))='' or btrim(coalesce(report.content#>>'{transfer,reason}',''))='' or btrim(coalesce(report.content#>>'{transfer,summary}',''))='' or btrim(coalesce(report.content#>>'{transfer,date}',''))='' then
      raise exception 'transfer or discharge report requires receiving care, reason, summary and date';
    end if;
  elsif report.document_type='school_monitoring_summary' then
    begin auth_id:=(report.content#>>'{schoolConsent,authorisationId}')::uuid; exception when others then raise exception 'valid school report authorisation is required'; end;
    select * into auth_row from public.report_sharing_authorisations where id=auth_id and patient_id=report.patient_id;
    select id into latest_id from public.report_sharing_authorisations where patient_id=report.patient_id and purpose='school_progress_summary' order by recorded_at desc limit 1;
    if auth_row.id is null or latest_id is distinct from auth_row.id or auth_row.status<>'granted' or (auth_row.expires_at is not null and auth_row.expires_at<=now()) then raise exception 'current purpose-specific school report authorisation is required' using errcode='42501'; end if;
    if report.content#>>'{school,schoolName}' is distinct from auth_row.recipient_name then raise exception 'school recipient does not match the recorded authorisation'; end if;
    if btrim(coalesce(report.content#>>'{school,yearLevel}',''))='' or btrim(coalesce(report.content#>>'{school,clinicianNote}',''))='' then raise exception 'school, year level and clinician note are required'; end if;
    if coalesce((report.content#>>'{schoolConsent,includeSocialFunctioning}')::boolean,false) and not auth_row.include_social_functioning then raise exception 'social functioning sharing is not authorised' using errcode='42501'; end if;
  end if;
end $$;
revoke all on function private.validate_mon015_report(public.review_reports) from public;

create or replace function public.approve_review_report_with_artifact(p_report_id uuid,p_next_review_date date,p_pdf_base64 text,p_renderer_version text) returns text
language plpgsql security definer set search_path='' as $$
declare digest text; report_row public.review_reports%rowtype;
begin
  select * into report_row from public.review_reports where id=p_report_id;
  if report_row.id is null then raise exception 'report not found' using errcode='P0002'; end if;
  perform private.validate_mon015_report(report_row);
  perform public.approve_review_report(p_report_id,p_next_review_date);
  digest:=private.store_approved_report_artifact(p_report_id,p_pdf_base64,p_renderer_version);
  return digest;
end $$;

revoke all on function public.record_school_report_authorisation(uuid,text,text,boolean,timestamptz,text),public.revoke_school_report_authorisation(uuid,text) from public,anon;
grant execute on function public.record_school_report_authorisation(uuid,text,text,boolean,timestamptz,text),public.revoke_school_report_authorisation(uuid,text) to authenticated;

update public.report_templates set is_active=false where report_type in ('clinical_review','family_summary','primary_care_update','discharge_summary','school_monitoring_summary');
insert into public.report_templates(template_key,version,report_type,title,audience,sections,optional_appendices,review_status,provisional,is_active) values
('clinical-review',3,'clinical_review','Clinical Review Report','clinician','["clinical_summary","findings","actions","measurement_history","treatment","tolerability","physical_health","goals","strengths","provenance"]','["sleep","child_perspective","services"]','in_review',true,true),
('family-summary',3,'family_summary','Family Review Summary','family','["discussion","progress","goals","actions","next_review"]','[]','in_review',true,true),
('primary-care-update',3,'primary_care_update','GP Progress Letter','clinician','["addressee","gp_summary","treatment","monitoring","physical_health","plan"]','[]','in_review',true,true),
('discharge-summary',3,'discharge_summary','Transfer of Care Summary','clinician','["transfer_route","reason","care_summary","treatment","handover","measurement_history","physical_health","goals","strengths"]','[]','in_review',true,true),
('school-monitoring-summary',4,'school_monitoring_summary','School Progress Summary','clinician','["authorisation","strengths","school_goals","school_functioning","supports","clinician_note","requests"]','[]','in_review',true,true)
on conflict(template_key,version) do update set title=excluded.title,sections=excluded.sections,optional_appendices=excluded.optional_appendices,review_status=excluded.review_status,provisional=excluded.provisional,is_active=true;

insert into public.audit_events(actor_id,action,detail)
select id,'mon015_report_design_v2_controls_installed',jsonb_build_object('school_reports_fail_closed',true,'social_functioning_default',false,'design_version','2.0') from public.profiles where role='admin';
