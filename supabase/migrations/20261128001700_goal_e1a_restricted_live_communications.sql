create table public.communication_delivery_contacts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete restrict,
  channel text not null check (channel in ('email','sms')),
  destination text not null check (btrim(destination) <> ''),
  destination_hash text not null,
  destination_mask text not null,
  status text not null default 'pending' check (status in ('pending','verified','revoked')),
  verification_code_hash text not null default '',
  verification_expires_at timestamptz,
  verification_attempts integer not null default 0 check (verification_attempts between 0 and 10),
  verification_requested_at timestamptz,
  verification_request_count integer not null default 0 check (verification_request_count >= 0),
  verification_window_started_at timestamptz,
  verified_at timestamptz,
  revoked_at timestamptz,
  last_delivery_status text not null default 'not_tested' check (last_delivery_status in ('not_tested','provider_accepted','failed')),
  last_delivery_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, channel),
  unique (channel, destination_hash)
);

create index communication_delivery_contacts_status_idx on public.communication_delivery_contacts(status, channel);
create table public.communication_delivery_verification_attempts (
  id uuid primary key default gen_random_uuid(),
  contact_id uuid not null references public.communication_delivery_contacts(id) on delete restrict,
  user_id uuid not null references public.profiles(id) on delete restrict,
  channel text not null check (channel='sms'),
  outcome text not null check (outcome in ('provider_accepted','failed')),
  attempted_at timestamptz not null default now()
);
alter table public.communication_delivery_contacts enable row level security;
alter table public.communication_delivery_verification_attempts enable row level security;
create policy communication_delivery_contacts_scoped_read on public.communication_delivery_contacts
  for select to authenticated using (user_id=auth.uid() or private.is_admin());
create policy communication_delivery_verification_attempts_scoped_read on public.communication_delivery_verification_attempts
  for select to authenticated using (user_id=auth.uid() or private.is_admin());
revoke all on public.communication_delivery_contacts from anon,authenticated;
revoke all on public.communication_delivery_verification_attempts from anon,authenticated;
grant select on public.communication_delivery_contacts to authenticated;
grant select on public.communication_delivery_verification_attempts to authenticated;

create function private.mask_delivery_destination(p_channel text,p_destination text) returns text
language sql immutable set search_path='' as $$
  select case when p_channel='email' then
    left(split_part(p_destination,'@',1),2)||'***@'||split_part(p_destination,'@',2)
  else left(p_destination,4)||'***'||right(p_destination,3) end;
$$;

create function private.normalise_delivery_destination(p_channel text,p_destination text) returns text
language sql immutable set search_path='' as $$
  select case when p_channel='email' then lower(btrim(p_destination))
    else regexp_replace(btrim(p_destination),'[\s()-]','','g') end;
$$;

create function private.provision_profile_email_contact() returns trigger
language plpgsql security definer set search_path='' as $$
declare account_email text; confirmed timestamptz;
begin
  select lower(email),email_confirmed_at into account_email,confirmed from auth.users where id=new.id;
  if account_email is not null and confirmed is not null then
    insert into public.communication_delivery_contacts(user_id,channel,destination,destination_hash,destination_mask,status,verified_at)
    values(new.id,'email',account_email,encode(extensions.digest(convert_to(account_email,'UTF8'),'sha256'),'hex'),private.mask_delivery_destination('email',account_email),'verified',confirmed)
    on conflict(user_id,channel) do update set destination=excluded.destination,destination_hash=excluded.destination_hash,destination_mask=excluded.destination_mask,status='verified',verified_at=coalesce(public.communication_delivery_contacts.verified_at,excluded.verified_at),revoked_at=null,updated_at=now();
  end if;
  return new;
end; $$;

create trigger profile_delivery_email after insert on public.profiles for each row execute function private.provision_profile_email_contact();

create function private.revoke_changed_profile_phone_contact() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if private.normalise_delivery_destination('sms',new.phone) is distinct from private.normalise_delivery_destination('sms',old.phone) then
    update public.communication_delivery_contacts set status='revoked',verification_code_hash='',verification_expires_at=null,revoked_at=now(),updated_at=now() where user_id=new.id and channel='sms' and status<>'revoked';
    update public.notification_preferences set sms_available=false,sms_reminders_enabled=false,preferred_channel=case when preferred_channel in ('sms','email_and_sms') then 'email' else preferred_channel end,updated_at=now() where user_id=new.id;
  end if;
  return new;
