alter table public.registration_authorisations
  alter column authorised_by drop not null;

create function private.enforce_registration_authorisation_actor() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if new.authorised_by is null and exists(select 1 from public.profiles) then
    raise exception 'system registration bootstrap is available only before the first profile exists' using errcode='42501';
  end if;
  return new;
end;
$$;

create trigger registration_authorisation_actor_guard
before insert or update of authorised_by on public.registration_authorisations
for each row execute function private.enforce_registration_authorisation_actor();

grant insert on public.registration_authorisations to service_role;

comment on column public.registration_authorisations.authorised_by is
  'Administrator who authorised registration. Null is permitted only for the service-role-created first-account bootstrap while no profile exists.';
