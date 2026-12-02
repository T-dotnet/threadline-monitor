create table public.thread_connection_requests (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  receiver_record_ref uuid not null default gen_random_uuid() unique,
  source_system text not null check (source_system in ('snap5','navigator')),
  requested_by uuid not null references public.profiles(id) on delete restrict,
  requested_role public.user_role not null check (requested_role in ('family','clinician')),
  suggested_categories text[] not null default '{}'::text[],
  request_code_sha256 text not null unique check (request_code_sha256 ~ '^[a-f0-9]{64}$'),
  status text not null default 'issued' check (status in ('issued','fulfilled','expired','revoked')),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now()+interval '7 days',
  resolved_at timestamptz,
  check (expires_at=created_at+interval '7 days'),
  check ((status='issued' and resolved_at is null) or (status<>'issued' and resolved_at is not null))
);

create table public.external_subject_links (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  source_system text not null check (source_system in ('snap5','navigator')),
  source_namespace text not null check (btrim(source_namespace)<>''),
  source_subject_ref text not null check (btrim(source_subject_ref)<>''),
  receiver_subject_ref uuid not null default gen_random_uuid() unique,
  linked_by uuid not null references public.profiles(id) on delete restrict,
  linked_role public.user_role not null check (linked_role in ('family','clinician')),
  linked_at timestamptz not null default now(),
  status text not null default 'active' check (status in ('active','revoked')),
  revoked_at timestamptz,
  revoked_by uuid references public.profiles(id) on delete restrict,
  revocation_reason text not null default '',
  identity_snapshot jsonb not null check (jsonb_typeof(identity_snapshot)='object'),
  check ((status='active' and revoked_at is null and revoked_by is null) or (status='revoked' and revoked_at is not null and revoked_by is not null))
);
create unique index external_subject_links_active_source on public.external_subject_links(source_system,source_namespace,source_subject_ref) where status='active';

create table public.product_connections (
  id uuid primary key,
  invitation_id uuid not null unique,
  patient_id uuid not null references public.patients(id) on delete restrict,
  external_subject_link_id uuid not null references public.external_subject_links(id) on delete restrict,
  source_system text not null check (source_system in ('snap5','navigator')),
  receiver_system text not null default 'monitor' check (receiver_system='monitor'),
  status text not null default 'active' check (status in ('active','suspended_authority','suspended_identity','suspended_failure','disconnected')),
  current_grant_version integer not null default 1 check (current_grant_version>0),
  feed_cursor bigint not null default 0 check (feed_cursor>=0),
  established_at timestamptz not null,
  established_by uuid not null references public.profiles(id) on delete restrict,
  last_successful_sync_at timestamptz,
  last_reconciled_at timestamptz,
  failure_since timestamptz,
  disconnected_at timestamptz,
  disconnected_by text check (disconnected_by in ('source_user','receiver_user','source_system','receiver_system')),
  disconnect_reason text not null default '',
  remote_revoke_status text not null default 'not_required' check (remote_revoke_status in ('not_required','pending','accepted','failed')),
  remote_revoke_attempts integer not null default 0 check (remote_revoke_attempts>=0),
  check ((status='disconnected')=(disconnected_at is not null))
);

create table public.connection_grants (
  connection_id uuid not null references public.product_connections(id) on delete restrict,
  grant_version integer not null check (grant_version>0),
  grant_snapshot jsonb not null check (jsonb_typeof(grant_snapshot)='object'),
  change_kind text not null check (change_kind in ('initial','expansion','narrowing','mode_change')),
  approved_by uuid not null references public.profiles(id) on delete restrict,
  approved_role public.user_role not null check (approved_role='family'),
  authority_basis text not null check (btrim(authority_basis)<>''),
  approved_at timestamptz not null,
  recent_auth_at timestamptz not null,
  recorded_at timestamptz not null default now(),
  primary key(connection_id,grant_version),
  check (recent_auth_at<=approved_at and approved_at-recent_auth_at<=interval '15 minutes')
);

create table public.partner_request_nonces (
  credential_id uuid not null references public.integration_credentials(id) on delete restrict,
  nonce_sha256 text not null check (nonce_sha256 ~ '^[a-f0-9]{64}$'),
  request_timestamp timestamptz not null,
  used_at timestamptz not null default clock_timestamp(),
  expires_at timestamptz not null,
  primary key(credential_id,nonce_sha256),
  check (expires_at>used_at)
);

create table public.sync_inbox (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null unique,
  connection_id uuid not null references public.product_connections(id) on delete restrict,
  seq bigint not null check (seq>0),
  event_type text not null check (event_type in ('item.available','item.corrected','item.withdrawn','grant.changed','connection.suspended','connection.resumed','connection.disconnected','subject.identity_changed')),
  item_key text,
  item_version integer check (item_version is null or item_version>0),
  supersedes_version integer check (supersedes_version is null or supersedes_version>0),
  contract text check (contract is null or contract in ('evidence-package/1.1','measurement-exchange/1.1')),
  event_snapshot jsonb not null check (jsonb_typeof(event_snapshot)='object'),
  content_sha256 text check (content_sha256 is null or content_sha256 ~ '^[a-f0-9]{64}$'),
  status text not null default 'pending' check (status in ('pending','processing','retry_wait','dead_letter','committed','cancelled')),
  attempts integer not null default 0 check (attempts>=0),
  available_at timestamptz not null default now(),
  lease_id uuid,
  lease_expires_at timestamptz,
  last_error_code text,
  last_error_safe text,
  received_at timestamptz not null default now(),
  committed_at timestamptz,
  acknowledgement_status text check (acknowledgement_status is null or acknowledgement_status in ('accepted','duplicate','rejected','cancelled')),
  acknowledgement_reason text,
  unique(connection_id,seq),
  check ((status='processing')=(lease_id is not null and lease_expires_at is not null)),
  check ((status='committed')=(committed_at is not null))
);