end; $$;
create trigger profile_phone_delivery_contact after update of phone on public.profiles for each row execute function private.revoke_changed_profile_phone_contact();

insert into public.communication_delivery_contacts(user_id,channel,destination,destination_hash,destination_mask,status,verified_at)
select p.id,'email',lower(u.email),encode(extensions.digest(convert_to(lower(u.email),'UTF8'),'sha256'),'hex'),private.mask_delivery_destination('email',lower(u.email)),'verified',u.email_confirmed_at
from public.profiles p join auth.users u on u.id=p.id
where u.email is not null and u.email_confirmed_at is not null
on conflict(user_id,channel) do update set destination=excluded.destination,destination_hash=excluded.destination_hash,destination_mask=excluded.destination_mask,status='verified',verified_at=coalesce(public.communication_delivery_contacts.verified_at,excluded.verified_at),revoked_at=null,updated_at=now();

create function public.ensure_verified_email_delivery_contact() returns uuid
language plpgsql security definer set search_path='' as $$
declare account_email text; confirmed timestamptz; result uuid;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  select lower(email),email_confirmed_at into account_email,confirmed from auth.users where id=auth.uid();
  if account_email is null or confirmed is null then raise exception 'verified account email required' using errcode='42501'; end if;
  insert into public.communication_delivery_contacts(user_id,channel,destination,destination_hash,destination_mask,status,verified_at)
  values(auth.uid(),'email',account_email,encode(extensions.digest(convert_to(account_email,'UTF8'),'sha256'),'hex'),private.mask_delivery_destination('email',account_email),'verified',confirmed)
  on conflict(user_id,channel) do update set destination=excluded.destination,destination_hash=excluded.destination_hash,destination_mask=excluded.destination_mask,status='verified',verified_at=coalesce(public.communication_delivery_contacts.verified_at,excluded.verified_at),revoked_at=null,updated_at=now()
  returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),null,'delivery_email_confirmed',jsonb_build_object('contact_id',result,'source','authenticated_account'));
  return result;
end; $$;

create function public.begin_delivery_contact_verification(p_channel text,p_destination text,p_code text) returns jsonb
language plpgsql security definer set search_path='' as $$
declare normal text; profile_phone text; existing public.communication_delivery_contacts%rowtype; result uuid; window_start timestamptz; request_count integer; daily_attempts integer;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  if p_channel<>'sms' then raise exception 'only SMS contacts require an additional verification code'; end if;
  normal:=private.normalise_delivery_destination(p_channel,p_destination);
  if normal !~ '^\+[1-9][0-9]{7,14}$' then raise exception 'mobile number must use international format'; end if;
  select private.normalise_delivery_destination('sms',phone) into profile_phone from public.profiles where id=auth.uid();
  if normal is distinct from profile_phone then raise exception 'mobile number must match the saved account profile'; end if;
  if p_code !~ '^[0-9]{6}$' then raise exception 'verification code format invalid'; end if;
  select count(*) into daily_attempts from public.communication_delivery_verification_attempts where channel='sms' and (attempted_at at time zone 'Australia/Sydney')::date=(now() at time zone 'Australia/Sydney')::date;
  if daily_attempts>=5 then raise exception 'environment SMS daily limit reached'; end if;
  select * into existing from public.communication_delivery_contacts where user_id=auth.uid() and channel='sms' for update;
  if existing.verification_requested_at is not null and existing.verification_requested_at>now()-interval '60 seconds' then raise exception 'wait before requesting another code'; end if;
  window_start:=case when existing.verification_window_started_at is null or existing.verification_window_started_at<now()-interval '24 hours' then now() else existing.verification_window_started_at end;
  request_count:=case when existing.verification_window_started_at is null or existing.verification_window_started_at<now()-interval '24 hours' then 1 else existing.verification_request_count+1 end;
  if request_count>3 then raise exception 'daily verification request limit reached'; end if;
  insert into public.communication_delivery_contacts(user_id,channel,destination,destination_hash,destination_mask,status,verification_code_hash,verification_expires_at,verification_attempts,verification_requested_at,verification_request_count,verification_window_started_at,verified_at,revoked_at,updated_at)
  values(auth.uid(),'sms',normal,encode(extensions.digest(convert_to(normal,'UTF8'),'sha256'),'hex'),private.mask_delivery_destination('sms',normal),'pending',encode(extensions.digest(convert_to(p_code,'UTF8'),'sha256'),'hex'),now()+interval '10 minutes',0,now(),request_count,window_start,null,null,now())
  on conflict(user_id,channel) do update set destination=excluded.destination,destination_hash=excluded.destination_hash,destination_mask=excluded.destination_mask,status='pending',verification_code_hash=excluded.verification_code_hash,verification_expires_at=excluded.verification_expires_at,verification_attempts=0,verification_requested_at=now(),verification_request_count=request_count,verification_window_started_at=window_start,verified_at=null,revoked_at=null,updated_at=now()
  returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),null,'delivery_contact_verification_requested',jsonb_build_object('contact_id',result,'channel','sms','destination_mask',private.mask_delivery_destination('sms',normal)));
  return jsonb_build_object('contactId',result,'channel','sms','destinationMask',private.mask_delivery_destination('sms',normal),'expiresAt',now()+interval '10 minutes');
