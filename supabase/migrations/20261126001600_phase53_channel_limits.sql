alter table public.communication_settings
  add column email_daily_limit integer not null default 25 check (email_daily_limit between 1 and 25),
  add column sms_daily_limit integer not null default 5 check (sms_daily_limit between 0 and 5);

update public.communication_settings
set email_daily_limit=least(daily_send_limit,25), sms_daily_limit=5, daily_send_limit=least(daily_send_limit,25)+5;

create function public.set_communication_test_controls(p_mode text, p_allowlist text[], p_email_daily_limit integer, p_sms_daily_limit integer)
returns void language plpgsql security definer set search_path='' as $$
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_mode not in ('synthetic','restricted_test') then raise exception 'production delivery cannot be enabled through this demonstrator'; end if;
  if p_email_daily_limit not between 1 and 25 then raise exception 'email daily limit must be between 1 and 25'; end if;
  if p_sms_daily_limit not between 0 and 5 then raise exception 'SMS daily limit must be between 0 and 5'; end if;
  update public.communication_settings set
    environment_mode=p_mode,
    approved_recipient_allowlist=coalesce(p_allowlist,'{}'),
    email_daily_limit=p_email_daily_limit,
    sms_daily_limit=p_sms_daily_limit,
    daily_send_limit=p_email_daily_limit+p_sms_daily_limit,
    updated_by=auth.uid(),updated_at=now()
  where id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(
    auth.uid(),null,'communication_environment_updated',
    jsonb_build_object('mode',p_mode,'allowlist_count',coalesce(array_length(p_allowlist,1),0),'email_daily_limit',p_email_daily_limit,'sms_daily_limit',p_sms_daily_limit)
  );
end; $$;

create or replace function public.set_communication_test_mode(p_mode text, p_allowlist text[], p_daily_limit integer)
returns void language plpgsql security definer set search_path='' as $$
declare sms_limit integer;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_mode not in ('synthetic','restricted_test') then raise exception 'production delivery cannot be enabled through this demonstrator'; end if;
  if p_daily_limit not between 1 and 25 then raise exception 'email daily limit must be between 1 and 25'; end if;
  select sms_daily_limit into sms_limit from public.communication_settings where id;
  update public.communication_settings set
    environment_mode=p_mode,
    approved_recipient_allowlist=coalesce(p_allowlist,'{}'),
    email_daily_limit=p_daily_limit,
    daily_send_limit=p_daily_limit+coalesce(sms_limit,5),
    updated_by=auth.uid(),updated_at=now()
  where id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(
    auth.uid(),null,'communication_environment_updated',
    jsonb_build_object('mode',p_mode,'allowlist_count',coalesce(array_length(p_allowlist,1),0),'email_daily_limit',p_daily_limit,'sms_daily_limit',coalesce(sms_limit,5))
  );
end; $$;

create function public.set_communication_provider_status(p_email_status text, p_sms_status text, p_australian_processing_status text, p_sender_domain text, p_sms_sender_id text)
returns void language plpgsql security definer set search_path='' as $$
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_email_status not in ('unconfigured','configured','verified','suspended') then raise exception 'invalid email provider status'; end if;
  if p_sms_status not in ('unconfigured','configured','verified','suspended') then raise exception 'invalid SMS provider status'; end if;
  if p_australian_processing_status not in ('unconfirmed','confirmed','not_available') then raise exception 'invalid Australian processing status'; end if;
  update public.communication_settings set
    email_provider_status=p_email_status,
    sms_provider_status=p_sms_status,
    australian_processing_status=p_australian_processing_status,
    sender_domain=left(coalesce(p_sender_domain,''),240),
    sms_sender_id=left(coalesce(p_sms_sender_id,''),40),
    updated_by=auth.uid(),updated_at=now()
  where id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(
    auth.uid(),null,'communication_provider_status_updated',
    jsonb_build_object('email_status',p_email_status,'sms_status',p_sms_status,'australian_processing_status',p_australian_processing_status,'sender_domain',left(coalesce(p_sender_domain,''),240),'sms_sender_configured',coalesce(p_sms_sender_id,'')<>'')
  );
