create or replace function public.queue_report_availability_notification(p_report_id uuid)
returns uuid language plpgsql security definer set search_path='' as $$
declare report_row public.review_reports%rowtype; recipient_id uuid; template_key text; result uuid;
begin
  select * into report_row from public.review_reports where id=p_report_id;
  if report_row.id is null or report_row.status <> 'approved' or not private.can_access_patient(report_row.patient_id) then raise exception 'approved report access required' using errcode='42501'; end if;
  if report_row.audience='family' and report_row.sharing_status <> 'shared' then raise exception 'family report must be explicitly shared before notification'; end if;
  if report_row.audience='family' then
    select guardian_id into recipient_id from public.guardian_relationships where patient_id=report_row.patient_id and status='active' order by created_at limit 1;
    template_key := 'family_summary_available';
  else recipient_id := auth.uid(); template_key := 'clinical_report_available'; end if;
  result := private.queue_communication(template_key,'email','review_report',report_row.id::text,report_row.patient_id,recipient_id,report_row.audience::text,now(),jsonb_build_object('action_url','/'),report_row.id::text || ':availability:email:v' || report_row.version::text,true,auth.uid());
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report_row.patient_id,'report_availability_notification_queued',jsonb_build_object('report_id',report_row.id,'audience',report_row.audience,'communication_event_id',result,'explicit_action',true));
  return result;
end; $$;

create or replace function private.queue_profile_communication() returns trigger language plpgsql security definer set search_path='' as $$
declare key text;
begin
  if tg_op='INSERT' then key := case when new.role='clinician' then 'clinician_registration' else 'family_registration' end;
  elsif new.status is distinct from old.status and new.role='clinician' then
    key := case new.status when 'approved' then 'clinician_account_approved' when 'rejected' then 'clinician_account_rejected' when 'suspended' then 'clinician_account_suspended' else null end;
  end if;
  if key is not null then perform private.queue_communication(key,'email','account',new.id::text,null,new.id,new.role::text,now(),jsonb_build_object('display_name',new.display_name,'action_url','/'),new.id::text || ':' || key || ':' || coalesce(new.status::text,'created'),false,auth.uid()); end if;
  return new;
end; $$;

revoke all on function private.queue_profile_communication() from public, anon, authenticated;
