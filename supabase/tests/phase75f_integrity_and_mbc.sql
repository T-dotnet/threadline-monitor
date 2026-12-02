begin;
select plan(36);

set local session_replication_role=replica;
insert into auth.users(id,email,raw_user_meta_data,email_confirmed_at) values
  ('75f00000-0000-0000-0000-000000000001','admin75f@example.test','{}',now()),
  ('75f00000-0000-0000-0000-000000000002','clinician75f@example.test','{}',now()),
  ('75f00000-0000-0000-0000-000000000003','family75f@example.test','{}',now()),
  ('75f00000-0000-0000-0000-000000000004','other75f@example.test','{}',now()),
  ('75f00000-0000-0000-0000-000000000005','suspended75f@example.test','{}',now());
insert into public.profiles(id,display_name,role,status) values
  ('75f00000-0000-0000-0000-000000000001','Synthetic Administrator','admin','active'),
  ('75f00000-0000-0000-0000-000000000002','Synthetic Clinician','clinician','approved'),
  ('75f00000-0000-0000-0000-000000000003','Synthetic Family','family','active'),
  ('75f00000-0000-0000-0000-000000000004','Unrelated Synthetic Family','family','active'),
  ('75f00000-0000-0000-0000-000000000005','Suspended Synthetic Family','family','suspended');
set local session_replication_role=origin;

insert into public.policy_acceptances(policy_document_id,user_id,document_snapshot,demonstration_notice_acknowledged)
select document.id,actor.id,'{"test":"phase75f"}',true
from public.policy_documents document
cross join (values
  ('75f00000-0000-0000-0000-000000000001'::uuid,'admin'),
  ('75f00000-0000-0000-0000-000000000002'::uuid,'clinician'),
  ('75f00000-0000-0000-0000-000000000003'::uuid,'family'),
  ('75f00000-0000-0000-0000-000000000004'::uuid,'family')
) actor(id,role)
where document.required_for_access and document.status in ('demonstration_draft','approved') and document.effective_from<=now()
  and ('all'=any(document.audience) or actor.role=any(document.audience));

insert into public.patients(id,given_name,birth_year,date_of_birth,growth_reference_sex,tracking_mode,created_by)
values('75f00000-0000-0000-0000-000000000101','Priya Synthetic',2016,'2016-04-12','female','clinician_connected','75f00000-0000-0000-0000-000000000002');
insert into public.care_relationships(patient_id,clinician_id,care_role)
values('75f00000-0000-0000-0000-000000000101','75f00000-0000-0000-0000-000000000002','lead_clinician');
insert into public.guardian_relationships(id,patient_id,guardian_id,authority)
values
  ('75f00000-0000-0000-0000-000000000201','75f00000-0000-0000-0000-000000000101','75f00000-0000-0000-0000-000000000003','guardian'),
  ('75f00000-0000-0000-0000-000000000202','75f00000-0000-0000-0000-000000000101','75f00000-0000-0000-0000-000000000005','guardian');
insert into public.consent_events(id,patient_id,actor_id,subject_user_id,purpose,decision,authority_basis,scope)
values
  ('75f00000-0000-0000-0000-000000000211','75f00000-0000-0000-0000-000000000101','75f00000-0000-0000-0000-000000000003','75f00000-0000-0000-0000-000000000003','care_team_access','granted','Synthetic invited relationship','{}'),
  ('75f00000-0000-0000-0000-000000000212','75f00000-0000-0000-0000-000000000101','75f00000-0000-0000-0000-000000000003','75f00000-0000-0000-0000-000000000003','questionnaire_sharing','granted','Synthetic sharing decision','{}');

insert into public.review_instances(id,patient_id,reviewer_id,review_type,status,configuration_key,configuration_version,scheduled_on,started_at,preparation_snapshot)
values('75f00000-0000-0000-0000-000000000301','75f00000-0000-0000-0000-000000000101','75f00000-0000-0000-0000-000000000002','continuing_care','in_progress','paediatric_adhd_review',1,current_date,now(),'{}');
insert into public.care_plan_versions(id,patient_id,review_id,version,status,content,source_snapshot,created_by)
values('75f00000-0000-0000-0000-000000000311','75f00000-0000-0000-0000-000000000101','75f00000-0000-0000-0000-000000000301',1,'draft','{}','{}','75f00000-0000-0000-0000-000000000002');
insert into public.review_reports(id,review_id,patient_id,audience,version,status,title,content,source_snapshot,generation_provenance,created_by) values
  ('75f00000-0000-0000-0000-000000000321','75f00000-0000-0000-0000-000000000301','75f00000-0000-0000-0000-000000000101','clinician',1,'draft','Clinical report','{"summary":"Synthetic clinical report"}','{}','{"method":"test"}','75f00000-0000-0000-0000-000000000002'),
  ('75f00000-0000-0000-0000-000000000322','75f00000-0000-0000-0000-000000000301','75f00000-0000-0000-0000-000000000101','family',1,'draft','Family summary','{"summary":"Synthetic family summary"}','{}','{"method":"test"}','75f00000-0000-0000-0000-000000000002');

