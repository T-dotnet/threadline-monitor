-- Versioned research-informed monitoring stages. These are candidate defaults, not clinical instructions.

alter table public.measurement_plan_versions add column stage_key text;

update public.measurement_profiles set is_active=false where profile_key='paediatric_adhd_demo';
insert into public.measurement_profiles(profile_key,version,name,description,provisional,definition,is_active)
values('paediatric_adhd_demo',2,'Paediatric ADHD monitoring','Research-informed candidate stages from Research Pack v1.1. Clinician confirmation is required.',true,
$profile${
  "defaultStage":"S1",
  "items":[
    {"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"ad_hoc","dueOffsetDays":7},
    {"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"ad_hoc","dueOffsetDays":10},
    {"instrumentKey":"wfirs-p","instrumentVersion":"2011-10","informant":"parent","cadence":"ad_hoc","dueOffsetDays":7}
  ],
  "stages":[
    {"key":"S1","label":"Initial evidence baseline","purpose":"Describe difficulties, strengths and functioning before clinical baseline confirmation.","items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"ad_hoc","dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"ad_hoc","dueOffsetDays":10},{"instrumentKey":"wfirs-p","instrumentVersion":"2011-10","informant":"parent","cadence":"ad_hoc","dueOffsetDays":7}]},
    {"key":"S2","label":"Pre-treatment clinical baseline","purpose":"Clinician-confirmed symptoms, functioning, global severity and physical baseline.","items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"ad_hoc","dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"ad_hoc","dueOffsetDays":10},{"instrumentKey":"wfirs-p","instrumentVersion":"2011-10","informant":"parent","cadence":"ad_hoc","dueOffsetDays":7},{"instrumentKey":"cgi-s","instrumentVersion":"guy-1976","informant":"clinician","cadence":"ad_hoc","dueOffsetDays":0}]},
    {"key":"S3","label":"Medication initiation","purpose":"Record the first-dose event that anchors physical monitoring dates.","items":[]},
    {"key":"S4","label":"Titration and optimisation","purpose":"Collect symptoms and clinician global ratings around dose changes while recording tolerability and cardiovascular measures separately.","items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"weekly","intervalDays":7,"dueOffsetDays":3},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"weekly","intervalDays":7,"dueOffsetDays":3},{"instrumentKey":"cgi-s","instrumentVersion":"guy-1976","informant":"clinician","cadence":"review","dueOffsetDays":0},{"instrumentKey":"cgi-i","instrumentVersion":"guy-1976","informant":"clinician","cadence":"review","dueOffsetDays":0}]},
    {"key":"S5","label":"Post-initiation physical checks","purpose":"Track the 3-month and 6-month weight checks after medication initiation.","items":[]},
    {"key":"S6","label":"Stable continuing care","purpose":"Six-month symptom, function and physical monitoring candidate default.","items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"custom","intervalDays":180,"dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"custom","intervalDays":180,"dueOffsetDays":10},{"instrumentKey":"wfirs-p","instrumentVersion":"2011-10","informant":"parent","cadence":"custom","intervalDays":180,"dueOffsetDays":7},{"instrumentKey":"cgi-s","instrumentVersion":"guy-1976","informant":"clinician","cadence":"review","dueOffsetDays":0},{"instrumentKey":"cgi-i","instrumentVersion":"guy-1976","informant":"clinician","cadence":"review","dueOffsetDays":0}]},
    {"key":"S7","label":"Periodic review","purpose":"A focused review using current symptoms, functioning, tolerability, goals and physical measures.","items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"review","dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"review","dueOffsetDays":10},{"instrumentKey":"wfirs-p","instrumentVersion":"2011-10","informant":"parent","cadence":"review","dueOffsetDays":7},{"instrumentKey":"cgi-i","instrumentVersion":"guy-1976","informant":"clinician","cadence":"review","dueOffsetDays":0}]},
    {"key":"S8","label":"Annual review","purpose":"Annual review of preferences, benefits, adverse effects, functioning, physical health and support needs.","items":[{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"parent","cadence":"review","dueOffsetDays":7},{"instrumentKey":"swan","instrumentVersion":"phenx-px121502","informant":"teacher","cadence":"review","dueOffsetDays":10},{"instrumentKey":"wfirs-p","instrumentVersion":"2011-10","informant":"parent","cadence":"review","dueOffsetDays":7},{"instrumentKey":"cgi-s","instrumentVersion":"guy-1976","informant":"clinician","cadence":"review","dueOffsetDays":0},{"instrumentKey":"cgi-i","instrumentVersion":"guy-1976","informant":"clinician","cadence":"review","dueOffsetDays":0}]}
  ],
  "unavailableConditionalMeasures":["RCADS-25 Youth and Caregiver","SDQ","Pittsburgh Side-Effects Rating Scale"],
  "substitution":"Interim SWAN is used in place of SNAP-5 until an authoritative authorised SNAP-5 definition is available. No equivalence is implied."
}$profile$::jsonb,true);

