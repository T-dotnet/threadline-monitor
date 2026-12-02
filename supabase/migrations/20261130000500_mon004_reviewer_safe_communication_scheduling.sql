begin;

create or replace function public.schedule_due_communications(p_as_of date default current_date)
returns integer language plpgsql security definer set search_path='' as $$
declare
  request_row record;
  guardian_id uuid;
  preference public.notification_preferences%rowtype;
  queued integer := 0;
  event_id uuid;
  review_row record;
begin
  if not private.can_use_app() then
    raise exception 'application access required' using errcode='42501';
  end if;

  for request_row in
    select r.*
    from public.measurement_requests r
    where private.can_access_patient(r.patient_id)
      and not private.is_expert_reference_patient(r.patient_id,auth.uid())
      and r.status in ('issued','pending','in_progress','overdue')
  loop
    guardian_id := null;
    if request_row.respondent='parent' then
      select g.guardian_id into guardian_id
      from public.guardian_relationships g
      where g.patient_id=request_row.patient_id and g.status='active'
      order by g.created_at limit 1;
    end if;
    if guardian_id is not null then
      select * into preference from public.notification_preferences where user_id=guardian_id;
    else
      preference := null;
    end if;
    if request_row.status='overdue' or request_row.due_date < p_as_of then
      event_id := private.queue_communication('measurement_reminder_overdue','email','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date,'action_url','/'),request_row.id::text || ':overdue:email:' || p_as_of::text,true,auth.uid());
      queued := queued + 1;
      if coalesce(preference.sms_reminders_enabled,false) then
        perform private.queue_communication('measurement_reminder_overdue','sms','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date),request_row.id::text || ':overdue:sms:' || p_as_of::text,true,auth.uid());
        queued := queued + 1;
      end if;
    elsif request_row.due_date <= p_as_of + coalesce(preference.upcoming_days,3) then
      event_id := private.queue_communication('measurement_reminder_upcoming','email','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date,'action_url','/'),request_row.id::text || ':upcoming:email:' || p_as_of::text,true,auth.uid());
      queued := queued + 1;
      if coalesce(preference.sms_reminders_enabled,false) then
        perform private.queue_communication('measurement_reminder_upcoming','sms','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date),request_row.id::text || ':upcoming:sms:' || p_as_of::text,true,auth.uid());
        queued := queued + 1;
      end if;
    end if;
  end loop;

  for review_row in
    select p.id,p.next_review_date,g.guardian_id
    from public.patients p
    join public.guardian_relationships g on g.patient_id=p.id and g.status='active'
    where private.can_access_patient(p.id)
      and not private.is_expert_reference_patient(p.id,auth.uid())
      and p.next_review_date between p_as_of and p_as_of+7
  loop
    perform private.queue_communication('clinical_review_reminder','email','clinical_review',review_row.id::text,review_row.id,review_row.guardian_id,'family',now(),jsonb_build_object('review_date',review_row.next_review_date,'action_url','/'),review_row.id::text || ':review:email:' || review_row.next_review_date::text,true,auth.uid());
    queued := queued + 1;
  end loop;
  return queued;
end; $$;

revoke all on function public.schedule_due_communications(date) from public,anon;
grant execute on function public.schedule_due_communications(date) to authenticated;

comment on function public.schedule_due_communications(date) is
  'Repeat-safe user scheduler. Curated expert reference patients are excluded so reviewer refresh cannot attempt writes against protected records.';

commit;
