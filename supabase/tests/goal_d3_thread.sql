begin;
select plan(54);

select has_table('public','thread_connection_requests','connection requests are persistent');
select has_table('public','external_subject_links','external child links are persistent');
select has_table('public','product_connections','persistent product connections exist');
select has_table('public','connection_grants','immutable sharing grants exist');
select has_table('public','partner_request_nonces','durable replay protection exists');
select has_table('public','sync_inbox','durable receiver inbox exists');
select has_table('public','received_item_versions','received source versions are persistent');
select has_table('public','received_documents','received document provenance exists');
select has_table('public','identity_resolutions','identity resolution decisions are persistent');
select has_table('public','connection_activity','metadata-only Thread activity exists');
select has_table('public','integration_export_permissions','instrument export permissions are persistent');

select has_column('public','thread_connection_requests','request_code_sha256','request codes are stored only as hashes');
select has_column('public','product_connections','feed_cursor','receiver cursor is durable');
select has_column('public','product_connections','remote_revoke_status','remote disconnection notification is durable');
select has_column('public','connection_grants','recent_auth_at','recent authentication evidence is retained');
select has_column('public','sync_inbox','lease_expires_at','crash-safe processing leases exist');
select has_column('public','sync_inbox','acknowledgement_status','source acknowledgement disposition is durable');
select has_column('public','received_item_versions','origin_content_sha256','original content identity is retained');
select has_column('public','received_item_versions','provenance_routes','multiple authorised routes are retained');
select has_column('public','received_item_versions','derivative_review_required','corrections can flag clinical derivatives');
select has_column('public','received_documents','scan_adapter_version','malware adapter evidence is retained');

select has_function('public','create_thread_connection_request',array['uuid','text','text[]','text'],'connection request RPC exists');
select has_function('public','establish_thread_connection',array['uuid','jsonb','jsonb','text'],'family-authorised establishment RPC exists');
select has_function('public','disconnect_thread_connection',array['uuid','text'],'immediate local disconnect RPC exists');
select has_function('public','resolve_thread_identity',array['uuid','uuid','uuid','text','text','text','jsonb','jsonb'],'identity resolution RPC exists');
select has_function('public','confirm_imported_series_compatibility',array['uuid','text','text','text','text[]','text'],'explicit series compatibility RPC exists');
select has_function('public','record_thread_partner_nonce',array['uuid','text','timestamp with time zone','timestamp with time zone'],'durable nonce RPC exists');
select has_function('public','enqueue_thread_event',array['uuid','jsonb'],'service event enqueue RPC exists');
select has_function('public','lease_thread_inbox',array['integer','integer'],'crash-safe inbox lease RPC exists');
select has_function('public','commit_thread_item',array['uuid','jsonb','jsonb','jsonb'],'commit-time recheck RPC exists');
select has_function('public','fail_thread_inbox',array['uuid','text','text','boolean'],'retry and dead-letter RPC exists');
select has_function('public','abandon_thread_dead_letter',array['uuid','text'],'reasoned dead-letter abandonment RPC exists');
select has_function('public','mark_thread_connection_stale',array['timestamp with time zone'],'stale connection suspension RPC exists');
select has_function('public','get_thread_sync_summary',array['uuid'],'patient-scoped sync summary RPC exists');
select has_function('public','get_received_thread_document',array['uuid'],'governed document download lookup exists');
select has_function('public','record_thread_remote_revoke',array['uuid','boolean'],'remote disconnection delivery result is durable');
select results_eq($$select public from storage.buckets where id='threadline-received-documents'$$,array[false],'received document bucket is private');

select has_trigger('public','connection_grants','connection_grants_immutable','grant versions are immutable');
select has_trigger('public','identity_resolutions','identity_resolutions_immutable','identity resolutions are immutable');
select has_trigger('public','connection_activity','connection_activity_immutable','Thread activity is immutable');
select has_trigger('public','integration_export_permissions','export_permissions_immutable','export permission records are immutable');
select has_trigger('public','guardian_relationships','thread_guardian_authority_loss','authority loss synchronously suspends connections');

select ok((select relrowsecurity from pg_class where oid='public.thread_connection_requests'::regclass),'connection requests use RLS');
select ok((select relrowsecurity from pg_class where oid='public.external_subject_links'::regclass),'subject links use RLS');
select ok((select relrowsecurity from pg_class where oid='public.product_connections'::regclass),'connections use RLS');
select ok((select relrowsecurity from pg_class where oid='public.connection_grants'::regclass),'grants use RLS');
select ok((select relrowsecurity from pg_class where oid='public.sync_inbox'::regclass),'inbox uses RLS');
select ok((select relrowsecurity from pg_class where oid='public.received_item_versions'::regclass),'received items use RLS');
select ok((select relrowsecurity from pg_class where oid='public.received_documents'::regclass),'received documents use RLS');

select ok(not has_table_privilege('anon','public.product_connections','SELECT') and not has_table_privilege('anon','public.received_item_versions','SELECT') and not has_table_privilege('anon','public.received_documents','SELECT'),'anonymous contexts cannot read connections or received records');
select ok(not has_table_privilege('authenticated','public.product_connections','INSERT') and not has_table_privilege('authenticated','public.connection_grants','INSERT') and not has_table_privilege('authenticated','public.sync_inbox','INSERT'),'authenticated clients cannot bypass governed writes');
select ok(has_function_privilege('service_role','public.enqueue_thread_event(uuid,jsonb)','EXECUTE') and not has_function_privilege('authenticated','public.enqueue_thread_event(uuid,jsonb)','EXECUTE'),'only the service role can enqueue partner events');
select ok(has_function_privilege('service_role','public.commit_thread_item(uuid,jsonb,jsonb,jsonb)','EXECUTE') and not has_function_privilege('authenticated','public.commit_thread_item(uuid,jsonb,jsonb,jsonb)','EXECUTE'),'only the service role can commit received items');
select ok(has_function_privilege('authenticated','public.disconnect_thread_connection(uuid,text)','EXECUTE'),'authorised users can disconnect locally');

select * from finish();
rollback;
