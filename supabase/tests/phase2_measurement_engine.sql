begin;
select plan(23);

select has_table('public', 'instrument_definitions', 'instrument definitions exist');
select has_table('public', 'measurement_sessions', 'measurement sessions exist');
select has_table('public', 'measurement_responses', 'measurement responses exist');
select has_table('public', 'measurement_results', 'measurement results exist');
select has_table('public', 'measurement_baselines', 'measurement baselines exist');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='instrument_definitions'), 'instrument definition RLS enabled');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='measurement_sessions'), 'session RLS enabled');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='measurement_responses'), 'response RLS enabled');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='measurement_results'), 'result RLS enabled');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='measurement_baselines'), 'baseline RLS enabled');
select policies_are('public', 'measurement_sessions', array['measurement_sessions_read'], 'sessions expose read access only through patient RLS');
select policies_are('public', 'measurement_responses', array['measurement_responses_read'], 'responses expose read access only through session patient RLS');
select policies_are('public', 'measurement_results', array['measurement_results_read'], 'results expose read access only through patient RLS');
select policies_are('public', 'measurement_baselines', array['measurement_baselines_read'], 'baselines expose read access only through patient RLS');
select has_function('public', 'start_measurement_session', array['uuid','uuid','text','jsonb'], 'start RPC exists');
select has_function('public', 'save_measurement_response', array['uuid','text','response_state','jsonb'], 'autosave RPC exists');
select has_function('public', 'submit_measurement_session', array['uuid','date'], 'submit RPC exists');
select has_function('public', 'confirm_measurement_baseline', array['uuid','uuid','uuid','baseline_type','text'], 'baseline RPC exists');
select has_trigger('public', 'measurement_sessions', 'measurement_session_immutable', 'submitted session immutability trigger exists');
select has_trigger('public', 'measurement_responses', 'measurement_response_immutable', 'submitted response immutability trigger exists');
select results_eq('select count(*)::bigint from public.instrument_definitions where instrument_key = ''swan'' and instrument_version = ''phenx-px121502''', array[1::bigint], 'one interim SWAN definition is seeded');
select results_eq('select jsonb_array_length(definition->''items'') from public.instrument_definitions where instrument_key = ''swan''', array[18], 'SWAN has 18 items');
select results_eq('select jsonb_array_length(definition->''eligibleInformants'') from public.instrument_definitions where instrument_key = ''swan''', array[2], 'SWAN retains parent and teacher informants');

select * from finish();
rollback;
