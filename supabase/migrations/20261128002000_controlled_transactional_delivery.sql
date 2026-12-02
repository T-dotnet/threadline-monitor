alter table public.patient_invitations
  add column delivery_consent_confirmed_at timestamptz,
  add column delivery_consent_confirmed_by uuid references public.profiles(id) on delete restrict;

alter table public.collection_invitations
  add column recipient_email text,
  add column recipient_email_hash text not null default '',
  add column recipient_email_mask text not null default '',
  add column delivery_consent_confirmed_at timestamptz,
  add column delivery_consent_confirmed_by uuid references public.profiles(id) on delete restrict,
  add column invitation_email_event_id uuid references public.communication_events(id) on delete restrict;

create function public.create_patient_invitation(
  p_patient_id uuid,p_email text,p_display_name text,p_relationship_role text,p_expires_at timestamptz,
  p_delivery_consent_confirmed boolean
) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; patient_is_synthetic boolean;
begin
  if p_delivery_consent_confirmed is not true then raise exception 'recipient delivery consent confirmation is required' using errcode='42501'; end if;
  select is_synthetic into patient_is_synthetic from public.patients where id=p_patient_id;
  if patient_is_synthetic is not true then raise exception 'external invitations are restricted to synthetic evaluation records' using errcode='42501'; end if;
  result:=public.create_patient_invitation(p_patient_id,p_email,p_display_name,p_relationship_role,p_expires_at);
  update public.patient_invitations set delivery_consent_confirmed_at=now(),delivery_consent_confirmed_by=auth.uid(),updated_at=now() where id=result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'patient_invitation_delivery_consent_attested',jsonb_build_object('invitation_id',result,'relationship_role',p_relationship_role,'recipient_mask',private.mask_email(lower(btrim(p_email)))));
  return result;
end; $$;

create function public.create_collection_invitation(
  p_request_id uuid,p_expires_at timestamptz,p_informant_email text,p_informant_label text,
  p_send_email boolean,p_recipient_consent_confirmed boolean
) returns text language plpgsql security definer set search_path='' as $$
declare token text; invitation_id uuid; event_id uuid; request_row public.measurement_requests%rowtype; patient_is_synthetic boolean; normal_email text:=lower(btrim(p_informant_email));
begin
  if p_send_email and p_recipient_consent_confirmed is not true then raise exception 'teacher delivery consent confirmation is required' using errcode='42501'; end if;
  if normal_email !~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$' then raise exception 'valid teacher email required'; end if;
  select * into request_row from public.measurement_requests where id=p_request_id;
  select is_synthetic into patient_is_synthetic from public.patients where id=request_row.patient_id;
  if patient_is_synthetic is not true then raise exception 'external invitations are restricted to synthetic evaluation records' using errcode='42501'; end if;
  token:=public.create_collection_invitation(p_request_id,p_expires_at,p_informant_email,p_informant_label);
  select id into invitation_id from public.collection_invitations where request_id=p_request_id and token_hash=encode(extensions.digest(token,'sha256'),'hex');
  if invitation_id is null then raise exception 'scoped invitation was not created'; end if;
  update public.collection_invitations set
    recipient_email=case when p_send_email then normal_email else null end,
    recipient_email_hash=encode(extensions.digest(convert_to(normal_email,'UTF8'),'sha256'),'hex'),
    recipient_email_mask=private.mask_email(normal_email),
    delivery_consent_confirmed_at=case when p_send_email then now() else null end,
    delivery_consent_confirmed_by=case when p_send_email then auth.uid() else null end
  where id=invitation_id;
  if p_send_email then
    event_id:=private.queue_communication(
      'teacher_questionnaire_invitation','email','collection_invitation',invitation_id::text,
      request_row.patient_id,null,'teacher',now(),
      jsonb_build_object('due_date',request_row.due_date,'action_url','/?invite='||token),
      invitation_id::text||':teacher_invitation:email',false,auth.uid()
    );
    update public.collection_invitations set invitation_email_event_id=event_id where id=invitation_id;
    update public.communication_events set recipient_mask=private.mask_email(normal_email) where id=event_id;
  end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),request_row.patient_id,'teacher_invitation_delivery_configured',jsonb_build_object('invitation_id',invitation_id,'email_requested',p_send_email,'recipient_consent_attested',p_send_email and p_recipient_consent_confirmed,'recipient_mask',private.mask_email(normal_email),'communication_event_id',event_id));
  return token;