create table public.received_item_versions (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  connection_id uuid not null references public.product_connections(id) on delete restrict,
  item_key text not null check (btrim(item_key)<>''),
  item_version integer not null check (item_version>0),
  supersedes_version integer check (supersedes_version is null or supersedes_version>0),
  contract text not null check (contract in ('evidence-package/1.1','measurement-exchange/1.1')),
  category text not null,
  instrument_key text,
  instrument_version text,
  origin_system text not null check (origin_system in ('snap5','navigator')),
  origin_namespace text not null,
  origin_record_id text not null,
  origin_version integer not null check (origin_version>0),
  origin_content_sha256 text not null check (origin_content_sha256 ~ '^[a-f0-9]{64}$'),
  origin_subject_ref text,
  relay_chain jsonb not null default '[]'::jsonb check (jsonb_typeof(relay_chain)='array'),
  provenance_routes jsonb not null default '[]'::jsonb check (jsonb_typeof(provenance_routes)='array'),
  current_status text not null default 'current' check (current_status in ('current','superseded','withdrawn','quarantined')),
  clinical_status text not null check (clinical_status in ('family_provided_history','awaiting_clinician_review','clinician_confirmed')),
  baseline_status text not null default 'not_baseline' check (baseline_status in ('not_baseline','historical_reference','treatment_baseline')),
  derivative_review_required boolean not null default false,
  item_snapshot jsonb not null check (jsonb_typeof(item_snapshot)='object'),
  source_status_assertion jsonb not null check (jsonb_typeof(source_status_assertion)='object'),
  export_permissions_applied jsonb not null check (jsonb_typeof(export_permissions_applied)='array'),
  received_at timestamptz not null default now(),
  confirmed_by uuid references public.profiles(id) on delete restrict,
  confirmed_at timestamptz,
  confirmation_snapshot jsonb,
  unique(patient_id,origin_system,origin_namespace,origin_record_id,origin_version),
  unique(connection_id,item_key,item_version),
  check ((clinical_status='clinician_confirmed')=(confirmed_by is not null and confirmed_at is not null and confirmation_snapshot is not null))
);

create table public.received_documents (
  id uuid primary key default gen_random_uuid(),
  received_item_version_id uuid not null unique references public.received_item_versions(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  source_document_id uuid not null,
  original_filename text not null check (btrim(original_filename)<>''),
  mime_type text not null check (mime_type in ('application/pdf','application/json','text/plain')),
  byte_length bigint not null check (byte_length>0 and byte_length<=5242880),
  content_sha256 text not null check (content_sha256 ~ '^[a-f0-9]{64}$'),
  classification text not null check (classification='synthetic'),
  scan_status text not null check (scan_status in ('clean','rejected')),
  scan_adapter_version text not null,
  storage_bucket text,
  storage_path text,
  status text not null default 'available' check (status in ('available','quarantined','withdrawn')),
  received_at timestamptz not null default now(),
  check ((status='available')=(scan_status='clean' and storage_bucket is not null and storage_path is not null))
);

create table public.identity_resolutions (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  connection_id uuid references public.product_connections(id) on delete restrict,
  invitation_id uuid,
  mismatch_kind text not null check (mismatch_kind in ('material','minor','link_conflict','cross_route_conflict')),
  outcome text not null check (outcome in ('confirmed_minor','corrected_at_source','different_record_selected','clinician_verified','rejected')),
  reason text not null check (btrim(reason)<>''),
  source_snapshot jsonb not null check (jsonb_typeof(source_snapshot)='object'),
  receiver_snapshot jsonb not null check (jsonb_typeof(receiver_snapshot)='object'),
  resolved_by uuid not null references public.profiles(id) on delete restrict,
  resolved_at timestamptz not null default now()
);

create table public.connection_activity (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete restrict,
  connection_id uuid references public.product_connections(id) on delete restrict,
  event text not null check (btrim(event)<>''),
  actor_type text not null check (actor_type in ('family','clinician','administrator','source','receiver','system')),
  actor_id uuid references public.profiles(id) on delete restrict,
  occurred_at timestamptz not null default clock_timestamp(),
  detail jsonb not null default '{}'::jsonb check (jsonb_typeof(detail)='object'),
  check (octet_length(detail::text)<=4096),
  check (not (detail ?| array['patient_name','child_name','date_of_birth','dob','responses','scores','clinical_content','document_content']))
);

create table public.integration_export_permissions (
  id uuid primary key default gen_random_uuid(),
  source_system text not null check (source_system in ('snap5','navigator')),
  receiver_system text not null check (receiver_system in ('navigator','monitor')),
  instrument_key text not null,
  instrument_version text not null,
  register_version text not null,
  item_wording boolean not null default false,
  responses boolean not null default false,
  scores boolean not null default false,
  score_detail boolean not null default false,
  original_reports boolean not null default false,
  limitations text[] not null default '{}'::text[],
  rights_status text not null check (rights_status in ('approved_synthetic','approved','unresolved','prohibited')),
  active boolean not null default false,
  recorded_by uuid not null references public.profiles(id) on delete restrict,
  recorded_at timestamptz not null default now(),
  unique(source_system,receiver_system,instrument_key,instrument_version,register_version)
);

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('threadline-received-documents','threadline-received-documents',false,5242880,array['application/pdf','application/json','text/plain'])
on conflict(id) do update set public=false,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;

alter table public.thread_connection_requests enable row level security;
alter table public.external_subject_links enable row level security;
alter table public.product_connections enable row level security;
alter table public.connection_grants enable row level security;
alter table public.partner_request_nonces enable row level security;
alter table public.sync_inbox enable row level security;
alter table public.received_item_versions enable row level security;
alter table public.received_documents enable row level security;
alter table public.identity_resolutions enable row level security;
alter table public.connection_activity enable row level security;
alter table public.integration_export_permissions enable row level security;

create policy thread_connection_requests_patient_read on public.thread_connection_requests for select to authenticated using (private.can_access_patient(patient_id));
create policy external_subject_links_patient_read on public.external_subject_links for select to authenticated using (private.can_access_patient(patient_id));
create policy product_connections_patient_read on public.product_connections for select to authenticated using (private.can_access_patient(patient_id));
create policy connection_grants_patient_read on public.connection_grants for select to authenticated using (exists(select 1 from public.product_connections c where c.id=connection_id and private.can_access_patient(c.patient_id)));
create policy received_item_versions_patient_read on public.received_item_versions for select to authenticated using (private.can_access_patient(patient_id));
create policy received_documents_patient_read on public.received_documents for select to authenticated using (private.can_access_patient(patient_id));
create policy identity_resolutions_clinician_read on public.identity_resolutions for select to authenticated using (private.can_manage_care_team(patient_id));
create policy connection_activity_patient_read on public.connection_activity for select to authenticated using (private.can_access_patient(patient_id));
create policy sync_inbox_clinician_read on public.sync_inbox for select to authenticated using (exists(select 1 from public.product_connections c where c.id=connection_id and private.can_manage_care_team(c.patient_id)));
create policy integration_export_permissions_admin_read on public.integration_export_permissions for select to authenticated using (private.is_admin());

revoke all on public.thread_connection_requests,public.external_subject_links,public.product_connections,public.connection_grants,
  public.partner_request_nonces,public.sync_inbox,public.received_item_versions,public.received_documents,public.identity_resolutions,
  public.connection_activity,public.integration_export_permissions from public,anon,authenticated;
grant select on public.thread_connection_requests,public.external_subject_links,public.product_connections,public.connection_grants,
  public.received_item_versions,public.received_documents,public.identity_resolutions,public.connection_activity to authenticated;
grant select on public.sync_inbox,public.integration_export_permissions to authenticated;

create function private.prevent_thread_history_change() returns trigger language plpgsql security definer set search_path='' as $$
begin raise exception 'Thread history is immutable' using errcode='55000'; end; $$;
create trigger connection_grants_immutable before update or delete on public.connection_grants for each row execute function private.prevent_thread_history_change();
create trigger identity_resolutions_immutable before update or delete on public.identity_resolutions for each row execute function private.prevent_thread_history_change();
create trigger connection_activity_immutable before update or delete on public.connection_activity for each row execute function private.prevent_thread_history_change();
create trigger export_permissions_immutable before update or delete on public.integration_export_permissions for each row execute function private.prevent_thread_history_change();

create function private.thread_activity(p_patient_id uuid,p_connection_id uuid,p_event text,p_actor_type text,p_detail jsonb default '{}'::jsonb) returns void language plpgsql security definer set search_path='' as $$
begin
  insert into public.connection_activity(patient_id,connection_id,event,actor_type,actor_id,detail)
  values(p_patient_id,p_connection_id,p_event,p_actor_type,case when p_actor_type in ('family','clinician','administrator') then auth.uid() else null end,coalesce(p_detail,'{}'::jsonb));
end; $$;
revoke all on function private.prevent_thread_history_change(),private.thread_activity(uuid,uuid,text,text,jsonb) from public,anon,authenticated;

create function public.create_thread_connection_request(p_patient_id uuid,p_source_system text,p_suggested_categories text[],p_request_code_sha256 text) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; actor public.profiles%rowtype;
begin
  if not private.can_access_patient(p_patient_id) then raise exception 'patient access required' using errcode='42501'; end if;
  select * into actor from public.profiles where id=auth.uid();
  if actor.role not in ('family','clinician') or p_source_system not in ('snap5','navigator') or p_request_code_sha256!~'^[a-f0-9]{64}$' then raise exception 'invalid connection request'; end if;
  if actor.role='clinician' and not exists(select 1 from public.care_relationships where patient_id=p_patient_id and clinician_id=auth.uid() and status='active') then raise exception 'active care relationship required' using errcode='42501'; end if;
  if actor.role='family' and not exists(select 1 from public.guardian_relationships where patient_id=p_patient_id and guardian_id=auth.uid() and status='active') then raise exception 'current family authority required' using errcode='42501'; end if;
  insert into public.thread_connection_requests(patient_id,source_system,requested_by,requested_role,suggested_categories,request_code_sha256)
  values(p_patient_id,p_source_system,auth.uid(),actor.role,p_suggested_categories,p_request_code_sha256) returning id into result;
  perform private.thread_activity(p_patient_id,null,'connection.requested',actor.role::text,jsonb_build_object('request_id',result,'source_system',p_source_system,'expires_in_days',7));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'thread_connection_requested',jsonb_build_object('request_id',result,'source_system',p_source_system,'suggested_categories',p_suggested_categories,'grants_access',false));
  return result;
