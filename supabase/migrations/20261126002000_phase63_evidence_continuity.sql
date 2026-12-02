alter table public.evidence_imports
  add column if not exists package_kind text not null default 'legacy_evidence_package',
  add column if not exists sharing_authorisation jsonb not null default '{}'::jsonb check (jsonb_typeof(sharing_authorisation)='object'),
  add column if not exists patient_match_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(patient_match_snapshot)='object'),
  add column if not exists seal_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(seal_snapshot)='object');

create table public.evidence_import_items (
  id uuid primary key default gen_random_uuid(),
  evidence_import_id uuid not null references public.evidence_imports(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  source_item_id text not null,
  source_version text not null,
  category text not null check (category in ('developmental_clinical_background','presenting_concern','perspective','historical_measurement','strength','support_strategy','family_priority','candidate_goal','historical_observation','document_metadata','outstanding_information','clinician_finding','legacy_item')),
  source_status text not null check (source_status in ('draft','final','superseded')),
  observed_at timestamptz,
  recorded_at timestamptz not null,
  informant jsonb not null check (jsonb_typeof(informant)='object'),
  provenance text not null,
  collected_state text not null check (collected_state in ('answered','nil','not_applicable','not_collected')),
  verification text not null check (verification in ('reported','verified','not_verified')),
  payload jsonb not null check (jsonb_typeof(payload)='object'),
  instrument_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(instrument_snapshot)='object'),
  response_snapshot jsonb not null default '[]'::jsonb check (jsonb_typeof(response_snapshot)='array'),
  document_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(document_snapshot)='object'),
  supersedes_source_item_id text,
  relevance_status text not null default 'not_reviewed' check (relevance_status in ('not_reviewed','relevant','requires_update','missing','not_relevant')),
  relevance_note text not null default '',
  reviewed_by uuid references public.profiles(id) on delete restrict,
  reviewed_at timestamptz,
  imported_at timestamptz not null default now(),
  unique(evidence_import_id,source_item_id,source_version),
  check ((relevance_status='not_reviewed' and reviewed_at is null and reviewed_by is null) or (relevance_status<>'not_reviewed' and reviewed_at is not null and reviewed_by is not null))
);

alter table public.evidence_import_items enable row level security;
create policy evidence_import_items_read on public.evidence_import_items for select to authenticated using (private.can_access_patient(patient_id));
revoke all on public.evidence_import_items from anon,authenticated;
grant select on public.evidence_import_items to authenticated;

create function private.prevent_evidence_import_source_change() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if new.evidence_import_id<>old.evidence_import_id or new.patient_id<>old.patient_id or new.source_item_id<>old.source_item_id or new.source_version<>old.source_version or new.category<>old.category or new.source_status<>old.source_status or new.observed_at is distinct from old.observed_at or new.recorded_at<>old.recorded_at or new.informant<>old.informant or new.provenance<>old.provenance or new.collected_state<>old.collected_state or new.verification<>old.verification or new.payload<>old.payload or new.instrument_snapshot<>old.instrument_snapshot or new.response_snapshot<>old.response_snapshot or new.document_snapshot<>old.document_snapshot or new.supersedes_source_item_id is distinct from old.supersedes_source_item_id then raise exception 'imported evidence source snapshot is immutable' using errcode='55000'; end if;
  return new;
end; $$;
create trigger evidence_import_source_immutable before update on public.evidence_import_items for each row execute function private.prevent_evidence_import_source_change();
create trigger evidence_import_item_no_delete before delete on public.evidence_import_items for each row execute function private.prevent_secure_message_evidence_change();

