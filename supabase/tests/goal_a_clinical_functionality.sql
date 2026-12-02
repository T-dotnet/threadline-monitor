begin;
select plan(17);

set local session_replication_role=replica;
insert into auth.users(id,email,raw_user_meta_data,email_confirmed_at) values
  ('a0000000-0000-4000-8000-000000000001','goal-a-clinician@example.test','{}',now()),
  ('a0000000-0000-4000-8000-000000000002','goal-a-family@example.test','{}',now());
insert into public.profiles(id,display_name,role,status) values
  ('a0000000-0000-4000-8000-000000000001','Goal A Clinician','clinician','approved'),
  ('a0000000-0000-4000-8000-000000000002','Goal A Family','family','active');
set local session_replication_role=origin;
insert into public.policy_acceptances(policy_document_id,user_id,document_snapshot,demonstration_notice_acknowledged)
select document.id,actor.id,jsonb_build_object('test','goal-a'),true
from public.policy_documents document
cross join (values
  ('a0000000-0000-4000-8000-000000000001'::uuid,'clinician'),
  ('a0000000-0000-4000-8000-000000000002'::uuid,'family')
) actor(id,role)
where document.required_for_access and document.status in ('demonstration_draft','approved') and document.effective_from<=now()
  and ('all'=any(document.audience) or actor.role=any(document.audience));
insert into public.patients(id,given_name,birth_year,date_of_birth,growth_reference_sex,tracking_mode,created_by)
values('a0000000-0000-4000-8000-000000000101','Goal A Patient',2017,'2017-01-01','female','clinician_connected','a0000000-0000-4000-8000-000000000001');
insert into public.care_relationships(patient_id,clinician_id,care_role)
values('a0000000-0000-4000-8000-000000000101','a0000000-0000-4000-8000-000000000001','lead_clinician');
insert into public.guardian_relationships(patient_id,guardian_id,authority)
values('a0000000-0000-4000-8000-000000000101','a0000000-0000-4000-8000-000000000002','guardian');

set local "request.jwt.claim.sub"='a0000000-0000-4000-8000-000000000001';
set local "request.jwt.claims"='{"sub":"a0000000-0000-4000-8000-000000000001","role":"authenticated"}';
set local role authenticated;
select lives_ok($$select public.record_clinical_information('a0000000-0000-4000-8000-000000000101','diagnosis_history','confirmed','Existing diagnosis confirmed','Source record reviewed',current_date,'','{"interpretation":"none"}')$$,'approved clinician records confirmed diagnosis history without diagnosing');
select lives_ok($$select public.record_clinical_information('a0000000-0000-4000-8000-000000000101','impairment_setting','reported','School functioning','Factual reported information',current_date,'school','{}')$$,'approved clinician records impairment for a named setting');
select lives_ok($$select public.record_clinical_information('a0000000-0000-4000-8000-000000000101','medication_consent','confirmed','External medication consent confirmed','Confirmation only, not prescribing consent',current_date,'','{"externalConsentRecordOnly":true,"interpretation":"none"}')$$,'approved clinician records external medication consent confirmation without replacing prescribing consent');
select is((select count(*) from public.clinical_information_records where patient_id='a0000000-0000-4000-8000-000000000101'),3::bigint,'clinical information records persist');
select is((select count(*) from public.audit_events where patient_id='a0000000-0000-4000-8000-000000000101' and action='clinical_information_recorded'),3::bigint,'clinical information writes are audited');
select ok((select structured_data->>'externalConsentRecordOnly'='true' and structured_data->>'interpretation'='none' from public.clinical_information_records where record_type='medication_consent'),'medication consent record remains an external confirmation without interpretation');
select throws_ok($$select public.record_clinical_information('a0000000-0000-4000-8000-000000000101','impairment_setting','reported','Missing setting','',current_date,'','{}')$$,'P0001','impairment setting is required','impairment recording requires an explicit setting');
select lives_ok($$select public.record_tolerability_observation_v2('a0000000-0000-4000-8000-000000000101','mood','Reported mood observation','answered','mild','moderate',current_date,'parent','During current treatment',true,'Reported by parent')$$,'structured answered tolerability observation persists');
select lives_ok($$select public.record_tolerability_observation_v2('a0000000-0000-4000-8000-000000000101','appetite','Appetite response unavailable','not_collected','marked','not_known',current_date,'parent','',false,'')$$,'explicit missing tolerability response persists');
select results_eq($$select response_state||':'||severity from public.tolerability_observations where observation_key='appetite'$$,array['not_collected:not_known'::text],'missing tolerability is not converted to severity or zero');
reset role;