set local "request.jwt.claim.sub"='75f00000-0000-0000-0000-000000000002';
set local "request.jwt.claims"='{"sub":"75f00000-0000-0000-0000-000000000002","email":"clinician75f@example.test","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.approve_review_report_with_artifact('75f00000-0000-0000-0000-000000000321',null,encode(convert_to(E'%PDF-1.4\n1 0 obj\n<<>>\nendobj\ntrailer\n<<>>\n%%EOF\n','UTF8'),'base64'),'phase75f-v1')$$,'clinician report approval binds an immutable artifact');
select lives_ok($$select public.approve_review_report_with_artifact('75f00000-0000-0000-0000-000000000322',null,encode(convert_to(E'%PDF-1.4\n1 0 obj\n<<>>\nendobj\ntrailer\n<<>>\n%%EOF\n','UTF8'),'base64'),'phase75f-v1')$$,'family report approval binds an immutable artifact');
select is((select (public.get_approved_report_artifact('75f00000-0000-0000-0000-000000000321')->>'available')::boolean),true,'legitimate clinician can download the clinician artifact');
select lives_ok($$select public.share_family_review_report('75f00000-0000-0000-0000-000000000322',false)$$,'lead clinician can explicitly share the family artifact');
select is((select count(*) from public.report_recipient_authorisations where report_id='75f00000-0000-0000-0000-000000000322'),2::bigint,'sharing creates individual recipient authorisations for both active guardian relationships');
reset role;

set local "request.jwt.claim.sub"='75f00000-0000-0000-0000-000000000003';
set local "request.jwt.claims"='{"sub":"75f00000-0000-0000-0000-000000000003","email":"family75f@example.test","role":"authenticated"}';
set local role authenticated;
select is_empty($$select id from public.review_reports where id='75f00000-0000-0000-0000-000000000321'$$,'guardian cannot read clinician report metadata');
select is_empty($$select report_id from public.review_report_artifacts where report_id='75f00000-0000-0000-0000-000000000321'$$,'guardian cannot directly select clinician artifact metadata');
select throws_ok($$select public.get_approved_report_artifact('75f00000-0000-0000-0000-000000000321')$$,'42501','approved report access required','guardian cannot call artifact RPC for clinician report');
select results_eq($$select id from public.review_reports where id='75f00000-0000-0000-0000-000000000322'$$,array['75f00000-0000-0000-0000-000000000322'::uuid],'individually authorised guardian can read shared family metadata');
select is((select (public.get_approved_report_artifact('75f00000-0000-0000-0000-000000000322')->>'available')::boolean),true,'individually authorised guardian can download shared family artifact');
reset role;

set local "request.jwt.claim.sub"='75f00000-0000-0000-0000-000000000004';
set local "request.jwt.claims"='{"sub":"75f00000-0000-0000-0000-000000000004","email":"other75f@example.test","role":"authenticated"}';
set local role authenticated;
select throws_ok($$select public.get_approved_report_artifact('75f00000-0000-0000-0000-000000000322')$$,'42501','approved report access required','unrelated family account cannot retrieve shared family artifact');
reset role;

set local "request.jwt.claim.sub"='75f00000-0000-0000-0000-000000000005';
set local "request.jwt.claims"='{"sub":"75f00000-0000-0000-0000-000000000005","email":"suspended75f@example.test","role":"authenticated"}';
set local role authenticated;
select throws_ok($$select public.get_approved_report_artifact('75f00000-0000-0000-0000-000000000322')$$,'42501','approved report access required','suspended family account cannot retrieve a shared family artifact');
reset role;

set local "request.jwt.claim.sub"='75f00000-0000-0000-0000-000000000003';
set local "request.jwt.claims"='{"sub":"75f00000-0000-0000-0000-000000000003","email":"family75f@example.test","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.record_consent_event('75f00000-0000-0000-0000-000000000101','75f00000-0000-0000-0000-000000000003','care_team_access','withdrawn','Synthetic withdrawal','{}',null,null,'75f00000-0000-0000-0000-000000000211')$$,'family can withdraw the invited care-team relationship');
select is_empty($$select id from public.patients where id='75f00000-0000-0000-0000-000000000101'$$,'care-team withdrawal removes future patient access');
select throws_ok($$select public.get_approved_report_artifact('75f00000-0000-0000-0000-000000000322')$$,'42501','approved report access required','care-team withdrawal removes future report artifact access');
reset role;
select is((select status::text from public.guardian_relationships where id='75f00000-0000-0000-0000-000000000201'),'revoked','care-team withdrawal revokes the relationship');
select ok((select revoked_at is not null from public.report_recipient_authorisations where report_id='75f00000-0000-0000-0000-000000000322' and recipient_user_id='75f00000-0000-0000-0000-000000000003'),'care-team withdrawal revokes individual report authorisation');

