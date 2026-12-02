begin;
select plan(16);

set local session_replication_role=replica;
insert into auth.users(id,email,raw_user_meta_data,email_confirmed_at) values
  ('75a00000-0000-0000-0000-000000000001','clinician75g@example.test','{}',now()),
  ('75a00000-0000-0000-0000-000000000002','family75g@example.test','{}',now()),
  ('75a00000-0000-0000-0000-000000000003','other-family75g@example.test','{}',now());
insert into public.profiles(id,display_name,role,status,professional_title,registration_authority,registration_number) values
  ('75a00000-0000-0000-0000-000000000001','Synthetic Phase 7.5G Clinician','clinician','approved','Psychiatrist','Synthetic authority','SYN-75G'),
  ('75a00000-0000-0000-0000-000000000002','Synthetic Phase 7.5G Family','family','active','','',''),
  ('75a00000-0000-0000-0000-000000000003','Synthetic Unrelated Family','family','active','','','');
set local session_replication_role=origin;

insert into public.policy_acceptances(policy_document_id,user_id,document_snapshot,demonstration_notice_acknowledged)
select document.id,actor.id,'{"test":"phase75g"}',true
from public.policy_documents document
cross join (values
  ('75a00000-0000-0000-0000-000000000001'::uuid,'clinician'),
  ('75a00000-0000-0000-0000-000000000002'::uuid,'family'),
  ('75a00000-0000-0000-0000-000000000003'::uuid,'family')
) actor(id,role)
where document.required_for_access and document.status in ('demonstration_draft','approved') and document.effective_from<=now()
  and ('all'=any(document.audience) or actor.role=any(document.audience));

insert into public.patients(id,given_name,birth_year,date_of_birth,growth_reference_sex,tracking_mode,created_by)
values('75a00000-0000-0000-0000-000000000101','Synthetic Withdrawal',2017,'2017-01-01','female','clinician_connected','75a00000-0000-0000-0000-000000000001');
insert into public.care_relationships(patient_id,clinician_id,care_role)
values('75a00000-0000-0000-0000-000000000101','75a00000-0000-0000-0000-000000000001','lead_clinician');
insert into public.patient_invitations(id,patient_id,invited_email,invited_display_name,relationship_role,expires_at,created_by) values
  ('75a00000-0000-0000-0000-000000000201','75a00000-0000-0000-0000-000000000101','family75g@example.test','Synthetic Phase 7.5G Family','guardian',now()+interval '7 days','75a00000-0000-0000-0000-000000000001'),
  ('75a00000-0000-0000-0000-000000000202','75a00000-0000-0000-0000-000000000101','other-family75g@example.test','Synthetic Unrelated Family','guardian',now()+interval '7 days','75a00000-0000-0000-0000-000000000001');

insert into public.measurement_sessions(id,patient_id,instrument_key,instrument_version,definition_hash,definition_snapshot,informant,contributor_id,status,context,submitted_at) values
  ('75a00000-0000-0000-0000-000000000301','75a00000-0000-0000-0000-000000000101','swan','phenx-px121502',repeat('a',64),'{}','parent','75a00000-0000-0000-0000-000000000001','submitted','{}',now()),
  ('75a00000-0000-0000-0000-000000000302','75a00000-0000-0000-0000-000000000101','swan','phenx-px121502',repeat('b',64),'{}','parent','75a00000-0000-0000-0000-000000000001','submitted','{}',now());
insert into public.measurement_results(id,session_id,patient_id,instrument_key,instrument_version,informant,observed_on,scoring_key,scoring_version,values,answered_counts,calculation_provenance) values
  ('75a00000-0000-0000-0000-000000000401','75a00000-0000-0000-0000-000000000301','75a00000-0000-0000-0000-000000000101','swan','phenx-px121502','parent','2026-07-14','swan_domain_mean','phenx-px121502-domain-mean-v1','{"inattention":1.56}','{"inattention":9}','{"method":"domain_mean"}'),
  ('75a00000-0000-0000-0000-000000000402','75a00000-0000-0000-0000-000000000302','75a00000-0000-0000-0000-000000000101','swan','phenx-px121502','parent','2026-09-16','swan_domain_mean','phenx-px121502-domain-mean-v1','{"inattention":0.78}','{"inattention":9}','{"method":"domain_mean"}');

