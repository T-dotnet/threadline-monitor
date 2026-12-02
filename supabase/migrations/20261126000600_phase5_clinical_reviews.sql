create type public.review_lifecycle_status as enum ('planned','preparing','in_progress','draft_completed','approved','shared','amended','superseded','cancelled');
create type public.review_kind as enum ('baseline','treatment_initiation','treatment_optimisation','continuing_care','ad_hoc');
create type public.review_section_status as enum ('not_started','in_progress','reviewed','deferred','not_applicable');
create type public.review_audience as enum ('clinician','family');
create type public.review_report_status as enum ('draft','approved','revoked');

create table public.measurement_result_corrections (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  result_id uuid not null unique references public.measurement_results(id) on delete restrict,
  canonical_result_id uuid not null references public.measurement_results(id) on delete restrict,
  correction_type text not null check (correction_type = 'duplicate'), reason text not null,
  corrected_by uuid not null references public.profiles(id), corrected_at timestamptz not null default now(),
  check (result_id <> canonical_result_id)
);

create table public.review_configurations (
  id uuid primary key default gen_random_uuid(), configuration_key text not null, version integer not null check (version > 0),
  name text not null, provisional boolean not null default true, sections jsonb not null check (jsonb_typeof(sections) = 'array'),
  checklist jsonb not null check (jsonb_typeof(checklist) = 'array'), source_references jsonb not null default '[]'::jsonb,
  is_active boolean not null default false, created_at timestamptz not null default now(), unique(configuration_key, version)
);

create table public.review_instances (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  reviewer_id uuid not null references public.profiles(id), review_type public.review_kind not null,
  status public.review_lifecycle_status not null default 'planned', configuration_key text not null, configuration_version integer not null,
  scheduled_on date, started_at timestamptz, draft_completed_at timestamptz, approved_at timestamptz, cancelled_at timestamptz,
  previous_review_id uuid references public.review_instances(id) on delete restrict, supersedes_review_id uuid references public.review_instances(id) on delete restrict,
  preparation_snapshot jsonb not null check (jsonb_typeof(preparation_snapshot) = 'object'),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);

