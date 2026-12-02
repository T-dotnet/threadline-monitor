create table public.integration_partners (
  id uuid primary key default gen_random_uuid(),
  partner_key text not null unique,
  display_name text not null,
  status text not null check (status in ('development','active','suspended','retired')),
  environment text not null default 'synthetic' check (environment='synthetic'),
  allowed_contracts text[] not null default '{}'::text[],
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.integration_credentials (
  id uuid primary key default gen_random_uuid(),
  partner_id uuid not null references public.integration_partners(id) on delete restrict,
  credential_key text not null unique,
  secret_fingerprint text not null check (secret_fingerprint ~ '^[a-f0-9]{64}$'),
  scopes text[] not null check (cardinality(scopes)>0),
  status text not null check (status in ('active','revoked','expired')),
  valid_from timestamptz not null,
  expires_at timestamptz not null,
  requests_per_minute integer not null check (requests_per_minute between 1 and 600),
  revoked_at timestamptz,
  revoked_by uuid references public.profiles(id) on delete restrict,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  check (expires_at>valid_from),
  check ((status='revoked' and revoked_at is not null and revoked_by is not null) or status<>'revoked')
);

create table public.integration_request_audit (
  id uuid primary key default gen_random_uuid(),
  partner_id uuid not null references public.integration_partners(id) on delete restrict,
  credential_id uuid references public.integration_credentials(id) on delete restrict,
  patient_id uuid references public.patients(id) on delete restrict,
  correlation_id text not null,
  idempotency_key text not null,
  contract_key text not null,
  contract_version text not null,
  request_body_sha256 text not null check (request_body_sha256 ~ '^[a-f0-9]{64}$'),
  outcome text not null check (outcome in ('accepted','duplicate','rejected','failed','corrected','withdrawn')),
  failure_code text not null default '',
  request_timestamp timestamptz not null,
  recorded_at timestamptz not null default now(),
  unique(partner_id,idempotency_key)
);

create table public.structured_review_imports (
  id uuid primary key default gen_random_uuid(),
  return_id uuid not null unique,
  patient_id uuid not null references public.patients(id) on delete restrict,
  source_system text not null,
  source_record_id text not null,
  source_version text not null,
  checksum text not null check (checksum ~ '^[a-f0-9]{64}$'),
  original_return jsonb not null check (jsonb_typeof(original_return)='object'),
  supersedes_return_id uuid,
  imported_by uuid not null references public.profiles(id) on delete restrict,
  imported_at timestamptz not null default now(),
  unique(source_system,source_record_id,source_version)
);

create table public.integration_transfer_controls (
  id uuid primary key default gen_random_uuid(),
  control_id uuid not null unique,
  patient_id uuid not null references public.patients(id) on delete restrict,
  target_contract text not null check (target_contract in ('evidence-package','measurement-exchange','structured-review')),
  action text not null check (action in ('correct','withdraw')),
  target_transfer_id uuid not null,
  replacement_transfer_id uuid,
  reason text not null check (btrim(reason)<>''),
  effective_at timestamptz not null,
  source_snapshot jsonb not null check (jsonb_typeof(source_snapshot)='object'),
  recorded_by uuid not null references public.profiles(id) on delete restrict,
  recorded_at timestamptz not null default now(),
  check ((action='correct' and replacement_transfer_id is not null) or (action='withdraw' and replacement_transfer_id is null))
);

alter table public.integration_partners enable row level security;
alter table public.integration_credentials enable row level security;
alter table public.integration_request_audit enable row level security;
alter table public.structured_review_imports enable row level security;
alter table public.integration_transfer_controls enable row level security;

create policy integration_partners_admin_read on public.integration_partners for select to authenticated using (private.is_admin());
create policy integration_credentials_admin_read on public.integration_credentials for select to authenticated using (private.is_admin());
create policy integration_request_audit_governed_read on public.integration_request_audit for select to authenticated using (
  private.is_admin() or (patient_id is not null and private.can_access_patient(patient_id) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved'))
);
create policy structured_review_imports_patient_read on public.structured_review_imports for select to authenticated using (
  private.can_access_patient(patient_id) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved')
);
create policy integration_transfer_controls_patient_read on public.integration_transfer_controls for select to authenticated using (
  private.can_access_patient(patient_id) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved')
);

revoke all on public.integration_partners,public.integration_credentials,public.integration_request_audit,public.structured_review_imports,public.integration_transfer_controls from anon,authenticated;
grant select on public.integration_partners,public.integration_credentials,public.integration_request_audit,public.structured_review_imports,public.integration_transfer_controls to authenticated;

create function private.prevent_integration_evidence_change() returns trigger language plpgsql security definer set search_path='' as $$
begin raise exception 'integration evidence is append-only' using errcode='55000'; end; $$;
create trigger integration_request_audit_immutable before update or delete on public.integration_request_audit for each row execute function private.prevent_integration_evidence_change();
create trigger structured_review_imports_immutable before update or delete on public.structured_review_imports for each row execute function private.prevent_integration_evidence_change();
create trigger integration_transfer_controls_immutable before update or delete on public.integration_transfer_controls for each row execute function private.prevent_integration_evidence_change();

create function public.register_synthetic_integration_partner(
  p_partner_key text,p_display_name text,p_allowed_contracts text[],p_credential_key text,p_secret_fingerprint text,p_scopes text[],p_valid_from timestamptz,p_expires_at timestamptz,p_requests_per_minute integer
) returns uuid language plpgsql security definer set search_path='' as $$
declare partner_id uuid;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if btrim(coalesce(p_partner_key,''))='' or btrim(coalesce(p_display_name,''))='' then raise exception 'partner identity required'; end if;
  insert into public.integration_partners(partner_key,display_name,status,allowed_contracts,created_by)
  values(btrim(p_partner_key),btrim(p_display_name),'development',p_allowed_contracts,auth.uid()) returning id into partner_id;
  insert into public.integration_credentials(partner_id,credential_key,secret_fingerprint,scopes,status,valid_from,expires_at,requests_per_minute,created_by)
  values(partner_id,btrim(p_credential_key),lower(p_secret_fingerprint),p_scopes,'active',p_valid_from,p_expires_at,p_requests_per_minute,auth.uid());
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'synthetic_integration_partner_registered',jsonb_build_object('partner_id',partner_id,'partner_key',btrim(p_partner_key),'contracts',p_allowed_contracts,'credential_key',btrim(p_credential_key),'synthetic_only',true));
  return partner_id;
end; $$;

create function public.revoke_synthetic_integration_credential(p_credential_id uuid,p_reason text) returns void language plpgsql security definer set search_path='' as $$
declare credential public.integration_credentials%rowtype;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if btrim(coalesce(p_reason,''))='' then raise exception 'revocation reason required'; end if;
  select * into credential from public.integration_credentials where id=p_credential_id for update;
  if credential.id is null then raise exception 'credential not found' using errcode='P0002'; end if;
  if credential.status='revoked' then return; end if;
  update public.integration_credentials set status='revoked',revoked_at=now(),revoked_by=auth.uid() where id=credential.id;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'synthetic_integration_credential_revoked',jsonb_build_object('credential_id',credential.id,'partner_id',credential.partner_id,'reason',btrim(p_reason)));
