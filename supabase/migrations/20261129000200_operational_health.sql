-- Minimal external availability probe. No patient or configuration data is returned.
create function public.application_health_check() returns boolean
language sql stable security definer set search_path='' as $$
  select to_regclass('public.patients') is not null
    and to_regclass('public.profiles') is not null
    and to_regclass('public.audit_events') is not null;
$$;
revoke all on function public.application_health_check() from public;
grant execute on function public.application_health_check() to anon,authenticated,service_role;
