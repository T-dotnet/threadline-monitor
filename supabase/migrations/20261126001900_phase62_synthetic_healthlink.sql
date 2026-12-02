create table public.synthetic_provider_directory (
  id uuid primary key,
  clinician_name text not null,
  practice_name text not null,
  organisation_identifier text not null,
  provider_identifier text not null,
  messaging_address text not null check (messaging_address ~ '^[A-Z0-9]{8}$'),
  capabilities text[] not null default array['REF_I12_PDF']::text[],
  active boolean not null default true,
  synthetic boolean not null default true check (synthetic),
  unique(provider_identifier), unique(messaging_address)
);

create table public.secure_messages (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  report_id uuid not null references public.review_reports(id) on delete restrict,
  report_version integer not null,
  supersedes_report_id uuid references public.review_reports(id) on delete restrict,
  recipient_id uuid not null references public.synthetic_provider_directory(id) on delete restrict,
  recipient_snapshot jsonb not null check (jsonb_typeof(recipient_snapshot)='object'),
  message_identifier text not null unique,
  idempotency_key text not null unique,
  status text not null check (status in ('ready','queued','submitted','awaiting_acknowledgement','import_confirmed','failed','retry_required','cancelled')),
  transport_provider text not null default 'synthetic' check (transport_provider='synthetic'),
  message_snapshot jsonb not null check (jsonb_typeof(message_snapshot)='object'),
  content_sha256 text not null check (content_sha256 ~ '^[a-f0-9]{64}$'),
  pdf_bytes integer not null check (pdf_bytes > 0),
  encoded_payload_bytes integer not null check (encoded_payload_bytes > 0),
  message_bytes integer not null check (message_bytes > 0),
  attempt_count integer not null default 0 check (attempt_count between 0 and 3),
  failure_code text not null default '',
  failure_detail text not null default '',
  prepared_by uuid not null references public.profiles(id) on delete restrict,
  prepared_at timestamptz not null default now(),
  submitted_at timestamptz,
  acknowledged_at timestamptz,
  synthetic boolean not null default true check (synthetic),
  unique(report_id,recipient_id,report_version)
);

create table public.secure_message_attempts (
  id uuid primary key default gen_random_uuid(),
  message_id uuid not null references public.secure_messages(id) on delete restrict,
  attempt_number integer not null check (attempt_number between 1 and 3),
  outcome text not null,
  failure_code text not null default '',
  attempted_by uuid not null references public.profiles(id) on delete restrict,
  attempted_at timestamptz not null default now(),
  synthetic boolean not null default true check (synthetic),
  unique(message_id,attempt_number)
);

create table public.secure_acknowledgements (
  id uuid primary key default gen_random_uuid(),
  message_id uuid not null references public.secure_messages(id) on delete restrict,
  acknowledgement_identifier text not null unique,
  code text not null check (code in ('AA','AE','AR')),
  detail text not null,
  received_at timestamptz not null default now(),
  synthetic boolean not null default true check (synthetic),
  unique(message_id)
);

alter table public.synthetic_provider_directory enable row level security;
alter table public.secure_messages enable row level security;
alter table public.secure_message_attempts enable row level security;
alter table public.secure_acknowledgements enable row level security;

create policy synthetic_provider_directory_read on public.synthetic_provider_directory for select to authenticated using (
  private.can_use_app() and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved')
);
create policy secure_messages_read on public.secure_messages for select to authenticated using (
  private.can_access_patient(patient_id) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved')
);
create policy secure_message_attempts_read on public.secure_message_attempts for select to authenticated using (
  exists(select 1 from public.secure_messages m where m.id=message_id and private.can_access_patient(m.patient_id))
  and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved')
);
create policy secure_acknowledgements_read on public.secure_acknowledgements for select to authenticated using (
  exists(select 1 from public.secure_messages m where m.id=message_id and private.can_access_patient(m.patient_id))
  and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved')
);

revoke all on public.synthetic_provider_directory,public.secure_messages,public.secure_message_attempts,public.secure_acknowledgements from anon,authenticated;
grant select on public.synthetic_provider_directory,public.secure_messages,public.secure_message_attempts,public.secure_acknowledgements to authenticated;

