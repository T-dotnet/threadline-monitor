begin;
select plan(48);

select has_table('public','sleep_records','dedicated sleep records exist');
select has_table('public','sleep_observations','sleep observations exist');
select has_table('public','sleep_layer_activations','governed sleep layer activations exist');
select has_table('public','sleep_diary_entries','bounded sleep diary entries exist');
select has_table('public','check_in_budget_configurations','check-in budget configuration exists');
select has_table('public','check_in_bundles','planned check-in bundles exist');
select has_table('public','check_in_bundle_items','atomic check-in bundle items exist');
select has_table('public','child_participation_profiles','child participation settings exist');
select has_table('public','child_structured_contributions','distinct child contributions exist');
select has_table('public','care_mode_transitions','care-mode transition records exist');
select has_table('public','clinical_reference_configurations','governed physical references exist');
select has_table('public','instrument_catalogue','governed instrument catalogue remains available');

select has_function('public','record_sleep_observation','sleep observation RPC exists');
select has_function('public','activate_sleep_layer','sleep layer activation RPC exists');
select has_function('public','record_sleep_diary_entry','sleep diary RPC exists');
select has_function('public','configure_child_participation','child participation configuration RPC exists');
select has_function('public','record_child_structured_contribution','child contribution RPC exists');
select has_function('public','request_clinician_connection','family transition request RPC exists');
select has_function('public','confirm_care_mode_transition','clinician transition confirmation RPC exists');

select ok((select relrowsecurity from pg_class where oid='public.sleep_records'::regclass),'sleep records use RLS');
select ok((select relrowsecurity from pg_class where oid='public.sleep_observations'::regclass),'sleep observations use RLS');
select ok((select relrowsecurity from pg_class where oid='public.sleep_layer_activations'::regclass),'sleep layer activations use RLS');
select ok((select relrowsecurity from pg_class where oid='public.sleep_diary_entries'::regclass),'sleep diary entries use RLS');
select ok((select relrowsecurity from pg_class where oid='public.check_in_bundles'::regclass),'check-in bundles use RLS');
select ok((select relrowsecurity from pg_class where oid='public.child_participation_profiles'::regclass),'child participation profiles use RLS');
select ok((select relrowsecurity from pg_class where oid='public.child_structured_contributions'::regclass),'child contributions use RLS');
select ok((select relrowsecurity from pg_class where oid='public.care_mode_transitions'::regclass),'care-mode transitions use RLS');
select ok((select relrowsecurity from pg_class where oid='public.clinical_reference_configurations'::regclass),'clinical reference configurations use RLS');

select has_trigger('public','sleep_observations','sleep_observations_immutable','sleep observations are immutable');
select has_trigger('public','sleep_diary_entries','sleep_diary_entries_immutable','sleep diary entries are immutable');
select has_trigger('public','child_structured_contributions','child_structured_contributions_immutable','child contributions are immutable');
select has_trigger('public','tolerability_observations','tolerability_requires_canonical_sleep','new sleep entries cannot be duplicated in tolerability');
select has_function('private','review_snapshot','review snapshots include the governed Goal D2 domains');

select is((select count(*)::integer from public.instrument_catalogue where family_key in ('promis_sleep_disturbance','promis_sleep_impairment','cshq')),3,'three sleep instrument families have catalogue shells');
select is((select count(*)::integer from public.instrument_catalogue where family_key in ('promis_sleep_disturbance','promis_sleep_impairment','cshq') and availability='unavailable'),3,'sleep instrument shells are unavailable');
select is((select count(*)::integer from public.instrument_catalogue where family_key in ('promis_sleep_disturbance','promis_sleep_impairment','cshq') and clinical_status='not_reviewed'),3,'sleep instrument shells remain not clinically reviewed');
select is((select count(*)::integer from public.instrument_definitions where family_key='promis_sleep_disturbance'),0,'PROMIS sleep disturbance content is absent');
select is((select count(*)::integer from public.instrument_definitions where family_key='promis_sleep_impairment'),0,'PROMIS sleep impairment content is absent');
select is((select count(*)::integer from public.instrument_definitions where family_key='cshq'),0,'CSHQ content is absent');

select is((select version from public.measurement_profiles where profile_key='paediatric_adhd_demo' and is_active),3,'provisional monitoring profile version 3 is active');
select is((select jsonb_array_length(definition->'stages') from public.measurement_profiles where profile_key='paediatric_adhd_demo' and is_active),7,'monitoring profile has seven stages');
select ok((select provisional from public.measurement_profiles where profile_key='paediatric_adhd_demo' and is_active),'monitoring profile remains provisional');
select is((select count(*)::integer from public.report_templates where is_active and report_type in ('clinical_review','family_summary','discharge_summary','school_monitoring_summary','primary_care_update')),5,'all five approved report families have one active template');
select is((select title from public.report_templates where report_type='school_monitoring_summary' and is_active),'School Progress Summary','future school reports use the approved School Progress Summary title');
select is((select count(*)::integer from public.contextual_explanations where use_case_id in ('UC-16','UC-17','UC-18','UC-19') and review_status='in_review'),4,'four sleep explanations remain in review');
select is((select count(*)::integer from public.evidence_references where id in ('sung-2008-sleep','cortese-2013-sleep','kidwell-2015-sleep','forrest-2018-promis-sleep','aap-2017-bp-screening','rch-paediatric-heart-rate') and review_status='in_review'),6,'six Goal D2 evidence sources remain in review');
select is((select target_seconds from public.check_in_budget_configurations where audience='parent'),300,'parent target is five minutes');
select is((select ceiling_seconds from public.check_in_budget_configurations where audience='child'),300,'child ceiling is five minutes');

select * from finish();
rollback;
