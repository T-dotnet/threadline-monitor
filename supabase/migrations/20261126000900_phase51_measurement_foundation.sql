-- Phase 5.1 clinical measurement and research translation foundation.

alter table public.patients add column date_of_birth date;
alter table public.patients add column growth_reference_sex text check (growth_reference_sex in ('male','female'));
update public.patients
set date_of_birth = case when given_name = 'Priya' then date '2017-04-18' else make_date(birth_year, 7, 1) end,
    growth_reference_sex = case when given_name = 'Priya' then 'female' else null end;

alter table public.physical_health_measurements add column age_months numeric;
alter table public.physical_health_measurements add column height_z numeric;
alter table public.physical_health_measurements add column height_percentile numeric check (height_percentile is null or height_percentile between 0 and 100);
alter table public.physical_health_measurements add column weight_z numeric;
alter table public.physical_health_measurements add column weight_percentile numeric check (weight_percentile is null or weight_percentile between 0 and 100);
alter table public.physical_health_measurements add column bmi_z numeric;
alter table public.physical_health_measurements add column bmi_percentile numeric check (bmi_percentile is null or bmi_percentile between 0 and 100);
alter table public.physical_health_measurements add column growth_reference jsonb not null default '{}'::jsonb check (jsonb_typeof(growth_reference) = 'object');

