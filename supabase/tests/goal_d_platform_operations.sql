begin;
select plan(72);

select has_table('public','organisation_invitations','organisation invitation lifecycle exists');
select has_table('public','app_session_controls','application session controls exist');
select has_table('public','identity_provider_configurations','identity provider configuration exists');
select has_table('public','operational_events','privacy-preserving operational events exist');
select has_table('public','operational_health_snapshots','operational health snapshots exist');
select has_table('public','operational_incidents','operational incident records exist');
select has_table('public','support_requests','support request lifecycle exists');
select has_table('public','data_governance_configuration','data governance configuration exists');
select has_table('public','data_correction_requests','data correction requests exist');
select has_table('public','platform_entitlements','commercial entitlement foundation exists');
select has_table('public','recovery_verification_records','recovery evidence registry exists');
select has_column('public','practices','configuration','organisation configuration is persistent');
select has_column('public','practices','offboarded_at','organisation offboarding time is persistent');
select has_column('public','app_session_controls','revoked_at','session revocation is persistent');
select has_column('public','platform_entitlements','payment_collection_enabled','payment collection control is explicit');
select has_function('public','invite_organisation_member','organisation invitation RPC exists');
select has_function('public','respond_to_organisation_invitation','organisation response RPC exists');
select has_function('public','set_organisation_membership','membership role and status RPC exists');
select has_function('public','offboard_organisation','organisation offboarding RPC exists');
select has_function('public','register_current_app_session','session registration RPC exists');
select has_function('public','revoke_app_session','session revocation RPC exists');
select has_function('public','record_operational_event','operational analytics RPC exists');
select has_function('public','create_support_request','support request RPC exists');
select has_function('public','set_platform_entitlement','entitlement RPC exists');
select ok((select relrowsecurity from pg_class where oid='public.organisation_invitations'::regclass),'organisation invitations use RLS');
select ok((select relrowsecurity from pg_class where oid='public.app_session_controls'::regclass),'application sessions use RLS');
select ok((select relrowsecurity from pg_class where oid='public.identity_provider_configurations'::regclass),'identity providers use RLS');
select ok((select relrowsecurity from pg_class where oid='public.operational_events'::regclass),'operational events use RLS');
select ok((select relrowsecurity from pg_class where oid='public.operational_health_snapshots'::regclass),'health snapshots use RLS');
select ok((select relrowsecurity from pg_class where oid='public.operational_incidents'::regclass),'incidents use RLS');
select ok((select relrowsecurity from pg_class where oid='public.support_requests'::regclass),'support requests use RLS');
select ok((select relrowsecurity from pg_class where oid='public.data_governance_configuration'::regclass),'governance configuration uses RLS');
select ok((select relrowsecurity from pg_class where oid='public.data_correction_requests'::regclass),'correction requests use RLS');
select ok((select relrowsecurity from pg_class where oid='public.platform_entitlements'::regclass),'entitlements use RLS');
select ok((select relrowsecurity from pg_class where oid='public.recovery_verification_records'::regclass),'recovery evidence uses RLS');

set local session_replication_role=replica;
insert into auth.users(id,email,raw_user_meta_data,email_confirmed_at) values
  ('d0000000-0000-4000-8000-000000000001','admin-goald@example.test','{}',now()),
  ('d0000000-0000-4000-8000-000000000002','owner-goald@example.test','{}',now()),
  ('d0000000-0000-4000-8000-000000000003','member-goald@example.test','{}',now()),
  ('d0000000-0000-4000-8000-000000000004','family-goald@example.test','{}',now());
insert into public.profiles(id,display_name,role,status) values
  ('d0000000-0000-4000-8000-000000000001','Synthetic Goal D Administrator','admin','active'),
  ('d0000000-0000-4000-8000-000000000002','Synthetic Organisation Owner','clinician','approved'),
  ('d0000000-0000-4000-8000-000000000003','Synthetic Organisation Member','clinician','approved'),
  ('d0000000-0000-4000-8000-000000000004','Synthetic Goal D Family','family','active');
set local session_replication_role=origin;