end; $$;

create or replace function public.process_communication_queue(p_limit integer default 30)
returns integer language plpgsql security definer set search_path='' as $$
declare
  settings public.communication_settings%rowtype;
  event_row public.communication_events%rowtype;
  processed integer := 0;
  email_processed integer := 0;
  sms_processed integer := 0;
  email_sent_today integer;
  sms_sent_today integer;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into settings from public.communication_settings where id;
  select
    count(*) filter(where channel='email'),
    count(*) filter(where channel='sms')
  into email_sent_today,sms_sent_today
  from public.communication_events
  where (delivered_at at time zone settings.timezone)::date=(now() at time zone settings.timezone)::date
    and status in ('simulated_delivered','provider_accepted','delivered');
  for event_row in
    select * from public.communication_events
    where status='queued' and scheduled_for<=now()
    order by scheduled_for,id for update skip locked limit 1000
  loop
    exit when processed >= least(greatest(p_limit,1),30);
    if event_row.channel='email' and email_sent_today+email_processed >= settings.email_daily_limit then continue; end if;
    if event_row.channel='sms' and sms_sent_today+sms_processed >= settings.sms_daily_limit then continue; end if;
    if settings.environment_mode='synthetic' then
      update public.communication_events set status='simulated_delivered',attempt_count=attempt_count+1,delivered_at=now(),provider_reference='synthetic-'||id::text,updated_at=now() where id=event_row.id;
      insert into public.communication_attempts(event_id,attempt_number,provider,outcome,provider_reference,response_metadata) values(event_row.id,event_row.attempt_count+1,'synthetic','simulated_delivered','synthetic-'||event_row.id::text,'{"external_delivery":false}'::jsonb);
    else raise exception 'restricted test delivery must be processed through the authenticated Worker'; end if;
    processed := processed+1;
    if event_row.channel='email' then email_processed:=email_processed+1; else sms_processed:=sms_processed+1; end if;
  end loop;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(
    auth.uid(),null,'communication_queue_processed',
    jsonb_build_object('processed',processed,'email_processed',email_processed,'sms_processed',sms_processed,'email_daily_limit',settings.email_daily_limit,'sms_daily_limit',settings.sms_daily_limit,'mode',settings.environment_mode,'external_delivery',false)
  );
  return processed;
end; $$;

create or replace function public.claim_communication_events(p_limit integer default 30)
returns setof public.communication_events language plpgsql security definer set search_path='' as $$
declare
  settings public.communication_settings%rowtype;
  email_sent_today integer;
  sms_sent_today integer;
  email_remaining integer;
  sms_remaining integer;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into settings from public.communication_settings where id;
  if settings.environment_mode <> 'restricted_test' or settings.production_delivery_enabled then raise exception 'restricted test mode required'; end if;
  select
    count(*) filter(where channel='email'),
    count(*) filter(where channel='sms')
  into email_sent_today,sms_sent_today
  from public.communication_events
  where (delivered_at at time zone settings.timezone)::date=(now() at time zone settings.timezone)::date
    and status in ('simulated_delivered','provider_accepted','delivered');
  email_remaining:=greatest(0,settings.email_daily_limit-email_sent_today);
  sms_remaining:=greatest(0,settings.sms_daily_limit-sms_sent_today);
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

revoke all on function public.set_communication_test_controls(text,text[],integer,integer) from public,anon,authenticated;
revoke all on function public.set_communication_provider_status(text,text,text,text,text) from public,anon,authenticated;
grant execute on function public.set_communication_test_controls(text,text[],integer,integer) to authenticated;
grant execute on function public.set_communication_provider_status(text,text,text,text,text) to authenticated;