end; $$;

create function public.confirm_delivery_contact_verification(p_channel text,p_code text) returns uuid
language plpgsql security definer set search_path='' as $$
declare contact public.communication_delivery_contacts%rowtype;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  select * into contact from public.communication_delivery_contacts where user_id=auth.uid() and channel=p_channel for update;
  if contact.id is null or contact.status<>'pending' or contact.verification_expires_at<=now() then raise exception 'active verification request required'; end if;
  if contact.verification_attempts>=5 then raise exception 'verification attempt limit reached'; end if;
  update public.communication_delivery_contacts set verification_attempts=verification_attempts+1,updated_at=now() where id=contact.id;
  if encode(extensions.digest(convert_to(coalesce(p_code,''),'UTF8'),'sha256'),'hex')<>contact.verification_code_hash then raise exception 'verification code did not match'; end if;
  update public.communication_delivery_contacts set status='verified',verification_code_hash='',verification_expires_at=null,verified_at=now(),revoked_at=null,updated_at=now() where id=contact.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),null,'delivery_contact_verified',jsonb_build_object('contact_id',contact.id,'channel',contact.channel,'destination_mask',contact.destination_mask));
  return contact.id;
end; $$;

create function public.revoke_delivery_contact(p_channel text) returns void
language plpgsql security definer set search_path='' as $$
declare contact_id uuid;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  update public.communication_delivery_contacts set status='revoked',verification_code_hash='',verification_expires_at=null,revoked_at=now(),updated_at=now() where user_id=auth.uid() and channel=p_channel returning id into contact_id;
  if contact_id is null then raise exception 'delivery contact not found'; end if;
  if p_channel='sms' then update public.notification_preferences set sms_available=false,sms_reminders_enabled=false,preferred_channel=case when preferred_channel='email_and_sms' then 'email' else preferred_channel end,updated_at=now() where user_id=auth.uid(); end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),null,'delivery_contact_revoked',jsonb_build_object('contact_id',contact_id,'channel',p_channel));
end; $$;

create function public.record_delivery_contact_verification_result(p_contact_id uuid,p_accepted boolean) returns void
language plpgsql security definer set search_path='' as $$
declare contact_user uuid; contact_channel text;
begin
  select user_id,channel into contact_user,contact_channel from public.communication_delivery_contacts where id=p_contact_id;
  if auth.uid() is distinct from contact_user and auth.role()<>'service_role' then raise exception 'contact access denied' using errcode='42501'; end if;
  update public.communication_delivery_contacts set last_delivery_status=case when p_accepted then 'provider_accepted' else 'failed' end,last_delivery_at=now(),updated_at=now() where id=p_contact_id;
  insert into public.communication_delivery_verification_attempts(contact_id,user_id,channel,outcome) values(p_contact_id,contact_user,contact_channel,case when p_accepted then 'provider_accepted' else 'failed' end);
end; $$;