end; $$;

create function public.establish_thread_connection(p_patient_id uuid,p_invitation jsonb,p_claim_receipt jsonb,p_identity_outcome text default 'none') returns uuid language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; v_invitation_id uuid; v_connection_id uuid; v_link_id uuid; v_grant jsonb; v_source_system text; v_source_namespace text; v_source_ref text; v_approved_at timestamptz; v_recent_auth timestamptz; v_request_id uuid;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.role<>'family' or actor.status<>'active' or not exists(select 1 from public.guardian_relationships where patient_id=p_patient_id and guardian_id=auth.uid() and status='active') then raise exception 'current family authority is required to establish sharing' using errcode='42501'; end if;
  if p_invitation->>'schemaVersion'<>'1.0' or p_invitation->>'receiverSystem'<>'monitor' or p_invitation->>'status'<>'claimed' then raise exception 'claimed Monitor invitation required'; end if;
  v_invitation_id:=(p_invitation->>'invitationId')::uuid; v_connection_id:=(p_claim_receipt->>'connectionId')::uuid; v_source_system:=p_invitation->>'sourceSystem'; v_source_namespace:=p_invitation->>'sourceNamespace'; v_source_ref:=p_invitation->>'sourceSubjectRef'; v_grant:=p_invitation->'proposedGrant';
  if v_source_system not in ('snap5','navigator') or coalesce(v_source_namespace,'')='' or coalesce(v_source_ref,'')='' or p_claim_receipt->>'invitationId'<>v_invitation_id::text or p_claim_receipt->>'claimStatus'<>'accepted' then raise exception 'invalid invitation claim receipt'; end if;
  v_approved_at:=(v_grant->>'approvedAt')::timestamptz; v_recent_auth:=(v_grant->>'recentAuthAt')::timestamptz;
  if v_grant#>>'{approvedBy,role}' not in ('parent','guardian') or v_approved_at-v_recent_auth>interval '15 minutes' or v_recent_auth>v_approved_at then raise exception 'recent family approval required' using errcode='42501'; end if;
  if coalesce((v_grant->>'grantVersion')::integer,0)<>1 or v_grant->>'changeKind'<>'initial' then raise exception 'initial grant version 1 required'; end if;
  if p_identity_outcome='material' then raise exception 'material identity mismatch must be resolved before establishment' using errcode='22000'; end if;
  select l.id into v_link_id from public.external_subject_links l where l.source_system=v_source_system and l.source_namespace=v_source_namespace and l.source_subject_ref=v_source_ref and l.status='active';
  if v_link_id is not null and not exists(select 1 from public.external_subject_links l where l.id=v_link_id and l.patient_id=p_patient_id) then raise exception 'source child is already linked to another Monitor record' using errcode='23505'; end if;
  insert into public.external_subject_links(patient_id,source_system,source_namespace,source_subject_ref,linked_by,linked_role,identity_snapshot)
  values(p_patient_id,v_source_system,v_source_namespace,v_source_ref,auth.uid(),'family',jsonb_build_object('sourceProfile',p_invitation->'subjectProfile','receiverPatientId',p_patient_id,'identityOutcome',p_identity_outcome,'selectedExplicitly',true))
  on conflict(source_system,source_namespace,source_subject_ref) where status='active' do update set source_subject_ref=excluded.source_subject_ref returning id into v_link_id;
  insert into public.product_connections(id,invitation_id,patient_id,external_subject_link_id,source_system,status,current_grant_version,established_at,established_by)
  values(v_connection_id,v_invitation_id,p_patient_id,v_link_id,v_source_system,'active',1,v_approved_at,auth.uid())
  on conflict(invitation_id) do update set invitation_id=excluded.invitation_id returning id into v_connection_id;
  if not exists(select 1 from public.connection_grants g where g.connection_id=v_connection_id and g.grant_version=1) then
    insert into public.connection_grants(connection_id,grant_version,grant_snapshot,change_kind,approved_by,approved_role,authority_basis,approved_at,recent_auth_at)
    values(v_connection_id,1,v_grant,'initial',auth.uid(),'family',v_grant#>>'{approvedBy,authorityBasis}',v_approved_at,v_recent_auth);
  end if;
  v_request_id:=nullif(p_invitation->>'connectionRequestId','')::uuid;
  if v_request_id is not null then update public.thread_connection_requests set status='fulfilled',resolved_at=now() where id=v_request_id and patient_id=p_patient_id and status='issued'; end if;
  perform private.thread_activity(p_patient_id,v_connection_id,'connection.established','family',jsonb_build_object('source_system',v_source_system,'grant_version',1,'automatic_sync',v_grant->>'syncMode'='automatic','identity_outcome',p_identity_outcome));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'thread_connection_established',jsonb_build_object('connection_id',v_connection_id,'source_system',v_source_system,'grant_version',1,'professional_verification',false));
  return v_connection_id;
