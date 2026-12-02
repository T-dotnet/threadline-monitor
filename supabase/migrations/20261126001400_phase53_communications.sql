create table public.communication_templates (
  id uuid primary key default gen_random_uuid(),
  template_key text not null check (template_key ~ '^[a-z0-9_]+$'),
  channel text not null check (channel in ('email','sms')),
  version integer not null check (version > 0),
  display_name text not null check (btrim(display_name) <> ''),
  purpose text not null default '',
  subject_template text not null default '',
  body_template text not null check (btrim(body_template) <> ''),
  html_template text not null default '',
  mandatory boolean not null default false,
  active boolean not null default true,
  content_policy jsonb not null default '{}'::jsonb check (jsonb_typeof(content_policy) = 'object'),
  created_at timestamptz not null default now(),
  unique (template_key, channel, version)
);

create table public.communication_settings (
  id boolean primary key default true check (id),
  provider text not null default 'smtp2go' check (provider = 'smtp2go'),
  environment_mode text not null default 'synthetic' check (environment_mode in ('synthetic','restricted_test')),
  production_delivery_enabled boolean not null default false check (not production_delivery_enabled),
  email_provider_status text not null default 'unconfigured' check (email_provider_status in ('unconfigured','configured','verified','suspended')),
  sms_provider_status text not null default 'unconfigured' check (sms_provider_status in ('unconfigured','configured','verified','suspended')),
  australian_processing_status text not null default 'unconfirmed' check (australian_processing_status in ('unconfirmed','confirmed','not_available')),
  sender_domain text not null default '',
  sms_sender_id text not null default '',
  approved_recipient_allowlist text[] not null default '{}',
  daily_send_limit integer not null default 25 check (daily_send_limit between 1 and 1000),
  retry_limit integer not null default 3 check (retry_limit between 0 and 10),
  timezone text not null default 'Australia/Sydney',
  updated_by uuid references public.profiles(id) on delete restrict,
  updated_at timestamptz not null default now()
);

create table public.notification_preferences (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete restrict unique,
  preferred_channel text not null default 'email' check (preferred_channel in ('email','sms','email_and_sms')),
  email_available boolean not null default true,
  sms_available boolean not null default false,
  optional_reminders_enabled boolean not null default true,
  upcoming_days integer not null default 3 check (upcoming_days between 0 and 30),
  email_reminders_enabled boolean not null default true,
  sms_reminders_enabled boolean not null default false,
  sms_contact_last4 text not null default '' check (sms_contact_last4 = '' or sms_contact_last4 ~ '^[0-9]{4}$'),
  email_consent_recorded_at timestamptz,
  sms_consent_recorded_at timestamptz,
  suspended boolean not null default false,
  timezone text not null default 'Australia/Sydney',
  updated_at timestamptz not null default now()
);

