begin;
select plan(35);

-- Fixed synthetic identities keep this test deterministic and make failures easy to reproduce.
set local session_replication_role=replica;
insert into auth.users(id,email,raw_user_meta_data,email_confirmed_at) values
  ('75000000-0000-0000-0000-000000000001','admin75d@example.test','{}',now()),
  ('75000000-0000-0000-0000-000000000002','clinician75d@example.test','{}',now()),
  ('75000000-0000-0000-0000-000000000003','clinician2-75d@example.test','{}',now()),
  ('75000000-0000-0000-0000-000000000004','suspended75d@example.test','{}',now()),
  ('75000000-0000-0000-0000-000000000011','family1-75d@example.test','{}',now()),
  ('75000000-0000-0000-0000-000000000012','family2-75d@example.test','{}',now()),
  ('75000000-0000-0000-0000-000000000013','family3-75d@example.test','{}',now()),
  ('75000000-0000-0000-0000-000000000014','nopolicy75d@example.test','{}',now());
insert into public.profiles(id,display_name,role,status,professional_title,registration_authority,registration_number) values
  ('75000000-0000-0000-0000-000000000001','Synthetic Administrator','admin','active','','',''),
  ('75000000-0000-0000-0000-000000000002','Synthetic Clinician One','clinician','approved','Psychiatrist','Synthetic authority','SYN-001'),
  ('75000000-0000-0000-0000-000000000003','Synthetic Clinician Two','clinician','approved','Psychiatrist','Synthetic authority','SYN-002'),
  ('75000000-0000-0000-0000-000000000004','Synthetic Suspended Clinician','clinician','suspended','Psychiatrist','Synthetic authority','SYN-003'),
  ('75000000-0000-0000-0000-000000000011','Synthetic Family One','family','active','','',''),
  ('75000000-0000-0000-0000-000000000012','Synthetic Family Two','family','active','','',''),
  ('75000000-0000-0000-0000-000000000013','Synthetic Family Three','family','active','','',''),
  ('75000000-0000-0000-0000-000000000014','Synthetic Family No Policy','family','active','','','');
set local session_replication_role=origin;

insert into public.policy_acceptances(policy_document_id,user_id,document_snapshot,demonstration_notice_acknowledged)
select document.id,actor.id,jsonb_build_object('test','phase75d'),true
from public.policy_documents document
cross join (values
  ('75000000-0000-0000-0000-000000000001'::uuid,'admin'),
  ('75000000-0000-0000-0000-000000000002'::uuid,'clinician'),
  ('75000000-0000-0000-0000-000000000003'::uuid,'clinician'),
  ('75000000-0000-0000-0000-000000000004'::uuid,'clinician'),
  ('75000000-0000-0000-0000-000000000011'::uuid,'family'),
  ('75000000-0000-0000-0000-000000000012'::uuid,'family'),
  ('75000000-0000-0000-0000-000000000013'::uuid,'family')
) actor(id,role)
where document.required_for_access and document.status in ('demonstration_draft','approved') and document.effective_from<=now()
  and ('all'=any(document.audience) or actor.role=any(document.audience));

insert into public.patients(id,given_name,birth_year,date_of_birth,growth_reference_sex,tracking_mode,created_by) values
  ('75000000-0000-0000-0000-000000000101','Synthetic One',2017,'2017-04-18','female','clinician_connected','75000000-0000-0000-0000-000000000002'),
  ('75000000-0000-0000-0000-000000000102','Synthetic Two',2016,'2016-02-01','male','clinician_connected','75000000-0000-0000-0000-000000000003');
insert into public.care_relationships(patient_id,clinician_id,care_role) values
  ('75000000-0000-0000-0000-000000000101','75000000-0000-0000-0000-000000000002','lead_clinician'),
  ('75000000-0000-0000-0000-000000000102','75000000-0000-0000-0000-000000000003','lead_clinician'),
  ('75000000-0000-0000-0000-000000000101','75000000-0000-0000-0000-000000000004','clinician');
insert into public.guardian_relationships(patient_id,guardian_id,authority) values
  ('75000000-0000-0000-0000-000000000101','75000000-0000-0000-0000-000000000011','guardian'),
  ('75000000-0000-0000-0000-000000000101','75000000-0000-0000-0000-000000000012','guardian');
