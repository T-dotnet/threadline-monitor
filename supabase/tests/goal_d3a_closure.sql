begin;
select plan(14);

select has_function('public','preview_thread_connection_request',array['text','text'],'receiver request preview is persistent');
select has_function('public','validate_thread_connection_request',array['uuid','uuid','text'],'connection establishment revalidates the request');
select has_function('public','commit_thread_control_event',array['uuid'],'control events have an atomic commit boundary');
select ok(has_function_privilege('service_role','public.preview_thread_connection_request(text,text)','EXECUTE'),'service role can preview request codes');
select ok(not has_function_privilege('anon','public.preview_thread_connection_request(text,text)','EXECUTE'),'anonymous callers cannot preview request codes');
select ok(has_function_privilege('authenticated','public.validate_thread_connection_request(uuid,uuid,text)','EXECUTE'),'authenticated establishment can validate its request');
select ok(not has_function_privilege('anon','public.validate_thread_connection_request(uuid,uuid,text)','EXECUTE'),'anonymous callers cannot validate requests');
select ok(has_function_privilege('service_role','public.commit_thread_control_event(uuid)','EXECUTE'),'service role can commit control events');
select ok(not has_function_privilege('authenticated','public.commit_thread_control_event(uuid)','EXECUTE'),'authenticated clients cannot commit control events');
select ok(not has_function_privilege('anon','public.commit_thread_control_event(uuid)','EXECUTE'),'anonymous clients cannot commit control events');
select ok(not has_table_privilege('anon','public.partner_request_nonces','SELECT'),'anonymous clients cannot inspect partner nonces');
select ok(not has_table_privilege('authenticated','public.sync_inbox','UPDATE'),'authenticated clients cannot bypass inbox processing');
select ok(has_function_privilege('anon','public.get_collection_invitation(text)','EXECUTE'),'anonymous collection invitation remains narrowly available');
select ok(not has_function_privilege('anon','public.get_thread_sync_summary(uuid)','EXECUTE'),'anonymous clients cannot read Thread sync summaries');

select * from finish();
rollback;
