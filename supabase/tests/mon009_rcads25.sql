begin;
select plan(10);

select has_function('private','calculate_measurement_score',array['uuid'],'RCADS-25 uses the governed measurement scoring boundary');
select has_function('public','start_measurement_session',array['uuid','uuid','text','jsonb'],'session start accepts persisted scoring context');
select ok(has_function_privilege('authenticated','public.start_measurement_session(uuid,uuid,text,jsonb)','execute'),'authenticated users can start authorised sessions');
select ok(not has_function_privilege('anon','public.start_measurement_session(uuid,uuid,text,jsonb)','execute'),'anonymous users cannot start account sessions');
select ok(position('rcads25Norm' in pg_get_functiondef('public.start_measurement_session(uuid,uuid,text,jsonb)'::regprocedure))>0,'RCADS-25 norm selection is validated at session start');
select ok(
  exists(select 1 from pg_trigger where tgrelid='public.measurement_sessions'::regclass and tgname='measurement_sessions_rcads25_collection_boundary' and not tgisinternal)
  and position('governed synthetic youth pathway' in pg_get_functiondef('private.enforce_rcads25_collection_boundary()'::regprocedure))>0,
  'invited RCADS-25 is restricted to the governed synthetic youth pathway'
);

do $$
declare patient uuid := '00900000-0000-4000-8000-000000000002'; contributor uuid := '00900000-0000-4000-8000-000000000003'; session uuid := '00900000-0000-4000-8000-000000000001'; definition jsonb; item_keys jsonb;
begin
  alter table auth.users disable trigger all;
  insert into auth.users(id,email,raw_user_meta_data) values(contributor,'mon009-clinician@example.invalid','{"display_name":"MON-009 synthetic clinician"}'::jsonb);
  alter table auth.users enable trigger all;
  insert into public.profiles(id,display_name,role,status) values(contributor,'MON-009 synthetic clinician','clinician','approved');
  insert into public.patients(id,given_name,birth_year,is_synthetic,tracking_mode,created_by,date_of_birth)
    values(patient,'MON-009 synthetic child',2016,true,'clinician_connected',contributor,date '2016-07-01');
  select jsonb_agg(format('rcads25_y_%s',lpad(value::text,2,'0')) order by value) into item_keys from generate_series(1,25) value;
  definition := jsonb_build_object('scoring',jsonb_build_object(
    'method','rcads25_raw_tscore','key','rcads25-test','version','1','decimals',0,
    'rcads25',jsonb_build_object(
      'depressionItemKeys',(select jsonb_agg(format('rcads25_y_%s',lpad(value::text,2,'0')) order by value) from unnest(array[1,4,8,10,13,15,16,19,21,24]) value),
      'anxietyItemKeys',(select jsonb_agg(format('rcads25_y_%s',lpad(value::text,2,'0')) order by value) from unnest(array[2,3,5,6,7,9,11,12,14,17,18,20,22,23,25]) value),
      'missingPolicy',jsonb_build_object('depressionMaximumMissing',2,'anxietyMaximumMissing',3),
      'standardisation',jsonb_build_object('referenceId','synthetic-test-norms','version','1','tables',jsonb_build_array(jsonb_build_object(
        'gradeBand','7-8','normGender','boys',
        'depression',(select jsonb_agg(value+40 order by value) from generate_series(0,30) value),
        'anxiety',(select jsonb_agg(value+40 order by value) from generate_series(0,45) value),
        'total',(select jsonb_agg(value+40 order by value) from generate_series(0,75) value)
      )))
    )
  ));
  insert into public.measurement_sessions(id,patient_id,instrument_key,instrument_version,definition_hash,definition_snapshot,informant,contributor_id,context)
  values(session,patient,'rcads-25-youth','test',repeat('9',64),definition,'child',contributor,'{"purpose":"test","source":"test","rcads25Norm":{"gradeBand":"7-8","normGender":"boys"}}'::jsonb);
  insert into public.measurement_responses(session_id,item_key,state,raw_value)
    select session,value#>>'{}','answered','1'::jsonb from jsonb_array_elements(item_keys);
end $$;

select is((private.calculate_measurement_score('00900000-0000-4000-8000-000000000001')->'values'->>'depression_raw')::integer,10,'depression raw score is calculated separately');
select is((private.calculate_measurement_score('00900000-0000-4000-8000-000000000001')->'values'->>'anxiety_raw')::integer,15,'anxiety raw score is calculated separately');
select is((private.calculate_measurement_score('00900000-0000-4000-8000-000000000001')->'values'->>'total_t')::integer,65,'the confirmed norm table supplies the standardised score');
select is(private.calculate_measurement_score('00900000-0000-4000-8000-000000000001')#>>'{provenance,interpretation}','none','scoring does not add clinical interpretation');

select * from finish();
rollback;