insert into public.consent_events(patient_id,actor_id,subject_user_id,purpose,decision,authority_basis,scope) values
  ('75000000-0000-0000-0000-000000000101','75000000-0000-0000-0000-000000000011','75000000-0000-0000-0000-000000000011','questionnaire_sharing','granted','Synthetic behavioural test','{}'),
  ('75000000-0000-0000-0000-000000000101','75000000-0000-0000-0000-000000000011','75000000-0000-0000-0000-000000000011','data_export','granted','Synthetic behavioural test','{}');

insert into public.patient_invitations(id,patient_id,invited_email,invited_display_name,relationship_role,expires_at,created_by) values
  ('75000000-0000-0000-0000-000000000201','75000000-0000-0000-0000-000000000102','family2-75d@example.test','Synthetic Family Two','guardian',now()+interval '7 days','75000000-0000-0000-0000-000000000003'),
  ('75000000-0000-0000-0000-000000000202','75000000-0000-0000-0000-000000000102','family3-75d@example.test','Synthetic Family Three','guardian',now()+interval '7 days','75000000-0000-0000-0000-000000000003');

insert into public.review_instances(id,patient_id,reviewer_id,review_type,status,configuration_key,configuration_version,scheduled_on,started_at,preparation_snapshot)
values('75000000-0000-0000-0000-000000000501','75000000-0000-0000-0000-000000000102','75000000-0000-0000-0000-000000000003','ad_hoc','in_progress','paediatric_adhd_review',1,current_date,now(),'{}');
insert into public.care_plan_versions(id,patient_id,review_id,version,status,content,source_snapshot,created_by)
values('75000000-0000-0000-0000-000000000601','75000000-0000-0000-0000-000000000102','75000000-0000-0000-0000-000000000501',1,'draft','{}','{}','75000000-0000-0000-0000-000000000003');
insert into public.review_reports(id,review_id,patient_id,audience,version,status,title,content,source_snapshot,generation_provenance,created_by)
values('75000000-0000-0000-0000-000000000701','75000000-0000-0000-0000-000000000501','75000000-0000-0000-0000-000000000102','clinician',1,'draft','Synthetic assurance report','{"summary":"Synthetic assurance content"}','{}','{"method":"deterministic"}','75000000-0000-0000-0000-000000000003');

set local "request.jwt.claim.sub"='75000000-0000-0000-0000-000000000003';
set local "request.jwt.claims"='{"sub":"75000000-0000-0000-0000-000000000003","email":"clinician2-75d@example.test","role":"authenticated"}';
set local role authenticated;
select ok(not has_function_privilege('authenticated','public.approve_review_report(uuid,date)','EXECUTE'),'legacy artifact-free approval is not executable');
select throws_ok($$select public.approve_review_report_with_artifact('75000000-0000-0000-0000-000000000701',null,'bm90IGEgcGRm','phase75f-v1')$$,'P0001','valid PDF artifact required','approval rejects an invalid PDF artifact');
select is((select status::text from public.review_reports where id='75000000-0000-0000-0000-000000000701'),'draft','failed artifact validation rolls approval back atomically');
select lives_ok($$select public.approve_review_report_with_artifact('75000000-0000-0000-0000-000000000701',null,encode(convert_to(E'%PDF-1.4\n1 0 obj\n<<>>\nendobj\ntrailer\n<<>>\n%%EOF\n','UTF8'),'base64'),'phase75f-v1')$$,'valid PDF is bound in the approval transaction');
select results_eq($$select renderer_version from public.review_report_artifacts where report_id='75000000-0000-0000-0000-000000000701'$$,array['phase75f-v1'::text],'approved artifact retains the exact renderer version');
reset role;
select throws_ok($$update public.review_report_artifacts set renderer_version='tampered' where report_id='75000000-0000-0000-0000-000000000701'$$,'55000','governance history is immutable','approved PDF artifact is immutable');

set local "request.jwt.claim.sub"='75000000-0000-0000-0000-000000000004';
set local "request.jwt.claims"='{"sub":"75000000-0000-0000-0000-000000000004","email":"suspended75d@example.test","role":"authenticated"}';
set local role authenticated;
select throws_ok($$select public.update_own_profile('Changed','', 'Psychiatrist','Synthetic authority','SYN-003','')$$,'42501','active account access required','suspended clinician cannot update profile');
reset role;

set local "request.jwt.claim.sub"='75000000-0000-0000-0000-000000000014';
set local "request.jwt.claims"='{"sub":"75000000-0000-0000-0000-000000000014","email":"nopolicy75d@example.test","role":"authenticated"}';
set local role authenticated;
select throws_ok($$select public.create_family_synthetic_patient_with_authority('Blocked',9::smallint,'Synthetic authority')$$,'42501','active family access and current policy acceptance required','family child creation requires current policy acceptance');
reset role;

