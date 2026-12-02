begin;
select plan(36);

select has_table('public','integration_partners','partner identity registry exists');
select has_table('public','integration_credentials','partner credential lifecycle exists');
select has_table('public','integration_request_audit','integration request audit exists');
select has_table('public','structured_review_imports','structured review return persistence exists');
select has_table('public','integration_transfer_controls','correction and withdrawal controls exist');
select has_column('public','integration_credentials','secret_fingerprint','credentials retain a fingerprint rather than a secret');
select has_column('public','integration_credentials','scopes','credential scopes are persistent');
select has_column('public','integration_credentials','expires_at','credential expiry is persistent');
select has_column('public','integration_credentials','requests_per_minute','application rate limit is persistent');
select has_column('public','integration_request_audit','idempotency_key','request idempotency is auditable');
select has_column('public','integration_request_audit','request_body_sha256','request integrity digest is auditable');
select has_column('public','integration_transfer_controls','replacement_transfer_id','correction lineage is retained');
select has_function('public','register_synthetic_integration_partner',array['text','text','text[]','text','text','text[]','timestamp with time zone','timestamp with time zone','integer'],'governed partner registration RPC exists');
select has_function('public','revoke_synthetic_integration_credential',array['uuid','text'],'credential revocation RPC exists');
select has_function('public','import_structured_review_return',array['uuid','jsonb'],'structured review import RPC exists');
select has_trigger('public','integration_request_audit','integration_request_audit_immutable','request audit is immutable');
select has_trigger('public','structured_review_imports','structured_review_imports_immutable','structured review source is immutable');
select has_trigger('public','integration_transfer_controls','integration_transfer_controls_immutable','transfer control evidence is immutable');
select ok((select relrowsecurity from pg_class where oid='public.integration_partners'::regclass),'partner registry uses RLS');
select ok((select relrowsecurity from pg_class where oid='public.integration_credentials'::regclass),'credential registry uses RLS');
select ok((select relrowsecurity from pg_class where oid='public.integration_request_audit'::regclass),'request audit uses RLS');
select ok((select relrowsecurity from pg_class where oid='public.structured_review_imports'::regclass),'structured returns use RLS');
select ok((select relrowsecurity from pg_class where oid='public.integration_transfer_controls'::regclass),'transfer controls use RLS');

set local session_replication_role=replica;
insert into auth.users(id,email,raw_user_meta_data,email_confirmed_at) values
  ('c0000000-0000-0000-0000-000000000001','admin-goalc@example.test','{}',now()),
  ('c0000000-0000-0000-0000-000000000002','clinician-goalc@example.test','{}',now()),
  ('c0000000-0000-0000-0000-000000000003','other-goalc@example.test','{}',now()),
  ('c0000000-0000-0000-0000-000000000004','family-goalc@example.test','{}',now());
insert into public.profiles(id,display_name,role,status) values
  ('c0000000-0000-0000-0000-000000000001','Synthetic Goal C Administrator','admin','active'),
  ('c0000000-0000-0000-0000-000000000002','Synthetic Goal C Clinician','clinician','approved'),
  ('c0000000-0000-0000-0000-000000000003','Synthetic Other Clinician','clinician','approved'),
  ('c0000000-0000-0000-0000-000000000004','Synthetic Goal C Family','family','active');
set local session_replication_role=origin;

insert into public.policy_acceptances(policy_document_id,user_id,document_snapshot,demonstration_notice_acknowledged)
select document.id,actor.id,jsonb_build_object('test','goal-c'),true from public.policy_documents document
cross join (values
  ('c0000000-0000-0000-0000-000000000001'::uuid,'admin'),
  ('c0000000-0000-0000-0000-000000000002'::uuid,'clinician'),
  ('c0000000-0000-0000-0000-000000000003'::uuid,'clinician'),
  ('c0000000-0000-0000-0000-000000000004'::uuid,'family')
) actor(id,role)
where document.required_for_access and document.status in ('demonstration_draft','approved') and document.effective_from<=now()
  and ('all'=any(document.audience) or actor.role=any(document.audience));

insert into public.patients(id,given_name,birth_year,tracking_mode,created_by) values
  ('c0000000-0000-0000-0000-000000000101','Synthetic Integration Patient',2017,'clinician_connected','c0000000-0000-0000-0000-000000000002');
insert into public.care_relationships(patient_id,clinician_id,care_role) values
  ('c0000000-0000-0000-0000-000000000101','c0000000-0000-0000-0000-000000000002','lead_clinician');
insert into public.guardian_relationships(patient_id,guardian_id,authority) values
  ('c0000000-0000-0000-0000-000000000101','c0000000-0000-0000-0000-000000000004','guardian');
insert into public.integration_partners(id,partner_key,display_name,status,allowed_contracts,created_by) values
  ('c0000000-0000-0000-0000-000000000201','synthetic-partner','Synthetic Partner','development',array['evidence-package-1.0'],'c0000000-0000-0000-0000-000000000001');