create table public.communication_events (
  id uuid primary key default gen_random_uuid(),
  template_id uuid not null references public.communication_templates(id) on delete restrict,
  template_key text not null,
  template_version integer not null,
  channel text not null check (channel in ('email','sms')),
  workflow_type text not null check (workflow_type ~ '^[a-z0-9_]+$'),
  workflow_reference text not null default '',
  patient_id uuid references public.patients(id) on delete restrict,
  recipient_user_id uuid references public.profiles(id) on delete restrict,
  recipient_role text not null default '',
  recipient_mask text not null default '',
  scheduled_for timestamptz not null,
  status text not null default 'queued' check (status in ('queued','dispatching','simulated_delivered','provider_accepted','delivered','failed','cancelled','suppressed')),
  idempotency_key text not null unique check (length(idempotency_key) between 8 and 240),
  optional_message boolean not null default true,
  template_snapshot jsonb not null check (jsonb_typeof(template_snapshot) = 'object'),
  safe_payload jsonb not null default '{}'::jsonb check (jsonb_typeof(safe_payload) = 'object'),
  attempt_count integer not null default 0 check (attempt_count >= 0),
  next_attempt_at timestamptz,
  provider_reference text not null default '',
  failure_reason text not null default '',
  delivered_at timestamptz,
  cancelled_at timestamptz,
  created_by uuid references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index communication_events_due_idx on public.communication_events(status, scheduled_for) where status = 'queued';
create index communication_events_patient_idx on public.communication_events(patient_id, created_at desc) where patient_id is not null;

create table public.communication_attempts (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.communication_events(id) on delete restrict,
  attempt_number integer not null check (attempt_number > 0),
  provider text not null default 'synthetic',
  outcome text not null check (outcome in ('simulated_delivered','provider_accepted','delivered','failed','cancelled')),
  provider_reference text not null default '',
  failure_code text not null default '',
  response_metadata jsonb not null default '{}'::jsonb check (jsonb_typeof(response_metadata) = 'object'),
  attempted_at timestamptz not null default now(),
  unique (event_id, attempt_number)
);

alter table public.review_reports
  add column sharing_status text not null default 'withheld' check (sharing_status in ('withheld','shared','sharing_revoked')),
  add column shared_at timestamptz,
  add column shared_by uuid references public.profiles(id) on delete restrict;

drop policy review_reports_read on public.review_reports;
create policy review_reports_read on public.review_reports for select to authenticated using (
  private.can_access_patient(patient_id) and (
    exists(select 1 from public.profiles where id=auth.uid() and role='clinician')
    or (audience='family' and status='approved' and sharing_status='shared')
  )
);

create or replace function private.prevent_approved_review_change() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if tg_op='DELETE' then
    if old.status::text in ('approved','revoked','superseded') then raise exception 'approved review records are immutable' using errcode='55000'; end if;
    return old;
  end if;
  if tg_table_name='review_reports' and old.status::text='approved' and new.status::text='revoked'
    and (to_jsonb(new)-'status'-'revoked_at'-'revocation_reason'-'updated_at')=(to_jsonb(old)-'status'-'revoked_at'-'revocation_reason'-'updated_at') then return new; end if;
  if tg_table_name='review_reports' and old.status::text='approved' and new.status::text='approved'
    and (to_jsonb(new)-'sharing_status'-'shared_at'-'shared_by'-'updated_at')=(to_jsonb(old)-'sharing_status'-'shared_at'-'shared_by'-'updated_at') then return new; end if;
  if old.status::text in ('approved','revoked','superseded') then raise exception 'approved review records are immutable' using errcode='55000'; end if;
  return new;
end; $$;

alter table public.communication_templates enable row level security;
alter table public.communication_settings enable row level security;
alter table public.notification_preferences enable row level security;
alter table public.communication_events enable row level security;
alter table public.communication_attempts enable row level security;

create policy communication_templates_admin_read on public.communication_templates for select to authenticated using (private.is_admin());
create policy communication_settings_admin_read on public.communication_settings for select to authenticated using (private.is_admin());
create policy notification_preferences_self_read on public.notification_preferences for select to authenticated using (user_id = auth.uid());
create policy communication_events_scoped_read on public.communication_events for select to authenticated using (
  private.is_admin() or recipient_user_id = auth.uid() or (
    patient_id is not null and private.can_access_patient(patient_id)
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'clinician')
  )
);
create policy communication_attempts_admin_read on public.communication_attempts for select to authenticated using (private.is_admin());

revoke all on public.communication_templates, public.communication_settings, public.notification_preferences,
  public.communication_events, public.communication_attempts from anon, authenticated;
grant select on public.communication_templates, public.communication_settings, public.notification_preferences,
  public.communication_events, public.communication_attempts to authenticated;

insert into public.communication_settings(id) values (true);