create or replace function private.calculate_measurement_score(p_session_id uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  session_row public.measurement_sessions%rowtype; method text; decimals integer; domain jsonb; output jsonb;
  key text; label text; operation text; minimum_answered integer; threshold numeric; item_count integer;
  answer_count integer; calculated numeric; result_values jsonb := '{}'::jsonb; result_counts jsonb := '{}'::jsonb;
begin
  select * into session_row from public.measurement_sessions where id = p_session_id;
  if session_row.id is null then raise exception 'measurement session not found' using errcode = 'P0002'; end if;
  method := session_row.definition_snapshot#>>'{scoring,method}';
  decimals := coalesce((session_row.definition_snapshot#>>'{scoring,decimals}')::integer, 2);
  if method = 'domain_mean' then
    for domain in select value from jsonb_array_elements(session_row.definition_snapshot->'domains') loop
      key := domain->>'key'; label := domain->>'label';
      select count(*), count(r.id), avg((r.raw_value#>>'{}')::numeric) into item_count, answer_count, calculated
      from jsonb_array_elements(session_row.definition_snapshot->'items') item
      left join public.measurement_responses r on r.session_id = p_session_id and r.item_key = item->>'key'
        and r.state = 'answered' and jsonb_typeof(r.raw_value) = 'number'
      where item->>'domainKey' = key;
      if answer_count < coalesce((session_row.definition_snapshot#>>'{scoring,minimumAnsweredPerDomain}')::integer, item_count) then
        raise exception '% does not contain enough answered items to score', label;
      end if;
      result_values := result_values || jsonb_build_object(key, round(calculated, decimals));
      result_counts := result_counts || jsonb_build_object(key, answer_count);
    end loop;
  elsif method = 'configured_aggregates' then
    for output in select value from jsonb_array_elements(session_row.definition_snapshot#>'{scoring,outputs}') loop
      key := output->>'key'; label := output->>'label'; operation := output->>'operation';
      minimum_answered := coalesce((output->>'minimumAnswered')::integer, 1);
      threshold := nullif(output->>'threshold','')::numeric;
      select count(r.id),
        case operation
          when 'mean' then avg((r.raw_value#>>'{}')::numeric)
          when 'sum' then sum((r.raw_value#>>'{}')::numeric)
          when 'count_gte' then count(*) filter (where (r.raw_value#>>'{}')::numeric >= threshold)::numeric
          when 'value' then max((r.raw_value#>>'{}')::numeric)
          else null
        end
      into answer_count, calculated
      from jsonb_array_elements_text(output->'itemKeys') requested(item_key)
      join public.measurement_responses r on r.session_id = p_session_id and r.item_key = requested.item_key
        and r.state = 'answered' and jsonb_typeof(r.raw_value) = 'number';
      if answer_count < minimum_answered then raise exception '% does not contain enough answered items to score', label; end if;
      if answer_count = 0 then calculated := null; end if;
      result_counts := result_counts || jsonb_build_object(key, answer_count);
      if calculated is not null then result_values := result_values || jsonb_build_object(key, round(calculated, decimals)); end if;
    end loop;
  else
    raise exception 'definition has no supported scoring methodology';
  end if;
  return jsonb_build_object('values',result_values,'counts',result_counts,'method',method);
end; $$;
revoke all on function private.calculate_measurement_score(uuid) from public, anon, authenticated;

create or replace function public.submit_measurement_session(p_session_id uuid, p_observed_on date) returns uuid
language plpgsql security definer set search_path = '' as $$
declare session_row public.measurement_sessions%rowtype; missing_count integer; result_id uuid; score jsonb;
begin
  select * into session_row from public.measurement_sessions where id = p_session_id for update;
  if session_row.id is null or session_row.invitation_id is not null or not private.can_access_patient(session_row.patient_id) or session_row.contributor_id is distinct from auth.uid() then raise exception 'measurement session access denied' using errcode = '42501'; end if;
  if session_row.status not in ('draft', 'in_progress') then raise exception 'measurement session cannot be submitted'; end if;
  select count(*) into missing_count from jsonb_array_elements(session_row.definition_snapshot->'items') item
    where not exists (select 1 from public.measurement_responses r where r.session_id = p_session_id and r.item_key = item->>'key')
      or ((item->>'required')::boolean and not exists (select 1 from public.measurement_responses r where r.session_id = p_session_id and r.item_key = item->>'key' and r.state = 'answered'));
  if missing_count > 0 then raise exception 'all required responses must be answered; missing responses are never scored as zero'; end if;
  score := private.calculate_measurement_score(p_session_id);
  insert into public.measurement_results(session_id,patient_id,instrument_key,instrument_version,informant,observed_on,scoring_key,scoring_version,values,answered_counts,calculation_provenance)
  values(p_session_id,session_row.patient_id,session_row.instrument_key,session_row.instrument_version,session_row.informant,p_observed_on,
    session_row.definition_snapshot#>>'{scoring,key}',session_row.definition_snapshot#>>'{scoring,version}',score->'values',score->'counts',
    jsonb_build_object('method',score->>'method','definition_hash',session_row.definition_hash,'session_id',p_session_id,'calculated_at',now(),'missing_as_zero',false)) returning id into result_id;
  update public.measurement_sessions set status='submitted',submitted_at=now(),saved_at=now(),context=context||jsonb_build_object('observedOn',p_observed_on) where id=p_session_id;
  update public.measurement_requests set status='completed',completed_at=now() where id=session_row.request_id;
  insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label) values(session_row.patient_id,now(),'Measurement submitted',session_row.instrument_key||' response submitted by '||session_row.informant||'.','Threadline Monitor');
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),session_row.patient_id,'measurement_session_submitted',jsonb_build_object('session_id',p_session_id,'result_id',result_id,'definition_hash',session_row.definition_hash));
  return result_id;
end; $$;

create or replace function public.submit_invited_measurement_session(p_token text, p_observed_on date) returns uuid
language plpgsql security definer set search_path = '' as $$
declare invitation_row public.collection_invitations%rowtype; session_row public.measurement_sessions%rowtype; missing_count integer; result_id uuid; score jsonb;
begin
  invitation_row := private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at <= now() then raise exception 'invitation is invalid or unavailable' using errcode = '42501'; end if;
  select * into session_row from public.measurement_sessions where invitation_id=invitation_row.id for update;
  if session_row.id is null or session_row.status not in ('draft','in_progress') then raise exception 'invited session cannot be submitted'; end if;
  select count(*) into missing_count from jsonb_array_elements(session_row.definition_snapshot->'items') item
    where not exists(select 1 from public.measurement_responses r where r.session_id=session_row.id and r.item_key=item->>'key')
      or ((item->>'required')::boolean and not exists(select 1 from public.measurement_responses r where r.session_id=session_row.id and r.item_key=item->>'key' and r.state='answered'));
  if missing_count > 0 then raise exception 'all required responses must be answered; missing responses are never scored as zero'; end if;
  score := private.calculate_measurement_score(session_row.id);
  insert into public.measurement_results(session_id,patient_id,instrument_key,instrument_version,informant,observed_on,scoring_key,scoring_version,values,answered_counts,calculation_provenance)
  values(session_row.id,session_row.patient_id,session_row.instrument_key,session_row.instrument_version,session_row.informant,p_observed_on,
    session_row.definition_snapshot#>>'{scoring,key}',session_row.definition_snapshot#>>'{scoring,version}',score->'values',score->'counts',
    jsonb_build_object('method',score->>'method','definition_hash',session_row.definition_hash,'session_id',session_row.id,'calculated_at',now(),'missing_as_zero',false,'source','scoped_invitation')) returning id into result_id;
  update public.measurement_sessions set status='submitted',submitted_at=now(),saved_at=now(),context=context||jsonb_build_object('observedOn',p_observed_on) where id=session_row.id;
  update public.measurement_requests set status='completed',completed_at=now() where id=session_row.request_id;
  update public.collection_invitations set used_at=now(),use_count=use_count+1 where id=invitation_row.id;
  insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label) values(session_row.patient_id,now(),'Measurement submitted',session_row.instrument_key||' response submitted by '||session_row.informant||'.','Scoped invitation');
  insert into public.audit_events(actor_id,patient_id,action,detail) values(null,session_row.patient_id,'invited_measurement_submitted',jsonb_build_object('invitation_id',invitation_row.id,'session_id',session_row.id,'result_id',result_id,'definition_hash',session_row.definition_hash));
  return result_id;
end; $$;

drop function public.record_physical_health(uuid,date,numeric,numeric,smallint,smallint,smallint,text);
create function public.record_physical_health(p_patient_id uuid,p_observed_on date,p_height_cm numeric default null,p_weight_kg numeric default null,p_systolic_bp smallint default null,p_diastolic_bp smallint default null,p_heart_rate smallint default null,p_context text default '',p_growth jsonb default '{}'::jsonb) returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype; calculated_bmi numeric; snapshot jsonb; patient_row public.patients%rowtype;
begin
  actor := private.require_patient_writer(p_patient_id,false); select * into patient_row from public.patients where id=p_patient_id;
  if jsonb_typeof(coalesce(p_growth,'{}'::jsonb)) <> 'object' then raise exception 'growth calculation must be an object'; end if;
  if p_height_cm is not null and p_weight_kg is not null then
    calculated_bmi := round(p_weight_kg/power(p_height_cm/100,2),2);
    if p_growth ? 'bmi' and abs(calculated_bmi-(p_growth#>>'{bmi,value}')::numeric) > 0.02 then raise exception 'BMI calculation does not match source measurements'; end if;
  end if;
  if p_growth <> '{}'::jsonb and (patient_row.date_of_birth is null or patient_row.growth_reference_sex is null) then raise exception 'date of birth and growth reference sex are required'; end if;
  snapshot := jsonb_build_object('observedOn',p_observed_on,'heightCm',p_height_cm,'weightKg',p_weight_kg,'systolicBp',p_systolic_bp,'diastolicBp',p_diastolic_bp,'heartRate',p_heart_rate,'context',coalesce(p_context,''),'growth',p_growth);
  insert into public.physical_health_measurements(patient_id,observed_on,height_cm,weight_kg,systolic_bp,diastolic_bp,heart_rate,bmi,age_months,height_z,height_percentile,weight_z,weight_percentile,bmi_z,bmi_percentile,calculation_provenance,growth_reference,context,contributor_id,source_kind,source_record_key,source_snapshot)
  values(p_patient_id,p_observed_on,p_height_cm,p_weight_kg,p_systolic_bp,p_diastolic_bp,p_heart_rate,calculated_bmi,nullif(p_growth->>'ageMonths','')::numeric,
    nullif(p_growth#>>'{height,z}','')::numeric,nullif(p_growth#>>'{height,percentile}','')::numeric,nullif(p_growth#>>'{weight,z}','')::numeric,nullif(p_growth#>>'{weight,percentile}','')::numeric,
    nullif(p_growth#>>'{bmi,z}','')::numeric,nullif(p_growth#>>'{bmi,percentile}','')::numeric,
    jsonb_build_object('bmiMethod',case when calculated_bmi is null then 'not_calculated' else 'weight_kg / height_m^2' end,'growth',p_growth,'interpretation','none'),p_growth,coalesce(p_context,''),auth.uid(),'clinician_entry',gen_random_uuid()::text,snapshot) returning id into result;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'physical_health_recorded',jsonb_build_object('record_id',result,'growth_reference',p_growth->'bmi'->>'referenceId'));
  return result;
end; $$;
revoke all on function public.record_physical_health(uuid,date,numeric,numeric,smallint,smallint,smallint,text,jsonb) from public, anon;
grant execute on function public.record_physical_health(uuid,date,numeric,numeric,smallint,smallint,smallint,text,jsonb) to authenticated;