end; $$;

create function public.import_structured_review_return(p_patient_id uuid,p_return jsonb) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; existing uuid; target uuid;
begin
  perform private.require_patient_writer(p_patient_id,false);
  if p_return->>'schemaVersion'<>'1.0' or p_return#>>'{subject,externalId}'<>p_patient_id::text or not ((p_return#>'{authorisation,scope}') ? 'monitor.structured-review.import') then raise exception 'invalid or unauthorised structured review return' using errcode='42501'; end if;
  select id into existing from public.structured_review_imports where source_system=p_return->>'sourceSystem' and source_record_id=p_return->>'sourceRecordId' and source_version=p_return->>'sourceVersion';
  if existing is not null then
    insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'structured_review_duplicate_prevented',jsonb_build_object('existing_import_id',existing)); return existing;
  end if;
  if p_return ? 'correction' then
    select id into target from public.structured_review_imports where return_id=(p_return#>>'{correction,supersedesReturnId}')::uuid and patient_id=p_patient_id;
    if target is null then raise exception 'structured review correction target not found'; end if;
  end if;
  insert into public.structured_review_imports(return_id,patient_id,source_system,source_record_id,source_version,checksum,original_return,supersedes_return_id,imported_by)
  values((p_return->>'returnId')::uuid,p_patient_id,p_return->>'sourceSystem',p_return->>'sourceRecordId',p_return->>'sourceVersion',p_return#>>'{manifest,checksum}',p_return,case when p_return ? 'correction' then (p_return#>>'{correction,supersedesReturnId}')::uuid else null end,auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'structured_review_return_imported',jsonb_build_object('import_id',result,'return_id',p_return->>'returnId','source_system',p_return->>'sourceSystem','source_version',p_return->>'sourceVersion','correction',p_return ? 'correction'));
  return result;
end; $$;

revoke all on function public.register_synthetic_integration_partner(text,text,text[],text,text,text[],timestamptz,timestamptz,integer),public.revoke_synthetic_integration_credential(uuid,text),public.import_structured_review_return(uuid,jsonb) from public,anon;
grant execute on function public.register_synthetic_integration_partner(text,text,text[],text,text,text[],timestamptz,timestamptz,integer),public.revoke_synthetic_integration_credential(uuid,text),public.import_structured_review_return(uuid,jsonb) to authenticated;