create table public.review_sections (
  id uuid primary key default gen_random_uuid(), review_id uuid not null references public.review_instances(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict, section_key text not null,
  status public.review_section_status not null default 'not_started', content jsonb not null default '{}'::jsonb check (jsonb_typeof(content) = 'object'),
  source_references jsonb not null default '[]'::jsonb check (jsonb_typeof(source_references) = 'array'),
  status_reason text not null default '', updated_by uuid not null references public.profiles(id), updated_at timestamptz not null default now(),
  unique(review_id, section_key)
);

create table public.care_plan_versions (
  id uuid primary key default gen_random_uuid(), patient_id uuid not null references public.patients(id) on delete restrict,
  review_id uuid not null references public.review_instances(id) on delete restrict, version integer not null check (version > 0),
  status text not null check (status in ('draft','approved','superseded','revoked')), content jsonb not null check (jsonb_typeof(content) = 'object'),
  source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'), created_by uuid not null references public.profiles(id),
  approved_by uuid references public.profiles(id), approved_at timestamptz, supersedes_id uuid references public.care_plan_versions(id) on delete restrict,
  created_at timestamptz not null default now(), unique(patient_id, version)
);

create table public.review_reports (
  id uuid primary key default gen_random_uuid(), review_id uuid not null references public.review_instances(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict, audience public.review_audience not null,
  version integer not null check (version > 0), status public.review_report_status not null default 'draft', title text not null,
  content jsonb not null check (jsonb_typeof(content) = 'object'), source_snapshot jsonb not null check (jsonb_typeof(source_snapshot) = 'object'),
  generation_provenance jsonb not null check (jsonb_typeof(generation_provenance) = 'object'), created_by uuid not null references public.profiles(id),
  approved_by uuid references public.profiles(id), approved_at timestamptz, supersedes_id uuid references public.review_reports(id) on delete restrict,
  revoked_at timestamptz, revocation_reason text not null default '', created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(review_id, audience, version)
);

create table public.report_delivery_records (
  id uuid primary key default gen_random_uuid(), report_id uuid not null references public.review_reports(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict, intended_recipient text not null,
  recipient_organisation text not null default '', patient_matching_snapshot jsonb not null check (jsonb_typeof(patient_matching_snapshot) = 'object'),
  status text not null check (status in ('prepared','synthetic_sent','acknowledged','failed','cancelled')),
  idempotency_key text not null unique, delivery_timestamp timestamptz, acknowledgement text, failure_detail text,
  created_by uuid not null references public.profiles(id), created_at timestamptz not null default now()
);

create table public.review_operational_events (
  id uuid primary key default gen_random_uuid(), review_id uuid not null references public.review_instances(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict, event_key text not null,
  section_key text, elapsed_seconds integer check (elapsed_seconds is null or elapsed_seconds >= 0),
  actor_id uuid not null references public.profiles(id), occurred_at timestamptz not null default now()
);

insert into public.review_configurations(configuration_key,version,name,provisional,sections,checklist,source_references,is_active)
values ('paediatric_adhd_review',1,'Provisional paediatric ADHD review',true,
  '[{"key":"preparation","label":"Review preparation"},{"key":"symptoms","label":"Symptoms and functioning"},{"key":"treatment","label":"Treatment and tolerability"},{"key":"physical","label":"Physical health"},{"key":"goals","label":"Goals and priorities"},{"key":"findings","label":"Clinical findings and decisions"},{"key":"actions","label":"Agreed actions and next review"},{"key":"report","label":"Review and approve report"}]'::jsonb,
  '[{"key":"measurement_received","label":"Measurement received"},{"key":"measurement_outstanding","label":"Measurement outstanding"},{"key":"physical_health_recorded","label":"Physical health measurement recorded"},{"key":"information_missing","label":"Information not available"}]'::jsonb,
  '["Dundee scientific foundation","ADMiRE functional benchmark","AADPA guideline reference; provisional pending clinical review"]'::jsonb,true);

alter table public.measurement_result_corrections enable row level security;
alter table public.review_configurations enable row level security;
alter table public.review_instances enable row level security;
alter table public.review_sections enable row level security;
alter table public.care_plan_versions enable row level security;
alter table public.review_reports enable row level security;
alter table public.report_delivery_records enable row level security;
alter table public.review_operational_events enable row level security;

create policy measurement_result_corrections_read on public.measurement_result_corrections for select to authenticated using (private.can_access_patient(patient_id));
create policy review_configurations_read on public.review_configurations for select to authenticated using (is_active or exists (select 1 from public.profiles where id=auth.uid() and role='admin'));
create policy review_instances_read on public.review_instances for select to authenticated using (private.can_access_patient(patient_id));
create policy review_sections_read on public.review_sections for select to authenticated using (private.can_access_patient(patient_id) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician'));
create policy care_plan_versions_read on public.care_plan_versions for select to authenticated using (private.can_access_patient(patient_id) and (exists(select 1 from public.profiles where id=auth.uid() and role='clinician') or status='approved'));
create policy review_reports_read on public.review_reports for select to authenticated using (private.can_access_patient(patient_id) and (exists(select 1 from public.profiles where id=auth.uid() and role='clinician') or (audience='family' and status='approved')));
create policy report_delivery_records_read on public.report_delivery_records for select to authenticated using (private.can_access_patient(patient_id) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician'));
create policy review_operational_events_read on public.review_operational_events for select to authenticated using (private.can_access_patient(patient_id) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician'));

revoke all on public.measurement_result_corrections, public.review_instances, public.review_sections, public.care_plan_versions, public.review_reports, public.report_delivery_records, public.review_operational_events from anon, authenticated;
grant select on public.measurement_result_corrections, public.review_instances, public.review_sections, public.care_plan_versions, public.review_reports, public.report_delivery_records, public.review_operational_events to authenticated;
grant select on public.review_configurations to authenticated;

create function private.prevent_approved_review_change() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if old.status::text in ('approved','revoked','superseded') then raise exception 'approved review records are immutable' using errcode='55000'; end if;
  return new;
end; $$;
create trigger care_plan_approved_immutable before update or delete on public.care_plan_versions for each row execute function private.prevent_approved_review_change();
create trigger review_report_approved_immutable before update or delete on public.review_reports for each row execute function private.prevent_approved_review_change();

create function public.correct_duplicate_measurement_result(p_result_id uuid, p_canonical_result_id uuid, p_reason text) returns uuid
language plpgsql security definer set search_path='' as $$
declare duplicate_row public.measurement_results%rowtype; canonical_row public.measurement_results%rowtype; patient_row public.patients%rowtype; result uuid;
begin
  select * into duplicate_row from public.measurement_results where id=p_result_id;
  select * into canonical_row from public.measurement_results where id=p_canonical_result_id;
  if duplicate_row.id is null or canonical_row.id is null then raise exception 'measurement result not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(duplicate_row.patient_id,false);
  select * into patient_row from public.patients where id=duplicate_row.patient_id;
  if not patient_row.is_synthetic then raise exception 'correction is restricted to synthetic records' using errcode='42501'; end if;
  if duplicate_row.patient_id <> canonical_row.patient_id or duplicate_row.instrument_key <> canonical_row.instrument_key or duplicate_row.instrument_version <> canonical_row.instrument_version or duplicate_row.informant <> canonical_row.informant or duplicate_row.observed_on <> canonical_row.observed_on or duplicate_row.scoring_key <> canonical_row.scoring_key or duplicate_row.scoring_version <> canonical_row.scoring_version or duplicate_row.values <> canonical_row.values then raise exception 'results are not exact duplicates'; end if;
  if btrim(coalesce(p_reason,''))='' then raise exception 'correction reason required'; end if;
  insert into public.measurement_result_corrections(patient_id,result_id,canonical_result_id,correction_type,reason,corrected_by)
  values(duplicate_row.patient_id,p_result_id,p_canonical_result_id,'duplicate',btrim(p_reason),auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),duplicate_row.patient_id,'measurement_result_corrected',jsonb_build_object('correction_id',result,'result_id',p_result_id,'canonical_result_id',p_canonical_result_id,'reason',btrim(p_reason)));
  return result;
end; $$;

create function private.review_snapshot(p_patient_id uuid) returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object(
    'assembledAt',now(),'patientId',p_patient_id,
    'measurementResultIds',coalesce((select jsonb_agg(id order by observed_on) from public.measurement_results r where r.patient_id=p_patient_id and not exists(select 1 from public.measurement_result_corrections c where c.result_id=r.id)),'[]'::jsonb),
    'measurementRequestIds',coalesce((select jsonb_agg(id) from public.measurement_requests where patient_id=p_patient_id and status in ('issued','pending','in_progress','overdue')),'[]'::jsonb),
    'medicationEventIds',coalesce((select jsonb_agg(id order by occurred_on) from public.medication_events where patient_id=p_patient_id),'[]'::jsonb),
    'interventionEventIds',coalesce((select jsonb_agg(id order by occurred_on) from public.intervention_events where patient_id=p_patient_id),'[]'::jsonb),
    'tolerabilityIds',coalesce((select jsonb_agg(id order by observed_on) from public.tolerability_observations where patient_id=p_patient_id),'[]'::jsonb),
    'physicalHealthIds',coalesce((select jsonb_agg(id order by observed_on) from public.physical_health_measurements where patient_id=p_patient_id),'[]'::jsonb),
    'goalIds',coalesce((select jsonb_agg(id) from public.personalised_goals where patient_id=p_patient_id),'[]'::jsonb),
    'observationIds',coalesce((select jsonb_agg(id order by observation_date) from public.everyday_observations where patient_id=p_patient_id),'[]'::jsonb)
  );
$$;

create function public.start_clinical_review(p_patient_id uuid, p_review_type public.review_kind, p_scheduled_on date default null) returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid; config public.review_configurations%rowtype; prior uuid;
begin
  perform private.require_patient_writer(p_patient_id,false);
  select * into config from public.review_configurations where configuration_key='paediatric_adhd_review' and is_active order by version desc limit 1;
  select id into prior from public.review_instances where patient_id=p_patient_id and status in ('approved','shared') order by approved_at desc nulls last limit 1;
  insert into public.review_instances(patient_id,reviewer_id,review_type,status,configuration_key,configuration_version,scheduled_on,started_at,previous_review_id,preparation_snapshot)
  values(p_patient_id,auth.uid(),p_review_type,'preparing',config.configuration_key,config.version,p_scheduled_on,now(),prior,private.review_snapshot(p_patient_id)) returning id into result;
  insert into public.review_operational_events(review_id,patient_id,event_key,actor_id) values(result,p_patient_id,'review_started',auth.uid());
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'clinical_review_started',jsonb_build_object('review_id',result,'review_type',p_review_type));
  return result;
end; $$;

create function public.save_review_section(p_review_id uuid, p_section_key text, p_status public.review_section_status, p_content jsonb, p_source_references jsonb default '[]'::jsonb, p_status_reason text default '') returns uuid
language plpgsql security definer set search_path='' as $$
declare review public.review_instances%rowtype; result uuid;
begin
  select * into review from public.review_instances where id=p_review_id;
  if review.id is null then raise exception 'review not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(review.patient_id,false);
  if review.reviewer_id <> auth.uid() or review.status in ('approved','shared','superseded','cancelled') then raise exception 'review is not editable' using errcode='42501'; end if;
  if p_status in ('deferred','not_applicable') and btrim(coalesce(p_status_reason,''))='' then raise exception 'status reason required'; end if;
  insert into public.review_sections(review_id,patient_id,section_key,status,content,source_references,status_reason,updated_by)
  values(review.id,review.patient_id,p_section_key,p_status,coalesce(p_content,'{}'::jsonb),coalesce(p_source_references,'[]'::jsonb),coalesce(p_status_reason,''),auth.uid())
  on conflict(review_id,section_key) do update set status=excluded.status,content=excluded.content,source_references=excluded.source_references,status_reason=excluded.status_reason,updated_by=auth.uid(),updated_at=now()
  returning id into result;
  update public.review_instances set status='in_progress',updated_at=now() where id=review.id and status in ('planned','preparing');
  insert into public.review_operational_events(review_id,patient_id,event_key,section_key,actor_id) values(review.id,review.patient_id,'section_saved',p_section_key,auth.uid());
  return result;
end; $$;

create function public.generate_review_outputs(p_review_id uuid, p_next_review_date date, p_care_plan jsonb, p_clinician_report jsonb, p_family_summary jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare review public.review_instances%rowtype; care_version integer; clinician_version integer; family_version integer; care_id uuid; clinician_id uuid; family_id uuid; provenance jsonb;
begin
  select * into review from public.review_instances where id=p_review_id;
  if review.id is null then raise exception 'review not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(review.patient_id,false);
  if review.reviewer_id <> auth.uid() or review.status in ('approved','shared','superseded','cancelled') then raise exception 'review is not editable' using errcode='42501'; end if;
  select coalesce(max(version),0)+1 into care_version from public.care_plan_versions where patient_id=review.patient_id;
  select coalesce(max(version),0)+1 into clinician_version from public.review_reports where review_id=review.id and audience='clinician';
  select coalesce(max(version),0)+1 into family_version from public.review_reports where review_id=review.id and audience='family';
  provenance := jsonb_build_object('method','deterministic_structured_synthesis','version','phase5-v1','externalService',false,'generatedAt',now(),'reviewConfiguration',jsonb_build_object('key',review.configuration_key,'version',review.configuration_version));
  insert into public.care_plan_versions(patient_id,review_id,version,status,content,source_snapshot,created_by) values(review.patient_id,review.id,care_version,'draft',p_care_plan,review.preparation_snapshot,auth.uid()) returning id into care_id;
  insert into public.review_reports(review_id,patient_id,audience,version,status,title,content,source_snapshot,generation_provenance,created_by) values(review.id,review.patient_id,'clinician',clinician_version,'draft','Clinical review report',p_clinician_report,review.preparation_snapshot,provenance,auth.uid()) returning id into clinician_id;
  insert into public.review_reports(review_id,patient_id,audience,version,status,title,content,source_snapshot,generation_provenance,created_by) values(review.id,review.patient_id,'family',family_version,'draft','Family review summary',p_family_summary,review.preparation_snapshot,provenance,auth.uid()) returning id into family_id;
  update public.review_instances set status='draft_completed',draft_completed_at=now(),updated_at=now() where id=review.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),review.patient_id,'review_outputs_generated',jsonb_build_object('review_id',review.id,'care_plan_id',care_id,'clinician_report_id',clinician_id,'family_report_id',family_id));
  return jsonb_build_object('carePlanId',care_id,'clinicianReportId',clinician_id,'familyReportId',family_id,'nextReviewDate',p_next_review_date);
end; $$;

create function public.approve_review_report(p_report_id uuid, p_next_review_date date default null) returns void
language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; review public.review_instances%rowtype; remaining integer;
begin
  select * into report from public.review_reports where id=p_report_id;
  if report.id is null then raise exception 'report not found' using errcode='P0002'; end if;
  select * into review from public.review_instances where id=report.review_id;
  perform private.require_patient_writer(report.patient_id,false);
  if review.reviewer_id <> auth.uid() or report.status <> 'draft' then raise exception 'draft report approval required' using errcode='42501'; end if;
  update public.review_reports set status='approved',approved_by=auth.uid(),approved_at=now(),updated_at=now() where id=report.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'review_report_approved',jsonb_build_object('report_id',report.id,'review_id',review.id,'audience',report.audience,'version',report.version));
  select count(*) into remaining from public.review_reports where review_id=review.id and status='draft';
  if remaining=0 then
    update public.care_plan_versions set status='approved',approved_by=auth.uid(),approved_at=now() where review_id=review.id and status='draft';
    update public.review_instances set status='approved',approved_at=now(),updated_at=now() where id=review.id;
    if p_next_review_date is not null then update public.patients set next_review_date=p_next_review_date where id=review.patient_id; end if;
    insert into public.clinical_reviews(patient_id,reviewed_on,summary,contributor_id,source_kind,source_record_key,source_snapshot) values(review.patient_id,current_date,'Phase 5 structured clinical review approved.',auth.uid(),'clinical_review_workflow',review.id::text,jsonb_build_object('reviewId',review.id,'reviewType',review.review_type,'approvedAt',now()));
    insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label) values(review.patient_id,now(),'Clinical review approved','The clinician approved the review, care plan and audience-specific reports.','Threadline Monitor review workflow');
    update public.patient_actions set status='complete',completed_at=now() where patient_id=review.patient_id and audience='clinician' and status='open';
    if p_next_review_date is not null then insert into public.patient_actions(patient_id,title,detail,due_date,audience) values(review.patient_id,'Prepare the next review','Review measurement completeness and relevant changes before the appointment.',p_next_review_date,'clinician'); end if;
    insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),review.patient_id,'clinical_review_approved',jsonb_build_object('review_id',review.id));
  end if;
