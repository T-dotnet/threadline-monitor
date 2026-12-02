create function public.update_draft_report_assurance_snapshot(p_report_id uuid,p_content jsonb,p_source_snapshot jsonb) returns void
language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; review public.review_instances%rowtype;
begin
  select * into report from public.review_reports where id=p_report_id;
  if report.id is null then raise exception 'report not found' using errcode='P0002'; end if;
  select * into review from public.review_instances where id=report.review_id;
  perform private.require_patient_writer(report.patient_id,false);
  if review.reviewer_id<>auth.uid() or report.status<>'draft' then raise exception 'draft report update required' using errcode='42501'; end if;
  if p_content is null or jsonb_typeof(p_content)<>'object' or p_source_snapshot is null or jsonb_typeof(p_source_snapshot)<>'object' then raise exception 'report content and source snapshot objects are required'; end if;
  update public.review_reports
  set content=p_content,
      source_snapshot=p_source_snapshot,
      generation_provenance=coalesce(generation_provenance,'{}'::jsonb)||jsonb_build_object('rendererVersion','phase75b-v2','assuranceAmendment',true,'snapshotUpdatedAt',now()),
      updated_at=now()
  where id=p_report_id;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),report.patient_id,'draft_report_assurance_snapshot_updated',jsonb_build_object('report_id',report.id,'review_id',report.review_id,'audience',report.audience,'version',report.version,'renderer_version','phase75b-v2'));
end; $$;

revoke all on function public.update_draft_report_assurance_snapshot(uuid,jsonb,jsonb) from public,anon;
grant execute on function public.update_draft_report_assurance_snapshot(uuid,jsonb,jsonb) to authenticated;