set local "request.jwt.claim.sub"='75000000-0000-0000-0000-000000000012';
set local "request.jwt.claims"='{"sub":"75000000-0000-0000-0000-000000000012","email":"family2-75d@example.test","role":"authenticated"}';
set local role authenticated;
select throws_ok($$select public.accept_patient_invitation('75000000-0000-0000-0000-000000000201')$$,'42501','patient-scoped care relationship authorisation is required','missing care-team consent fails closed');
select throws_ok($$select public.create_patient_data_export('75000000-0000-0000-0000-000000000101')$$,'42501','current requester structured export authorisation is required','one guardian grant cannot authorise another guardian export');
select is_empty($$select id from public.measurement_imports where patient_id='75000000-0000-0000-0000-000000000101' and respondent='teacher'$$,'family cannot read imported teacher measurements');
select is_empty($$select id from public.measurement_requests where patient_id='75000000-0000-0000-0000-000000000101' and respondent='teacher'$$,'family cannot read teacher request metadata');
select is_empty($$select id from public.timeline_events where patient_id='75000000-0000-0000-0000-000000000101' and visibility='clinician_only'$$,'family cannot read clinician-only teacher timeline entries');
reset role;

set local "request.jwt.claim.sub"='75000000-0000-0000-0000-000000000001';
set local "request.jwt.claims"='{"sub":"75000000-0000-0000-0000-000000000001","email":"admin75d@example.test","role":"authenticated"}';
set local role authenticated;
select throws_ok($$select public.record_consent_event('75000000-0000-0000-0000-000000000101','75000000-0000-0000-0000-000000000011','data_export','granted','Administrator attempt')$$,'42501','administrators cannot record consent for users','administrator cannot impersonate a consent actor');
select is_empty($$select id from public.patients$$,'administrator has no patient-record access');
reset role;

set local "request.jwt.claim.sub"='75000000-0000-0000-0000-000000000002';
set local "request.jwt.claims"='{"sub":"75000000-0000-0000-0000-000000000002","email":"clinician75d@example.test","role":"authenticated"}';
set local role authenticated;
select throws_ok($$select public.link_family_to_patient('75000000-0000-0000-0000-000000000101','family3-75d@example.test')$$,'42501','permission denied for function link_family_to_patient','legacy direct family-link RPC cannot be executed');
reset role;

set local "request.jwt.claim.sub"='75000000-0000-0000-0000-000000000013';
set local "request.jwt.claims"='{"sub":"75000000-0000-0000-0000-000000000013","email":"family3-75d@example.test","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.record_consent_event('75000000-0000-0000-0000-000000000102','75000000-0000-0000-0000-000000000013','care_team_access','granted','Synthetic patient-scoped invitation','{"synthetic_only":true}',null,'75000000-0000-0000-0000-000000000202',null)$$,'invited verified family can record its own patient-scoped consent');
select lives_ok($$select public.accept_patient_invitation('75000000-0000-0000-0000-000000000202')$$,'consented verified family can accept the scoped invitation');
select results_eq($$select source_invitation_id from public.guardian_relationships where patient_id='75000000-0000-0000-0000-000000000102' and guardian_id='75000000-0000-0000-0000-000000000013'$$,array['75000000-0000-0000-0000-000000000202'::uuid],'accepted guardian relationship retains invitation provenance');
reset role;

insert into public.measurement_imports(import_id,patient_id,source_system,source_record_id,source_version,schema_version,instrument_key,instrument_version,respondent,checksum,original_import,imported_by)
values('75000000-0000-0000-0000-000000000301','75000000-0000-0000-0000-000000000101','synthetic.phase75d','teacher-import','1','0.1','swan','phenx-px121502','teacher',repeat('a',64),'{"synthetic":true}','75000000-0000-0000-0000-000000000002');
insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label,visibility) values('75000000-0000-0000-0000-000000000101',now(),'Teacher measurement submitted','Teacher contribution retained separately','Scoped invitation','clinician_only');
insert into public.tolerability_observations(patient_id,symptom,severity,observed_on,informant,treatment_context,is_baseline,original_response,contributor_id,source_kind,source_record_key) values
  ('75000000-0000-0000-0000-000000000101','Teacher-only observation','mild',current_date,'teacher','Synthetic','false','{}','75000000-0000-0000-0000-000000000002','clinician_entry','teacher-only'),
  ('75000000-0000-0000-0000-000000000101','Parent observation','none',current_date,'parent','Synthetic','false','{}','75000000-0000-0000-0000-000000000002','clinician_entry','parent-visible');