-- A second family report remains withheld to reproduce the original unshared download failure.
insert into public.review_reports(id,review_id,patient_id,audience,version,status,title,content,source_snapshot,generation_provenance,created_by)
values('75f00000-0000-0000-0000-000000000323','75f00000-0000-0000-0000-000000000301','75f00000-0000-0000-0000-000000000101','family',2,'draft','Unshared summary','{}','{}','{}','75f00000-0000-0000-0000-000000000002');
set local "request.jwt.claim.sub"='75f00000-0000-0000-0000-000000000002';
set local "request.jwt.claims"='{"sub":"75f00000-0000-0000-0000-000000000002","email":"clinician75f@example.test","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.approve_review_report_with_artifact('75f00000-0000-0000-0000-000000000323',null,encode(convert_to(E'%PDF-1.4\n1 0 obj\n<<>>\nendobj\ntrailer\n<<>>\n%%EOF\n','UTF8'),'base64'),'phase75f-v1')$$,'unshared family report can be approved for the negative test');
reset role;
insert into public.guardian_relationships(id,patient_id,guardian_id,authority) values('75f00000-0000-0000-0000-000000000203','75f00000-0000-0000-0000-000000000101','75f00000-0000-0000-0000-000000000004','guardian');
insert into public.consent_events(patient_id,actor_id,subject_user_id,purpose,decision,authority_basis,scope)
values('75f00000-0000-0000-0000-000000000101','75f00000-0000-0000-0000-000000000004','75f00000-0000-0000-0000-000000000004','questionnaire_sharing','granted','Synthetic sharing decision','{}');
set local "request.jwt.claim.sub"='75f00000-0000-0000-0000-000000000004';
set local "request.jwt.claims"='{"sub":"75f00000-0000-0000-0000-000000000004","email":"other75f@example.test","role":"authenticated"}';
set local role authenticated;
select is_empty($$select id from public.review_reports where id='75f00000-0000-0000-0000-000000000323'$$,'guardian cannot read unshared family report metadata');
select throws_ok($$select public.get_approved_report_artifact('75f00000-0000-0000-0000-000000000323')$$,'42501','approved report access required','guardian cannot retrieve unshared family artifact');
reset role;