create function public.apply_measurement_profile_stage(p_plan_id uuid,p_stage_key text,p_reason text) returns uuid
language plpgsql security definer set search_path='' as $$
declare plan_row public.measurement_plans%rowtype; prior public.measurement_plan_versions%rowtype; profile_row public.measurement_profiles%rowtype; stage jsonb; item jsonb; definition_row public.instrument_definitions%rowtype; next_version integer; next_id uuid;
begin
  select * into plan_row from public.measurement_plans where id=p_plan_id for update;
  if plan_row.id is null or not private.can_manage_care_team(plan_row.patient_id) then raise exception 'lead clinician access required' using errcode='42501'; end if;
  if plan_row.status='completed' then raise exception 'completed plan cannot be revised'; end if;
  select * into profile_row from public.measurement_profiles where profile_key='paediatric_adhd_demo' and is_active order by version desc limit 1;
  select value into stage from jsonb_array_elements(profile_row.definition->'stages') where value->>'key'=p_stage_key;
  if stage is null then raise exception 'monitoring stage not found'; end if;
  if jsonb_array_length(stage->'items')=0 then raise exception 'this stage contains record-based monitoring only and does not change questionnaire schedules'; end if;
  select * into prior from public.measurement_plan_versions where plan_id=plan_row.id and version=plan_row.current_version;
  next_version := plan_row.current_version+1;
  update public.measurement_plan_versions set effective_to=current_date where id=prior.id and effective_to is null;
  insert into public.measurement_plan_versions(plan_id,patient_id,version,profile_key,profile_version,stage_key,status,effective_from,reason,created_by)
  values(plan_row.id,plan_row.patient_id,next_version,profile_row.profile_key,profile_row.version,p_stage_key,plan_row.status,current_date,btrim(p_reason),auth.uid()) returning id into next_id;
  for item in select value from jsonb_array_elements(stage->'items') loop
    select * into definition_row from public.instrument_definitions where instrument_key=item->>'instrumentKey' and instrument_version=item->>'instrumentVersion' and is_active;
    if definition_row.id is not null then
      insert into public.measurement_plan_items(plan_version_id,instrument_definition_id,informant,cadence,interval_days,due_offset_days)
      values(next_id,definition_row.id,item->>'informant',item->>'cadence',nullif(item->>'intervalDays','')::integer,coalesce((item->>'dueOffsetDays')::integer,7));
    end if;
  end loop;
  update public.measurement_plans set current_version=next_version,updated_at=now() where id=plan_row.id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),plan_row.patient_id,'measurement_plan_stage_applied',jsonb_build_object('plan_id',plan_row.id,'version',next_version,'stage_key',p_stage_key,'profile_version',profile_row.version,'reason',btrim(p_reason)));
  return next_id;
end; $$;
revoke all on function public.apply_measurement_profile_stage(uuid,text,text) from public,anon;
grant execute on function public.apply_measurement_profile_stage(uuid,text,text) to authenticated;