create function public.resolve_communication_recipient(p_event_id uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare event_row public.communication_events%rowtype; contact public.communication_delivery_contacts%rowtype; preference public.notification_preferences%rowtype; account_ok boolean;
begin
  if not (private.is_admin() or auth.role()='service_role') then raise exception 'administrator or service access required' using errcode='42501'; end if;
  select * into event_row from public.communication_events where id=p_event_id and status='dispatching';
  if event_row.id is null or event_row.recipient_user_id is null then raise exception 'account-bound communication recipient required'; end if;
  select ((role='clinician' and status='approved') or (role in ('family','admin') and status='active')) into account_ok from public.profiles where id=event_row.recipient_user_id;
  if account_ok is not true then raise exception 'recipient account is not active'; end if;
  select * into contact from public.communication_delivery_contacts where user_id=event_row.recipient_user_id and channel=event_row.channel and status='verified';
  if contact.id is null then raise exception 'verified delivery contact required'; end if;
  select * into preference from public.notification_preferences where user_id=event_row.recipient_user_id;
  if event_row.optional_message then
    if coalesce(preference.optional_reminders_enabled,false) is not true then raise exception 'optional notifications are disabled'; end if;
    if event_row.channel='email' and coalesce(preference.email_reminders_enabled,false) is not true then raise exception 'email reminders are disabled'; end if;
    if event_row.channel='sms' and (coalesce(preference.sms_reminders_enabled,false) is not true or preference.sms_consent_recorded_at is null) then raise exception 'SMS reminders are not consented'; end if;
  end if;
  update public.communication_events set recipient_mask=contact.destination_mask,updated_at=now() where id=event_row.id;
  return jsonb_build_object('recipient',contact.destination,'mask',contact.destination_mask,'contactId',contact.id,'channel',contact.channel);
end; $$;

create function public.service_schedule_due_communications(p_as_of date default current_date) returns integer
language plpgsql security definer set search_path='' as $$
declare request_row record; guardian_id uuid; preference public.notification_preferences%rowtype; queued integer:=0; review_row record;
begin
  if auth.role()<>'service_role' then raise exception 'service role required' using errcode='42501'; end if;
  for request_row in select r.* from public.measurement_requests r join public.patients p on p.id=r.patient_id where p.is_synthetic and r.status in ('issued','pending','in_progress','overdue') loop
    guardian_id:=null;
    if request_row.respondent='parent' then select g.guardian_id into guardian_id from public.guardian_relationships g where g.patient_id=request_row.patient_id and g.status='active' order by g.created_at limit 1; end if;
    if guardian_id is not null then select * into preference from public.notification_preferences where user_id=guardian_id; else preference:=null; end if;
    if guardian_id is not null and (request_row.status='overdue' or request_row.due_date<p_as_of) then
      perform private.queue_communication('measurement_reminder_overdue','email','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date,'action_url','/'),request_row.id::text||':overdue:email:'||p_as_of::text,true,null); queued:=queued+1;
      if coalesce(preference.sms_reminders_enabled,false) then perform private.queue_communication('measurement_reminder_overdue','sms','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date),request_row.id::text||':overdue:sms:'||p_as_of::text,true,null); queued:=queued+1; end if;
    elsif guardian_id is not null and request_row.due_date<=p_as_of+coalesce(preference.upcoming_days,3) then
      perform private.queue_communication('measurement_reminder_upcoming','email','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date,'action_url','/'),request_row.id::text||':upcoming:email:'||p_as_of::text,true,null); queued:=queued+1;
      if coalesce(preference.sms_reminders_enabled,false) then perform private.queue_communication('measurement_reminder_upcoming','sms','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date),request_row.id::text||':upcoming:sms:'||p_as_of::text,true,null); queued:=queued+1; end if;
    end if;
  end loop;
  for review_row in select p.id,p.next_review_date,g.guardian_id from public.patients p join public.guardian_relationships g on g.patient_id=p.id and g.status='active' where p.is_synthetic and p.next_review_date between p_as_of and p_as_of+7 loop
    perform private.queue_communication('clinical_review_reminder','email','clinical_review',review_row.id::text,review_row.id,review_row.guardian_id,'family',now(),jsonb_build_object('review_date',review_row.next_review_date,'action_url','/'),review_row.id::text||':review:email:'||review_row.next_review_date::text,true,null); queued:=queued+1;
  end loop;
  return queued;
end; $$;

create or replace function public.claim_communication_events(p_limit integer default 30)
returns setof public.communication_events language plpgsql security definer set search_path='' as $$
declare settings public.communication_settings%rowtype; email_attempts_today integer; sms_attempts_today integer; email_remaining integer; sms_remaining integer;
begin
  if not (private.is_admin() or auth.role()='service_role') then raise exception 'administrator or service access required' using errcode='42501'; end if;
  select * into settings from public.communication_settings where id for update;
  if settings.environment_mode<>'restricted_test' or settings.production_delivery_enabled then raise exception 'restricted test mode required'; end if;
  select count(*) filter(where channel='email'),count(*) filter(where channel='sms') into email_attempts_today,sms_attempts_today from (
    select e.channel from public.communication_attempts a join public.communication_events e on e.id=a.event_id where (a.attempted_at at time zone settings.timezone)::date=(now() at time zone settings.timezone)::date
    union all select e.channel from public.communication_events e where e.status='dispatching' and (e.updated_at at time zone settings.timezone)::date=(now() at time zone settings.timezone)::date
  ) quota_use;
  sms_attempts_today:=sms_attempts_today+(select count(*) from public.communication_delivery_verification_attempts where (attempted_at at time zone settings.timezone)::date=(now() at time zone settings.timezone)::date);
  email_remaining:=greatest(0,settings.email_daily_limit-email_attempts_today); sms_remaining:=greatest(0,settings.sms_daily_limit-sms_attempts_today);
  if email_remaining+sms_remaining=0 then return; end if;
  return query with eligible as materialized (
    select e.id,e.channel,e.scheduled_for from public.communication_events e where (e.status='queued' and e.scheduled_for<=now()) or (e.status='dispatching' and e.next_attempt_at<now()) order by e.scheduled_for,e.id for update skip locked limit 1000
  ), ranked as (
    select id,channel,scheduled_for,row_number() over(partition by channel order by scheduled_for,id) channel_position from eligible
  ), claimed as (
    select id from ranked where (channel='email' and channel_position<=email_remaining) or (channel='sms' and channel_position<=sms_remaining) order by scheduled_for,id limit least(greatest(p_limit,1),30)
  ) update public.communication_events e set status='dispatching',next_attempt_at=now()+interval '10 minutes',updated_at=now() from claimed where e.id=claimed.id returning e.*;
end; $$;

create or replace function public.record_communication_dispatch_result(p_event_id uuid,p_accepted boolean,p_provider_reference text default '',p_failure_code text default '') returns void
language plpgsql security definer set search_path='' as $$
declare event_row public.communication_events%rowtype; next_attempt integer;
begin
  if not (private.is_admin() or auth.role()='service_role') then raise exception 'administrator or service access required' using errcode='42501'; end if;
  select * into event_row from public.communication_events where id=p_event_id for update;
  if event_row.id is null or event_row.status<>'dispatching' then raise exception 'claimed communication event required'; end if;
  next_attempt:=event_row.attempt_count+1;
  update public.communication_events set status=case when p_accepted then 'provider_accepted' else 'failed' end,attempt_count=next_attempt,provider_reference=left(coalesce(p_provider_reference,''),240),failure_reason=case when p_accepted then '' else left(coalesce(nullif(p_failure_code,''),'provider_rejected'),240) end,delivered_at=case when p_accepted then now() else null end,next_attempt_at=null,updated_at=now() where id=p_event_id;
  insert into public.communication_attempts(event_id,attempt_number,provider,outcome,provider_reference,failure_code,response_metadata) values(p_event_id,next_attempt,'smtp2go',case when p_accepted then 'provider_accepted' else 'failed' end,left(coalesce(p_provider_reference,''),240),left(coalesce(p_failure_code,''),120),jsonb_build_object('external_delivery',true,'restricted_test',true));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),event_row.patient_id,'communication_dispatch_recorded',jsonb_build_object('event_id',p_event_id,'accepted',p_accepted,'attempt',next_attempt,'failure_code',left(coalesce(p_failure_code,''),120)));
end; $$;

revoke all on function private.mask_delivery_destination(text,text),private.normalise_delivery_destination(text,text),private.provision_profile_email_contact(),private.revoke_changed_profile_phone_contact() from public,anon,authenticated;
revoke all on function public.ensure_verified_email_delivery_contact(),public.begin_delivery_contact_verification(text,text,text),public.confirm_delivery_contact_verification(text,text),public.revoke_delivery_contact(text),public.record_delivery_contact_verification_result(uuid,boolean),public.resolve_communication_recipient(uuid),public.service_schedule_due_communications(date) from public,anon,authenticated;
grant execute on function public.ensure_verified_email_delivery_contact(),public.begin_delivery_contact_verification(text,text,text),public.confirm_delivery_contact_verification(text,text),public.revoke_delivery_contact(text) to authenticated;
grant execute on function public.record_delivery_contact_verification_result(uuid,boolean) to authenticated,service_role;
grant execute on function public.resolve_communication_recipient(uuid),public.service_schedule_due_communications(date) to service_role;
grant execute on function public.resolve_communication_recipient(uuid) to authenticated;
grant execute on function public.claim_communication_events(integer),public.record_communication_dispatch_result(uuid,boolean,text,text) to service_role;

update public.communication_settings set environment_mode='restricted_test',production_delivery_enabled=false,email_daily_limit=25,sms_daily_limit=5,daily_send_limit=30,updated_at=now() where id;