set local "request.jwt.claim.sub"='a0000000-0000-4000-8000-000000000002';
set local "request.jwt.claims"='{"sub":"a0000000-0000-4000-8000-000000000002","role":"authenticated"}';
set local role authenticated;
select throws_ok($$select public.record_clinical_information('a0000000-0000-4000-8000-000000000101','diagnosis_history','reported','Family attempt','',current_date,'','{}')$$,'42501','approved clinician access required','family cannot write clinician-confirmed information');
select is_empty($$select id from public.clinical_information_records where patient_id='a0000000-0000-4000-8000-000000000101'$$,'family cannot read clinician-only information records');
select throws_ok($$select public.get_growth_patient_context('a0000000-0000-4000-8000-000000000001','a0000000-0000-4000-8000-000000000101')$$,'42501','permission denied for function get_growth_patient_context','browser-authenticated roles cannot call the growth service functions');
reset role;

set local role service_role;
create temporary table goal_a_growth_context on commit drop as
select * from public.get_growth_patient_context('a0000000-0000-4000-8000-000000000001','a0000000-0000-4000-8000-000000000101');
select public.record_physical_health_server(
  'a0000000-0000-4000-8000-000000000001'::uuid,'a0000000-0000-4000-8000-000000000101'::uuid,current_date,
  130::numeric,30::numeric,null::smallint,null::smallint,80::smallint,'Synthetic reference test',
  jsonb_build_object('status','server_calculated','authority','cloudflare_worker','configurationKey','cdc-child-growth-provisional','configurationVersion','2026-11-27','configurationLifecycleStatus','provisional_evaluation','ageMonths',round(((current_date-'2017-01-01'::date)::numeric/30.4375),3),
    'height',jsonb_build_object('z',0.1,'percentile',53.98,'referenceChecksum','45130d2a9d7c50c54a47e7ba626b66c61d4554bc2d901198cedd9419a53f7251'),
    'weight',jsonb_build_object('z',-0.2,'percentile',42.07,'referenceChecksum','3406c9d125bcb69c062a9e84eb8c0209bfe9346542bdc1d308643750dcc241b7'),
    'bmi',jsonb_build_object('value',17.75,'z',0.2,'percentile',57.93,'referenceChecksum','7f416a213157a5209bb6cbfd1b19292510248f3f31fe43c9ff63f6d8e39f7890'))
);
reset role;
select is((select growth_reference_sex from goal_a_growth_context),'female'::text,'service-only context returns eligible reference inputs after actor access validation');
select is((select count(*) from public.physical_health_measurements where patient_id='a0000000-0000-4000-8000-000000000101'),1::bigint,'service-only persistence accepts pinned checksums and reproducible derived values');
select results_eq($$select height_percentile::text||':'||weight_percentile::text||':'||bmi_percentile::text from public.physical_health_measurements where patient_id='a0000000-0000-4000-8000-000000000101'$$,array['53.98:42.07:57.93'::text],'server-controlled centiles persist with raw measurements');
select ok((select calculation_provenance->>'serverControlled'='true' and growth_reference->>'status'='verified' and growth_reference->>'clinicalApproval'='provisional_not_approved' from public.physical_health_measurements where patient_id='a0000000-0000-4000-8000-000000000101'),'growth provenance distinguishes verified calculation from provisional clinical approval');

select * from finish();
rollback;
