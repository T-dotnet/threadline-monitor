begin;
select plan(13);

set local session_replication_role=replica;
insert into auth.users(id,email,raw_user_meta_data,email_confirmed_at) values
  ('e1000000-0000-4000-8000-000000000001','admin-reviewer-fixture@example.test','{}',now()),
  ('e1000000-0000-4000-8000-000000000002','reviewer-one@example.test','{}',now()),
  ('e1000000-0000-4000-8000-000000000003','reviewer-two@example.test','{}',now());
insert into public.profiles(id,display_name,role,status,professional_title,registration_authority,registration_number) values
  ('e1000000-0000-4000-8000-000000000001','Synthetic Reviewer Administrator','admin','active','','',''),
  ('e1000000-0000-4000-8000-000000000002','Synthetic Reviewer One','clinician','approved','Reviewer','Synthetic only','EVAL-001'),
  ('e1000000-0000-4000-8000-000000000003','Synthetic Reviewer Two','clinician','approved','Reviewer','Synthetic only','EVAL-002');
insert into public.patients(id,given_name,birth_year,date_of_birth,growth_reference_sex,tracking_mode,created_by,is_synthetic) values
  ('e1000000-0000-4000-8000-000000000101','Anika',2017,'2017-04-18','female','clinician_connected','e1000000-0000-4000-8000-000000000001',true),
  ('e1000000-0000-4000-8000-000000000102','Curated Reference',2016,'2016-02-01','male','clinician_connected','e1000000-0000-4000-8000-000000000001',true);
insert into public.audit_events(actor_id,patient_id,action,detail) values
  ('e1000000-0000-4000-8000-000000000001','e1000000-0000-4000-8000-000000000101','expert_presentation_record_loaded','{"synthetic":true}'),
  ('e1000000-0000-4000-8000-000000000001','e1000000-0000-4000-8000-000000000102','expert_presentation_record_loaded','{"synthetic":true}');
set local session_replication_role=origin;

select set_config('request.jwt.claim.sub','e1000000-0000-4000-8000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"e1000000-0000-4000-8000-000000000001","role":"service_role"}',true);
set local role service_role;
create temp table reviewer_fixture(reviewer_id uuid primary key, workspace_id uuid, writable_patient_id uuid, practice_id uuid);
insert into reviewer_fixture(reviewer_id,workspace_id)
values
  ('e1000000-0000-4000-8000-000000000002',public.provision_expert_reviewer_workspace('e1000000-0000-4000-8000-000000000002')),
  ('e1000000-0000-4000-8000-000000000003',public.provision_expert_reviewer_workspace('e1000000-0000-4000-8000-000000000003'));
update reviewer_fixture fixture set
  writable_patient_id=workspace.writable_patient_id,
  practice_id=workspace.practice_id
from public.expert_reviewer_workspaces workspace where workspace.id=fixture.workspace_id;
grant select on reviewer_fixture to authenticated;
reset role;

select is((select count(*) from reviewer_fixture),2::bigint,'two reviewer workspaces are provisioned');
select is((select count(distinct writable_patient_id) from reviewer_fixture),2::bigint,'each reviewer receives a distinct writable Anika copy');
select is((select count(distinct practice_id) from reviewer_fixture),2::bigint,'each reviewer receives a distinct practice');
select is((select count(*) from public.expert_reviewer_reference_patients where reviewer_id in ('e1000000-0000-4000-8000-000000000002','e1000000-0000-4000-8000-000000000003')),4::bigint,'each reviewer receives both curated records as references');
select is((select count(*) from public.audit_events where action='expert_reviewer_workspace_provisioned' and actor_id='e1000000-0000-4000-8000-000000000001'),2::bigint,'workspace provisioning is audited');
select ok(exists(select 1 from public.care_relationships where clinician_id='e1000000-0000-4000-8000-000000000002' and patient_id=(select writable_patient_id from reviewer_fixture where reviewer_id='e1000000-0000-4000-8000-000000000002') and status='active'),'reviewer has an active relationship to their writable copy');
select ok(not exists(select 1 from public.care_relationships where clinician_id='e1000000-0000-4000-8000-000000000002' and patient_id=(select writable_patient_id from reviewer_fixture where reviewer_id='e1000000-0000-4000-8000-000000000003') and status='active'),'reviewer has no relationship to another reviewer writable copy');

select set_config('request.jwt.claim.sub','e1000000-0000-4000-8000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"e1000000-0000-4000-8000-000000000002","role":"authenticated"}',true);
set local role authenticated;
select throws_ok($$select public.record_clinical_review('e1000000-0000-4000-8000-000000000101',current_date,'Blocked curated edit')$$,'42501','curated expert evaluation records are read-only','curated reference records reject writes through the application workflow');
reset role;
select ok(
  position('private.is_expert_reference_patient' in pg_get_functiondef('private.require_patient_writer(uuid,boolean)'::regprocedure))
    < position('private.can_access_patient' in pg_get_functiondef('private.require_patient_writer(uuid,boolean)'::regprocedure)),
  'curated read-only enforcement precedes the ordinary patient writer check'
);

select set_config('request.jwt.claim.sub','e1000000-0000-4000-8000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"e1000000-0000-4000-8000-000000000001","role":"service_role"}',true);
set local role service_role;
create temp table reset_fixture(old_patient_id uuid,new_workspace_id uuid,new_patient_id uuid);
insert into reset_fixture(old_patient_id,new_workspace_id)
select writable_patient_id,public.reset_expert_reviewer_workspace('e1000000-0000-4000-8000-000000000002','Synthetic reset verification')
from reviewer_fixture where reviewer_id='e1000000-0000-4000-8000-000000000002';
update reset_fixture fixture set new_patient_id=workspace.writable_patient_id
from public.expert_reviewer_workspaces workspace where workspace.id=fixture.new_workspace_id;
grant select on reset_fixture to authenticated;
reset role;
select isnt((select old_patient_id from reset_fixture),(select new_patient_id from reset_fixture),'reset creates a new writable patient identity');
select is((select count(*) from public.expert_reviewer_workspaces where reviewer_id='e1000000-0000-4000-8000-000000000002' and status='active'),1::bigint,'reset leaves exactly one active workspace');
select ok(not exists(select 1 from public.care_relationships where clinician_id='e1000000-0000-4000-8000-000000000002' and patient_id=(select old_patient_id from reset_fixture) and status='active'),'reset revokes the prior practice relationship');
select ok(exists(select 1 from public.care_relationships where clinician_id='e1000000-0000-4000-8000-000000000002' and patient_id=(select new_patient_id from reset_fixture) and status='active'),'reset grants the replacement practice relationship');

select * from finish();
rollback;