create function private.prevent_secure_message_evidence_change() returns trigger language plpgsql security definer set search_path='' as $$
begin raise exception 'secure messaging evidence is append-only' using errcode='55000'; end; $$;
create trigger secure_message_attempt_immutable before update or delete on public.secure_message_attempts for each row execute function private.prevent_secure_message_evidence_change();
create trigger secure_acknowledgement_immutable before update or delete on public.secure_acknowledgements for each row execute function private.prevent_secure_message_evidence_change();

create function public.prepare_synthetic_secure_message(
  p_report_id uuid,p_recipient_id uuid,p_message_identifier text,p_idempotency_key text,p_message_snapshot jsonb,
  p_content_sha256 text,p_pdf_bytes integer,p_encoded_payload_bytes integer,p_message_bytes integer
) returns uuid language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; recipient public.synthetic_provider_directory%rowtype; result uuid; existing uuid;
begin
  select * into report from public.review_reports where id=p_report_id;
  if report.id is null or report.status <> 'approved' or report.audience <> 'clinician' or report.revoked_at is not null then raise exception 'approved current clinician report required'; end if;
  perform private.require_patient_writer(report.patient_id,false);
  select * into recipient from public.synthetic_provider_directory where id=p_recipient_id and active;
  if recipient.id is null then raise exception 'active synthetic recipient required'; end if;
  if p_message_snapshot->>'syntheticTransport' <> 'true' or p_message_snapshot->>'format' <> 'HL7 v2.3.1 REF^I12' then raise exception 'synthetic REF message snapshot required'; end if;
  if p_pdf_bytes > 3145728 or p_encoded_payload_bytes > 4194304 or p_message_bytes > 4259840 then raise exception 'message size exceeds synthetic profile'; end if;
  select id into existing from public.secure_messages where idempotency_key=p_idempotency_key or (report_id=report.id and recipient_id=recipient.id and report_version=report.version);
  if existing is not null then
    insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'secure_message_duplicate_prevented',jsonb_build_object('message_id',existing,'report_id',report.id,'recipient_id',recipient.id));
    return existing;
  end if;
  insert into public.secure_messages(patient_id,report_id,report_version,supersedes_report_id,recipient_id,recipient_snapshot,message_identifier,idempotency_key,status,message_snapshot,content_sha256,pdf_bytes,encoded_payload_bytes,message_bytes,prepared_by)
  values(report.patient_id,report.id,report.version,report.supersedes_id,recipient.id,jsonb_build_object('clinicianName',recipient.clinician_name,'practiceName',recipient.practice_name,'organisationIdentifier',recipient.organisation_identifier,'providerIdentifier',recipient.provider_identifier,'messagingAddress',recipient.messaging_address,'capabilities',recipient.capabilities,'synthetic',true),btrim(p_message_identifier),btrim(p_idempotency_key),'ready',p_message_snapshot,p_content_sha256,p_pdf_bytes,p_encoded_payload_bytes,p_message_bytes,auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'synthetic_secure_message_prepared',jsonb_build_object('message_id',result,'report_id',report.id,'report_version',report.version,'recipient_id',recipient.id,'pdf_bytes',p_pdf_bytes,'encoded_payload_bytes',p_encoded_payload_bytes,'message_bytes',p_message_bytes));
  return result;
end; $$;