-- Exact teacher notice, acceptance evidence and new timeline restriction.
insert into public.measurement_requests(id,patient_id,instrument_key,instrument_version,display_name,respondent,status,due_date,instrument_definition_id,request_kind,issued_at,created_by)
select '75f00000-0000-0000-0000-000000000401','75f00000-0000-0000-0000-000000000101','swan','phenx-px121502','SWAN Rating Scale','teacher','pending',current_date+7,id,'ad_hoc',now(),'75f00000-0000-0000-0000-000000000002' from public.instrument_definitions where instrument_key='swan' and instrument_version='phenx-px121502';
create temporary table phase75f_values(key text primary key,value text);
grant select on phase75f_values to anon;
select set_config('request.jwt.claim.sub','75f00000-0000-0000-0000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"75f00000-0000-0000-0000-000000000002","email":"clinician75f@example.test","role":"authenticated"}',true);
insert into phase75f_values values('token',public.create_collection_invitation('75f00000-0000-0000-0000-000000000401',now()+interval '7 days','teacher75f@example.test','Synthetic Teacher'));
insert into phase75f_values select 'notice_content',content from public.participation_notices where notice_key='teacher_participation' and status='active';
insert into phase75f_values select 'notice_hash',content_hash from public.participation_notices where notice_key='teacher_participation' and status='active';
select set_config('request.jwt.claim.sub','',true);
select set_config('request.jwt.claims','{"role":"anon"}',true);
set local role anon;
select is((public.get_collection_invitation((select value from phase75f_values where key='token'))#>>'{participationNotice,content}'),(select value from phase75f_values where key='notice_content'),'teacher sees the exact authoritative notice content');
select is((public.get_collection_invitation((select value from phase75f_values where key='token'))#>>'{participationNotice,contentHash}'),(select value from phase75f_values where key='notice_hash'),'teacher invitation returns the authoritative notice hash');
select throws_ok($$select public.start_invited_measurement_session((select value from phase75f_values where key='token'),jsonb_build_object('participationNoticeAcknowledged',true,'participationNoticeVersion',1,'participationNoticeHash',repeat('0',64),'completionMode','independent','responsesEnteredBy','respondent','wordingUnchanged',true))$$,'42501','current teacher participation notice acknowledgement is required','incorrect displayed notice hash fails closed');
select lives_ok($$select public.start_invited_measurement_session((select value from phase75f_values where key='token'),jsonb_build_object('participationNoticeAcknowledged',true,'participationNoticeVersion',1,'participationNoticeHash',(select value from phase75f_values where key='notice_hash'),'patientScoped',true,'completionMode','independent','responsesEnteredBy','respondent','wordingUnchanged',true))$$,'exact notice version and hash start the teacher session');
reset role;
select is((select notice_content_hash from public.teacher_participation_acceptances where invitation_id=(select id from public.collection_invitations where request_id='75f00000-0000-0000-0000-000000000401')),(select value from phase75f_values where key='notice_hash'),'acceptance retains the exact displayed content hash');

insert into public.measurement_responses(session_id,item_key,state,raw_value)
select session.id,item->>'key','answered',to_jsonb(0)
from public.measurement_sessions session cross join lateral jsonb_array_elements(session.definition_snapshot->'items') item
where session.request_id='75f00000-0000-0000-0000-000000000401';
select set_config('request.jwt.claim.sub','',true);
select set_config('request.jwt.claims','{"role":"anon"}',true);
set local role anon;
select lives_ok($$select public.submit_invited_measurement_session((select value from phase75f_values where key='token'),current_date)$$,'new teacher submission completes through the governed path');
reset role;
select results_eq($$select visibility from public.timeline_events where source_context->>'sessionId'=(select id::text from public.measurement_sessions where request_id='75f00000-0000-0000-0000-000000000401')$$,array['clinician_only'::text],'new teacher timeline event is clinician-only');
set local "request.jwt.claim.sub"='75f00000-0000-0000-0000-000000000004';
set local "request.jwt.claims"='{"sub":"75f00000-0000-0000-0000-000000000004","email":"other75f@example.test","role":"authenticated"}';
set local role authenticated;
select is_empty($$select id from public.timeline_events where source_context->>'sessionId' is not null$$,'active guardian cannot read newly submitted teacher timeline metadata');
reset role;

-- Bounded MBC and document workflows are persisted, immutable and access controlled.
set local "request.jwt.claim.sub"='75f00000-0000-0000-0000-000000000002';
set local "request.jwt.claims"='{"sub":"75f00000-0000-0000-0000-000000000002","email":"clinician75f@example.test","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.record_medication_event('75f00000-0000-0000-0000-000000000101','stopped','Synthetic medication','tablet',null,'','','','Clinician-directed cessation',current_date)$$,'clinician can record treatment cessation with date, source and reason');
select lives_ok($$select public.record_care_activity('75f00000-0000-0000-0000-000000000101','psychoeducation','Synthetic psychoeducation','completed',current_date,null,'clinician','Completion reported during review')$$,'clinician can persist a structured care activity');
select lives_ok($$select public.configure_physical_monitoring_requirement('75f00000-0000-0000-0000-000000000101','blood_pressure','scheduled',current_date+30,'Clinician-configured synthetic schedule')$$,'clinician can configure a physical monitoring requirement');
select lives_ok($$select public.preserve_synthetic_patient_document('75f00000-0000-0000-0000-000000000101','Synthetic source','source_evidence','text/plain','source.txt',encode(convert_to('synthetic original','UTF8'),'base64'),current_date,'{"source":"test"}')$$,'clinician can preserve a bounded synthetic original document');
select throws_ok($$select public.preserve_synthetic_patient_document('75f00000-0000-0000-0000-000000000101','Duplicate','source_evidence','text/plain','duplicate.txt',encode(convert_to('synthetic original','UTF8'),'base64'),current_date,'{}')$$,'P0001','duplicate document content','document checksum prevents duplicate preservation');
select is((select event_type from public.medication_events where patient_id='75f00000-0000-0000-0000-000000000101' order by created_at desc limit 1),'stopped','cessation remains represented as a factual historical event');
reset role;

set local "request.jwt.claim.sub"='75f00000-0000-0000-0000-000000000004';
set local "request.jwt.claims"='{"sub":"75f00000-0000-0000-0000-000000000004","email":"other75f@example.test","role":"authenticated"}';
set local role authenticated;
select is_empty($$select id from public.patient_documents$$,'family account cannot directly read preserved clinical documents');
select throws_ok($$select public.get_synthetic_patient_document((select id from public.patient_documents limit 1))$$,'42501','document access denied','family account cannot download a preserved clinical document');
reset role;

select * from finish();
rollback;