end; $$;

create function public.disconnect_thread_connection(p_connection_id uuid,p_reason text) returns void language plpgsql security definer set search_path='' as $$
declare item public.product_connections%rowtype; actor_role text;
begin
  select * into item from public.product_connections where id=p_connection_id for update;
  if item.id is null or not private.can_access_patient(item.patient_id) then raise exception 'connection access denied' using errcode='42501'; end if;
  select role::text into actor_role from public.profiles where id=auth.uid();
  if item.status='disconnected' then return; end if;
  update public.product_connections set status='disconnected',disconnected_at=now(),disconnected_by='receiver_user',disconnect_reason=left(btrim(p_reason),500),remote_revoke_status='pending' where id=item.id;
  update public.sync_inbox set status='cancelled',lease_id=null,lease_expires_at=null,last_error_code='connection_disconnected',last_error_safe='Connection ended before commit.',acknowledgement_status='cancelled',acknowledgement_reason='connection_disconnected' where connection_id=item.id and status in ('pending','processing','retry_wait');
  update public.external_subject_links set status='revoked',revoked_at=now(),revoked_by=auth.uid(),revocation_reason=left(btrim(p_reason),500) where id=item.external_subject_link_id and status='active';
  perform private.thread_activity(item.patient_id,item.id,'connection.disconnected',actor_role,jsonb_build_object('reason',left(btrim(p_reason),500),'remote_notification','pending','previously_received_retained',true));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),item.patient_id,'thread_connection_disconnected',jsonb_build_object('connection_id',item.id,'source_system',item.source_system,'reason',left(btrim(p_reason),500),'received_records_deleted',false));
end; $$;

create function private.suspend_connections_after_authority_loss() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if old.status='active' and new.status='revoked' then
    update public.product_connections set status='suspended_authority',failure_since=coalesce(failure_since,now()) where patient_id=new.patient_id and established_by=new.guardian_id and status='active';
    update public.sync_inbox i set status='cancelled',lease_id=null,lease_expires_at=null,last_error_code='authority_withdrawn',last_error_safe='Family authority ended before commit.',acknowledgement_status='cancelled',acknowledgement_reason='authority_withdrawn'
    where i.connection_id in(select c.id from public.product_connections c where c.patient_id=new.patient_id and c.established_by=new.guardian_id and c.status='suspended_authority') and i.status in ('pending','processing','retry_wait');
  end if;
  return new;
end; $$;
create trigger thread_guardian_authority_loss after update of status on public.guardian_relationships for each row execute function private.suspend_connections_after_authority_loss();
revoke all on function private.suspend_connections_after_authority_loss() from public,anon,authenticated;

