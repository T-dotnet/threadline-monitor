alter table public.patients add column if not exists date_of_birth date;
alter table public.patients add constraint patients_birth_year_matches_dob
  check (date_of_birth is null or extract(year from date_of_birth)::smallint = birth_year);

create type public.navigator_transfer_state as enum ('pending','consumed','cancelled','expired');
create type public.navigator_attempt_state as enum ('staged','committed','failed','discarded');

create table public.navigator_transfer_requests (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  clinic_name text not null check (btrim(clinic_name) <> ''),
  state public.navigator_transfer_state not null default 'pending',
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '7 days',
  consumed_at timestamptz,
  cancelled_at timestamptz,
  check (expires_at > created_at),
  check ((state='consumed')=(consumed_at is not null)),
  check ((state='cancelled')=(cancelled_at is not null))
);

create table public.navigator_import_attempts (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.navigator_transfer_requests(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  state public.navigator_attempt_state not null default 'staged',
  authorisation_id uuid not null,
  package_id uuid not null,
  manifest_hash text not null check (manifest_hash ~ '^[a-f0-9]{64}$'),
  pdf_sha256 text not null check (pdf_sha256 ~ '^[a-f0-9]{64}$'),
  pdf_size integer not null check (pdf_size between 1 and 15728640),
  storage_path text not null,
  staged_envelope jsonb not null check (jsonb_typeof(staged_envelope)='object'),
  match_result jsonb not null check (jsonb_typeof(match_result)='object'),
  navigator_receipt jsonb,
  evidence_import_id uuid references public.evidence_imports(id) on delete restrict,
  failure_reason text,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  committed_at timestamptz,
  unique(request_id, authorisation_id),
  check ((state='committed')=(committed_at is not null)),
  check (state not in ('failed','discarded') or failure_reason is not null)
);

create unique index navigator_committed_package_once
  on public.navigator_import_attempts(patient_id,package_id) where state='committed';

create table public.evidence_import_documents (
  id uuid primary key default gen_random_uuid(),
  evidence_import_id uuid not null references public.evidence_imports(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  source_system text not null default 'threadline.navigator',
  filename text not null,
  media_type text not null check (media_type='application/pdf'),
  byte_length integer not null check (byte_length between 1 and 15728640),
  content_sha256 text not null check (content_sha256 ~ '^[a-f0-9]{64}$'),
  storage_bucket text not null default 'navigator-evidence-reports',
  storage_path text not null unique,
  created_at timestamptz not null default now()
);

create function private.enforce_evidence_document_patient_binding() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if not exists(
    select 1 from public.evidence_imports
    where id=new.evidence_import_id and patient_id=new.patient_id
  ) then
    raise exception 'evidence import patient binding mismatch' using errcode='23514';
  end if;
  return new;
end; $$;
create trigger evidence_document_patient_binding
before insert or update on public.evidence_import_documents
for each row execute function private.enforce_evidence_document_patient_binding();

create table public.evidence_import_instrument_definitions (
  id uuid primary key default gen_random_uuid(),
  evidence_import_id uuid not null references public.evidence_imports(id) on delete restrict,
  definition_hash text not null check (definition_hash ~ '^[a-f0-9]{64}$'),
  definition_version text not null,
  source_run_id text not null,
  definition jsonb not null check (jsonb_typeof(definition)='object'),
  created_at timestamptz not null default now(),
  unique(evidence_import_id,definition_hash)
);

alter table public.evidence_import_items add column if not exists visibility text not null default 'clinician_only'
  check (visibility in ('clinician_only','family_visible'));

alter table public.navigator_transfer_requests enable row level security;
alter table public.navigator_import_attempts enable row level security;
alter table public.evidence_import_documents enable row level security;
alter table public.evidence_import_instrument_definitions enable row level security;

create policy navigator_requests_read on public.navigator_transfer_requests for select to authenticated
  using (private.can_access_patient(patient_id) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved'));
create policy navigator_attempts_read on public.navigator_import_attempts for select to authenticated
  using (private.can_access_patient(patient_id) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved'));
create policy navigator_documents_read on public.evidence_import_documents for select to authenticated
  using (private.can_access_patient(patient_id) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved'));
create policy navigator_definitions_read on public.evidence_import_instrument_definitions for select to authenticated
  using (exists(select 1 from public.evidence_imports i where i.id=evidence_import_id and private.can_access_patient(i.patient_id)) and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved'));

drop policy if exists evidence_import_items_read on public.evidence_import_items;
create policy evidence_import_items_read on public.evidence_import_items for select to authenticated using (
  private.can_access_patient(patient_id) and (
    exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved')
    or (visibility='family_visible' and exists(select 1 from public.profiles where id=auth.uid() and role='family' and status='active'))
  )
);

revoke all on public.navigator_transfer_requests,public.navigator_import_attempts,public.evidence_import_documents,public.evidence_import_instrument_definitions from anon,authenticated;
grant select on public.navigator_transfer_requests,public.navigator_import_attempts,public.evidence_import_documents,public.evidence_import_instrument_definitions to authenticated;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('navigator-evidence-reports','navigator-evidence-reports',false,15728640,array['application/pdf'])
on conflict(id) do update set public=false,file_size_limit=15728640,allowed_mime_types=array['application/pdf'];

do $$ begin
  if to_regclass('storage.objects') is not null then
    execute $policy$
      create policy navigator_evidence_report_read on storage.objects for select to authenticated using (
        bucket_id='navigator-evidence-reports' and exists(
          select 1 from public.evidence_import_documents d
          join public.profiles p on p.id=auth.uid() and p.role='clinician' and p.status='approved'
          where d.storage_path=name and private.can_access_patient(d.patient_id)
        )
      )
    $policy$;
  end if;
end $$;

create function public.create_navigator_transfer_request(p_patient_id uuid,p_clinic_name text) returns public.navigator_transfer_requests
language plpgsql security definer set search_path='' as $$
declare result public.navigator_transfer_requests;
begin
  perform private.require_patient_writer(p_patient_id,false);
  if not exists(select 1 from public.patients where id=p_patient_id and date_of_birth is not null) then
    raise exception 'patient full date of birth is required for Navigator matching' using errcode='22023';
  end if;
  insert into public.navigator_transfer_requests(patient_id,clinic_name,created_by)
  values(p_patient_id,btrim(p_clinic_name),auth.uid()) returning * into result;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),p_patient_id,'navigator_transfer_requested',jsonb_build_object('request_id',result.id,'expires_at',result.expires_at));
  return result;
end; $$;

create function public.stage_navigator_import(
  p_request_id uuid,p_authorisation_id uuid,p_package_id uuid,p_manifest_hash text,
  p_pdf_sha256 text,p_pdf_size integer,p_storage_path text,p_envelope jsonb,p_match_result jsonb
) returns uuid language plpgsql security definer set search_path='' as $$
declare req public.navigator_transfer_requests%rowtype; result uuid;
begin
  select * into req from public.navigator_transfer_requests where id=p_request_id for update;
  if req.id is null or req.state<>'pending' or req.expires_at<=now() then raise exception 'transfer request is not available'; end if;
  perform private.require_patient_writer(req.patient_id,false);
  if coalesce(p_match_result->>'status','') not in ('match','name_confirmation_required') then raise exception 'patient match blocked'; end if;
  insert into public.navigator_import_attempts(request_id,patient_id,authorisation_id,package_id,manifest_hash,pdf_sha256,pdf_size,storage_path,staged_envelope,match_result,created_by)
  values(req.id,req.patient_id,p_authorisation_id,p_package_id,p_manifest_hash,p_pdf_sha256,p_pdf_size,p_storage_path,p_envelope,p_match_result,auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail)
  values(auth.uid(),req.patient_id,'navigator_import_staged',jsonb_build_object('attempt_id',result,'request_id',req.id,'package_id',p_package_id,'match_status',p_match_result->>'status'));
  return result;
end; $$;

create function public.fail_navigator_import(p_attempt_id uuid,p_reason text) returns void
language plpgsql security definer set search_path='' as $$
declare item public.navigator_import_attempts%rowtype;
begin
  select * into item from public.navigator_import_attempts where id=p_attempt_id for update;
  if item.id is null then raise exception 'attempt not found'; end if;
  perform private.require_patient_writer(item.patient_id,false);
  if item.state='staged' then update public.navigator_import_attempts set state='failed',failure_reason=left(p_reason,500),updated_at=now() where id=item.id; end if;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),item.patient_id,'navigator_import_failed',jsonb_build_object('attempt_id',item.id,'reason',left(p_reason,500)));
end; $$;

create function public.commit_navigator_import(p_attempt_id uuid,p_receipt jsonb,p_name_reason text default null) returns uuid
language plpgsql security definer set search_path='' as $$
declare item public.navigator_import_attempts%rowtype; req public.navigator_transfer_requests%rowtype; pkg jsonb; import_id uuid; definition jsonb; source_role text;
begin
  select * into item from public.navigator_import_attempts where id=p_attempt_id for update;
  if item.id is null or item.state<>'staged' then raise exception 'staged attempt not available'; end if;
  select * into req from public.navigator_transfer_requests where id=item.request_id for update;
  perform private.require_patient_writer(item.patient_id,false);
  if req.state<>'pending' or req.expires_at<=now() then raise exception 'transfer request is no longer available'; end if;
  if p_receipt->>'status'<>'consumed' or p_receipt->>'authorisationId'<>item.authorisation_id::text or p_receipt->>'manifestHash'<>item.manifest_hash then raise exception 'Navigator receipt is invalid'; end if;
  if item.match_result->>'status'='name_confirmation_required' and btrim(coalesce(p_name_reason,''))='' then raise exception 'name mismatch confirmation reason required'; end if;
  pkg:=jsonb_set(item.staged_envelope->'evidencePackage','{subject,externalId}',to_jsonb(item.patient_id::text),true);
  import_id:=public.import_evidence_package(item.patient_id,pkg);
  update public.evidence_imports set patient_match_snapshot=item.match_result where id=import_id;
  update public.evidence_import_items set visibility=case when informant->>'role'='parent' then 'family_visible' else 'clinician_only' end where evidence_import_id=import_id;
  insert into public.evidence_import_documents(evidence_import_id,patient_id,filename,media_type,byte_length,content_sha256,storage_path)
  values(import_id,item.patient_id,item.staged_envelope#>>'{pdf,filename}','application/pdf',item.pdf_size,item.pdf_sha256,replace(item.storage_path,'staged/','committed/'));
  for definition in select value from jsonb_array_elements(coalesce(item.staged_envelope->'instrumentDefinitions','[]'::jsonb)) loop
    insert into public.evidence_import_instrument_definitions(evidence_import_id,definition_hash,definition_version,source_run_id,definition)
    values(import_id,definition->>'definitionHash',definition->>'version',definition->>'runId',definition->'definition') on conflict do nothing;
  end loop;
  update public.navigator_import_attempts set state='committed',navigator_receipt=p_receipt,evidence_import_id=import_id,storage_path=replace(storage_path,'staged/','committed/'),committed_at=now(),updated_at=now() where id=item.id;
  update public.navigator_transfer_requests set state='consumed',consumed_at=now() where id=req.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),item.patient_id,'navigator_import_committed',jsonb_build_object('attempt_id',item.id,'evidence_import_id',import_id,'name_confirmation_reason',nullif(btrim(coalesce(p_name_reason,'')),'')));
  return import_id;
end; $$;

create function public.cancel_navigator_transfer_request(p_request_id uuid) returns void language plpgsql security definer set search_path='' as $$
declare req public.navigator_transfer_requests%rowtype;
begin
  select * into req from public.navigator_transfer_requests where id=p_request_id for update;
  perform private.require_patient_writer(req.patient_id,false);
  if req.state<>'pending' then raise exception 'only a pending request can be cancelled'; end if;
  update public.navigator_transfer_requests set state='cancelled',cancelled_at=now() where id=req.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),req.patient_id,'navigator_transfer_cancelled',jsonb_build_object('request_id',req.id));
end; $$;

revoke all on function public.create_navigator_transfer_request(uuid,text),public.stage_navigator_import(uuid,uuid,uuid,text,text,integer,text,jsonb,jsonb),public.fail_navigator_import(uuid,text),public.commit_navigator_import(uuid,jsonb,text),public.cancel_navigator_transfer_request(uuid) from public,anon;
grant execute on function public.create_navigator_transfer_request(uuid,text),public.stage_navigator_import(uuid,uuid,uuid,text,text,integer,text,jsonb,jsonb),public.fail_navigator_import(uuid,text),public.commit_navigator_import(uuid,jsonb,text),public.cancel_navigator_transfer_request(uuid) to authenticated;

insert into public.audit_events(actor_id,action,detail)
select id,'navigator_evidence_transfer_schema_established',jsonb_build_object('feature_flag_default',false,'synthetic_only',true,'pdf_limit_bytes',15728640)
from public.profiles where role='admin' order by created_at limit 1;