create or replace function public.import_evidence_package(p_patient_id uuid,p_package jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare result uuid; existing uuid; item jsonb; schema_version text:=p_package->>'schemaVersion'; source_system text:=p_package->>'sourceSystem'; source_record text:=p_package->>'sourceRecordId'; source_version text:=p_package->>'sourceVersion'; category text; role text;
begin
  perform private.require_patient_writer(p_patient_id,false);
  if p_package#>>'{subject,externalId}'<>p_patient_id::text or p_package#>>'{manifest,algorithm}'<>'sha256' then raise exception 'invalid or mismatched Evidence Package'; end if;
  if schema_version not in ('0.1','1.0') then raise exception 'unsupported Evidence Package contract'; end if;
  if schema_version='0.1' and not ((p_package#>'{consent,scope}') ? 'evidence.import') then raise exception 'evidence import consent required' using errcode='42501'; end if;
  if schema_version='1.0' and not ((p_package#>'{sharingAuthorisation,scope}') ? 'monitor.evidence.import') then raise exception 'explicit evidence sharing authorisation required' using errcode='42501'; end if;
  select id into existing from public.evidence_imports where evidence_imports.source_system=source_system and evidence_imports.source_record_id=source_record and evidence_imports.source_version=source_version;
  if existing is not null then insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'evidence_import_duplicate_prevented',jsonb_build_object('existing_import_id',existing,'source_system',source_system,'source_record_id',source_record,'source_version',source_version)); return existing; end if;
  insert into public.evidence_imports(package_id,patient_id,source_system,source_record_id,source_version,schema_version,checksum,original_package,imported_by,package_kind,sharing_authorisation,patient_match_snapshot,seal_snapshot)
  values((p_package->>'packageId')::uuid,p_patient_id,source_system,source_record,source_version,schema_version,p_package#>>'{manifest,checksum}',p_package,auth.uid(),coalesce(p_package->>'packageKind','legacy_evidence_package'),coalesce(p_package->'sharingAuthorisation',p_package->'consent','{}'::jsonb),jsonb_build_object('method','external_id_and_namespace','externalId',p_package#>>'{subject,externalId}','namespace',p_package#>>'{subject,namespace}','matchedPatientId',p_patient_id,'exact',true),coalesce(p_package->'seal','{}'::jsonb)) returning id into result;
  for item in select value from jsonb_array_elements(p_package->'items') loop
    category:=case when schema_version='1.0' then item->>'category' else 'legacy_item' end;
    role:=case when schema_version='1.0' then item#>>'{informant,role}' else item#>>'{reporter,role}' end;
    insert into public.evidence_import_items(evidence_import_id,patient_id,source_item_id,source_version,category,source_status,observed_at,recorded_at,informant,provenance,collected_state,verification,payload,instrument_snapshot,response_snapshot,document_snapshot,supersedes_source_item_id)
    values(result,p_patient_id,item->>'sourceItemId',item->>'sourceVersion',category,coalesce(item->>'status','final'),nullif(item->>'observedAt','')::timestamptz,(item->>'recordedAt')::timestamptz,coalesce(item->'informant',item->'reporter','{}'::jsonb),coalesce(item->>'provenance','seed'),item->>'collectedState',item->>'verification',coalesce(item->'payload','{}'::jsonb),coalesce(item->'instrument','{}'::jsonb),coalesce(item->'responses','[]'::jsonb),coalesce(item->'sourceDocument','{}'::jsonb),item->>'supersedesSourceItemId');
    if category='historical_measurement' and jsonb_typeof(item->'instrument')='object' and jsonb_typeof(item->'responses')='array' then
      insert into public.measurement_imports(import_id,patient_id,source_system,source_record_id,source_version,schema_version,instrument_key,instrument_version,respondent,checksum,original_import,imported_by,measured_at,definition_hash,informant_identity,scoring_provenance,sharing_authorisation,patient_match_snapshot)
      values(gen_random_uuid(),p_patient_id,source_system,source_record||':'||(item->>'sourceItemId'),item->>'sourceVersion','1.0-evidence',item#>>'{instrument,key}',item#>>'{instrument,version}',role,p_package#>>'{manifest,checksum}',jsonb_build_object('schemaVersion','1.0-evidence','sourceSystem',source_system,'sourceRecordId',source_record||':'||(item->>'sourceItemId'),'sourceVersion',item->>'sourceVersion','measuredAt',item->>'observedAt','instrument',item->'instrument','respondent',role,'informant',item->'informant','scoring',coalesce(item#>'{payload,scoring}','{}'::jsonb)||jsonb_build_object('methodologyKey',item#>>'{instrument,scoringMethodologyKey}','methodologyVersion',item#>>'{instrument,scoringMethodologyVersion}'),'responses',item->'responses','sharingAuthorisation',p_package->'sharingAuthorisation','sourceEvidencePackageId',result),auth.uid(),nullif(item->>'observedAt','')::timestamptz,item#>>'{instrument,definitionHash}',item->'informant',coalesce(item#>'{payload,scoring}','{}'::jsonb),p_package->'sharingAuthorisation',jsonb_build_object('method','evidence_package_subject_match','matchedPatientId',p_patient_id,'exact',true)) on conflict(source_system,source_record_id,source_version) do nothing;
    end if;
  end loop;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'evidence_package_imported',jsonb_build_object('import_id',result,'schema_version',schema_version,'package_kind',coalesce(p_package->>'packageKind','legacy_evidence_package'),'item_count',jsonb_array_length(p_package->'items'),'sharing_authorisation_reference',p_package#>>'{sharingAuthorisation,reference}'));
  return result;
end; $$;

create function public.review_evidence_import_item(p_item_id uuid,p_relevance_status text,p_note text default '') returns void language plpgsql security definer set search_path='' as $$
declare item public.evidence_import_items%rowtype;
begin
  select * into item from public.evidence_import_items where id=p_item_id;
  if item.id is null then raise exception 'imported evidence item not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(item.patient_id,false);
  if p_relevance_status not in ('relevant','requires_update','missing','not_relevant') then raise exception 'review status is invalid'; end if;
  if p_relevance_status in ('requires_update','missing','not_relevant') and btrim(coalesce(p_note,''))='' then raise exception 'review note required'; end if;
  update public.evidence_import_items set relevance_status=p_relevance_status,relevance_note=coalesce(p_note,''),reviewed_by=auth.uid(),reviewed_at=now() where id=item.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),item.patient_id,'imported_evidence_reviewed',jsonb_build_object('item_id',item.id,'evidence_import_id',item.evidence_import_id,'relevance_status',p_relevance_status,'note',coalesce(p_note,'')));
end; $$;

revoke all on function public.import_evidence_package(uuid,jsonb),public.review_evidence_import_item(uuid,text,text) from public,anon;
grant execute on function public.import_evidence_package(uuid,jsonb),public.review_evidence_import_item(uuid,text,text) to authenticated;
