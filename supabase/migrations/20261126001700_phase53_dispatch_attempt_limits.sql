create or replace function public.process_communication_queue(p_limit integer default 30)
returns integer language plpgsql security definer set search_path='' as $$
declare
  settings public.communication_settings%rowtype;
  event_row public.communication_events%rowtype;
  processed integer := 0;
  email_processed integer := 0;
  sms_processed integer := 0;
  email_attempts_today integer;
  sms_attempts_today integer;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into settings from public.communication_settings where id for update;
  select
    count(*) filter(where e.channel='email'),
    count(*) filter(where e.channel='sms')
  into email_attempts_today,sms_attempts_today
  from public.communication_attempts a
  join public.communication_events e on e.id=a.event_id
  where (a.attempted_at at time zone settings.timezone)::date=(now() at time zone settings.timezone)::date;
  for event_row in
    select * from public.communication_events
    where status='queued' and scheduled_for<=now()
    order by scheduled_for,id for update skip locked limit 1000
  loop
    exit when processed >= least(greatest(p_limit,1),30);
    if event_row.channel='email' and email_attempts_today+email_processed >= settings.email_daily_limit then continue; end if;
    if event_row.channel='sms' and sms_attempts_today+sms_processed >= settings.sms_daily_limit then continue; end if;
    if settings.environment_mode='synthetic' then
      update public.communication_events set status='simulated_delivered',attempt_count=attempt_count+1,delivered_at=now(),provider_reference='synthetic-'||id::text,updated_at=now() where id=event_row.id;
      insert into public.communication_attempts(event_id,attempt_number,provider,outcome,provider_reference,response_metadata) values(event_row.id,event_row.attempt_count+1,'synthetic','simulated_delivered','synthetic-'||event_row.id::text,'{"external_delivery":false}'::jsonb);
    else raise exception 'restricted test delivery must be processed through the authenticated Worker'; end if;
    processed := processed+1;
    if event_row.channel='email' then email_processed:=email_processed+1; else sms_processed:=sms_processed+1; end if;
  end loop;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(
    auth.uid(),null,'communication_queue_processed',
    jsonb_build_object('processed',processed,'email_processed',email_processed,'sms_processed',sms_processed,'email_daily_limit',settings.email_daily_limit,'sms_daily_limit',settings.sms_daily_limit,'quota_basis','dispatch_attempts','mode',settings.environment_mode,'external_delivery',false)
  );
  return processed;
end; $$;

create or replace function public.claim_communication_events(p_limit integer default 30)
returns setof public.communication_events language plpgsql security definer set search_path='' as $$
declare
  settings public.communication_settings%rowtype;
  email_attempts_today integer;
  sms_attempts_today integer;
  email_remaining integer;
  sms_remaining integer;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into settings from public.communication_settings where id for update;
  if settings.environment_mode <> 'restricted_test' or settings.production_delivery_enabled then raise exception 'restricted test mode required'; end if;
  select
    count(*) filter(where channel='email'),
    count(*) filter(where channel='sms')
  into email_attempts_today,sms_attempts_today
  from (
    select e.channel
    from public.communication_attempts a
    join public.communication_events e on e.id=a.event_id
    where (a.attempted_at at time zone settings.timezone)::date=(now() at time zone settings.timezone)::date
    union all
    select e.channel
    from public.communication_events e
    where e.status='dispatching'
      and (e.updated_at at time zone settings.timezone)::date=(now() at time zone settings.timezone)::date
  ) quota_use;
  email_remaining:=greatest(0,settings.email_daily_limit-email_attempts_today);
  sms_remaining:=greatest(0,settings.sms_daily_limit-sms_attempts_today);
  if email_remaining+sms_remaining=0 then return; end if;
  return query
    with eligible as materialized (
      select e.id,e.channel,e.scheduled_for from public.communication_events e
      where (e.status='queued' and e.scheduled_for<=now()) or (e.status='dispatching' and e.next_attempt_at<now())
      order by e.scheduled_for,e.id for update skip locked limit 1000
    ), ranked as (
      select id,channel,scheduled_for,row_number() over(partition by channel order by scheduled_for,id) as channel_position from eligible
    ), claimed as (
      select id from ranked
      where (channel='email' and channel_position<=email_remaining) or (channel='sms' and channel_position<=sms_remaining)
      order by scheduled_for,id limit least(greatest(p_limit,1),30)
    )
    update public.communication_events e set status='dispatching',next_attempt_at=now()+interval '10 minutes',updated_at=now()
    from claimed where e.id=claimed.id returning e.*;
end; $$;
