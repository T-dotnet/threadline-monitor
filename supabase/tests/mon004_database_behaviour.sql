begin;
select plan(28);

set local session_replication_role=replica;
insert into auth.users(id,email,raw_user_meta_data,email_confirmed_at) values
  ('e4000000-0000-4000-8000-000000000001','mon004-clinician@example.test','{}',now()),
  ('e4000000-0000-4000-8000-000000000002','mon004-family@example.test','{}',now()),
  ('e4000000-0000-4000-8000-000000000003','mon004-unrelated@example.test','{}',now());
insert into public.profiles(id,display_name,role,status) values
  ('e4000000-0000-4000-8000-000000000001','MON-004 clinician','clinician','approved'),
  ('e4000000-0000-4000-8000-000000000002','MON-004 family','family','active'),
  ('e4000000-0000-4000-8000-000000000003','MON-004 unrelated','family','active');
insert into public.patients(id,given_name,birth_year,tracking_mode,created_by,is_synthetic) values
  ('e4000000-0000-4000-8000-000000000101','MON-004 child',2017,'clinician_connected','e4000000-0000-4000-8000-000000000001',true);
insert into public.care_relationships(patient_id,clinician_id,care_role) values
  ('e4000000-0000-4000-8000-000000000101','e4000000-0000-4000-8000-000000000001','lead_clinician');
insert into public.guardian_relationships(patient_id,guardian_id,authority) values
  ('e4000000-0000-4000-8000-000000000101','e4000000-0000-4000-8000-000000000002','guardian'),
  ('e4000000-0000-4000-8000-000000000101','e4000000-0000-4000-8000-000000000003','authorised_family');
insert into public.care_communication_threads(id,patient_id,subject,communication_type,created_by) values
  ('e4000000-0000-4000-8000-000000000201','e4000000-0000-4000-8000-000000000101','A message','care_coordination','e4000000-0000-4000-8000-000000000001');
insert into public.care_communication_entries(id,thread_id,patient_id,author_id,author_role,body,created_at) values
  ('e4000000-0000-4000-8000-000000000202','e4000000-0000-4000-8000-000000000201','e4000000-0000-4000-8000-000000000101','e4000000-0000-4000-8000-000000000001','clinician','Please review this message.','2026-11-30T00:00:00Z');
insert into public.personalised_goals(id,patient_id,title,description,owner_type,measurement_type,unit,status,created_by,source_kind,source_record_key) values
  ('e4000000-0000-4000-8000-000000000301','e4000000-0000-4000-8000-000000000101','Morning routine','','family_defined','numeric','mornings','active','e4000000-0000-4000-8000-000000000002','test','mon004:goal');
insert into public.goal_progress(id,goal_id,patient_id,observed_on,value,note,contributor_id,source_kind,source_record_key) values
  ('e4000000-0000-4000-8000-000000000302','e4000000-0000-4000-8000-000000000301','e4000000-0000-4000-8000-000000000101','2026-11-30','{"kind":"numeric","value":2}','Two mornings','e4000000-0000-4000-8000-000000000002','test','mon004:progress');
set local session_replication_role=origin;
insert into public.policy_acceptances(policy_document_id,user_id,document_snapshot,demonstration_notice_acknowledged)
select document.id,actor.id,jsonb_build_object('test','mon-004'),true
from public.policy_documents document
cross join (values
  ('e4000000-0000-4000-8000-000000000001'::uuid,'clinician'),
  ('e4000000-0000-4000-8000-000000000002'::uuid,'family'),
  ('e4000000-0000-4000-8000-000000000003'::uuid,'family')
) actor(id,role)
where document.required_for_access
  and document.status in ('demonstration_draft','approved')
  and document.effective_from<=now()
  and ('all'=any(document.audience) or actor.role=any(document.audience));

set local "request.jwt.claim.sub"='e4000000-0000-4000-8000-000000000001';
set local "request.jwt.claims"='{"sub":"e4000000-0000-4000-8000-000000000001","role":"authenticated"}';
set local role authenticated;
select is(auth.uid(),'e4000000-0000-4000-8000-000000000001'::uuid,'clinician identity is active in the isolated test session');
select lives_ok($$select public.confirm_measurement_plan('e4000000-0000-4000-8000-000000000101','P1',null,'2026-11-30','Clinician confirmed provisional synthetic plan')$$,'authorised lead clinician can confirm a plan transactionally');
reset role;

select is((select count(*) from public.measurement_plans where patient_id='e4000000-0000-4000-8000-000000000101'),1::bigint,'plan confirmation creates one plan');
select is((select count(*) from public.measurement_plan_versions where patient_id='e4000000-0000-4000-8000-000000000101'),1::bigint,'plan confirmation creates one version');
select is((select count(*) from public.measurement_plan_items where plan_version_id=(select id from public.measurement_plan_versions where patient_id='e4000000-0000-4000-8000-000000000101')),2::bigint,'plan confirmation creates all configured P1 items');
select is((select count(*) from public.measurement_requests where patient_id='e4000000-0000-4000-8000-000000000101'),0::bigint,'plan confirmation sends no questionnaire');
select is((select count(*) from public.audit_events where patient_id='e4000000-0000-4000-8000-000000000101' and action='measurement_plan_confirmed'),1::bigint,'plan confirmation is audited once');

