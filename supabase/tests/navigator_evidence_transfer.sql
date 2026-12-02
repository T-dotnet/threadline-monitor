begin;
select plan(18);

select has_table('public','navigator_transfer_requests','Navigator transfer requests are persistent');
select has_table('public','navigator_import_attempts','Navigator import attempts are persistent');
select has_table('public','evidence_import_documents','original Evidence Report metadata is persistent');
select has_table('public','evidence_import_instrument_definitions','historical definitions are persistent');
select has_column('public','patients','date_of_birth','full date of birth supports exact matching');
select has_column('public','evidence_import_items','visibility','imported evidence has explicit visibility');
select has_function('public','create_navigator_transfer_request',array['uuid','text'],'transfer request RPC exists');
select has_function('public','stage_navigator_import',array['uuid','uuid','uuid','text','text','integer','text','jsonb','jsonb'],'staged import RPC exists');
select has_function('public','commit_navigator_import',array['uuid','jsonb','text'],'single-transaction commit RPC exists');
select has_function('public','fail_navigator_import',array['uuid','text'],'explained failure RPC exists');
select results_eq($$select public from storage.buckets where id='navigator-evidence-reports'$$,array[false],'Evidence Report bucket is private');
select ok((select relrowsecurity from pg_class where oid='public.navigator_transfer_requests'::regclass),'requests use RLS');
select ok((select relrowsecurity from pg_class where oid='public.navigator_import_attempts'::regclass),'attempts use RLS');
select ok((select relrowsecurity from pg_class where oid='public.evidence_import_documents'::regclass),'documents use RLS');
select ok(not has_table_privilege('anon','public.navigator_transfer_requests','SELECT') and not has_table_privilege('anon','public.navigator_import_attempts','SELECT'),'anonymous contexts cannot read transfer state');
select ok(not has_table_privilege('authenticated','public.navigator_import_attempts','INSERT') and not has_table_privilege('authenticated','public.evidence_import_documents','INSERT'),'authenticated clients cannot bypass governed writes');
select ok(has_function_privilege('authenticated','public.commit_navigator_import(uuid,jsonb,text)','EXECUTE') and not has_function_privilege('anon','public.commit_navigator_import(uuid,jsonb,text)','EXECUTE'),'only authenticated application users can commit through the governed RPC');
select has_trigger('public','evidence_import_documents','evidence_document_patient_binding','document rows cannot cross patient boundaries');

select * from finish();
rollback;
