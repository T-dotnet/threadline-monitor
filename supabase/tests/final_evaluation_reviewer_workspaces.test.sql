begin;
select plan(12);

select has_table('public','expert_reviewer_workspaces','reviewer workspace register exists');
select has_table('public','expert_reviewer_reference_patients','read-only reference register exists');
select has_function('private','is_expert_reference_patient',array['uuid','uuid'],'reference access helper exists');
select has_function('public','provision_expert_reviewer_workspace',array['uuid'],'provisioning function exists');
select has_function('public','reset_expert_reviewer_workspace',array['uuid','text'],'reset function exists');
select has_function('public','renew_synthetic_integration_credential',array['uuid','timestamp with time zone','text'],'controlled integration credential renewal exists');
select has_function('public','application_health_check',array[]::text[],'application health probe exists');
select function_privs_are('public','application_health_check',array[]::text[],'anon',array['EXECUTE'],'anonymous health probe has execute only');
select policies_are('public','expert_reviewer_workspaces',array['expert_reviewer_workspace_read'],'workspace register has one scoped read policy');
select policies_are('public','expert_reviewer_reference_patients',array['expert_reviewer_reference_read'],'reference register has one scoped read policy');
select triggers_are('public','patients',array['patients_expert_reference_read_only'],'curated patient mutation is guarded');
select ok(
  has_function_privilege('authenticated','public.provision_expert_reviewer_workspace(uuid)','execute')
  and has_function_privilege('service_role','public.provision_expert_reviewer_workspace(uuid)','execute')
  and not has_function_privilege('anon','public.provision_expert_reviewer_workspace(uuid)','execute'),
  'provisioning is restricted to authenticated administrators or service role callers'
);

select * from finish();
rollback;