create function public.submit_synthetic_secure_message(p_message_id uuid,p_scenario text default 'positive_ack') returns text
language plpgsql security definer set search_path='' as $$
declare message public.secure_messages%rowtype; next_attempt integer; next_status text; failure text := ''; ack_code text; ack_detail text;
begin
  select * into message from public.secure_messages where id=p_message_id for update;
  if message.id is null then raise exception 'secure message not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(message.patient_id,false);
  if message.status not in ('ready','retry_required') then raise exception 'message is not eligible for submission'; end if;
  next_attempt := message.attempt_count + 1;
  if next_attempt > 3 then raise exception 'retry limit reached'; end if;
  if p_scenario='positive_ack' then next_status:='import_confirmed'; ack_code:='AA'; ack_detail:='Synthetic receiving system accepted responsibility for import. This does not confirm reading or clinical action.';
  elsif p_scenario='negative_ack' then next_status:='failed'; failure:='negative_acknowledgement'; ack_code:='AE'; ack_detail:='Synthetic receiving system could not import the message.';
  elsif p_scenario='missing_ack' then next_status:='awaiting_acknowledgement';
  elsif p_scenario='temporary_failure' then next_status:='retry_required'; failure:='temporary_transport_failure';
  elsif p_scenario='invalid_recipient' then next_status:='failed'; failure:='invalid_recipient';
  elsif p_scenario='invalid_message' then next_status:='failed'; failure:='invalid_message';
  elsif p_scenario='message_size_failure' then next_status:='failed'; failure:='message_size_exceeded';
  else raise exception 'unsupported synthetic scenario'; end if;
  insert into public.secure_message_attempts(message_id,attempt_number,outcome,failure_code,attempted_by) values(message.id,next_attempt,p_scenario,failure,auth.uid());
  update public.secure_messages set status=next_status,attempt_count=next_attempt,failure_code=failure,failure_detail=case when failure='' then '' else replace(failure,'_',' ') end,submitted_at=coalesce(submitted_at,now()),acknowledged_at=case when ack_code is not null then now() else acknowledged_at end where id=message.id;
  if ack_code is not null then insert into public.secure_acknowledgements(message_id,acknowledgement_identifier,code,detail) values(message.id,'SYNACK-'||replace(gen_random_uuid()::text,'-',''),ack_code,ack_detail); end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),message.patient_id,'synthetic_secure_message_outcome',jsonb_build_object('message_id',message.id,'scenario',p_scenario,'status',next_status,'attempt',next_attempt,'acknowledgement_code',ack_code));
  return next_status;
end; $$;

create function public.retry_synthetic_secure_message(p_message_id uuid,p_scenario text default 'positive_ack') returns text
language plpgsql security definer set search_path='' as $$
declare message public.secure_messages%rowtype;
begin
  select * into message from public.secure_messages where id=p_message_id;
  if message.id is null then raise exception 'secure message not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(message.patient_id,false);
  if message.status <> 'retry_required' then raise exception 'message does not require retry'; end if;
  if message.attempt_count >= 3 then raise exception 'retry limit reached'; end if;
  return public.submit_synthetic_secure_message(p_message_id,p_scenario);
end; $$;

create function public.cancel_synthetic_secure_message(p_message_id uuid,p_reason text) returns void language plpgsql security definer set search_path='' as $$
declare message public.secure_messages%rowtype;
begin select * into message from public.secure_messages where id=p_message_id for update; if message.id is null then raise exception 'secure message not found'; end if; perform private.require_patient_writer(message.patient_id,false); if message.status in ('import_confirmed','failed','cancelled') then raise exception 'terminal message cannot be cancelled'; end if; if btrim(coalesce(p_reason,''))='' then raise exception 'cancellation reason required'; end if; update public.secure_messages set status='cancelled',failure_detail=btrim(p_reason) where id=message.id; insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),message.patient_id,'synthetic_secure_message_cancelled',jsonb_build_object('message_id',message.id,'reason',btrim(p_reason))); end; $$;

revoke all on function public.prepare_synthetic_secure_message(uuid,uuid,text,text,jsonb,text,integer,integer,integer),public.submit_synthetic_secure_message(uuid,text),public.retry_synthetic_secure_message(uuid,text),public.cancel_synthetic_secure_message(uuid,text) from public,anon;
grant execute on function public.prepare_synthetic_secure_message(uuid,uuid,text,text,jsonb,text,integer,integer,integer),public.submit_synthetic_secure_message(uuid,text),public.retry_synthetic_secure_message(uuid,text),public.cancel_synthetic_secure_message(uuid,text) to authenticated;

insert into public.synthetic_provider_directory(id,clinician_name,practice_name,organisation_identifier,provider_identifier,messaging_address,capabilities) values
('61000000-0000-4000-8000-000000000001','Dr Alex Rivers','Harbour Child Health','SYNTH-ORG-001','SYNTH-PROV-001','SYNTH001',array['REF_I12_PDF','REF_I12_TEXT']),
('61000000-0000-4000-8000-000000000002','Dr Morgan Lee','Gumtree Family Practice','SYNTH-ORG-002','SYNTH-PROV-002','SYNTH002',array['REF_I12_PDF']),
('61000000-0000-4000-8000-000000000003','Dr Casey Patel','Southern Paediatrics','SYNTH-ORG-003','SYNTH-PROV-003','SYNTH003',array['REF_I12_PDF','REF_I12_TEXT']);