end; $$;

create or replace function private.queue_measurement_request_communication() returns trigger language plpgsql security definer set search_path='' as $$
declare recipient_id uuid;
begin
  if new.status not in ('issued','pending') then return new; end if;
  if new.respondent='parent' then
    select guardian_id into recipient_id from public.guardian_relationships where patient_id=new.patient_id and status='active' order by created_at limit 1;
    perform private.queue_communication('measurement_request','email','measurement_request',new.id::text,new.patient_id,recipient_id,new.respondent,now(),jsonb_build_object('due_date',new.due_date,'action_url','/'),new.id::text||':issued:email',false,auth.uid());
  elsif new.respondent in ('teacher','child') then
    insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),new.patient_id,'measurement_invitation_delivery_deferred',jsonb_build_object('request_id',new.id,'respondent',new.respondent,'reason',case when new.respondent='teacher' then 'explicit_scoped_invitation_required' else 'child_participation_not_enabled' end));
  end if;
  return new;
end; $$;

create function private.queue_matching_sms() returns trigger language plpgsql security definer set search_path='' as $$
declare preference public.notification_preferences%rowtype; verified_sms boolean;
begin
  if new.channel<>'email' or new.recipient_user_id is null or new.template_key not in ('family_invitation','measurement_request','clinical_review_reminder','family_summary_available','account_security_notice') then return new; end if;
  select * into preference from public.notification_preferences where user_id=new.recipient_user_id;
  select exists(select 1 from public.communication_delivery_contacts where user_id=new.recipient_user_id and channel='sms' and status='verified' and delivery_enabled) into verified_sms;
  if verified_sms and coalesce(preference.sms_reminders_enabled,false) and preference.sms_consent_recorded_at is not null then
    perform private.queue_communication(new.template_key,'sms',new.workflow_type,new.workflow_reference,new.patient_id,new.recipient_user_id,new.recipient_role,new.scheduled_for,new.safe_payload-'action_url',left(new.idempotency_key,230)||':sms',new.optional_message,new.created_by);
  end if;
  return new;
end; $$;
create trigger communication_matching_sms after insert on public.communication_events for each row execute function private.queue_matching_sms();

