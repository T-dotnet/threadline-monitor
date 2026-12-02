-- Goal D3B permits only private synthetic response evidence from explicitly
-- named provisional SNAP-5 review definitions. No scoring or item wording is permitted.

insert into public.integration_export_permissions(
  source_system,receiver_system,instrument_key,instrument_version,register_version,
  item_wording,responses,scores,score_detail,original_reports,limitations,rights_status,active,recorded_by
)
select 'snap5','monitor','snap5-provisional',version,'goal-d3b-private-synthetic-1',
  false,true,false,false,false,
  array['Private synthetic review only.','Definition is provisional and not authoritative SNAP-5.','No approved scoring methodology.','No original report transfer.'],
  'approved_synthetic',true,administrator.id
from (values
  ('child-parent-provisional-1'),
  ('child-teacher-provisional-1'),
  ('adolescent-parent-provisional-1'),
  ('adolescent-teacher-provisional-1'),
  ('adult-self-provisional-1')
) definitions(version)
cross join lateral (select id from public.profiles where role='admin' and status='active' order by created_at limit 1) administrator
on conflict do nothing;

insert into public.audit_events(actor_id,action,detail)
select id,'goal_d3b_private_synthetic_permissions_recorded',jsonb_build_object(
  'source_system','snap5','receiver_system','monitor','instrument_key','snap5-provisional',
  'definition_count',5,'responses',true,'scores',false,'item_wording',false,'original_reports',false,
  'private_synthetic_only',true
)
from public.profiles where role='admin' and status='active' order by created_at limit 1;
