begin;
select plan(22);

select has_table('public', 'profiles', 'profiles table exists');
select has_table('public', 'practices', 'practices table exists');
select has_table('public', 'practice_memberships', 'practice memberships table exists');
select has_table('public', 'patients', 'patients table exists');
select has_table('public', 'guardian_relationships', 'guardian relationships table exists');
select has_table('public', 'care_relationships', 'care relationships table exists');
select has_table('public', 'audit_events', 'audit table exists');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='profiles'), 'profiles RLS enabled');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='practices'), 'practices RLS enabled');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='practice_memberships'), 'memberships RLS enabled');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='patients'), 'patients RLS enabled');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='guardian_relationships'), 'guardian RLS enabled');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='care_relationships'), 'care RLS enabled');
select ok((select c.relrowsecurity from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='audit_events'), 'audit RLS enabled');
select has_function('private', 'can_access_patient', array['uuid'], 'patient access helper exists');
select has_function('private', 'can_manage_care_team', array['uuid'], 'care management helper exists');
select has_function('public', 'create_synthetic_patient', array['text', 'smallint'], 'patient creation RPC exists');
select has_function('public', 'set_clinician_status', array['uuid', 'account_status', 'text'], 'approval RPC exists');
select has_function('public', 'create_practice', array['text'], 'practice RPC exists');
select has_function('public', 'link_family_to_patient', array['uuid', 'text'], 'family connection RPC exists');
select policies_are('public', 'patients', array['patients_read'], 'patient table has only the relationship read policy');
select policies_are('public', 'practice_memberships', array['memberships_read'], 'practice membership has no patient policy');

select * from finish();
rollback;
