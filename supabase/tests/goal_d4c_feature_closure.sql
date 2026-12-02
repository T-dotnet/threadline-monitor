begin;
select plan(15);

select has_column('public','resource_shares','completed_at','resource review time is persistent');
select has_column('public','resource_shares','completed_by','resource review actor is persistent');
select has_function('public','complete_shared_clinical_resource',array['uuid'],'family completion RPC exists');
select ok(has_function_privilege('authenticated','public.complete_shared_clinical_resource(uuid)','EXECUTE'),'authenticated family clients can call the bounded completion RPC');
select ok(not has_function_privilege('anon','public.complete_shared_clinical_resource(uuid)','EXECUTE'),'anonymous clients cannot record resource completion');

select has_function('public','save_invited_teacher_school_supports',array['text','text'],'teacher school support RPC exists');
select ok(has_function_privilege('anon','public.save_invited_teacher_school_supports(text,text)','EXECUTE'),'scoped teacher links can record optional school context');
select ok(position('recipient_role<>''teacher''' in pg_get_functiondef('public.save_invited_teacher_school_supports(text,text)'::regprocedure))>0,'non-teacher invitations are rejected');
select ok(position('char_length(cleaned)>2000' in pg_get_functiondef('public.save_invited_teacher_school_supports(text,text)'::regprocedure))>0,'school context has a server-side length bound');

select has_table('public','availability_alerts','availability alert lifecycle is persistent');
select ok((select relrowsecurity from pg_class where oid='public.availability_alerts'::regclass),'availability alerts use RLS');
select has_function('public','record_scheduled_availability',array['text','text','text'],'scheduled availability recorder exists');
select ok(has_function_privilege('service_role','public.record_scheduled_availability(text,text,text)','EXECUTE'),'service role can record scheduled availability');
select ok(not has_function_privilege('authenticated','public.record_scheduled_availability(text,text,text)','EXECUTE'),'application users cannot forge availability alerts');
select is((select title from public.report_templates where report_type='school_monitoring_summary' and is_active),'School Progress Summary','new school report template title is active');

select * from finish();
rollback;