set local "request.jwt.claim.sub"='75000000-0000-0000-0000-000000000011';
set local "request.jwt.claims"='{"sub":"75000000-0000-0000-0000-000000000011","email":"family1-75d@example.test","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.create_patient_data_export('75000000-0000-0000-0000-000000000101')$$,'requesting guardian with current export grant can export');
select is_empty($$select id from public.measurement_imports where respondent='teacher'$$,'family teacher-import denial remains effective after a teacher import exists');
select results_eq($$select symptom from public.tolerability_observations where patient_id='75000000-0000-0000-0000-000000000101' order by symptom$$,array['Parent observation'::text],'family receives parent but not raw teacher tolerability content');
reset role;

insert into public.measurement_requests(id,patient_id,instrument_key,instrument_version,display_name,respondent,status,due_date,instrument_definition_id,request_kind,issued_at,created_by)
select '75000000-0000-0000-0000-000000000401', '75000000-0000-0000-0000-000000000101','swan','phenx-px121502','SWAN Rating Scale','teacher','pending',current_date+7,id,'ad_hoc',now(),'75000000-0000-0000-0000-000000000002' from public.instrument_definitions where instrument_key='swan' and instrument_version='phenx-px121502';
create temporary table phase75d_values(key text primary key,value text);
grant select on phase75d_values to anon;
select set_config('request.jwt.claim.sub','75000000-0000-0000-0000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"75000000-0000-0000-0000-000000000002","email":"clinician75d@example.test","role":"authenticated"}',true);
insert into phase75d_values values('token1',public.create_collection_invitation('75000000-0000-0000-0000-000000000401',now()+interval '7 days','teacher.one@example.test','Synthetic Teacher'));
insert into phase75d_values select 'identity1',external_informant_id::text from public.collection_invitations where request_id='75000000-0000-0000-0000-000000000401';
insert into phase75d_values select 'notice_hash',content_hash from public.participation_notices where notice_key='teacher_participation' and status='active';
select set_config('request.jwt.claim.sub','',true);
select set_config('request.jwt.claims','{"role":"anon"}',true);
set local role anon;
select throws_ok($$select public.start_invited_measurement_session((select value from phase75d_values where key='token1'),'{"participationNoticeAcknowledged":true,"completionMode":"independent","responsesEnteredBy":"respondent","wordingUnchanged":true}')$$,'42501','current teacher participation notice acknowledgement is required','missing teacher notice version fails closed');
select lives_ok($$select public.start_invited_measurement_session((select value from phase75d_values where key='token1'),jsonb_build_object('participationNoticeAcknowledged',true,'participationNoticeVersion',1,'participationNoticeHash',(select value from phase75d_values where key='notice_hash'),'patientScoped',true,'completionMode','independent','responsesEnteredBy','respondent','wordingUnchanged',true))$$,'current versioned teacher notice permits the scoped session');
reset role;
select results_eq($$select external_informant_id::text from public.measurement_sessions where request_id='75000000-0000-0000-0000-000000000401'$$,$$select value from phase75d_values where key='identity1'$$,'teacher session retains persistent scoped identity');

update public.measurement_requests set status='completed',completed_at=now() where id='75000000-0000-0000-0000-000000000401';
insert into public.measurement_requests(id,patient_id,instrument_key,instrument_version,display_name,respondent,status,due_date,instrument_definition_id,request_kind,issued_at,created_by)
select '75000000-0000-0000-0000-000000000402','75000000-0000-0000-0000-000000000101','swan','phenx-px121502','SWAN Rating Scale','teacher','pending',current_date+7,id,'ad_hoc',now(),'75000000-0000-0000-0000-000000000002' from public.instrument_definitions where instrument_key='swan' and instrument_version='phenx-px121502';
select set_config('request.jwt.claim.sub','75000000-0000-0000-0000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"75000000-0000-0000-0000-000000000002","email":"clinician75d@example.test","role":"authenticated"}',true);
insert into phase75d_values values('token2',public.create_collection_invitation('75000000-0000-0000-0000-000000000402',now()+interval '7 days','TEACHER.ONE@example.test','Updated Teacher Label'));
insert into phase75d_values select 'identity2',external_informant_id::text from public.collection_invitations where request_id='75000000-0000-0000-0000-000000000402';
select is((select value from phase75d_values where key='identity2'),(select value from phase75d_values where key='identity1'),'same normalised teacher identity forms one longitudinal series');
update public.collection_invitations set revoked_at=now() where request_id='75000000-0000-0000-0000-000000000402';
select set_config('request.jwt.claim.sub','',true);
select set_config('request.jwt.claims','{"role":"anon"}',true);
set local role anon;
select throws_ok($$select public.start_invited_measurement_session((select value from phase75d_values where key='token2'),'{"participationNoticeAcknowledged":true,"participationNoticeVersion":"teacher-participation-v1"}')$$,'42501','invitation is invalid or unavailable','revoked teacher link cannot start a session');
reset role;

