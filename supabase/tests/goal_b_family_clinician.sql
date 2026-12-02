begin;
select plan(25);

select has_table('public','care_communication_threads','patient-scoped care communication threads exist');
select has_table('public','care_communication_entries','append-only care communication entries exist');
select has_table('public','clinical_resources','governed resource catalogue exists');
select has_table('public','resource_shares','patient resource shares exist');
select has_table('public','report_templates','controlled report templates exist');

select ok((select relrowsecurity from pg_catalog.pg_class where oid='public.care_communication_threads'::regclass),'care communication threads use RLS');
select ok((select relrowsecurity from pg_catalog.pg_class where oid='public.care_communication_entries'::regclass),'care communication entries use RLS');
select ok((select relrowsecurity from pg_catalog.pg_class where oid='public.clinical_resources'::regclass),'clinical resources use RLS');
select ok((select relrowsecurity from pg_catalog.pg_class where oid='public.resource_shares'::regclass),'resource shares use RLS');
select ok((select relrowsecurity from pg_catalog.pg_class where oid='public.report_templates'::regclass),'report templates use RLS');

select has_function('public','create_care_communication',array['uuid','text','text','text'],'bounded care communication creation RPC exists');
select has_function('public','reply_care_communication',array['uuid','text'],'bounded care communication reply RPC exists');
select has_function('public','close_care_communication',array['uuid'],'care communication closure RPC exists');
select has_function('public','share_clinical_resource',array['uuid','uuid','text'],'governed resource sharing RPC exists');
select has_function('public','withdraw_clinical_resource',array['uuid','uuid'],'resource withdrawal RPC exists');
select has_function('public','prepare_additional_review_report',array['uuid','text'],'controlled report preparation RPC exists');
select has_function('public','start_clinical_review_with_configuration',array['uuid','review_kind','text','date'],'versioned workflow selection RPC exists');

select has_column('public','contextual_explanations','plain_language_rationale','family-facing evidence explanation field exists');
select has_column('public','review_reports','document_type','report purpose is persistent');
select has_column('public','review_reports','template_key','report template identity is persistent');
select has_column('public','review_reports','template_version','report template version is persistent');
select has_column('public','review_configurations','applicable_review_types','workflow applicability is persistent');
select has_trigger('public','review_reports','review_reports_template_identity','report identity is preserved through initial generation and amendments');

select is((select count(*) from public.report_templates where is_active),6::bigint,'six controlled report template families are active');
select is((select count(*) from public.clinical_resources where is_active and provisional and review_status='in_review'),3::bigint,'three source-linked provisional resources are registered');

select * from finish();
rollback;