create or replace function public.resolve_communication_recipient(p_event_id uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare event_row public.communication_events%rowtype; contact public.communication_delivery_contacts%rowtype; preference public.notification_preferences%rowtype; account_ok boolean; invitation public.patient_invitations%rowtype; collection public.collection_invitations%rowtype; destination text; mask text;
begin
  if not (private.is_admin() or auth.role()='service_role') then raise exception 'administrator or service access required' using errcode='42501'; end if;
  select * into event_row from public.communication_events where id=p_event_id and status='dispatching';
  if event_row.id is null then raise exception 'claimed communication event required'; end if;

  if event_row.workflow_type='patient_invitation' and event_row.channel='email' then
    select i.* into invitation from public.patient_invitations i join public.patients p on p.id=i.patient_id and p.is_synthetic where i.id::text=event_row.workflow_reference and i.status='pending' and i.expires_at>now() and i.delivery_consent_confirmed_at is not null;
    if invitation.id is null then raise exception 'active consented patient invitation required'; end if;
    destination:=lower(btrim(invitation.invited_email)); mask:=private.mask_email(destination);
    update public.communication_events set recipient_mask=mask,updated_at=now() where id=event_row.id;
    return jsonb_build_object('recipient',destination,'mask',mask,'contactId',invitation.id,'channel','email');
  end if;

  if event_row.workflow_type='collection_invitation' and event_row.channel='email' then
    select i.* into collection from public.collection_invitations i join public.patients p on p.id=i.patient_id and p.is_synthetic where i.id::text=event_row.workflow_reference and i.recipient_role='teacher' and i.revoked_at is null and i.used_at is null and i.expires_at>now() and i.delivery_consent_confirmed_at is not null and btrim(coalesce(i.recipient_email,''))<>'';
    if collection.id is null then raise exception 'active consented teacher invitation required'; end if;
    destination:=lower(btrim(collection.recipient_email)); mask:=collection.recipient_email_mask;
    update public.communication_events set recipient_mask=mask,updated_at=now() where id=event_row.id;
    return jsonb_build_object('recipient',destination,'mask',mask,'contactId',collection.id,'channel','email');
  end if;

  if event_row.recipient_user_id is null then raise exception 'account-bound communication recipient required'; end if;
  select ((role='clinician' and status='approved') or (role in ('family','admin') and status='active')) into account_ok from public.profiles where id=event_row.recipient_user_id;
  if account_ok is not true then raise exception 'recipient account is not active'; end if;
  select * into contact from public.communication_delivery_contacts where user_id=event_row.recipient_user_id and channel=event_row.channel and status='verified' and (event_row.channel='email' and not event_row.optional_message or delivery_enabled);
  if contact.id is null then raise exception 'verified and authorised delivery contact required'; end if;
  select * into preference from public.notification_preferences where user_id=event_row.recipient_user_id;
  if event_row.channel='sms' and (coalesce(preference.sms_reminders_enabled,false) is not true or preference.sms_consent_recorded_at is null) then raise exception 'SMS delivery is not consented'; end if;
  if event_row.optional_message then
    if coalesce(preference.optional_reminders_enabled,false) is not true then raise exception 'optional notifications are disabled'; end if;
    if event_row.channel='email' and coalesce(preference.email_reminders_enabled,false) is not true then raise exception 'email reminders are disabled'; end if;
  end if;
  update public.communication_events set recipient_mask=contact.destination_mask,updated_at=now() where id=event_row.id;
  return jsonb_build_object('recipient',contact.destination,'mask',contact.destination_mask,'contactId',contact.id,'channel',contact.channel);
end; $$;

create function private.redact_invitation_credential() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if old.status is distinct from new.status and new.workflow_type='collection_invitation' and new.status in ('provider_accepted','cancelled','suppressed') then
    new.safe_payload:=jsonb_set(new.safe_payload,'{action_url}',to_jsonb('[redacted]'::text),true);
    update public.collection_invitations set recipient_email=null where id::text=new.workflow_reference;
  end if;
  return new;
end; $$;
create trigger communication_invitation_credential_redaction before update on public.communication_events for each row execute function private.redact_invitation_credential();

create function private.cancel_closed_collection_invitation_communications() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if (new.revoked_at is not null and old.revoked_at is null) or (new.used_at is not null and old.used_at is null) then
    update public.communication_events set status='cancelled',cancelled_at=now(),failure_reason=case when new.revoked_at is not null then 'invitation_revoked' else 'invitation_used' end,updated_at=now() where workflow_type='collection_invitation' and workflow_reference=new.id::text and status in ('queued','dispatching');
  end if;
  return new;
end; $$;
create trigger collection_invitation_communication_closure after update on public.collection_invitations for each row execute function private.cancel_closed_collection_invitation_communications();

update public.communication_events set status='suppressed',failure_reason='explicit_scoped_invitation_required',updated_at=now()
where template_key in ('teacher_questionnaire_invitation','child_participation_invitation') and workflow_type='measurement_request' and status in ('queued','dispatching');

revoke all on function public.create_patient_invitation(uuid,text,text,text,timestamptz,boolean),public.create_collection_invitation(uuid,timestamptz,text,text,boolean,boolean) from public,anon;
grant execute on function public.create_patient_invitation(uuid,text,text,text,timestamptz,boolean),public.create_collection_invitation(uuid,timestamptz,text,text,boolean,boolean) to authenticated;
revoke all on function private.queue_matching_sms(),private.redact_invitation_credential(),private.cancel_closed_collection_invitation_communications() from public,anon,authenticated;

insert into public.audit_events(actor_id,action,detail)
select id,'transactional_communications_v2_activated',jsonb_build_object('templates','20_email_8_sms','external_invitation_delivery','consent_attested','historical_queues_released',false,'child_participation_enabled',false)
from public.profiles where role='admin';
