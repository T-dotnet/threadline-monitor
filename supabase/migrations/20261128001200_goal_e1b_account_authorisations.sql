-- Prepare restricted synthetic reviewer accounts for the expert presentation environment.
-- Administrative approval is demonstrator access only and is not professional registration verification.

do $$
declare
  administrator uuid;
  item record;
begin
  select id into administrator from public.profiles where role = 'admin' and status = 'active' order by created_at limit 1;
  -- A clean local verification database has no hosted Auth users. In that
  -- environment this hosted account-preparation migration is intentionally a
  -- no-op. The presentation data loader still fails closed when its approved
  -- secure account mapping is absent.
  if administrator is null then
    raise notice 'Goal E1B account authorisation skipped because no hosted administrator exists';
    return;
  end if;

  for item in select * from (values
    ('dr.lin.review.monitor@threadline.com.au','clinician'),
    ('dr.rossi.review.monitor@threadline.com.au','clinician'),
    ('sam.review.monitor@threadline.com.au','family'),
    ('grace.review.monitor@threadline.com.au','family'),
    ('meera.review.monitor@threadline.com.au','family')
  ) as accounts(email,account_role) loop
    insert into public.registration_authorisations(email,account_role,expires_at,authorised_by,reason)
    values(item.email,item.account_role,now()+interval '30 days',administrator,'Goal E1B restricted synthetic expert presentation account')
    on conflict(email,account_role) where consumed_at is null and revoked_at is null
    do update set expires_at=excluded.expires_at,authorised_by=excluded.authorised_by,reason=excluded.reason;
  end loop;

  insert into public.audit_events(actor_id,action,detail)
  values(administrator,'goal_e1b_account_authorisations_prepared',jsonb_build_object('synthetic_only',true,'account_count',5,'distribution_status','restricted_not_distributed'));
end $$;