insert into public.policy_acceptances(policy_document_id,user_id,document_snapshot,demonstration_notice_acknowledged)
select document.id,actor.id,jsonb_build_object('test','goal-d'),true from public.policy_documents document
cross join (values
  ('d0000000-0000-4000-8000-000000000001'::uuid,'admin'),
  ('d0000000-0000-4000-8000-000000000002'::uuid,'clinician'),
  ('d0000000-0000-4000-8000-000000000003'::uuid,'clinician'),
  ('d0000000-0000-4000-8000-000000000004'::uuid,'family')
) actor(id,role)
where document.required_for_access and document.status in ('demonstration_draft','approved') and document.effective_from<=now()
  and ('all'=any(document.audience) or actor.role=any(document.audience));

select set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000002","role":"authenticated","email":"owner-goald@example.test","session_id":"goal-d-owner-session"}',true);
set local role authenticated;
select isnt(public.create_practice('Synthetic Goal D Practice'),null::uuid,'independent clinician can create an optional organisation');
select results_eq($$select status from public.practices where name='Synthetic Goal D Practice'$$,array['active'::text],'new organisation is active');
select isnt(public.invite_organisation_member((select id from public.practices where name='Synthetic Goal D Practice'),'member-goald@example.test','member',now()+interval '7 days'),null::uuid,'organisation owner can invite a clinician');
select results_eq($$select status from public.organisation_invitations where invited_email='member-goald@example.test'$$,array['pending'::text],'invitation remains pending until the invited clinician responds');
reset role;

select set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000003',true);
select set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000003","role":"authenticated","email":"member-goald@example.test","session_id":"goal-d-member-session"}',true);
set local role authenticated;
select lives_ok($$select public.respond_to_organisation_invitation((select id from public.organisation_invitations where invited_email='member-goald@example.test'),true)$$,'invited clinician can accept an exact-email invitation');
select results_eq($$select status from public.practice_memberships where clinician_id='d0000000-0000-4000-8000-000000000003'$$,array['active'::public.relationship_status],'accepted membership is active');
select results_eq($$select practice_role from public.practice_memberships where clinician_id='d0000000-0000-4000-8000-000000000003'$$,array['member'::public.practice_role],'accepted role is preserved');
select results_eq($$select name from public.practices where name='Synthetic Goal D Practice'$$,array['Synthetic Goal D Practice'::text],'member can read their organisation');
reset role;

insert into public.patients(id,given_name,birth_year,tracking_mode,created_by) values('d0000000-0000-4000-8000-000000000101','Synthetic Boundary Patient',2017,'clinician_connected','d0000000-0000-4000-8000-000000000002');
insert into public.care_relationships(patient_id,clinician_id,care_role) values('d0000000-0000-4000-8000-000000000101','d0000000-0000-4000-8000-000000000002','lead_clinician');

select set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000003',true);
select set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000003","role":"authenticated","email":"member-goald@example.test","session_id":"goal-d-member-session"}',true);
set local role authenticated;
select is_empty($$select id from public.patients where id='d0000000-0000-4000-8000-000000000101'$$,'organisation membership alone grants no patient access');
select isnt(public.record_operational_event('onboarding.complete','completed',1200,'{"channel":"self_service"}'),null::uuid,'member can record a non-identifying operational event');
select throws_ok($$select public.record_operational_event('measurement.complete','completed',100,'{"patient_id":"blocked"}')$$,'P0001','identifiable or clinical analytics dimensions are prohibited','analytics reject patient identifiers');
select results_eq($$select completed_count from public.get_operational_metric_summary(now()-interval '1 day') where event_key='onboarding.complete'$$,array[]::bigint[],'non-admin cannot obtain service analytics');
select isnt(public.create_support_request('technical','routine','Synthetic support request','No patient-specific information supplied.'),null::uuid,'user can create a scoped support request');
reset role;

select set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
select set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","role":"authenticated","email":"family-goald@example.test","session_id":"goal-d-family-session"}',true);
set local role authenticated;
select is_empty($$select id from public.support_requests$$,'family account cannot read another user support request');
reset role;

