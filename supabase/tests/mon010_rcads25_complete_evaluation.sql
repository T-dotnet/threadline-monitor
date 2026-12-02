begin;
select plan(16);

select has_function('public','configure_measurement_plan_item',array['uuid','uuid','text','text','integer','integer','text'],'clinicians can add governed measures to a versioned plan');
select has_function('public','create_child_collection_invitation',array['uuid','timestamp with time zone','text','text','text','text'],'the youth invitation boundary is explicit');
select ok(has_function_privilege('authenticated','public.create_child_collection_invitation(uuid,timestamptz,text,text,text,text)','execute'),'authenticated clinicians can call the governed youth invitation function');
select ok(not has_function_privilege('anon','public.create_child_collection_invitation(uuid,timestamptz,text,text,text,text)','execute'),'anonymous users cannot create youth invitations');
select ok(has_function_privilege('anon','public.get_collection_invitation(text)','execute'),'scoped invitation tokens can load the external questionnaire');
select ok(has_function_privilege('anon','public.start_invited_measurement_session(text,jsonb)','execute'),'scoped invitation tokens can start the governed external session');
select ok(has_function_privilege('anon','public.submit_invited_measurement_session(text,date)','execute'),'scoped invitation tokens can submit through the server scoring boundary');
select ok(position('rcads25_raw_tscore' in pg_get_functiondef('public.submit_invited_measurement_session(text,date)'::regprocedure))>0,'invited submission supports explicit RCADS-25 missingness');
select ok(position('private.calculate_measurement_score' in pg_get_functiondef('public.submit_invited_measurement_session(text,date)'::regprocedure))>0,'invited RCADS-25 uses the same server scoring boundary');
select ok(position('assentConfirmed' in pg_get_functiondef('public.start_invited_measurement_session(text,jsonb)'::regprocedure))>0,'youth assent is enforced at the database boundary');
select ok(position('private.patient_has_guardian_authorisation' in pg_get_functiondef('public.create_child_collection_invitation(uuid,timestamptz,text,text,text,text)'::regprocedure))>0,'current guardian sharing authority is required before a youth link is created');
select ok(position('is_synthetic is not true' in pg_get_functiondef('public.create_child_collection_invitation(uuid,timestamptz,text,text,text,text)'::regprocedure))>0,'youth invitation creation is restricted to synthetic patients');
select is((select audience from public.participation_notices where notice_key='youth_participation' and status='active'),'child','the active youth notice is versioned and audience-scoped');
select is((select licensing_status from public.instrument_catalogue where family_key='rcads25'),'approved_with_limits','RCADS-25 permission is recorded for the bounded evaluation scope');
select is((select clinical_status from public.instrument_catalogue where family_key='rcads25'),'restricted','RCADS-25 remains restricted to the synthetic evaluation boundary');
select ok(
  (select position('child' in pg_get_expr(polqual,polrelid))>0 and position('teacher' in pg_get_expr(polqual,polrelid))>0 and position('is_patient_clinician' in pg_get_expr(polqual,polrelid))>0
  from pg_policy where polrelid='public.measurement_results'::regclass and polname='measurement_results_read'),
  'family access does not expose youth or teacher result rows'
);

select * from finish();
rollback;