insert into public.communication_templates(template_key, channel, version, display_name, purpose, subject_template, body_template, html_template, mandatory, content_policy) values
  ('clinician_registration','email',1,'Clinician registration','Confirm account creation','Your Threadline Monitor registration','Hello {{display_name}},\n\nYour Monitor account has been created. Clinical access remains pending until an administrator approves demonstrator access. This approval is not professional registration verification.\n\nThreadline Monitor support','<h1>Your Monitor registration</h1><p>Hello {{display_name}},</p><p>Your Monitor account has been created. Clinical access remains pending until an administrator approves demonstrator access.</p><p>This approval is not professional registration verification.</p>',true,'{"clinical_content":false,"single_action":false}'::jsonb),
  ('email_verification','email',1,'Email verification','Verify account email','Verify your Threadline email','Use the secure verification link to confirm your email address. If you did not create this account, you can ignore this message.\n\n{{action_url}}','<h1>Verify your email</h1><p>Use the secure link below to confirm your email address.</p><p><a href="{{action_url}}">Verify email</a></p><p>If you did not create this account, you can ignore this message.</p>',true,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('clinician_access_request','email',1,'Clinician access request','Confirm pending access','Your Monitor access request is pending','Your request for Monitor demonstrator access has been received. We will notify you after administrative review.','<h1>Access request received</h1><p>Your request for Monitor demonstrator access has been received.</p><p>We will notify you after administrative review.</p>',true,'{"clinical_content":false,"single_action":false}'::jsonb),
  ('clinician_account_approved','email',1,'Clinician account approved','Notify administrative approval','Your Monitor demonstrator access is ready','Your account has been approved for the synthetic Monitor demonstrator. This is administrative access approval, not professional registration verification.\n\n{{action_url}}','<h1>Your access is ready</h1><p>Your account has been approved for the synthetic Monitor demonstrator.</p><p><a href="{{action_url}}">Open Monitor</a></p><p>This is administrative access approval, not professional registration verification.</p>',true,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('clinician_account_rejected','email',1,'Clinician account rejected','Notify access decision','Update about your Monitor access request','Your request for Monitor demonstrator access was not approved. Contact Threadline support if you believe this is incorrect.','<h1>Access request update</h1><p>Your request for Monitor demonstrator access was not approved.</p><p>Contact Threadline support if you believe this is incorrect.</p>',true,'{"clinical_content":false,"single_action":false}'::jsonb),
  ('clinician_account_suspended','email',1,'Clinician account suspended','Notify access suspension','Your Monitor access has been suspended','Your Monitor demonstrator access has been suspended. Contact Threadline support for assistance.','<h1>Access suspended</h1><p>Your Monitor demonstrator access has been suspended.</p><p>Contact Threadline support for assistance.</p>',true,'{"clinical_content":false,"single_action":false}'::jsonb),
  ('family_registration','email',1,'Family registration','Confirm family account','Welcome to Threadline Monitor','Your family account has been created. Sign in to view the information and requests that have been shared with you.\n\n{{action_url}}','<h1>Welcome to Threadline</h1><p>Your family account has been created.</p><p><a href="{{action_url}}">Open Monitor</a></p>',true,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('family_invitation','email',1,'Family invitation','Invite a family account','You have been invited to Threadline Monitor','A care team has invited you to use Threadline Monitor. Use the secure link to continue. No clinical details are included in this email.\n\n{{action_url}}','<h1>You have been invited</h1><p>A care team has invited you to use Threadline Monitor.</p><p><a href="{{action_url}}">Continue securely</a></p><p>No clinical details are included in this email.</p>',true,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('teacher_questionnaire_invitation','email',1,'Teacher questionnaire invitation','Invite a scoped teacher contribution','A secure Threadline questionnaire is ready','You have been invited to complete a secure questionnaire. The link is scoped to this request and expires. No diagnosis, treatment or score information is included.\n\n{{action_url}}','<h1>A questionnaire is ready</h1><p>You have been invited to complete a secure questionnaire.</p><p><a href="{{action_url}}">Open secure questionnaire</a></p><p>The link is scoped to this request and expires. No diagnosis, treatment or score information is included.</p>',true,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('child_participation_invitation','email',1,'Child participation invitation','Invite approved child participation','A secure Threadline activity is ready','A secure Threadline activity is ready. An adult can help if needed. Use the link provided by the care team.','<h1>A secure activity is ready</h1><p>An adult can help if needed.</p><p>Use the secure link provided by the care team.</p>',true,'{"clinical_content":false,"single_action":false}'::jsonb),
  ('measurement_request','email',1,'Measurement request','Request a measurement contribution','A Threadline questionnaire is ready','A questionnaire is ready in Threadline Monitor. Please complete it by {{due_date}}. No clinical details are included in this email.\n\n{{action_url}}','<h1>A questionnaire is ready</h1><p>Please complete it by <strong>{{due_date}}</strong>.</p><p><a href="{{action_url}}">Open Monitor</a></p><p>No clinical details are included in this email.</p>',false,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('measurement_reminder_upcoming','email',1,'Upcoming measurement reminder','Remind before due date','Reminder: a Threadline questionnaire is due soon','A questionnaire in Threadline Monitor is due on {{due_date}}.\n\n{{action_url}}','<h1>A questionnaire is due soon</h1><p>It is due on <strong>{{due_date}}</strong>.</p><p><a href="{{action_url}}">Open Monitor</a></p>',false,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('measurement_reminder_overdue','email',1,'Overdue measurement reminder','Remind after due date','Reminder: a Threadline questionnaire is overdue','A questionnaire in Threadline Monitor is overdue. If it is no longer needed, contact the care team.\n\n{{action_url}}','<h1>A questionnaire is overdue</h1><p>If it is no longer needed, contact the care team.</p><p><a href="{{action_url}}">Open Monitor</a></p>',false,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('clinical_review_reminder','email',1,'Clinical review reminder','Remind about an upcoming review','Your Threadline review is coming up','A clinical review is scheduled for {{review_date}}. Open Monitor for the current preparation tasks.\n\n{{action_url}}','<h1>Your review is coming up</h1><p>A clinical review is scheduled for <strong>{{review_date}}</strong>.</p><p><a href="{{action_url}}">Open Monitor</a></p>',false,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('family_summary_available','email',1,'Family summary available','Notify after explicit sharing','A family review summary is available','A family review summary has been approved and explicitly shared with your account. Sign in securely to view it.\n\n{{action_url}}','<h1>Your review summary is available</h1><p>A family review summary has been approved and explicitly shared with your account.</p><p><a href="{{action_url}}">Open Monitor securely</a></p>',false,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('clinical_report_available','email',1,'Clinical report available','Notify authorised clinician','A clinical review report is available','An approved clinical review report is available in Monitor. Sign in securely to view it.\n\n{{action_url}}','<h1>A report is available</h1><p>An approved clinical review report is available in Monitor.</p><p><a href="{{action_url}}">Open Monitor securely</a></p>',false,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('password_recovery','email',1,'Password recovery','Secure password reset','Reset your Threadline password','Use the secure link to reset your password. If you did not request this, contact Threadline support.\n\n{{action_url}}','<h1>Reset your password</h1><p><a href="{{action_url}}">Reset password securely</a></p><p>If you did not request this, contact Threadline support.</p>',true,'{"clinical_content":false,"single_action":true}'::jsonb),
  ('account_security_notice','email',1,'Account security notice','Relevant account security notification','Security notice for your Threadline account','A security-related change was recorded for your Threadline account. Sign in directly or contact Threadline support if you do not recognise it.','<h1>Account security notice</h1><p>A security-related change was recorded for your Threadline account.</p><p>Sign in directly or contact Threadline support if you do not recognise it.</p>',true,'{"clinical_content":false,"single_action":false}'::jsonb),
  ('family_invitation','sms',1,'Family invitation SMS','Invite a family account','','Threadline: You have a secure invitation. Open the link sent by your care team. Do not reply with clinical information.','',false,'{"clinical_content":false,"max_units":1}'::jsonb),
  ('teacher_questionnaire_invitation','sms',1,'Teacher invitation SMS','Invite a scoped teacher contribution','','Threadline: A secure questionnaire is ready. Use the scoped link provided. Do not reply with student information.','',false,'{"clinical_content":false,"max_units":1}'::jsonb),
  ('measurement_request','sms',1,'Measurement request SMS','Request a measurement contribution','','Threadline: A questionnaire is ready and due {{due_date}}. Sign in or use your secure scoped link.','',false,'{"clinical_content":false,"max_units":1}'::jsonb),
  ('measurement_reminder_upcoming','sms',1,'Upcoming reminder SMS','Remind before due date','','Threadline reminder: A questionnaire is due {{due_date}}. Open Monitor securely to continue.','',false,'{"clinical_content":false,"max_units":1}'::jsonb),
  ('measurement_reminder_overdue','sms',1,'Overdue reminder SMS','Remind after due date','','Threadline reminder: A questionnaire is overdue. Open Monitor securely or contact the care team.','',false,'{"clinical_content":false,"max_units":1}'::jsonb),
  ('clinical_review_reminder','sms',1,'Clinical review reminder SMS','Remind about an upcoming review','','Threadline reminder: A review is scheduled for {{review_date}}. Open Monitor for preparation tasks.','',false,'{"clinical_content":false,"max_units":1}'::jsonb),
  ('family_summary_available','sms',1,'Family summary SMS','Notify after explicit sharing','','Threadline: A review summary has been shared with your account. Sign in securely to view it.','',false,'{"clinical_content":false,"max_units":1}'::jsonb),
  ('account_security_notice','sms',1,'Account security SMS','Relevant account security notification','','Threadline security notice: Review the recent account change by signing in directly or contact support.','',true,'{"clinical_content":false,"max_units":1}'::jsonb);

create function private.mask_email(p_email text) returns text language sql immutable set search_path='' as $$
  select case when coalesce(p_email,'') = '' then '' else left(split_part(p_email,'@',1),1) || '***@' || split_part(p_email,'@',2) end
$$;

create function private.queue_communication(
  p_template_key text, p_channel text, p_workflow_type text, p_workflow_reference text,
  p_patient_id uuid, p_recipient_user_id uuid, p_recipient_role text, p_scheduled_for timestamptz,
  p_safe_payload jsonb, p_idempotency_key text, p_optional boolean, p_created_by uuid
) returns uuid language plpgsql security definer set search_path='' as $$
declare template_row public.communication_templates%rowtype; preference public.notification_preferences%rowtype;
  result uuid; recipient_email text; event_status text := 'queued'; reason text := '';
begin
  select * into template_row from public.communication_templates
    where template_key=p_template_key and channel=p_channel and active order by version desc limit 1;
  if template_row.id is null then raise exception 'active communication template not found'; end if;
  if p_channel not in ('email','sms') then raise exception 'unsupported communication channel'; end if;
  if p_safe_payload ?| array['patient_name','diagnosis','medication','measurement_score','clinical_findings','treatment'] then
    raise exception 'sensitive clinical fields are not permitted in communication payloads';
  end if;
  if p_recipient_user_id is not null then
    select * into preference from public.notification_preferences where user_id=p_recipient_user_id;
    if p_optional and (coalesce(preference.optional_reminders_enabled,true)=false or coalesce(preference.suspended,false)) then event_status := 'suppressed'; reason := 'recipient_preference'; end if;
    if p_channel='email' and coalesce(preference.email_reminders_enabled,true)=false and p_optional then event_status := 'suppressed'; reason := 'email_preference'; end if;
    if p_channel='sms' and (coalesce(preference.sms_available,false)=false or coalesce(preference.sms_reminders_enabled,false)=false) then event_status := 'suppressed'; reason := 'sms_unavailable_or_disabled'; end if;
    select email into recipient_email from auth.users where id=p_recipient_user_id;
  end if;
  insert into public.communication_events(template_id,template_key,template_version,channel,workflow_type,workflow_reference,
    patient_id,recipient_user_id,recipient_role,recipient_mask,scheduled_for,status,idempotency_key,optional_message,
    template_snapshot,safe_payload,failure_reason,created_by)
  values(template_row.id,template_row.template_key,template_row.version,template_row.channel,p_workflow_type,coalesce(p_workflow_reference,''),
    p_patient_id,p_recipient_user_id,coalesce(p_recipient_role,''),
    case when p_channel='email' then private.mask_email(recipient_email) when coalesce(preference.sms_contact_last4,'')<>'' then '***' || preference.sms_contact_last4 else coalesce(p_recipient_role,'recipient') || ' contact pending' end,
    coalesce(p_scheduled_for,now()),event_status,p_idempotency_key,p_optional,
    jsonb_build_object('displayName',template_row.display_name,'subject',template_row.subject_template,'body',template_row.body_template,'html',template_row.html_template,'contentPolicy',template_row.content_policy),
    coalesce(p_safe_payload,'{}'::jsonb),reason,p_created_by)
  on conflict (idempotency_key) do update set updated_at=public.communication_events.updated_at returning id into result;
  return result;
end; $$;

create function public.set_notification_preferences(
  p_preferred_channel text, p_optional_reminders boolean, p_email_enabled boolean, p_sms_enabled boolean,
  p_sms_available boolean, p_sms_contact_last4 text, p_timezone text, p_record_sms_consent boolean
) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  if p_preferred_channel not in ('email','sms','email_and_sms') then raise exception 'invalid preferred channel'; end if;
  if p_sms_enabled and not p_sms_available then raise exception 'SMS cannot be enabled without an available contact'; end if;
  if p_sms_available and coalesce(p_sms_contact_last4,'') !~ '^[0-9]{4}$' then raise exception 'last four phone digits are required'; end if;
  insert into public.notification_preferences(user_id,preferred_channel,email_available,sms_available,optional_reminders_enabled,
    email_reminders_enabled,sms_reminders_enabled,sms_contact_last4,email_consent_recorded_at,sms_consent_recorded_at,timezone,updated_at)
  values(auth.uid(),p_preferred_channel,true,p_sms_available,p_optional_reminders,p_email_enabled,p_sms_enabled,
    case when p_sms_available then p_sms_contact_last4 else '' end,now(),case when p_record_sms_consent then now() else null end,coalesce(nullif(p_timezone,''),'Australia/Sydney'),now())
  on conflict(user_id) do update set preferred_channel=excluded.preferred_channel,sms_available=excluded.sms_available,
    optional_reminders_enabled=excluded.optional_reminders_enabled,email_reminders_enabled=excluded.email_reminders_enabled,
    sms_reminders_enabled=excluded.sms_reminders_enabled,sms_contact_last4=excluded.sms_contact_last4,
    sms_consent_recorded_at=case when p_record_sms_consent then coalesce(public.notification_preferences.sms_consent_recorded_at,now()) else public.notification_preferences.sms_consent_recorded_at end,
    timezone=excluded.timezone,updated_at=now() returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),null,'notification_preferences_updated',
    jsonb_build_object('preferred_channel',p_preferred_channel,'optional_reminders',p_optional_reminders,'email_enabled',p_email_enabled,'sms_enabled',p_sms_enabled,'timezone',p_timezone));
  return result;
end; $$;

create function public.set_communication_test_mode(p_mode text, p_allowlist text[], p_daily_limit integer)
returns void language plpgsql security definer set search_path='' as $$
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_mode not in ('synthetic','restricted_test') then raise exception 'production delivery cannot be enabled through this demonstrator'; end if;
  if p_daily_limit not between 1 and 1000 then raise exception 'daily limit outside supported range'; end if;
  update public.communication_settings set environment_mode=p_mode,approved_recipient_allowlist=coalesce(p_allowlist,'{}'),daily_send_limit=p_daily_limit,updated_by=auth.uid(),updated_at=now() where id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),null,'communication_environment_updated',jsonb_build_object('mode',p_mode,'allowlist_count',coalesce(array_length(p_allowlist,1),0),'daily_limit',p_daily_limit));
end; $$;

create function public.schedule_due_communications(p_as_of date default current_date)
returns integer language plpgsql security definer set search_path='' as $$
declare request_row record; guardian_id uuid; preference public.notification_preferences%rowtype; queued integer := 0; event_id uuid; review_row record;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  for request_row in select r.* from public.measurement_requests r where private.can_access_patient(r.patient_id) and r.status in ('issued','pending','in_progress','overdue') loop
    guardian_id := null;
    if request_row.respondent='parent' then select g.guardian_id into guardian_id from public.guardian_relationships g where g.patient_id=request_row.patient_id and g.status='active' order by g.created_at limit 1; end if;
    if guardian_id is not null then select * into preference from public.notification_preferences where user_id=guardian_id; else preference := null; end if;
    if request_row.status='overdue' or request_row.due_date < p_as_of then
      event_id := private.queue_communication('measurement_reminder_overdue','email','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date,'action_url','/'),request_row.id::text || ':overdue:email:' || p_as_of::text,true,auth.uid()); queued := queued + 1;
      if coalesce(preference.sms_reminders_enabled,false) then perform private.queue_communication('measurement_reminder_overdue','sms','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date),request_row.id::text || ':overdue:sms:' || p_as_of::text,true,auth.uid()); queued := queued + 1; end if;
    elsif request_row.due_date <= p_as_of + coalesce(preference.upcoming_days,3) then
      event_id := private.queue_communication('measurement_reminder_upcoming','email','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date,'action_url','/'),request_row.id::text || ':upcoming:email:' || p_as_of::text,true,auth.uid()); queued := queued + 1;
      if coalesce(preference.sms_reminders_enabled,false) then perform private.queue_communication('measurement_reminder_upcoming','sms','measurement_request',request_row.id::text,request_row.patient_id,guardian_id,request_row.respondent,now(),jsonb_build_object('due_date',request_row.due_date),request_row.id::text || ':upcoming:sms:' || p_as_of::text,true,auth.uid()); queued := queued + 1; end if;
    end if;
  end loop;
  for review_row in select p.id,p.next_review_date,g.guardian_id from public.patients p join public.guardian_relationships g on g.patient_id=p.id and g.status='active' where private.can_access_patient(p.id) and p.next_review_date between p_as_of and p_as_of+7 loop
    perform private.queue_communication('clinical_review_reminder','email','clinical_review',review_row.id::text,review_row.id,review_row.guardian_id,'family',now(),jsonb_build_object('review_date',review_row.next_review_date,'action_url','/'),review_row.id::text || ':review:email:' || review_row.next_review_date::text,true,auth.uid()); queued := queued + 1;
  end loop;
  return queued;
end; $$;

create function public.process_communication_queue(p_limit integer default 25)
returns integer language plpgsql security definer set search_path='' as $$
declare settings public.communication_settings%rowtype; event_row public.communication_events%rowtype; processed integer := 0; sent_today integer;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into settings from public.communication_settings where id;
  select count(*) into sent_today from public.communication_events where delivered_at::date=current_date and status in ('simulated_delivered','provider_accepted','delivered');
  for event_row in select * from public.communication_events where status='queued' and scheduled_for<=now() order by scheduled_for,id for update skip locked limit least(p_limit,settings.daily_send_limit) loop
    exit when sent_today + processed >= settings.daily_send_limit;
    if settings.environment_mode='synthetic' then
      update public.communication_events set status='simulated_delivered',attempt_count=attempt_count+1,delivered_at=now(),provider_reference='synthetic-'||id::text,updated_at=now() where id=event_row.id;
      insert into public.communication_attempts(event_id,attempt_number,provider,outcome,provider_reference,response_metadata) values(event_row.id,event_row.attempt_count+1,'synthetic','simulated_delivered','synthetic-'||event_row.id::text,'{"external_delivery":false}'::jsonb);
    else raise exception 'restricted test delivery must be processed through the authenticated Worker'; end if;
    processed := processed + 1;
  end loop;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),null,'communication_queue_processed',jsonb_build_object('processed',processed,'mode',settings.environment_mode,'external_delivery',false));
  return processed;
end; $$;

create function public.claim_communication_events(p_limit integer default 25)
returns setof public.communication_events language plpgsql security definer set search_path='' as $$
declare settings public.communication_settings%rowtype; sent_today integer; remaining integer;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into settings from public.communication_settings where id;
  if settings.environment_mode <> 'restricted_test' or settings.production_delivery_enabled then raise exception 'restricted test mode required'; end if;
  select count(*) into sent_today from public.communication_events where delivered_at::date=current_date and status in ('simulated_delivered','provider_accepted','delivered');
  remaining := greatest(0,least(p_limit,settings.daily_send_limit-sent_today));
  if remaining=0 then return; end if;
  return query
    with claimed as (
      select e.id from public.communication_events e
      where (e.status='queued' and e.scheduled_for<=now()) or (e.status='dispatching' and e.next_attempt_at<now())
      order by e.scheduled_for,e.id for update skip locked limit remaining
    )
    update public.communication_events e set status='dispatching',next_attempt_at=now()+interval '10 minutes',updated_at=now()
    from claimed where e.id=claimed.id returning e.*;
end; $$;

create function public.record_communication_dispatch_result(p_event_id uuid, p_accepted boolean, p_provider_reference text default '', p_failure_code text default '')
returns void language plpgsql security definer set search_path='' as $$
declare event_row public.communication_events%rowtype; next_attempt integer;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into event_row from public.communication_events where id=p_event_id for update;
  if event_row.id is null or event_row.status <> 'dispatching' then raise exception 'claimed communication event required'; end if;
  next_attempt := event_row.attempt_count+1;
  update public.communication_events set status=case when p_accepted then 'provider_accepted' else 'failed' end,
    attempt_count=next_attempt,provider_reference=left(coalesce(p_provider_reference,''),240),
    failure_reason=case when p_accepted then '' else left(coalesce(nullif(p_failure_code,''),'provider_rejected'),240) end,
    delivered_at=case when p_accepted then now() else null end,next_attempt_at=null,updated_at=now() where id=p_event_id;
  insert into public.communication_attempts(event_id,attempt_number,provider,outcome,provider_reference,failure_code,response_metadata)
    values(p_event_id,next_attempt,'smtp2go',case when p_accepted then 'provider_accepted' else 'failed' end,left(coalesce(p_provider_reference,''),240),left(coalesce(p_failure_code,''),120),jsonb_build_object('external_delivery',true,'restricted_test',true));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),event_row.patient_id,'communication_dispatch_recorded',jsonb_build_object('event_id',p_event_id,'accepted',p_accepted,'attempt',next_attempt,'failure_code',left(coalesce(p_failure_code,''),120)));
end; $$;

create function public.retry_communication_event(p_event_id uuid) returns void language plpgsql security definer set search_path='' as $$
declare event_row public.communication_events%rowtype; settings public.communication_settings%rowtype;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  select * into event_row from public.communication_events where id=p_event_id;
  select * into settings from public.communication_settings where id;
  if event_row.id is null or event_row.status <> 'failed' then raise exception 'failed communication event required'; end if;
  if event_row.attempt_count >= settings.retry_limit then raise exception 'retry limit reached'; end if;
  update public.communication_events set status='queued',next_attempt_at=now(),failure_reason='',updated_at=now() where id=p_event_id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),event_row.patient_id,'communication_retry_queued',jsonb_build_object('event_id',p_event_id,'attempt_count',event_row.attempt_count));
end; $$;

create function public.approve_review_bundle(p_review_id uuid, p_approve_family boolean, p_next_review_date date default null)
returns jsonb language plpgsql security definer set search_path='' as $$
declare clinician_id uuid; family_id uuid;
begin
  select id into clinician_id from public.review_reports where review_id=p_review_id and audience='clinician' and status='draft' order by version desc limit 1;
  select id into family_id from public.review_reports where review_id=p_review_id and audience='family' and status='draft' order by version desc limit 1;
  if clinician_id is null then raise exception 'draft clinical report required'; end if;
  perform public.approve_review_report(clinician_id,p_next_review_date);
  if p_approve_family then
    if family_id is null then raise exception 'draft family summary required'; end if;
    perform public.approve_review_report(family_id,p_next_review_date);
  end if;
  insert into public.audit_events(actor_id,patient_id,action,detail)
    select auth.uid(),patient_id,'review_bundle_approval_completed',jsonb_build_object('review_id',p_review_id,'clinical_report_id',clinician_id,'family_report_id',case when p_approve_family then family_id else null end,'family_deferred',not p_approve_family)
    from public.review_instances where id=p_review_id;
  return jsonb_build_object('clinicalReportId',clinician_id,'familyReportId',case when p_approve_family then family_id else null end,'familyDeferred',not p_approve_family);
end; $$;

create function public.queue_report_availability_notification(p_report_id uuid)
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

create function public.share_family_review_report(p_report_id uuid, p_notify boolean default true)
returns jsonb language plpgsql security definer set search_path='' as $$
declare report_row public.review_reports%rowtype; notification_id uuid; delivery_id uuid;
begin
  select * into report_row from public.review_reports where id=p_report_id;
  if report_row.id is null or report_row.audience <> 'family' or report_row.status <> 'approved' then raise exception 'approved family report required'; end if;
  if not private.can_manage_care_team(report_row.patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  update public.review_reports set sharing_status='shared',shared_at=now(),shared_by=auth.uid(),updated_at=now() where id=p_report_id;
  insert into public.report_delivery_records(report_id,patient_id,intended_recipient,recipient_organisation,patient_matching_snapshot,status,idempotency_key,delivery_timestamp,created_by)
    values(p_report_id,report_row.patient_id,'Linked family account','Threadline Monitor','{}'::jsonb,'synthetic_sent','family-share:'||p_report_id::text,now(),auth.uid())
    on conflict(idempotency_key) do update set status=excluded.status returning id into delivery_id;
  if p_notify then notification_id := public.queue_report_availability_notification(p_report_id); end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report_row.patient_id,'family_report_explicitly_shared',jsonb_build_object('report_id',p_report_id,'delivery_id',delivery_id,'notification_event_id',notification_id,'notify',p_notify));
  return jsonb_build_object('deliveryId',delivery_id,'notificationEventId',notification_id);
end; $$;

create function private.queue_measurement_request_communication() returns trigger language plpgsql security definer set search_path='' as $$
declare recipient_id uuid; template_key text;
begin
  if new.status not in ('issued','pending') then return new; end if;
  if new.respondent='parent' then select guardian_id into recipient_id from public.guardian_relationships where patient_id=new.patient_id and status='active' order by created_at limit 1; template_key := 'measurement_request';
  elsif new.respondent='teacher' then template_key := 'teacher_questionnaire_invitation';
  elsif new.respondent='child' then template_key := 'child_participation_invitation';
  else template_key := 'measurement_request'; end if;
  perform private.queue_communication(template_key,'email','measurement_request',new.id::text,new.patient_id,recipient_id,new.respondent,now(),jsonb_build_object('due_date',new.due_date,'action_url','/'),new.id::text || ':issued:email',false,auth.uid());
  return new;
end; $$;
create trigger measurement_request_communication after insert on public.measurement_requests for each row execute function private.queue_measurement_request_communication();

create function private.cancel_closed_request_communications() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if new.status in ('completed','cancelled','expired') and old.status is distinct from new.status then
    update public.communication_events set status='cancelled',cancelled_at=now(),failure_reason='workflow_closed',updated_at=now()
      where workflow_type='measurement_request' and workflow_reference=new.id::text and status='queued';
  end if;
  return new;
end; $$;
create trigger measurement_request_communication_close after update of status on public.measurement_requests for each row execute function private.cancel_closed_request_communications();

create function private.queue_profile_communication() returns trigger language plpgsql security definer set search_path='' as $$
declare key text;
begin
  if tg_op='INSERT' then key := case when new.role='clinician' then 'clinician_registration' else 'family_registration' end;
  elsif new.status is distinct from old.status and new.role='clinician' then
    key := case new.status when 'approved' then 'clinician_account_approved' when 'rejected' then 'clinician_account_rejected' when 'suspended' then 'clinician_account_suspended' else null end;
  end if;
  if key is not null then perform private.queue_communication(key,'email','account',new.id::text,null,new.id,new.role::text,now(),jsonb_build_object('display_name',new.display_name,'action_url','/'),new.id::text || ':' || key || ':' || coalesce(new.status::text,'created'),false,auth.uid()); end if;
  return new;
end; $$;
create trigger profile_communication_created after insert on public.profiles for each row execute function private.queue_profile_communication();
create trigger profile_communication_status after update of status on public.profiles for each row execute function private.queue_profile_communication();

revoke all on function private.mask_email(text), private.queue_communication(text,text,text,text,uuid,uuid,text,timestamptz,jsonb,text,boolean,uuid),
  private.queue_measurement_request_communication(), private.cancel_closed_request_communications(), private.queue_profile_communication() from public, anon, authenticated;
revoke all on function public.set_notification_preferences(text,boolean,boolean,boolean,boolean,text,text,boolean),
  public.set_communication_test_mode(text,text[],integer), public.schedule_due_communications(date), public.process_communication_queue(integer),
  public.claim_communication_events(integer), public.record_communication_dispatch_result(uuid,boolean,text,text), public.retry_communication_event(uuid),
  public.approve_review_bundle(uuid,boolean,date), public.queue_report_availability_notification(uuid), public.share_family_review_report(uuid,boolean) from public, anon;
grant execute on function public.set_notification_preferences(text,boolean,boolean,boolean,boolean,text,text,boolean),
  public.set_communication_test_mode(text,text[],integer), public.schedule_due_communications(date), public.process_communication_queue(integer),
  public.claim_communication_events(integer), public.record_communication_dispatch_result(uuid,boolean,text,text), public.retry_communication_event(uuid),
  public.approve_review_bundle(uuid,boolean,date), public.queue_report_availability_notification(uuid), public.share_family_review_report(uuid,boolean) to authenticated;