create function public.resolve_thread_identity(p_patient_id uuid,p_connection_id uuid,p_invitation_id uuid,p_mismatch_kind text,p_outcome text,p_reason text,p_source_snapshot jsonb,p_receiver_snapshot jsonb) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; actor_role text;
begin
  select role::text into actor_role from public.profiles where id=auth.uid();
  if actor_role<>'clinician' or not private.can_manage_care_team(p_patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if p_mismatch_kind not in ('material','minor','link_conflict','cross_route_conflict') or p_outcome not in ('confirmed_minor','corrected_at_source','different_record_selected','clinician_verified','rejected') or btrim(p_reason)='' then raise exception 'complete identity resolution required'; end if;
  insert into public.identity_resolutions(patient_id,connection_id,invitation_id,mismatch_kind,outcome,reason,source_snapshot,receiver_snapshot,resolved_by)
  values(p_patient_id,p_connection_id,p_invitation_id,p_mismatch_kind,p_outcome,btrim(p_reason),p_source_snapshot,p_receiver_snapshot,auth.uid()) returning id into result;
  if p_connection_id is not null and p_outcome in ('confirmed_minor','corrected_at_source','clinician_verified') then update public.product_connections set status='active',failure_since=null where id=p_connection_id and patient_id=p_patient_id and status='suspended_identity'; end if;
  perform private.thread_activity(p_patient_id,p_connection_id,'identity.resolved','clinician',jsonb_build_object('resolution_id',result,'mismatch_kind',p_mismatch_kind,'outcome',p_outcome));
  return result;
end; $$;

create function public.confirm_imported_series_compatibility(p_received_item_id uuid,p_definition_hash text,p_scoring_key text,p_scoring_version text,p_subscale_keys text[],p_respondent text) returns uuid language plpgsql security definer set search_path='' as $$
declare item public.received_item_versions%rowtype; definition public.instrument_definitions%rowtype; result uuid; source jsonb;
begin
  select * into item from public.received_item_versions where id=p_received_item_id for update;
  if item.id is null or item.contract<>'measurement-exchange/1.1' or item.current_status<>'current' or not private.can_manage_care_team(item.patient_id) then raise exception 'eligible received measurement not found' using errcode='42501'; end if;
  select * into definition from public.instrument_definitions where instrument_key=item.instrument_key and instrument_version=item.instrument_version and content_hash=p_definition_hash and is_active=true;
  if definition.id is null then raise exception 'instrument identity, version or definition is incompatible'; end if;
  source:=item.item_snapshot;
  if source#>>'{payload,scoring,methodologyKey}'<>p_scoring_key or source#>>'{payload,scoring,methodologyVersion}'<>p_scoring_version or source#>>'{payload,informant,role}'<>p_respondent then raise exception 'scoring methodology or respondent is incompatible'; end if;
  if (select coalesce(array_agg(key order by key),'{}'::text[]) from jsonb_object_keys(coalesce(source#>'{payload,scoring,values}','{}'::jsonb)) key)<>coalesce((select array_agg(key order by key) from unnest(p_subscale_keys) key),'{}'::text[]) then raise exception 'subscale identity is incompatible'; end if;
  insert into public.measurement_imports(import_id,exchange_id,patient_id,source_system,source_record_id,source_version,schema_version,instrument_key,instrument_version,respondent,checksum,original_import,imported_by,exported_at,submitted_at,measured_at,definition_hash,informant_identity,scoring_provenance,sharing_authorisation,patient_match_snapshot)
  values(item.id,item.id,item.patient_id,item.origin_system,item.origin_record_id,item.origin_version::text,'1.1',item.instrument_key,item.instrument_version,p_respondent,item.origin_content_sha256,item.item_snapshot,auth.uid(),nullif(source->>'exportedAt','')::timestamptz,nullif(source#>>'{payload,submittedAt}','')::timestamptz,nullif(source#>>'{payload,measuredAt}','')::timestamptz,p_definition_hash,coalesce(source#>'{payload,informant}','{}'::jsonb),coalesce(source#>'{payload,scoring}','{}'::jsonb),jsonb_build_object('connectionId',item.connection_id,'grantVersion',source->>'grantVersion'),jsonb_build_object('method','explicit_external_link','receivedItemVersionId',item.id)) returning id into result;
  update public.received_item_versions set clinical_status='clinician_confirmed',confirmed_by=auth.uid(),confirmed_at=now(),confirmation_snapshot=jsonb_build_object('definition_hash',p_definition_hash,'scoring_key',p_scoring_key,'scoring_version',p_scoring_version,'subscale_keys',p_subscale_keys,'respondent',p_respondent,'measurement_import_id',result) where id=item.id;
  perform private.thread_activity(item.patient_id,item.connection_id,'measurement.series_confirmed','clinician',jsonb_build_object('received_item_id',item.id,'measurement_import_id',result,'baseline_selected',false));
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),item.patient_id,'thread_measurement_series_confirmed',jsonb_build_object('received_item_id',item.id,'measurement_import_id',result,'definition_hash',p_definition_hash,'baseline_selected',false));
  return result;
exception when unique_violation then
  select id into result from public.measurement_imports where import_id=item.id;
  return result;
end; $$;

create function public.record_thread_partner_nonce(p_credential_id uuid,p_nonce_sha256 text,p_request_timestamp timestamptz,p_expires_at timestamptz) returns boolean language plpgsql security definer set search_path='' as $$
begin
  if p_nonce_sha256!~'^[a-f0-9]{64}$' or abs(extract(epoch from clock_timestamp()-p_request_timestamp))>300 or p_expires_at<=clock_timestamp() then return false; end if;
  delete from public.partner_request_nonces where expires_at<=clock_timestamp();
  insert into public.partner_request_nonces(credential_id,nonce_sha256,request_timestamp,expires_at) values(p_credential_id,p_nonce_sha256,p_request_timestamp,p_expires_at)
  on conflict do nothing;
  return found;
end; $$;

create function public.enqueue_thread_event(p_connection_id uuid,p_event jsonb) returns uuid language plpgsql security definer set search_path='' as $$
declare connection public.product_connections%rowtype; result uuid; expected_seq bigint;
begin
  select * into connection from public.product_connections where id=p_connection_id for update;
  if connection.id is null or connection.status<>'active' or p_event->>'connectionId'<>connection.id::text then raise exception 'active connection required' using errcode='42501'; end if;
  if p_event->>'type' not in ('item.available','item.corrected','item.withdrawn','grant.changed','connection.suspended','connection.resumed','connection.disconnected','subject.identity_changed') then raise exception 'unsupported Thread event'; end if;
  expected_seq:=connection.feed_cursor+1;
  insert into public.sync_inbox(event_id,connection_id,seq,event_type,item_key,item_version,supersedes_version,contract,event_snapshot,content_sha256)
  values((p_event->>'eventId')::uuid,connection.id,(p_event->>'seq')::bigint,p_event->>'type',p_event->>'itemKey',nullif(p_event->>'itemVersion','')::integer,nullif(p_event->>'supersedesVersion','')::integer,p_event->>'contract',p_event,p_event->>'contentSha256')
  on conflict(event_id) do update set event_id=excluded.event_id returning id into result;
  if (p_event->>'seq')::bigint>expected_seq then
    perform private.thread_activity(connection.patient_id,connection.id,'sync.sequence_gap','system',jsonb_build_object('expected_seq',expected_seq,'received_seq',(p_event->>'seq')::bigint,'reconciliation_required',true));
  end if;
  perform private.thread_activity(connection.patient_id,connection.id,'sync.event_received','source',jsonb_build_object('event_id',p_event->>'eventId','seq',(p_event->>'seq')::bigint,'event_type',p_event->>'type'));
  return result;
end; $$;

create function public.lease_thread_inbox(p_limit integer default 20,p_lease_seconds integer default 90) returns setof public.sync_inbox language plpgsql security definer set search_path='' as $$
begin
  if p_limit not between 1 and 100 or p_lease_seconds not between 30 and 300 then raise exception 'invalid lease request'; end if;
  update public.sync_inbox set status='retry_wait',lease_id=null,lease_expires_at=null,last_error_code='lease_expired',last_error_safe='Processing lease expired and the event was made available again.' where status='processing' and lease_expires_at<=clock_timestamp();
  return query
  with candidates as (
    select i.id from public.sync_inbox i join public.product_connections c on c.id=i.connection_id
    where i.status in ('pending','retry_wait') and i.available_at<=clock_timestamp() and c.status='active'
    order by i.received_at for update of i skip locked limit p_limit
  ), leased as (
    update public.sync_inbox i set status='processing',attempts=attempts+1,lease_id=gen_random_uuid(),lease_expires_at=clock_timestamp()+make_interval(secs=>p_lease_seconds)
    from candidates c where i.id=c.id returning i.*
  ) select * from leased;
end; $$;

create function public.commit_thread_item(p_inbox_id uuid,p_item jsonb,p_status_assertion jsonb,p_receiver_document jsonb default null) returns uuid language plpgsql security definer set search_path='' as $$
declare inbox public.sync_inbox%rowtype; connection public.product_connections%rowtype; link public.external_subject_links%rowtype; v_grant jsonb; patient public.patients%rowtype; permission public.integration_export_permissions%rowtype; result uuid; existing uuid; clinical_status text; v_origin_system text; v_origin_namespace text; v_origin_record text; v_origin_version integer; source_subject_ref text; route jsonb; document jsonb;
begin
  select * into inbox from public.sync_inbox where id=p_inbox_id for update;
  if inbox.id is null or inbox.status<>'processing' or inbox.lease_expires_at<=clock_timestamp() then raise exception 'active inbox lease required' using errcode='42501'; end if;
  select * into connection from public.product_connections where id=inbox.connection_id for update;
  select * into link from public.external_subject_links where id=connection.external_subject_link_id for share;
  select * into patient from public.patients where id=connection.patient_id for share;
  select g.grant_snapshot into v_grant from public.connection_grants g where g.connection_id=connection.id and g.grant_version=connection.current_grant_version;
  if connection.status<>'active' or link.status<>'active' then raise exception 'connection or child link is not active' using errcode='42501'; end if;
  if not exists(select 1 from public.guardian_relationships where patient_id=patient.id and status='active') and not exists(select 1 from public.care_relationships where patient_id=patient.id and status='active') then raise exception 'receiver authority is no longer current' using errcode='42501'; end if;
  if p_item->>'schemaVersion'<>'1.1' or p_item->>'connectionId'<>connection.id::text or p_item->>'itemKey'<>inbox.item_key or (p_item->>'itemVersion')::integer<>inbox.item_version then raise exception 'item does not match the leased event'; end if;
  if p_item->>'confidentiality'<>'shareable' or p_item->>'releaseStatus'<>'released' then raise exception 'item is not eligible for sharing' using errcode='42501'; end if;
  if (p_item->>'grantVersion')::integer<>connection.current_grant_version or not ((v_grant->'categories') ? (p_item->>'category')) then raise exception 'current grant does not cover the item' using errcode='42501'; end if;
  if v_grant->>'selectionMode'='selected' and not ((v_grant->'selectedItemKeys') ? (p_item->>'itemKey')) then raise exception 'item is awaiting explicit approval' using errcode='42501'; end if;
  if p_item ? 'document' and coalesce((v_grant->>'includeDocuments')::boolean,false)=false then raise exception 'document transfer is not authorised' using errcode='42501'; end if;
  if p_status_assertion->>'connectionId'<>connection.id::text or p_status_assertion->>'itemKey'<>p_item->>'itemKey' or (p_status_assertion->>'itemVersion')::integer<>(p_item->>'itemVersion')::integer or (p_status_assertion->>'grantVersion')::integer<>connection.current_grant_version or coalesce((p_status_assertion->>'stillShareable')::boolean,false)=false or clock_timestamp()-(p_status_assertion->>'assertedAt')::timestamptz>interval '60 seconds' or (p_status_assertion->>'assertedAt')::timestamptz>clock_timestamp()+interval '5 seconds' then raise exception 'fresh source status assertion required' using errcode='42501'; end if;
  if p_item->>'instrumentKey' is not null then
    select * into permission from public.integration_export_permissions where source_system=connection.source_system and receiver_system='monitor' and instrument_key=p_item->>'instrumentKey' and instrument_version=p_item->>'instrumentVersion' and active=true and rights_status in ('approved_synthetic','approved') order by recorded_at desc limit 1;
    if permission.id is null then raise exception 'instrument export permission is not active' using errcode='42501'; end if;
    if (p_item#>'{payload,responses}') is not null and not permission.responses then raise exception 'response export is not permitted' using errcode='42501'; end if;
    if (p_item#>'{payload,scores}') is not null and not permission.scores then raise exception 'score export is not permitted' using errcode='42501'; end if;
    if (p_item#>'{payload,itemWording}') is not null and not permission.item_wording then raise exception 'item wording export is not permitted' using errcode='42501'; end if;
  end if;
  v_origin_system:=p_item#>>'{origin,originSystem}'; v_origin_namespace:=p_item#>>'{origin,originNamespace}'; v_origin_record:=p_item#>>'{origin,originRecordId}'; v_origin_version:=(p_item#>>'{origin,originVersion}')::integer; source_subject_ref:=p_item#>>'{origin,originSubjectRef}';
  if v_origin_system='snap5' and connection.source_system='navigator' and (p_item#>>'{onwardAuthorisation,allowedReceiver}'<>'monitor' or p_item#>>'{onwardAuthorisation,originConnectionId}' is null) then raise exception 'original SNAP-5 onward authorisation is required' using errcode='42501'; end if;
  if v_origin_system='snap5' and connection.source_system='navigator' and exists(select 1 from public.external_subject_links l where l.patient_id=patient.id and l.source_system='snap5' and l.status='active' and l.source_subject_ref<>source_subject_ref) then raise exception 'cross-route child identity conflict' using errcode='42501'; end if;
  route:=jsonb_build_object('connectionId',connection.id,'sourceSystem',connection.source_system,'receivedAt',clock_timestamp(),'itemKey',p_item->>'itemKey');
  select r.id into existing from public.received_item_versions r where r.patient_id=patient.id and r.origin_system=v_origin_system and r.origin_namespace=v_origin_namespace and r.origin_record_id=v_origin_record and r.origin_version=v_origin_version for update;
  if existing is not null then
    update public.received_item_versions set provenance_routes=case when provenance_routes @> jsonb_build_array(jsonb_build_object('connectionId',connection.id)) then provenance_routes else provenance_routes||jsonb_build_array(route) end where id=existing;
    result:=existing;
    perform private.thread_activity(patient.id,connection.id,'duplicate_prevented','system',jsonb_build_object('received_item_id',existing,'origin_system',v_origin_system,'origin_record_id',v_origin_record,'origin_version',v_origin_version));
    update public.sync_inbox set status='committed',lease_id=null,lease_expires_at=null,committed_at=clock_timestamp(),acknowledgement_status='duplicate',acknowledgement_reason='origin_version_already_received' where id=inbox.id;
    return result;
  end if;
  update public.received_item_versions set current_status='superseded',derivative_review_required=derivative_review_required or clinical_status='clinician_confirmed' or baseline_status<>'not_baseline'
  where patient_id=patient.id and received_item_versions.origin_system=v_origin_system and received_item_versions.origin_namespace=v_origin_namespace and received_item_versions.origin_record_id=v_origin_record and current_status='current';
  clinical_status:=case when patient.tracking_mode='family_independent' then 'family_provided_history' else 'awaiting_clinician_review' end;
  insert into public.received_item_versions(patient_id,connection_id,item_key,item_version,supersedes_version,contract,category,instrument_key,instrument_version,origin_system,origin_namespace,origin_record_id,origin_version,origin_content_sha256,origin_subject_ref,relay_chain,provenance_routes,clinical_status,item_snapshot,source_status_assertion,export_permissions_applied)
  values(patient.id,connection.id,p_item->>'itemKey',(p_item->>'itemVersion')::integer,nullif(p_item->>'supersedesVersion','')::integer,p_item->>'contract',p_item->>'category',p_item->>'instrumentKey',p_item->>'instrumentVersion',v_origin_system,v_origin_namespace,v_origin_record,v_origin_version,p_item#>>'{origin,originContentSha256}',source_subject_ref,coalesce(p_item#>'{origin,relayChain}','[]'::jsonb),jsonb_build_array(route),clinical_status,p_item,p_status_assertion,coalesce(p_item->'exportPermissionsApplied','[]'::jsonb)) returning id into result;
  if p_item ? 'document' then
    document:=p_item->'document';
    if document->>'classification'<>'synthetic' then raise exception 'real document transfer is not approved' using errcode='42501'; end if;
    if document->>'scanStatus'<>'clean' or p_receiver_document is null or p_receiver_document->>'scanStatus'<>'clean' then raise exception 'clean malware scan evidence is required' using errcode='42501'; end if;
    if (document->>'byteLength')::bigint>5242880 or document->>'mimeType' not in ('application/pdf','application/json','text/plain') or document->>'contentSha256'<>p_receiver_document->>'contentSha256' or (document->>'byteLength')::bigint<>(p_receiver_document->>'byteLength')::bigint then raise exception 'document integrity validation failed'; end if;
    insert into public.received_documents(received_item_version_id,patient_id,source_document_id,original_filename,mime_type,byte_length,content_sha256,classification,scan_status,scan_adapter_version,storage_bucket,storage_path,status)
    values(result,patient.id,(document->>'documentId')::uuid,document->>'originalFilename',document->>'mimeType',(document->>'byteLength')::bigint,document->>'contentSha256','synthetic','clean',p_receiver_document->>'scanAdapterVersion',p_receiver_document->>'storageBucket',p_receiver_document->>'storagePath','available');
  end if;
  update public.sync_inbox set status='committed',lease_id=null,lease_expires_at=null,committed_at=clock_timestamp(),acknowledgement_status='accepted' where id=inbox.id;
  update public.product_connections set feed_cursor=greatest(feed_cursor,inbox.seq),last_successful_sync_at=clock_timestamp(),failure_since=null where id=connection.id;
  perform private.thread_activity(patient.id,connection.id,'sync.item_committed','system',jsonb_build_object('received_item_id',result,'seq',inbox.seq,'item_key',p_item->>'itemKey','item_version',(p_item->>'itemVersion')::integer,'clinical_status',clinical_status,'original_release_at',p_item->>'releasedAt'));
  return result;
end; $$;

create function public.fail_thread_inbox(p_inbox_id uuid,p_error_code text,p_safe_message text,p_retryable boolean) returns void language plpgsql security definer set search_path='' as $$
declare item public.sync_inbox%rowtype; connection public.product_connections%rowtype; next_status text;
begin
  select * into item from public.sync_inbox where id=p_inbox_id for update;
  if item.id is null or item.status<>'processing' then raise exception 'processing inbox item required'; end if;
  select * into connection from public.product_connections where id=item.connection_id for update;
  next_status:=case when p_retryable and item.attempts<5 then 'retry_wait' else 'dead_letter' end;
  update public.sync_inbox set status=next_status,lease_id=null,lease_expires_at=null,last_error_code=left(btrim(p_error_code),80),last_error_safe=left(btrim(p_safe_message),500),available_at=clock_timestamp()+make_interval(secs=>least(21600,power(2,item.attempts)::integer*60)) where id=item.id;
  if next_status='dead_letter' then update public.product_connections set failure_since=coalesce(failure_since,clock_timestamp()) where id=connection.id; end if;
  perform private.thread_activity(connection.patient_id,connection.id,case when next_status='dead_letter' then 'sync.dead_letter' else 'sync.retry_scheduled' end,'system',jsonb_build_object('seq',item.seq,'attempts',item.attempts,'error_code',left(btrim(p_error_code),80),'retryable',p_retryable));
end; $$;

create function public.abandon_thread_dead_letter(p_inbox_id uuid,p_reason text) returns void language plpgsql security definer set search_path='' as $$
declare item public.sync_inbox%rowtype; connection public.product_connections%rowtype;
begin
  if not private.is_admin() or btrim(p_reason)='' then raise exception 'administrator and reason required' using errcode='42501'; end if;
  select * into item from public.sync_inbox where id=p_inbox_id and status='dead_letter' for update;
  if item.id is null then raise exception 'dead-letter item not found'; end if;
  select * into connection from public.product_connections where id=item.connection_id;
  update public.sync_inbox set status='cancelled',acknowledgement_status='cancelled',acknowledgement_reason='abandoned_by_administrator: '||left(btrim(p_reason),400) where id=item.id;
  perform private.thread_activity(connection.patient_id,connection.id,'sync.dead_letter_abandoned','administrator',jsonb_build_object('seq',item.seq,'reason',left(btrim(p_reason),400),'source_notification_required',true));
end; $$;

create function public.mark_thread_connection_stale(p_as_of timestamptz default clock_timestamp()) returns integer language plpgsql security definer set search_path='' as $$
declare affected integer;
begin
  update public.product_connections set status='suspended_failure',failure_since=coalesce(failure_since,p_as_of) where status='active' and last_successful_sync_at is not null and last_successful_sync_at<p_as_of-interval '7 days';
  get diagnostics affected=row_count;
  return affected;
end; $$;

create function public.record_thread_remote_revoke(p_connection_id uuid,p_accepted boolean) returns void language plpgsql security definer set search_path='' as $$
declare connection public.product_connections%rowtype;
begin
  select * into connection from public.product_connections where id=p_connection_id and status='disconnected' for update;
  if connection.id is null then raise exception 'disconnected connection required'; end if;
  update public.product_connections set remote_revoke_status=case when p_accepted then 'accepted' else 'failed' end,remote_revoke_attempts=remote_revoke_attempts+1 where id=connection.id;
  perform private.thread_activity(connection.patient_id,connection.id,case when p_accepted then 'connection.remote_revoke_accepted' else 'connection.remote_revoke_failed' end,'system',jsonb_build_object('attempt',connection.remote_revoke_attempts+1));
end; $$;

create function public.get_thread_sync_summary(p_patient_id uuid) returns table(connection_id uuid,source_system text,status text,sync_mode text,selection_mode text,last_successful_sync_at timestamptz,pending_count bigint,dead_letter_count bigint,current_item_count bigint) language sql stable security definer set search_path='' as $$
  select c.id,c.source_system,c.status,g.grant_snapshot->>'syncMode',g.grant_snapshot->>'selectionMode',c.last_successful_sync_at,
    count(i.id) filter(where i.status in ('pending','processing','retry_wait')),count(i.id) filter(where i.status='dead_letter'),
    (select count(*) from public.received_item_versions r where r.connection_id=c.id and r.current_status='current')
  from public.product_connections c join public.connection_grants g on g.connection_id=c.id and g.grant_version=c.current_grant_version
  left join public.sync_inbox i on i.connection_id=c.id
  where c.patient_id=p_patient_id and private.can_access_patient(p_patient_id)
  group by c.id,c.source_system,c.status,g.grant_snapshot,c.last_successful_sync_at order by c.established_at;
$$;

create function public.get_received_thread_document(p_document_id uuid) returns table(document_id uuid,patient_id uuid,original_filename text,mime_type text,byte_length bigint,content_sha256 text,storage_bucket text,storage_path text,status text) language sql stable security definer set search_path='' as $$
  select d.id,d.patient_id,d.original_filename,d.mime_type,d.byte_length,d.content_sha256,d.storage_bucket,d.storage_path,d.status
  from public.received_documents d where d.id=p_document_id and d.status='available' and private.can_access_patient(d.patient_id);
$$;

revoke all on function public.create_thread_connection_request(uuid,text,text[],text),public.establish_thread_connection(uuid,jsonb,jsonb,text),
  public.disconnect_thread_connection(uuid,text),public.resolve_thread_identity(uuid,uuid,uuid,text,text,text,jsonb,jsonb),
  public.confirm_imported_series_compatibility(uuid,text,text,text,text[],text),public.get_thread_sync_summary(uuid),
  public.record_thread_partner_nonce(uuid,text,timestamptz,timestamptz),public.enqueue_thread_event(uuid,jsonb),public.lease_thread_inbox(integer,integer),
  public.commit_thread_item(uuid,jsonb,jsonb,jsonb),public.fail_thread_inbox(uuid,text,text,boolean),public.abandon_thread_dead_letter(uuid,text),public.mark_thread_connection_stale(timestamptz),public.record_thread_remote_revoke(uuid,boolean),public.get_received_thread_document(uuid) from public,anon,authenticated;
grant execute on function public.create_thread_connection_request(uuid,text,text[],text),public.establish_thread_connection(uuid,jsonb,jsonb,text),
  public.disconnect_thread_connection(uuid,text),public.resolve_thread_identity(uuid,uuid,uuid,text,text,text,jsonb,jsonb),
  public.confirm_imported_series_compatibility(uuid,text,text,text,text[],text),public.get_thread_sync_summary(uuid),public.get_received_thread_document(uuid),public.abandon_thread_dead_letter(uuid,text) to authenticated;
grant execute on function public.record_thread_partner_nonce(uuid,text,timestamptz,timestamptz),public.enqueue_thread_event(uuid,jsonb),public.lease_thread_inbox(integer,integer),
  public.commit_thread_item(uuid,jsonb,jsonb,jsonb),public.fail_thread_inbox(uuid,text,text,boolean),public.mark_thread_connection_stale(timestamptz) to service_role;
grant execute on function public.record_thread_remote_revoke(uuid,boolean) to service_role;

insert into public.integration_export_permissions(source_system,receiver_system,instrument_key,instrument_version,register_version,item_wording,responses,scores,score_detail,original_reports,limitations,rights_status,active,recorded_by)
select 'snap5','monitor','swan','phenx-px121502','goal-d3-synthetic-1',false,true,true,true,false,array['Interim SWAN configuration for synthetic private demonstration only.','Not SNAP-5 and not clinically approved.'],'approved_synthetic',true,id
from public.profiles where role='admin' and status='active' order by created_at limit 1;

insert into public.integration_export_permissions(source_system,receiver_system,instrument_key,instrument_version,register_version,item_wording,responses,scores,score_detail,original_reports,limitations,rights_status,active,recorded_by)
select 'snap5','navigator','swan','phenx-px121502','goal-d3-synthetic-1',false,true,true,true,false,array['Interim SWAN configuration for synthetic private demonstration only.','Navigator must present source values without recalculation or interpretation.'],'approved_synthetic',true,id
from public.profiles where role='admin' and status='active' order by created_at limit 1;

insert into public.audit_events(actor_id,action,detail)
select id,'goal_d3_thread_schema_established',jsonb_build_object('contract_versions',array['connection-invitation/1.0','connection-request/1.0','connection-grant/1.0','evidence-package/1.1','measurement-exchange/1.1'],'directions',array['snap5:navigator','snap5:monitor','navigator:monitor'],'synthetic_only',true,'reverse_clinical_writeback',false)
from public.profiles where role='admin' and status='active' order by created_at limit 1;
