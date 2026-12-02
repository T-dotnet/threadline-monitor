alter table public.communication_delivery_contacts
  add column delivery_enabled boolean not null default false,
  add column delivery_authorised_at timestamptz;

create or replace function private.revoke_changed_profile_phone_contact() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if private.normalise_delivery_destination('sms',new.phone) is distinct from private.normalise_delivery_destination('sms',old.phone) then
    update public.communication_delivery_contacts set status='revoked',delivery_enabled=false,delivery_authorised_at=null,verification_code_hash='',verification_expires_at=null,revoked_at=now(),updated_at=now() where user_id=new.id and channel='sms' and status<>'revoked';
    update public.notification_preferences set sms_available=false,sms_reminders_enabled=false,preferred_channel=case when preferred_channel in ('sms','email_and_sms') then 'email' else preferred_channel end,updated_at=now() where user_id=new.id;
  end if;
  return new;
end; $$;

update public.communication_events
set status='suppressed',failure_reason='pre_live_activation',updated_at=now()
where status in ('queued','dispatching');

create or replace function public.set_notification_preferences(
  p_preferred_channel text,p_optional_reminders boolean,p_email_enabled boolean,p_sms_enabled boolean,
  p_sms_available boolean,p_sms_contact_last4 text,p_timezone text,p_record_sms_consent boolean
) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; verified_sms boolean;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  if p_preferred_channel not in ('email','sms','email_and_sms') then raise exception 'invalid preferred channel'; end if;
  select exists(select 1 from public.communication_delivery_contacts where user_id=auth.uid() and channel='sms' and status='verified') into verified_sms;
  if p_sms_enabled and (not p_sms_available or not verified_sms) then raise exception 'verified SMS contact required'; end if;
  if p_sms_available and coalesce(p_sms_contact_last4,'') !~ '^[0-9]{4}$' then raise exception 'last four phone digits are required'; end if;
  if p_email_enabled and not exists(select 1 from public.communication_delivery_contacts where user_id=auth.uid() and channel='email' and status='verified') then raise exception 'verified account email required'; end if;
  insert into public.notification_preferences(user_id,preferred_channel,email_available,sms_available,optional_reminders_enabled,email_reminders_enabled,sms_reminders_enabled,sms_contact_last4,email_consent_recorded_at,sms_consent_recorded_at,timezone,updated_at)
  values(auth.uid(),p_preferred_channel,true,verified_sms,p_optional_reminders,p_email_enabled,p_sms_enabled,case when verified_sms then p_sms_contact_last4 else '' end,case when p_email_enabled then now() else null end,case when p_record_sms_consent and p_sms_enabled then now() else null end,coalesce(nullif(p_timezone,''),'Australia/Sydney'),now())
  on conflict(user_id) do update set preferred_channel=excluded.preferred_channel,sms_available=excluded.sms_available,optional_reminders_enabled=excluded.optional_reminders_enabled,email_reminders_enabled=excluded.email_reminders_enabled,sms_reminders_enabled=excluded.sms_reminders_enabled,sms_contact_last4=excluded.sms_contact_last4,email_consent_recorded_at=case when p_email_enabled then coalesce(public.notification_preferences.email_consent_recorded_at,now()) else public.notification_preferences.email_consent_recorded_at end,sms_consent_recorded_at=case when p_record_sms_consent and p_sms_enabled then coalesce(public.notification_preferences.sms_consent_recorded_at,now()) else public.notification_preferences.sms_consent_recorded_at end,timezone=excluded.timezone,updated_at=now() returning id into result;
  update public.communication_delivery_contacts set delivery_enabled=p_email_enabled,delivery_authorised_at=case when p_email_enabled then coalesce(delivery_authorised_at,now()) else null end,updated_at=now() where user_id=auth.uid() and channel='email' and status='verified';
  update public.communication_delivery_contacts set delivery_enabled=p_sms_enabled,delivery_authorised_at=case when p_sms_enabled then coalesce(delivery_authorised_at,now()) else null end,updated_at=now() where user_id=auth.uid() and channel='sms' and status='verified';
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),null,'notification_preferences_updated',jsonb_build_object('preferred_channel',p_preferred_channel,'optional_reminders',p_optional_reminders,'email_enabled',p_email_enabled,'sms_enabled',p_sms_enabled,'timezone',p_timezone,'restricted_live_delivery',true));
  return result;
end; $$;

create or replace function public.resolve_communication_recipient(p_event_id uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare event_row public.communication_events%rowtype; contact public.communication_delivery_contacts%rowtype; preference public.notification_preferences%rowtype; account_ok boolean;
begin
  if not (private.is_admin() or auth.role()='service_role') then raise exception 'administrator or service access required' using errcode='42501'; end if;
  select * into event_row from public.communication_events where id=p_event_id and status='dispatching';
  if event_row.id is null or event_row.recipient_user_id is null then raise exception 'account-bound communication recipient required'; end if;
  select ((role='clinician' and status='approved') or (role in ('family','admin') and status='active')) into account_ok from public.profiles where id=event_row.recipient_user_id;
  if account_ok is not true then raise exception 'recipient account is not active'; end if;
  select * into contact from public.communication_delivery_contacts where user_id=event_row.recipient_user_id and channel=event_row.channel and status='verified' and delivery_enabled;
  if contact.id is null then raise exception 'verified and activated delivery contact required'; end if;
  select * into preference from public.notification_preferences where user_id=event_row.recipient_user_id;
  if event_row.optional_message then
    if coalesce(preference.optional_reminders_enabled,false) is not true then raise exception 'optional notifications are disabled'; end if;
    if event_row.channel='email' and coalesce(preference.email_reminders_enabled,false) is not true then raise exception 'email reminders are disabled'; end if;
    if event_row.channel='sms' and (coalesce(preference.sms_reminders_enabled,false) is not true or preference.sms_consent_recorded_at is null) then raise exception 'SMS reminders are not consented'; end if;
  end if;
  update public.communication_events set recipient_mask=contact.destination_mask,updated_at=now() where id=event_row.id;
  return jsonb_build_object('recipient',contact.destination,'mask',contact.destination_mask,'contactId',contact.id,'channel',contact.channel);
end; $$;

create or replace function public.revoke_delivery_contact(p_channel text) returns void
language plpgsql security definer set search_path='' as $$
declare contact_id uuid;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  update public.communication_delivery_contacts set status='revoked',delivery_enabled=false,delivery_authorised_at=null,verification_code_hash='',verification_expires_at=null,revoked_at=now(),updated_at=now() where user_id=auth.uid() and channel=p_channel returning id into contact_id;
  if contact_id is null then raise exception 'delivery contact not found'; end if;
  if p_channel='sms' then update public.notification_preferences set sms_available=false,sms_reminders_enabled=false,preferred_channel=case when preferred_channel in ('sms','email_and_sms') then 'email' else preferred_channel end,updated_at=now() where user_id=auth.uid(); end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),null,'delivery_contact_revoked',jsonb_build_object('contact_id',contact_id,'channel',p_channel));
end; $$;
