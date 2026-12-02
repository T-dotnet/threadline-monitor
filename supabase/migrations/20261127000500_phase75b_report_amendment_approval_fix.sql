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
  values(report.id,auth.uid(),approver.display_name,approved_time,'phase75b-v2',encode(extensions.digest(convert_to(report.content::text,'UTF8'),'sha256'),'hex'),encode(extensions.digest(convert_to(report.source_snapshot::text,'UTF8'),'sha256'),'hex'));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'review_report_approved',jsonb_build_object('report_id',report.id,'review_id',review.id,'audience',report.audience,'version',report.version,'approver_id',auth.uid(),'approved_at',approved_time,'renderer_version','phase75b-v2','amendment',report.supersedes_id is not null));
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

revoke all on function public.approve_review_report(uuid,date) from public,anon;
grant execute on function public.approve_review_report(uuid,date) to authenticated;
