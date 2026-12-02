-- Goal D3B credential lifecycle enforcement.
-- Cloudflare configuration and persistent credential governance must both allow a request.

create or replace function public.record_thread_partner_nonce(
  p_credential_id uuid,
  p_nonce_sha256 text,
  p_request_timestamp timestamptz,
  p_expires_at timestamptz
) returns boolean
language plpgsql security definer set search_path='' as $$
declare credential public.integration_credentials%rowtype;
begin
  if p_nonce_sha256!~'^[a-f0-9]{64}$' or abs(extract(epoch from clock_timestamp()-p_request_timestamp))>300 or p_expires_at<=clock_timestamp() then
    return false;
  end if;
  select * into credential from public.integration_credentials
    where id=p_credential_id and status='active'
      and valid_from<=clock_timestamp() and expires_at>clock_timestamp();
  if credential.id is null then return false; end if;
  delete from public.partner_request_nonces where expires_at<=clock_timestamp();
  insert into public.partner_request_nonces(credential_id,nonce_sha256,request_timestamp,expires_at)
    values(p_credential_id,p_nonce_sha256,p_request_timestamp,p_expires_at)
    on conflict do nothing;
  return found;
end;
$$;