update public.measurement_requests set status='cancelled',cancelled_at=now() where id='75000000-0000-0000-0000-000000000402';
insert into public.measurement_requests(id,patient_id,instrument_key,instrument_version,display_name,respondent,status,due_date,instrument_definition_id,request_kind,issued_at,created_by)
select '75000000-0000-0000-0000-000000000403','75000000-0000-0000-0000-000000000101','swan','phenx-px121502','SWAN Rating Scale','teacher','pending',current_date+7,id,'ad_hoc',now(),'75000000-0000-0000-0000-000000000002' from public.instrument_definitions where instrument_key='swan' and instrument_version='phenx-px121502';
select set_config('request.jwt.claim.sub','75000000-0000-0000-0000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"75000000-0000-0000-0000-000000000002","email":"clinician75d@example.test","role":"authenticated"}',true);
insert into phase75d_values values('token3',public.create_collection_invitation('75000000-0000-0000-0000-000000000403',now()+interval '7 days','teacher.two@example.test','Updated Teacher Label'));
insert into phase75d_values select 'identity3',external_informant_id::text from public.collection_invitations where request_id='75000000-0000-0000-0000-000000000403';
select isnt((select value from phase75d_values where key='identity3'),(select value from phase75d_values where key='identity1'),'different teacher with the same label remains a separate series');
update public.collection_invitations set created_at=now()-interval '2 hours',expires_at=now()-interval '1 hour' where request_id='75000000-0000-0000-0000-000000000403';
select set_config('request.jwt.claim.sub','',true);
select set_config('request.jwt.claims','{"role":"anon"}',true);
set local role anon;
select throws_ok($$select public.start_invited_measurement_session((select value from phase75d_values where key='token3'),'{"participationNoticeAcknowledged":true,"participationNoticeVersion":"teacher-participation-v1"}')$$,'42501','invitation is invalid or unavailable','expired teacher link cannot start a session');
reset role;

select ok(not has_table_privilege('authenticated','public.patients','INSERT') and not has_table_privilege('authenticated','public.patients','UPDATE') and not has_table_privilege('authenticated','public.patients','DELETE'),'authenticated has no direct patient-table write privileges');
select is((select count(*) from pg_tables where schemaname='public' and (has_table_privilege('authenticated',format('%I.%I',schemaname,tablename),'INSERT') or has_table_privilege('authenticated',format('%I.%I',schemaname,tablename),'UPDATE') or has_table_privilege('authenticated',format('%I.%I',schemaname,tablename),'DELETE'))),0::bigint,'authenticated has no direct write privilege on any public table');
select is((select count(*) from pg_tables where schemaname='public' and (has_table_privilege('anon',format('%I.%I',schemaname,tablename),'INSERT') or has_table_privilege('anon',format('%I.%I',schemaname,tablename),'UPDATE') or has_table_privilege('anon',format('%I.%I',schemaname,tablename),'DELETE'))),0::bigint,'anonymous has no direct write privilege on any public table');
select ok(not has_function_privilege('anon','public.correct_duplicate_measurement_result(uuid,uuid,text)','EXECUTE'),'anonymous role cannot execute clinical correction functions');
select ok(has_function_privilege('anon','public.start_invited_measurement_session(text,jsonb)','EXECUTE'),'anonymous role retains only the scoped invitation entry point required for collection');
select results_eq($$select p.proname from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and has_function_privilege('anon',p.oid,'execute') order by p.proname$$,array['application_health_check'::name,'get_collection_invitation'::name,'save_invited_measurement_response'::name,'save_invited_teacher_school_supports'::name,'start_invited_measurement_session'::name,'submit_invited_measurement_session'::name],'anonymous execution is limited to the public health probe and five scoped invitation functions');

select * from finish();
rollback;