end; $$;

create function public.create_report_amendment(p_report_id uuid) returns uuid
language plpgsql security definer set search_path='' as $$
declare prior public.review_reports%rowtype; result uuid; next_version integer;
begin
  select * into prior from public.review_reports where id=p_report_id;
  if prior.id is null then raise exception 'report not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(prior.patient_id,false);
  if prior.status <> 'approved' then raise exception 'approved report required'; end if;
  select max(version)+1 into next_version from public.review_reports where review_id=prior.review_id and audience=prior.audience;
  insert into public.review_reports(review_id,patient_id,audience,version,status,title,content,source_snapshot,generation_provenance,created_by,supersedes_id) values(prior.review_id,prior.patient_id,prior.audience,next_version,'draft',prior.title,prior.content,prior.source_snapshot,jsonb_set(prior.generation_provenance,'{amendmentCreatedAt}',to_jsonb(now())),auth.uid(),prior.id) returning id into result;
  update public.review_instances set status='amended',updated_at=now() where id=prior.review_id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),prior.patient_id,'review_report_amendment_created',jsonb_build_object('prior_report_id',prior.id,'new_report_id',result,'version',next_version));
  return result;
end; $$;

create function public.record_synthetic_report_delivery(p_report_id uuid, p_recipient text, p_organisation text, p_status text, p_idempotency_key text) returns uuid
language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; result uuid;
begin
  select * into report from public.review_reports where id=p_report_id;
  if report.id is null or report.status <> 'approved' or report.audience <> 'clinician' then raise exception 'approved clinician report required'; end if;
  perform private.require_patient_writer(report.patient_id,false);
  insert into public.report_delivery_records(report_id,patient_id,intended_recipient,recipient_organisation,patient_matching_snapshot,status,idempotency_key,delivery_timestamp,created_by)
  values(report.id,report.patient_id,btrim(p_recipient),coalesce(p_organisation,''),jsonb_build_object('patientId',report.patient_id,'synthetic',true),p_status,p_idempotency_key,case when p_status='synthetic_sent' then now() else null end,auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'synthetic_report_delivery_recorded',jsonb_build_object('delivery_id',result,'report_id',report.id,'status',p_status));
  return result;
end; $$;

grant execute on function public.correct_duplicate_measurement_result(uuid,uuid,text), public.start_clinical_review(uuid,public.review_kind,date), public.save_review_section(uuid,text,public.review_section_status,jsonb,jsonb,text), public.generate_review_outputs(uuid,date,jsonb,jsonb,jsonb), public.approve_review_report(uuid,date), public.create_report_amendment(uuid), public.record_synthetic_report_delivery(uuid,text,text,text,text) to authenticated;
