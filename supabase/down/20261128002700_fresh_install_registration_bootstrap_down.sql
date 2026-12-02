revoke insert on public.registration_authorisations from service_role;
drop trigger if exists registration_authorisation_actor_guard on public.registration_authorisations;
drop function if exists private.enforce_registration_authorisation_actor();
alter table public.registration_authorisations alter column authorised_by set not null;
