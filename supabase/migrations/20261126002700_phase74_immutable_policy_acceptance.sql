create or replace function public.accept_policy_version(p_policy_document_id uuid,p_context jsonb default '{}'::jsonb) returns uuid
language plpgsql security definer set search_path='' as $$
declare document public.policy_documents%rowtype; actor public.profiles%rowtype; result uuid;
begin
  select * into actor from public.profiles where id=auth.uid();
  select * into document from public.policy_documents where id=p_policy_document_id;
  if actor.id is null then raise exception 'authenticated profile required' using errcode='42501'; end if;
  if document.id is null or document.status not in ('demonstration_draft','approved') or document.effective_from>now() then raise exception 'current policy document required'; end if;
  if not ('all'=any(document.audience) or actor.role::text=any(document.audience)) then raise exception 'policy document is not applicable to this account'; end if;
  insert into public.policy_acceptances(policy_document_id,user_id,acceptance_context,acceptance_method,document_snapshot,demonstration_notice_acknowledged)
  values(document.id,auth.uid(),coalesce(p_context,'{}'::jsonb),'authenticated_checkbox',jsonb_build_object('policy_key',document.policy_key,'version',document.version,'title',document.title,'status',document.status,'content_hash',document.content_hash,'effective_from',document.effective_from),document.status='demonstration_draft')
  on conflict(policy_document_id,user_id) do nothing returning id into result;
  if result is null then select id into result from public.policy_acceptances where policy_document_id=document.id and user_id=auth.uid(); end if;
  if not exists(select 1 from public.audit_events where actor_id=auth.uid() and action='policy_version_accepted' and detail->>'policy_key'=document.policy_key and detail->>'version'=document.version::text) then
    insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'policy_version_accepted',jsonb_build_object('policy_key',document.policy_key,'version',document.version,'status',document.status));
  end if;
  return result;
end; $$;

revoke all on function public.accept_policy_version(uuid,jsonb) from public, anon;
grant execute on function public.accept_policy_version(uuid,jsonb) to authenticated;
