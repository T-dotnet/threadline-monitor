begin;
select plan(14);

set local session_replication_role=replica;
insert into auth.users(id,email,raw_user_meta_data,email_confirmed_at) values
  ('e6000000-0000-4000-8000-000000000001','mon004-idempotent-admin@example.test','{}',now()),
  ('e6000000-0000-4000-8000-000000000002','mon004-idempotent-reviewer@example.test','{}',now());
insert into public.profiles(id,display_name,role,status) values
  ('e6000000-0000-4000-8000-000000000001','Idempotency administrator','admin','active'),
  ('e6000000-0000-4000-8000-000000000002','Idempotency reviewer','clinician','approved');
insert into public.patients(id,given_name,birth_year,date_of_birth,growth_reference_sex,tracking_mode,created_by,is_synthetic) values
  ('e6000000-0000-4000-8000-000000000101','Anika',2017,'2017-04-18','female','clinician_connected','e6000000-0000-4000-8000-000000000001',true),
  ('e6000000-0000-4000-8000-000000000102','Curated Reference',2016,'2016-02-01','male','clinician_connected','e6000000-0000-4000-8000-000000000001',true);
insert into public.audit_events(actor_id,patient_id,action,detail) values
  ('e6000000-0000-4000-8000-000000000001','e6000000-0000-4000-8000-000000000101','expert_presentation_record_loaded','{"synthetic":true}'),
  ('e6000000-0000-4000-8000-000000000001','e6000000-0000-4000-8000-000000000102','expert_presentation_record_loaded','{"synthetic":true}');
set local session_replication_role=origin;

select set_config('request.jwt.claim.sub','e6000000-0000-4000-8000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"e6000000-0000-4000-8000-000000000001","role":"service_role"}',true);
set local role service_role;

create temp table provision_result(first_workspace uuid,second_workspace uuid,writable_patient uuid,practice uuid);
insert into provision_result(first_workspace)
values(public.provision_expert_reviewer_workspace('e6000000-0000-4000-8000-000000000002'));
update provision_result result set
  writable_patient=workspace.writable_patient_id,
  practice=workspace.practice_id
from public.expert_reviewer_workspaces workspace
where workspace.id=result.first_workspace;
insert into public.personalised_goals(patient_id,title,description,owner_type,measurement_type,unit,status,created_by,source_kind,source_record_key)
select writable_patient,'Retained reviewer goal','','family_defined','numeric','times','active',
  'e6000000-0000-4000-8000-000000000002','test','mon004:reviewer-idempotency'
from provision_result;
update provision_result set second_workspace=public.provision_expert_reviewer_workspace('e6000000-0000-4000-8000-000000000002');
reset role;

select is((select second_workspace::text from provision_result),(select first_workspace::text from provision_result),'rerun returns the existing active workspace');
select is((select count(*) from public.expert_reviewer_workspaces where reviewer_id='e6000000-0000-4000-8000-000000000002' and status='active'),1::bigint,'rerun retains one active workspace');
select is((select count(*) from public.practices where created_by='e6000000-0000-4000-8000-000000000002'),1::bigint,'rerun retains one reviewer practice');
select is((select count(*) from public.patients where created_by='e6000000-0000-4000-8000-000000000002' and given_name='Anika - practice copy'),1::bigint,'rerun retains one writable patient');
select is((select count(*) from public.practice_memberships where clinician_id='e6000000-0000-4000-8000-000000000002' and status='active'),1::bigint,'rerun retains one active practice membership');
select is((select count(*) from public.care_relationships where clinician_id='e6000000-0000-4000-8000-000000000002' and patient_id=(select writable_patient from provision_result) and status='active'),1::bigint,'rerun retains one writable-patient relationship');
select is((select count(*) from public.expert_reviewer_reference_patients where reviewer_id='e6000000-0000-4000-8000-000000000002'),2::bigint,'rerun does not duplicate curated references');
select is((select count(*) from public.personalised_goals where source_record_key='mon004:reviewer-idempotency'),1::bigint,'rerun retains reviewer records');
select is((select count(*) from public.audit_events where action='expert_reviewer_workspace_provisioned' and patient_id=(select writable_patient from provision_result)),1::bigint,'initial provisioning remains singly audited');
select is((select count(*) from public.audit_events where action='expert_reviewer_workspace_reconciled' and patient_id=(select writable_patient from provision_result)),1::bigint,'rerun reconciliation is audited');
select ok(has_function_privilege('service_role','public.provision_expert_reviewer_workspace(uuid)','execute'),'service role can execute the reconciler');
select ok(has_function_privilege('authenticated','public.provision_expert_reviewer_workspace(uuid)','execute'),'authenticated administrators can execute the reconciler');
select ok(not has_function_privilege('anon','public.provision_expert_reviewer_workspace(uuid)','execute'),'anonymous users cannot execute the reconciler');
select ok(not has_function_privilege('authenticated','public.provision_expert_reviewer_workspace_once(uuid)','execute'),'one-time creation primitive is not directly callable by authenticated users');

select * from finish();
rollback;
