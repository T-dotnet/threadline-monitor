create or replace function private.prevent_approved_review_change() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if tg_op = 'DELETE' then
    if old.status::text in ('approved','revoked','superseded') then
      raise exception 'approved review records are immutable' using errcode='55000';
    end if;
    return old;
  end if;

  if tg_table_name = 'review_reports'
     and old.status::text = 'approved'
     and new.status::text = 'revoked'
     and (to_jsonb(new) - 'status' - 'revoked_at' - 'revocation_reason' - 'updated_at')
       = (to_jsonb(old) - 'status' - 'revoked_at' - 'revocation_reason' - 'updated_at') then
    return new;
  end if;

  if old.status::text in ('approved','revoked','superseded') then
    raise exception 'approved review records are immutable' using errcode='55000';
  end if;
  return new;
end; $$;

create or replace function public.revoke_review_report(p_report_id uuid, p_reason text) returns void
language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; patient_row public.patients%rowtype;
begin
  select * into report from public.review_reports where id=p_report_id;
  if report.id is null then raise exception 'review report not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(report.patient_id,false);
  select * into patient_row from public.patients where id=report.patient_id;
  if not patient_row.is_synthetic then raise exception 'report revocation is restricted to synthetic records' using errcode='42501'; end if;
  if report.status <> 'approved' then raise exception 'only an approved report can be revoked'; end if;
  if btrim(coalesce(p_reason,''))='' then raise exception 'revocation reason required'; end if;

  update public.review_reports
  set status='revoked', revoked_at=now(), revocation_reason=btrim(p_reason), updated_at=now()
  where id=p_report_id;

  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),report.patient_id,'review_report_revoked',jsonb_build_object(
    'report_id',report.id,'review_id',report.review_id,'version',report.version,
    'audience',report.audience,'reason',btrim(p_reason)
  ));
  insert into public.review_operational_events(patient_id,review_id,event_type,occurred_at,detail,recorded_by)
  values(report.patient_id,report.review_id,'report_revoked',now(),jsonb_build_object(
    'report_id',report.id,'version',report.version,'audience',report.audience,'reason',btrim(p_reason)
  ),auth.uid());
end; $$;

revoke all on function public.revoke_review_report(uuid,text) from public, anon;
grant execute on function public.revoke_review_report(uuid,text) to authenticated;
