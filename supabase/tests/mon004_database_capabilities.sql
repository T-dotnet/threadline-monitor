begin;
select plan(20);

select has_function('public','confirm_measurement_plan',array['uuid','text','jsonb','date','text']);
select has_function('public','mark_care_communication_read',array['uuid']);
select has_function('public','transition_personalised_goal_status',array['uuid','text','text']);
select has_table('public','care_message_read_receipts','per-user communication read state is persistent');
select has_table('public','personalised_goal_status_events','goal lifecycle history is persistent');
select has_index('public','care_message_read_receipts','care_message_read_receipts_user_idx','read receipt lookup index exists');
select has_index('public','personalised_goal_status_events','personalised_goal_status_events_patient_idx','goal history lookup index exists');

select table_privs_are('public','care_message_read_receipts','authenticated',array['SELECT']);
select table_privs_are('public','personalised_goal_status_events','authenticated',array['SELECT']);
select function_privs_are('public','confirm_measurement_plan',array['uuid','text','jsonb','date','text'],'authenticated',array['EXECUTE']);
select function_privs_are('public','mark_care_communication_read',array['uuid'],'authenticated',array['EXECUTE']);
select function_privs_are('public','transition_personalised_goal_status',array['uuid','text','text'],'authenticated',array['EXECUTE']);

select function_privs_are('public','confirm_measurement_plan',array['uuid','text','jsonb','date','text'],'anon',array[]::text[]);
select function_privs_are('public','mark_care_communication_read',array['uuid'],'anon',array[]::text[]);
select function_privs_are('public','transition_personalised_goal_status',array['uuid','text','text'],'anon',array[]::text[]);
select policies_are('public','care_message_read_receipts',array['care_message_read_receipts_read']);
select policies_are('public','personalised_goal_status_events',array['personalised_goal_status_events_read']);

select throws_ok(
  $$select public.confirm_measurement_plan(gen_random_uuid(),'P1',null,current_date,'test')$$,
  '42501','lead clinician access required','anonymous plan confirmation is denied'
);
select throws_ok(
  $$select public.mark_care_communication_read(gen_random_uuid())$$,
  '42501','communication access denied','anonymous message read is denied'
);
select throws_ok(
  $$select public.transition_personalised_goal_status(gen_random_uuid(),'achieved','test')$$,
  'P0002','goal not found','unknown goal transition is rejected without writing'
);

select * from finish();
rollback;