select set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000001","role":"authenticated","email":"admin-goald@example.test","session_id":"goal-d-admin-session"}',true);
set local role authenticated;
select is((select count(*) from public.support_requests),1::bigint,'administrator can oversee support requests');
select results_eq($$select completed_count from public.get_operational_metric_summary(now()-interval '1 day') where event_key='onboarding.complete'$$,array[1::bigint],'administrator can read aggregated operational metrics');
select is((select automatic_deletion_enabled from public.data_governance_configuration),false,'automatic retention deletion is disabled');
select ok((select jsonb_array_length(processor_locations)>=2 from public.data_governance_configuration),'processor and location limitations are visible');
select isnt(public.set_platform_entitlement('account','d0000000-0000-4000-8000-000000000002',null,'evaluation',array['core_monitoring'],now()+interval '30 days','Synthetic evaluation only'),null::uuid,'administrator can configure a non-billing evaluation entitlement');
select is((select payment_collection_enabled from public.platform_entitlements where user_id='d0000000-0000-4000-8000-000000000002'),false,'payment collection is constrained off');
reset role;

select set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000002","role":"authenticated","email":"owner-goald@example.test","session_id":"goal-d-owner-session"}',true);
set local role authenticated;
select is(public.register_current_app_session('Synthetic browser'),'goal-d-owner-session','application session registers from the authenticated session claim');
select is((select count(*) from public.app_session_controls where user_id=auth.uid()),1::bigint,'user can read their registered session');
select lives_ok($$select public.revoke_app_session('goal-d-owner-session','Synthetic account-holder revocation')$$,'account holder can revoke their application session');
select throws_ok($$select public.record_operational_event('session.after_revocation','completed',null,'{}')$$,'42501','application access required','revoked application session fails the application access gate');
reset role;

select set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000001","role":"authenticated","email":"admin-goald@example.test","session_id":"goal-d-admin-session"}',true);
set local role authenticated;
select isnt(public.record_operational_health('database','healthy','isolated_local','{"migrationCount":44}'),null::uuid,'administrator can record a safe operational health check');
select results_eq($$select status from public.operational_health_snapshots where component='database'$$,array['healthy'::text],'health status is persistent');
select isnt(public.record_recovery_verification('goal-d-local-1','isolated_local',repeat('a',64),44,80,12,3,20,'{"synthetic":true}'),null::uuid,'administrator can record isolated recovery evidence');
select is((select assertions_passed from public.recovery_verification_records where verification_key='goal-d-local-1'),20,'recovery assertion count is persistent');
reset role;

select set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000003',true);
select set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000003","role":"authenticated","email":"member-goald@example.test","session_id":"goal-d-member-session"}',true);
set local role authenticated;
select isnt(public.request_data_correction(null,'account_or_export_record','synthetic-export-1','Correct the synthetic account label'),null::uuid,'user can request a governed record correction');
select is((select count(*) from public.data_correction_requests where requested_by=auth.uid()),1::bigint,'correction requester can read their request');
reset role;

select is(has_table_privilege('anon','public.organisation_invitations','select'),false,'anonymous users cannot read organisation invitations');
select is(has_table_privilege('anon','public.support_requests','select'),false,'anonymous users cannot read support records');

select set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000001","role":"authenticated","email":"admin-goald@example.test","session_id":"goal-d-admin-session"}',true);
set local role authenticated;
select lives_ok($$select public.offboard_organisation((select id from public.practices where name='Synthetic Goal D Practice'),'Synthetic offboarding verification')$$,'administrator can offboard an organisation');
select results_eq($$select status from public.practices where name='Synthetic Goal D Practice'$$,array['offboarded'::text],'offboarded organisation status is persistent');
select is((select count(*) from public.practice_memberships m join public.practices p on p.id=m.practice_id where p.name='Synthetic Goal D Practice' and m.status='active'),0::bigint,'offboarding revokes organisation memberships');
reset role;
select is((select count(*) from public.care_relationships where patient_id='d0000000-0000-4000-8000-000000000101' and status='active'),1::bigint,'organisation offboarding does not silently alter patient care relationships');
select ok((select count(*)>=8 from public.audit_events where action in ('practice_created','organisation_member_invited','organisation_invitation_resolved','support_request_created','platform_entitlement_changed','application_session_revoked','data_correction_requested','organisation_offboarded')),'material organisation, access, support, entitlement, correction and offboarding changes are audited');

select * from finish();
rollback;