set local "request.jwt.claim.sub"='75a00000-0000-0000-0000-000000000001';
set local "request.jwt.claims"='{"sub":"75a00000-0000-0000-0000-000000000001","email":"clinician75g@example.test","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.confirm_measurement_baseline('75a00000-0000-0000-0000-000000000101','75a00000-0000-0000-0000-000000000401',null,'treatment_baseline','First confirmed baseline')$$,'clinician confirms the first treatment baseline');
select lives_ok($$select public.confirm_measurement_baseline('75a00000-0000-0000-0000-000000000101','75a00000-0000-0000-0000-000000000402',null,'treatment_baseline','Updated confirmed baseline')$$,'clinician explicitly confirms a later treatment baseline');
reset role;
select results_eq($$select result_id from public.measurement_baselines where patient_id='75a00000-0000-0000-0000-000000000101' and baseline_type='treatment_baseline' and revoked_at is null$$,array['75a00000-0000-0000-0000-000000000402'::uuid],'latest clinician-confirmed treatment baseline is active');
select is((select count(*) from public.measurement_baselines where patient_id='75a00000-0000-0000-0000-000000000101' and baseline_type='treatment_baseline'),2::bigint,'superseded baseline history remains auditable');

set local "request.jwt.claim.sub"='75a00000-0000-0000-0000-000000000002';
set local "request.jwt.claims"='{"sub":"75a00000-0000-0000-0000-000000000002","email":"family75g@example.test","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.record_consent_event('75a00000-0000-0000-0000-000000000101',null,'care_team_access','granted','Synthetic invitation acceptance','{"synthetic_only":true}',null,'75a00000-0000-0000-0000-000000000201',null)$$,'invited verified guardian records patient-scoped authority');
select lives_ok($$select public.accept_patient_invitation('75a00000-0000-0000-0000-000000000201')$$,'invited verified guardian accepts through the governed workflow');
select results_eq($$select source_invitation_id from public.guardian_relationships where patient_id='75a00000-0000-0000-0000-000000000101' and guardian_id=auth.uid()$$,array['75a00000-0000-0000-0000-000000000201'::uuid],'relationship preserves invitation provenance');
reset role;

set local "request.jwt.claim.sub"='75a00000-0000-0000-0000-000000000003';
set local "request.jwt.claims"='{"sub":"75a00000-0000-0000-0000-000000000003","email":"other-family75g@example.test","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.record_consent_event('75a00000-0000-0000-0000-000000000101',null,'care_team_access','granted','Synthetic invitation acceptance','{"synthetic_only":true}',null,'75a00000-0000-0000-0000-000000000202',null)$$,'second invited guardian records its own authority');
select lives_ok($$select public.accept_patient_invitation('75a00000-0000-0000-0000-000000000202')$$,'second invited guardian accepts independently');
reset role;

set local "request.jwt.claim.sub"='75a00000-0000-0000-0000-000000000002';
set local "request.jwt.claims"='{"sub":"75a00000-0000-0000-0000-000000000002","email":"family75g@example.test","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.record_consent_event('75a00000-0000-0000-0000-000000000101',null,'care_team_access','withdrawn','Guardian withdrew synthetic demonstrator access','{"synthetic_only":true}',null,null,(select id from public.consent_events where patient_id='75a00000-0000-0000-0000-000000000101' and subject_user_id=auth.uid() and purpose='care_team_access' order by occurred_at desc,created_at desc limit 1))$$,'invitation-linked guardian can withdraw care-team access');
reset role;

select results_eq($$select status::text from public.guardian_relationships where patient_id='75a00000-0000-0000-0000-000000000101' and guardian_id='75a00000-0000-0000-0000-000000000002'$$,array['revoked'::text],'withdrawal revokes only the withdrawing relationship');
select results_eq($$select status from public.patient_invitations where id='75a00000-0000-0000-0000-000000000201'$$,array['accepted'::text],'accepted invitation remains historical evidence');
select ok((select accepted_at is not null from public.patient_invitations where id='75a00000-0000-0000-0000-000000000201'),'accepted invitation retains its acceptance timestamp');
select results_eq($$select status::text from public.guardian_relationships where patient_id='75a00000-0000-0000-0000-000000000101' and guardian_id='75a00000-0000-0000-0000-000000000003'$$,array['active'::text],'unrelated guardian relationship remains active');

set local "request.jwt.claim.sub"='75a00000-0000-0000-0000-000000000002';
set local "request.jwt.claims"='{"sub":"75a00000-0000-0000-0000-000000000002","email":"family75g@example.test","role":"authenticated"}';
set local role authenticated;
select is_empty($$select id from public.patients where id='75a00000-0000-0000-0000-000000000101'$$,'withdrawn guardian cannot read the patient');
reset role;

set local "request.jwt.claim.sub"='75a00000-0000-0000-0000-000000000003';
set local "request.jwt.claims"='{"sub":"75a00000-0000-0000-0000-000000000003","email":"other-family75g@example.test","role":"authenticated"}';
set local role authenticated;
select results_eq($$select given_name from public.patients where id='75a00000-0000-0000-0000-000000000101'$$,array['Synthetic Withdrawal'::text],'unrelated active guardian retains patient access');
reset role;

select * from finish();
rollback;