set local "request.jwt.claim.sub"='e4000000-0000-4000-8000-000000000001';
set local "request.jwt.claims"='{"sub":"e4000000-0000-4000-8000-000000000001","role":"authenticated"}';
set local role authenticated;
select throws_ok($$select public.confirm_measurement_plan('e4000000-0000-4000-8000-000000000101','P1',null,current_date,'Repeat')$$,'23505','an active measurement plan already exists','repeated plan submission is rejected');
reset role;
select is((select count(*) from public.measurement_plans where patient_id='e4000000-0000-4000-8000-000000000101'),1::bigint,'repeated submission leaves the prior plan unchanged');
select ok(position('pg_advisory_xact_lock' in pg_get_functiondef('public.confirm_measurement_plan(uuid,text,jsonb,date,text)'::regprocedure))>0,'plan confirmation serialises concurrent patient submissions');

set local "request.jwt.claim.sub"='e4000000-0000-4000-8000-000000000002';
set local "request.jwt.claims"='{"sub":"e4000000-0000-4000-8000-000000000002","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.mark_care_communication_read('e4000000-0000-4000-8000-000000000201')$$,'authorised family member can persist message read state');
select lives_ok($$select public.mark_care_communication_read('e4000000-0000-4000-8000-000000000201')$$,'duplicate read operation is idempotent');
reset role;
select is((select count(*) from public.care_message_read_receipts where thread_id='e4000000-0000-4000-8000-000000000201'),1::bigint,'duplicate reads retain one per-user receipt');
select is((select count(*) from public.audit_events where action='care_communication_read_state_advanced' and patient_id='e4000000-0000-4000-8000-000000000101'),1::bigint,'only a read-state advance creates an audit event');
select ok((select detail->>'acknowledged'='false' and detail->>'action_completed'='false' and detail->>'clinical_reviewed'='false' from public.audit_events where action='care_communication_read_state_advanced' limit 1),'read audit does not imply acknowledgement, action or review');

update public.guardian_relationships
set status='revoked',revoked_at=now()
where patient_id='e4000000-0000-4000-8000-000000000101'
  and guardian_id='e4000000-0000-4000-8000-000000000003';
set local "request.jwt.claim.sub"='e4000000-0000-4000-8000-000000000003';
set local "request.jwt.claims"='{"sub":"e4000000-0000-4000-8000-000000000003","role":"authenticated"}';
set local role authenticated;
select throws_ok($$select public.mark_care_communication_read('e4000000-0000-4000-8000-000000000201')$$,'42501','communication access denied','revoked family relationship cannot mark a message read');
reset role;
select is((select count(*) from public.care_message_read_receipts where user_id='e4000000-0000-4000-8000-000000000003'),0::bigint,'denied read creates no receipt');

set local "request.jwt.claim.sub"='e4000000-0000-4000-8000-000000000002';
set local "request.jwt.claims"='{"sub":"e4000000-0000-4000-8000-000000000002","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.transition_personalised_goal_status('e4000000-0000-4000-8000-000000000301','achieved','Family marked the goal achieved')$$,'authorised family member can append a valid goal transition');
select throws_ok($$select public.transition_personalised_goal_status('e4000000-0000-4000-8000-000000000301','achieved','Repeat')$$,'P0001','goal is already in the requested status','duplicate goal transition is rejected');
select lives_ok($$select public.transition_personalised_goal_status('e4000000-0000-4000-8000-000000000301','active','Restarted')$$,'achieved goal can be restarted');
reset role;
select is((select count(*) from public.personalised_goal_status_events where goal_id='e4000000-0000-4000-8000-000000000301'),2::bigint,'goal lifecycle retains append-only transition history');
select is((select status from public.personalised_goals where id='e4000000-0000-4000-8000-000000000301'),'active','original goal status remains unchanged');
select is((select count(*) from public.goal_progress where goal_id='e4000000-0000-4000-8000-000000000301'),1::bigint,'goal progress is preserved across lifecycle transitions');
select results_eq($$select sequence from public.personalised_goal_status_events where goal_id='e4000000-0000-4000-8000-000000000301' order by sequence$$,array[1,2],'goal transitions use monotonic sequence numbers');
select is((select count(*) from public.audit_events where action='personalised_goal_status_changed' and patient_id='e4000000-0000-4000-8000-000000000101'),2::bigint,'each valid goal transition is audited');
select ok(position('for update' in lower(pg_get_functiondef('public.transition_personalised_goal_status(uuid,text,text)'::regprocedure)))>0,'goal lifecycle serialises concurrent transitions');
select ok(exists(select 1 from pg_trigger where tgrelid='public.personalised_goal_status_events'::regclass and tgname='personalised_goal_status_events_immutable'),'goal lifecycle rows are immutable');
select ok((select count(*)=2 from public.personalised_goal_status_events where actor_id='e4000000-0000-4000-8000-000000000002'),'goal lifecycle preserves actor provenance');

select * from finish();
rollback;