insert into public.integration_credentials(id,partner_id,credential_key,secret_fingerprint,scopes,status,valid_from,expires_at,requests_per_minute,created_by) values
  ('c0000000-0000-0000-0000-000000000202','c0000000-0000-0000-0000-000000000201','synthetic-credential',repeat('a',64),array['monitor.evidence.import'],'active',now()-interval '1 minute',now()+interval '1 day',60,'c0000000-0000-0000-0000-000000000001');
insert into public.integration_request_audit(partner_id,credential_id,patient_id,correlation_id,idempotency_key,contract_key,contract_version,request_body_sha256,outcome,request_timestamp) values
  ('c0000000-0000-0000-0000-000000000201','c0000000-0000-0000-0000-000000000202','c0000000-0000-0000-0000-000000000101','goal-c-correlation','goal-c-idempotency','evidence-package','1.0',repeat('b',64),'accepted',now());
insert into public.structured_review_imports(return_id,patient_id,source_system,source_record_id,source_version,checksum,original_return,imported_by) values
  ('c0000000-0000-0000-0000-000000000301','c0000000-0000-0000-0000-000000000101','synthetic.smartforms','review-1','1',repeat('c',64),'{}','c0000000-0000-0000-0000-000000000002');
insert into public.integration_transfer_controls(control_id,patient_id,target_contract,action,target_transfer_id,reason,effective_at,source_snapshot,recorded_by) values
  ('c0000000-0000-0000-0000-000000000302','c0000000-0000-0000-0000-000000000101','structured-review','withdraw','c0000000-0000-0000-0000-000000000301','Synthetic withdrawal',now(),'{}','c0000000-0000-0000-0000-000000000002');

select set_config('request.jwt.claim.sub','c0000000-0000-0000-0000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"c0000000-0000-0000-0000-000000000001","role":"authenticated"}',true);
set local role authenticated;
select results_eq($$select partner_key from public.integration_partners$$,array['synthetic-partner'::text],'administrator can read synthetic partner configuration');
select results_eq($$select credential_key from public.integration_credentials$$,array['synthetic-credential'::text],'administrator can read credential metadata but not a secret');
select is_empty($$select id from public.structured_review_imports$$,'administrator is not granted clinical patient data access');
reset role;

select set_config('request.jwt.claim.sub','c0000000-0000-0000-0000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"c0000000-0000-0000-0000-000000000002","role":"authenticated"}',true);
set local role authenticated;
select is_empty($$select id from public.integration_partners$$,'clinician cannot read partner configuration');
select is_empty($$select id from public.integration_credentials$$,'clinician cannot read credential metadata');
select results_eq($$select outcome from public.integration_request_audit$$,array['accepted'::text],'assigned clinician can read patient-scoped integration audit');
select results_eq($$select source_system from public.structured_review_imports$$,array['synthetic.smartforms'::text],'assigned clinician can read structured review import');
select results_eq($$select action from public.integration_transfer_controls$$,array['withdraw'::text],'assigned clinician can read transfer control');
reset role;

select set_config('request.jwt.claim.sub','c0000000-0000-0000-0000-000000000003',true);
select set_config('request.jwt.claims','{"sub":"c0000000-0000-0000-0000-000000000003","role":"authenticated"}',true);
set local role authenticated;
select is_empty($$select id from public.integration_request_audit$$,'unassigned clinician cannot read integration audit');
select is_empty($$select id from public.structured_review_imports$$,'unassigned clinician cannot read structured review import');
reset role;

select set_config('request.jwt.claim.sub','c0000000-0000-0000-0000-000000000004',true);
select set_config('request.jwt.claims','{"sub":"c0000000-0000-0000-0000-000000000004","role":"authenticated"}',true);
set local role authenticated;
select is_empty($$select id from public.integration_request_audit$$,'family cannot read technical integration audit');
select is_empty($$select id from public.structured_review_imports$$,'family cannot read clinician structured review return');
select is_empty($$select id from public.integration_transfer_controls$$,'family cannot read technical correction controls');
reset role;

select ok(not has_table_privilege('anon','public.integration_partners','SELECT') and not has_table_privilege('anon','public.integration_credentials','SELECT') and not has_table_privilege('anon','public.integration_request_audit','SELECT') and not has_table_privilege('anon','public.structured_review_imports','SELECT') and not has_table_privilege('anon','public.integration_transfer_controls','SELECT'),'anonymous teacher or child collection contexts have no integration-record access');
select ok(not has_table_privilege('authenticated','public.integration_partners','INSERT') and not has_table_privilege('authenticated','public.integration_credentials','INSERT') and not has_table_privilege('authenticated','public.integration_request_audit','INSERT'),'authenticated users have no direct integration configuration writes');

select * from finish();
rollback;
