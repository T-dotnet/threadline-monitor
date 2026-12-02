-- MON-004 transactional measurement plan confirmation.
-- This function creates a clinician-confirmed plan and its selected stage in one transaction.

create function public.confirm_measurement_plan(
  p_patient_id uuid,
  p_stage_key text,
  p_custom_items jsonb default null,
  p_effective_from date default current_date,
  p_reason text default 'Clinician confirmed the monitoring plan'
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  profile_row public.measurement_profiles%rowtype;
  stage jsonb;
  selected_items jsonb;
  item jsonb;
  definition_row public.instrument_definitions%rowtype;
  plan_id uuid;
  version_id uuid;
  installed_items integer := 0;
begin
  perform pg_advisory_xact_lock(hashtextextended(p_patient_id::text, 42004));
  if not private.can_manage_care_team(p_patient_id) then
    raise exception 'lead clinician access required' using errcode = '42501';
  end if;
  if btrim(coalesce(p_stage_key, '')) = '' then raise exception 'stage of care is required'; end if;
  if btrim(coalesce(p_reason, '')) = '' then raise exception 'a clinician reason is required'; end if;
  if p_effective_from is null then raise exception 'effective date is required'; end if;
  if exists (
    select 1 from public.measurement_plans
    where patient_id = p_patient_id and status in ('active', 'suspended')
  ) then raise exception 'an active measurement plan already exists' using errcode = '23505'; end if;

  select * into profile_row
  from public.measurement_profiles
  where profile_key = 'paediatric_adhd_demo' and is_active
  order by version desc limit 1;
  if profile_row.id is null then raise exception 'active measurement profile not found'; end if;
  select value into stage
  from jsonb_array_elements(profile_row.definition->'stages')
  where value->>'key' = p_stage_key;
  if stage is null then raise exception 'monitoring stage not found'; end if;

  selected_items := coalesce(p_custom_items, stage->'items', '[]'::jsonb);
  if jsonb_typeof(selected_items) <> 'array' then raise exception 'plan items must be an array'; end if;

  insert into public.measurement_plans(patient_id, name, status, current_version, created_by)
  values(p_patient_id, 'Monitoring plan', 'active', 1, auth.uid()) returning id into plan_id;
  insert into public.measurement_plan_versions(
    plan_id, patient_id, version, profile_key, profile_version, stage_key,
    status, effective_from, reason, created_by
  ) values(
    plan_id, p_patient_id, 1, profile_row.profile_key, profile_row.version, p_stage_key,
    'active', p_effective_from, btrim(p_reason), auth.uid()
  ) returning id into version_id;

  for item in select value from jsonb_array_elements(selected_items) loop
    if coalesce(item->>'instrumentKey', '') = '' or coalesce(item->>'instrumentVersion', '') = ''
      or coalesce(item->>'informant', '') = '' or coalesce(item->>'cadence', '') = '' then
      raise exception 'each plan item requires an instrument, version, informant and cadence';
    end if;
    if item->>'cadence' not in ('ad_hoc', 'review', 'weekly', 'monthly', 'quarterly', 'custom') then
      raise exception 'invalid collection cadence';
    end if;
    if nullif(item->>'intervalDays', '')::integer is not null and nullif(item->>'intervalDays', '')::integer <= 0 then
      raise exception 'interval must be positive';
    end if;
    if coalesce(nullif(item->>'dueOffsetDays', '')::integer, 7) not between 0 and 365 then
      raise exception 'due offset is outside the supported range';
    end if;
    select * into definition_row
    from public.instrument_definitions
    where instrument_key = item->>'instrumentKey'
      and instrument_version = item->>'instrumentVersion'
      and is_active;
    if definition_row.id is null then raise exception 'active definition not found for plan item'; end if;
    if not ((definition_row.definition->'eligibleInformants') ? (item->>'informant')) then
      raise exception 'informant is not eligible for plan item';
    end if;
    insert into public.measurement_plan_items(
      plan_version_id, instrument_definition_id, informant, cadence,
      interval_days, due_offset_days
    ) values(
      version_id, definition_row.id, item->>'informant', item->>'cadence',
      nullif(item->>'intervalDays', '')::integer,
      coalesce(nullif(item->>'dueOffsetDays', '')::integer, 7)
    );
    installed_items := installed_items + 1;
  end loop;

  insert into public.audit_events(actor_id, patient_id, action, detail)
  values(auth.uid(), p_patient_id, 'measurement_plan_confirmed', jsonb_build_object(
    'plan_id', plan_id,
    'version_id', version_id,
    'stage_key', p_stage_key,
    'profile_key', profile_row.profile_key,
    'profile_version', profile_row.version,
    'questionnaire_items_installed', installed_items,
    'record_requirements', coalesce(stage->'recordRequirements', '[]'::jsonb),
    'effective_from', p_effective_from,
    'reason', btrim(p_reason),
    'clinical_status', 'provisional_clinician_confirmed',
    'requests_issued', false
  ));
  return plan_id;
end; $$;

revoke all on function public.confirm_measurement_plan(uuid,text,jsonb,date,text) from public, anon;
grant execute on function public.confirm_measurement_plan(uuid,text,jsonb,date,text) to authenticated;
