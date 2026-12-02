alter table public.professional_verification_reviews
  add column checked_display_name text not null default '',
  add column checked_registration_authority text not null default '',
  add column checked_registration_number text not null default '';

update public.professional_verification_reviews review
set checked_display_name=profile.display_name,
    checked_registration_authority=profile.registration_authority,
    checked_registration_number=profile.registration_number
from public.profiles profile
where profile.id=review.clinician_id;

drop trigger if exists professional_verification_reviews_immutable on public.professional_verification_reviews;
create trigger professional_verification_reviews_immutable before update or delete on public.professional_verification_reviews
for each row execute function private.prevent_governance_history_change();

create or replace function public.record_professional_verification_review(
  p_clinician_id uuid,p_status text,p_source_name text,p_source_reference text,p_note text default '',p_expires_at timestamptz default null
) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; clinician public.profiles%rowtype;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_status not in ('not_checked','manual_check_pending','confirmed','unable_to_confirm','expired') then raise exception 'unsupported verification status'; end if;
  select * into clinician from public.profiles where id=p_clinician_id and role='clinician';
  if clinician.id is null then raise exception 'clinician account required'; end if;
  if p_status in ('manual_check_pending','confirmed','unable_to_confirm') and (btrim(coalesce(p_source_name,''))='' or btrim(coalesce(p_source_reference,''))='') then raise exception 'verification source name and reference are required'; end if;
  if p_status='confirmed' and (btrim(clinician.display_name)='' or btrim(clinician.registration_authority)='' or btrim(clinician.registration_number)='') then raise exception 'checked clinician name, authority and registration number are required'; end if;
  if p_status='confirmed' and (p_expires_at is null or p_expires_at<=now()) then raise exception 'a future verification expiry is required'; end if;
  insert into public.professional_verification_reviews(clinician_id,status,source_name,source_reference,checked_at,checked_by,expires_at,note,checked_display_name,checked_registration_authority,checked_registration_number)
  values(p_clinician_id,p_status,btrim(coalesce(p_source_name,'')),btrim(coalesce(p_source_reference,'')),case when p_status in ('confirmed','unable_to_confirm') then now() else null end,auth.uid(),p_expires_at,btrim(coalesce(p_note,'')),clinician.display_name,clinician.registration_authority,clinician.registration_number) returning id into result;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'professional_verification_review_recorded',jsonb_build_object('review_id',result,'clinician_id',p_clinician_id,'status',p_status,'checked_display_name',clinician.display_name,'checked_registration_authority',clinician.registration_authority,'checked_registration_number',clinician.registration_number,'source_reference',btrim(coalesce(p_source_reference,'')),'expires_at',p_expires_at,'account_access_approval_changed',false));
  return result;
end; $$;

create or replace function public.update_own_profile(
  p_display_name text, p_phone text, p_professional_title text default '', p_registration_authority text default '',
  p_registration_number text default '', p_practice_affiliation text default ''
) returns void language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; confirmed_review public.professional_verification_reviews%rowtype;
begin
  select * into actor from public.profiles where id=auth.uid() for update;
  if actor.id is null then raise exception 'authenticated profile required' using errcode='42501'; end if;
  if btrim(p_display_name)='' then raise exception 'display name is required'; end if;
  if actor.role='clinician' then
    select * into confirmed_review from public.professional_verification_reviews where clinician_id=auth.uid() and status='confirmed' order by created_at desc limit 1;
    if confirmed_review.id is not null and (btrim(coalesce(p_registration_authority,''))<>confirmed_review.checked_registration_authority or btrim(coalesce(p_registration_number,''))<>confirmed_review.checked_registration_number) then
      raise exception 'registration details cannot change while a confirmed verification snapshot is current; administrative re-verification is required' using errcode='42501';
    end if;
  end if;
  update public.profiles set display_name=btrim(p_display_name),phone=btrim(coalesce(p_phone,'')),
    professional_title=case when role='clinician' then btrim(coalesce(p_professional_title,'')) else professional_title end,
    registration_authority=case when role='clinician' then btrim(coalesce(p_registration_authority,'')) else registration_authority end,
    registration_number=case when role='clinician' then btrim(coalesce(p_registration_number,'')) else registration_number end,
    practice_affiliation=case when role='clinician' then btrim(coalesce(p_practice_affiliation,'')) else practice_affiliation end,
    updated_at=now() where id=auth.uid();
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'profile_updated',jsonb_build_object('role',actor.role,'professional_verification_snapshot_preserved',confirmed_review.id is not null));
end; $$;

revoke all on function public.record_professional_verification_review(uuid,text,text,text,text,timestamptz),public.update_own_profile(text,text,text,text,text,text) from public,anon;
grant execute on function public.record_professional_verification_review(uuid,text,text,text,text,timestamptz),public.update_own_profile(text,text,text,text,text,text) to authenticated;

insert into public.audit_events(actor_id,action,detail)
select id,'phase75b_professional_verification_hardened',jsonb_build_object('synthetic_only',true,'specialist_policy_pending',true)
from public.profiles where role='admin';
