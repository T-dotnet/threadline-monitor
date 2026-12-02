-- MON-009 governed RCADS-25 scoring support.
-- Licensed questionnaire wording and norm values are supplied through the restricted definition pipeline and are not stored in Git.

create or replace function public.start_measurement_session(
  p_patient_id uuid, p_request_id uuid, p_informant text, p_context jsonb default '{}'::jsonb
) returns uuid language plpgsql security definer set search_path = '' as $$
declare result uuid; request_row public.measurement_requests%rowtype; definition_row public.instrument_definitions%rowtype; actor_role public.user_role;
begin
  if not private.can_access_patient(p_patient_id) then raise exception 'patient access denied' using errcode = '42501'; end if;
  select role into actor_role from public.profiles where id = auth.uid();
  select * into request_row from public.measurement_requests where id = p_request_id and patient_id = p_patient_id;
  if request_row.id is null or request_row.status not in ('issued', 'pending', 'in_progress', 'overdue') then raise exception 'eligible measurement request not found'; end if;
  if request_row.respondent <> p_informant then raise exception 'informant does not match request'; end if;
  if actor_role = 'family' and p_informant <> 'parent' then raise exception 'family accounts can complete parent requests only' using errcode = '42501'; end if;
  if actor_role = 'admin' then raise exception 'administrators cannot contribute patient measurements' using errcode = '42501'; end if;
  select * into definition_row from public.instrument_definitions where id = request_row.instrument_definition_id and is_active;
  if definition_row.id is null then raise exception 'active instrument definition not found'; end if;
  if not ((definition_row.definition->'eligibleInformants') ? p_informant) then raise exception 'informant is not eligible for this definition'; end if;
  if definition_row.definition#>>'{scoring,method}' = 'rcads25_raw_tscore' then
    if p_context#>>'{rcads25Norm,gradeBand}' not in ('3-4','5-6','7-8','9-10','11-12')
      or p_context#>>'{rcads25Norm,normGender}' not in ('boys','girls') then
      raise exception 'RCADS-25 requires a confirmed grade band and published norm reference group';
    end if;
  end if;
  select id into result from public.measurement_sessions where request_id = p_request_id and status in ('draft', 'in_progress');
  if result is not null then
    if not exists (select 1 from public.measurement_sessions where id = result and contributor_id = auth.uid() and invitation_id is null) then raise exception 'open session belongs to another contributor' using errcode = '42501'; end if;
    return result;
  end if;
  insert into public.measurement_sessions(patient_id, request_id, instrument_key, instrument_version, definition_hash, definition_snapshot, informant, contributor_id, context)
    values (p_patient_id, p_request_id, request_row.instrument_key, request_row.instrument_version, definition_row.content_hash, definition_row.definition, p_informant, auth.uid(), p_context || jsonb_build_object('source', 'monitor_questionnaire')) returning id into result;
  update public.measurement_requests set status = 'in_progress' where id = p_request_id;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), p_patient_id, 'measurement_session_started', jsonb_build_object('session_id', result, 'request_id', p_request_id, 'informant', p_informant, 'scoring_context_recorded', definition_row.definition#>>'{scoring,method}' = 'rcads25_raw_tscore'));
  return result;
end; $$;

create or replace function private.calculate_measurement_score(p_session_id uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  session_row public.measurement_sessions%rowtype; method text; decimals integer; domain jsonb; output jsonb;
  key text; label text; operation text; minimum_answered integer; threshold numeric; item_count integer;
  answer_count integer; calculated numeric; result_values jsonb := '{}'::jsonb; result_counts jsonb := '{}'::jsonb;
  rcads jsonb; norm_table jsonb; grade_band text; norm_gender text;
  depression_count integer; anxiety_count integer; depression_total integer; anxiety_total integer;
  depression_sum numeric; anxiety_sum numeric; depression_raw integer; anxiety_raw integer; total_raw integer;
  depression_missing integer; anxiety_missing integer;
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
      if answer_count < coalesce((session_row.definition_snapshot#>>'{scoring,minimumAnsweredPerDomain}')::integer, item_count) then raise exception '% does not contain enough answered items to score', label; end if;
      result_values := result_values || jsonb_build_object(key, round(calculated, decimals));
      result_counts := result_counts || jsonb_build_object(key, answer_count);
    end loop;
  elsif method = 'configured_aggregates' then
    for output in select value from jsonb_array_elements(session_row.definition_snapshot#>'{scoring,outputs}') loop
      key := output->>'key'; label := output->>'label'; operation := output->>'operation';
      minimum_answered := coalesce((output->>'minimumAnswered')::integer, 1);
      threshold := nullif(output->>'threshold','')::numeric;
      select count(r.id), case operation
        when 'mean' then avg((r.raw_value#>>'{}')::numeric)
        when 'sum' then sum((r.raw_value#>>'{}')::numeric)
        when 'count_gte' then count(*) filter (where (r.raw_value#>>'{}')::numeric >= threshold)::numeric
        when 'value' then max((r.raw_value#>>'{}')::numeric)
        else null end
      into answer_count, calculated
      from jsonb_array_elements_text(output->'itemKeys') requested(item_key)
      join public.measurement_responses r on r.session_id = p_session_id and r.item_key = requested.item_key
        and r.state = 'answered' and jsonb_typeof(r.raw_value) = 'number';
      if answer_count < minimum_answered then raise exception '% does not contain enough answered items to score', label; end if;
      if answer_count = 0 then calculated := null; end if;
      result_counts := result_counts || jsonb_build_object(key, answer_count);
      if calculated is not null then result_values := result_values || jsonb_build_object(key, round(calculated, decimals)); end if;
    end loop;
  elsif method = 'rcads25_raw_tscore' then
    rcads := session_row.definition_snapshot#>'{scoring,rcads25}';
    depression_total := jsonb_array_length(rcads->'depressionItemKeys');
    anxiety_total := jsonb_array_length(rcads->'anxietyItemKeys');
    select count(r.id), coalesce(sum((r.raw_value#>>'{}')::numeric),0) into depression_count, depression_sum
      from jsonb_array_elements_text(rcads->'depressionItemKeys') requested(item_key)
      join public.measurement_responses r on r.session_id=p_session_id and r.item_key=requested.item_key and r.state='answered' and jsonb_typeof(r.raw_value)='number';
    select count(r.id), coalesce(sum((r.raw_value#>>'{}')::numeric),0) into anxiety_count, anxiety_sum
      from jsonb_array_elements_text(rcads->'anxietyItemKeys') requested(item_key)
      join public.measurement_responses r on r.session_id=p_session_id and r.item_key=requested.item_key and r.state='answered' and jsonb_typeof(r.raw_value)='number';
    depression_missing := depression_total - depression_count;
    anxiety_missing := anxiety_total - anxiety_count;
    if depression_missing > (rcads#>>'{missingPolicy,depressionMaximumMissing}')::integer then raise exception 'RCADS-25 depression scale has too many missing responses to score'; end if;
    if anxiety_missing > (rcads#>>'{missingPolicy,anxietyMaximumMissing}')::integer then raise exception 'RCADS-25 anxiety scale has too many missing responses to score'; end if;
    depression_raw := round(depression_sum / depression_count * depression_total)::integer;
    anxiety_raw := round(anxiety_sum / anxiety_count * anxiety_total)::integer;
    total_raw := depression_raw + anxiety_raw;
    grade_band := session_row.context#>>'{rcads25Norm,gradeBand}';
    norm_gender := session_row.context#>>'{rcads25Norm,normGender}';
    select value into norm_table from jsonb_array_elements(rcads#>'{standardisation,tables}')
      where value->>'gradeBand'=grade_band and value->>'normGender'=norm_gender;
    if norm_table is null then raise exception 'confirmed RCADS-25 norm reference is unavailable'; end if;
    result_values := jsonb_build_object(
      'depression_raw',depression_raw,'anxiety_raw',anxiety_raw,'total_raw',total_raw,
      'depression_t',jsonb_array_element_text(norm_table->'depression',depression_raw)::integer,
      'anxiety_t',jsonb_array_element_text(norm_table->'anxiety',anxiety_raw)::integer,
      'total_t',jsonb_array_element_text(norm_table->'total',total_raw)::integer
    );
    result_counts := jsonb_build_object('depression_raw',depression_count,'anxiety_raw',anxiety_count,'total_raw',depression_count+anxiety_count);
    return jsonb_build_object('values',result_values,'counts',result_counts,'method',method,'provenance',jsonb_build_object(
      'standardisation_reference_id',rcads#>>'{standardisation,referenceId}',
      'standardisation_version',rcads#>>'{standardisation,version}',
      'grade_band',grade_band,'norm_gender',norm_gender,
      'missing_responses',jsonb_build_object('depression',depression_missing,'anxiety',anxiety_missing,'total',depression_missing+anxiety_missing),
      'missing_as_zero',false,'interpretation','none'));
  else
    raise exception 'definition has no supported scoring methodology';
  end if;
  return jsonb_build_object('values',result_values,'counts',result_counts,'method',method,'provenance',jsonb_build_object('missing_as_zero',false));
end; $$;
revoke all on function private.calculate_measurement_score(uuid) from public, anon, authenticated;

create or replace function public.submit_measurement_session(p_session_id uuid, p_observed_on date) returns uuid
language plpgsql security definer set search_path = '' as $$
declare session_row public.measurement_sessions%rowtype; missing_count integer; result_id uuid; score jsonb; method text;
begin
  select * into session_row from public.measurement_sessions where id = p_session_id for update;
  if session_row.id is null or session_row.invitation_id is not null or not private.can_access_patient(session_row.patient_id) or session_row.contributor_id is distinct from auth.uid() then raise exception 'measurement session access denied' using errcode = '42501'; end if;
  if session_row.status not in ('draft', 'in_progress') then raise exception 'measurement session cannot be submitted'; end if;
  method := session_row.definition_snapshot#>>'{scoring,method}';
  if method = 'rcads25_raw_tscore' then
    select count(*) into missing_count from jsonb_array_elements(session_row.definition_snapshot->'items') item
      where not exists (select 1 from public.measurement_responses r where r.session_id=p_session_id and r.item_key=item->>'key' and r.state in ('answered','nil','not_collected'));
  else
    select count(*) into missing_count from jsonb_array_elements(session_row.definition_snapshot->'items') item
      where not exists (select 1 from public.measurement_responses r where r.session_id = p_session_id and r.item_key = item->>'key')
        or ((item->>'required')::boolean and not exists (select 1 from public.measurement_responses r where r.session_id = p_session_id and r.item_key = item->>'key' and r.state = 'answered'));
  end if;
  if missing_count > 0 then raise exception 'all items require an answer or an explicit permitted missing-response state; missing responses are never scored as zero'; end if;
  score := private.calculate_measurement_score(p_session_id);
  insert into public.measurement_results(session_id,patient_id,instrument_key,instrument_version,informant,observed_on,scoring_key,scoring_version,values,answered_counts,calculation_provenance)
  values(p_session_id,session_row.patient_id,session_row.instrument_key,session_row.instrument_version,session_row.informant,p_observed_on,
    session_row.definition_snapshot#>>'{scoring,key}',session_row.definition_snapshot#>>'{scoring,version}',score->'values',score->'counts',
    jsonb_build_object('method',score->>'method','definition_hash',session_row.definition_hash,'session_id',p_session_id,'calculated_at',now(),'missing_as_zero',false)||coalesce(score->'provenance','{}'::jsonb)) returning id into result_id;
  update public.measurement_sessions set status='submitted',submitted_at=now(),saved_at=now(),context=context||jsonb_build_object('observedOn',p_observed_on) where id=p_session_id;
  update public.measurement_requests set status='completed',completed_at=now() where id=session_row.request_id;
  insert into public.timeline_events(patient_id,occurred_at,title,detail,source_label) values(session_row.patient_id,now(),'Measurement submitted',session_row.instrument_key||' response submitted by '||session_row.informant||'.','Threadline Monitor');
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),session_row.patient_id,'measurement_session_submitted',jsonb_build_object('session_id',p_session_id,'result_id',result_id,'definition_hash',session_row.definition_hash,'scoring_method',method));
  return result_id;
end; $$;

create or replace function private.enforce_rcads25_collection_boundary() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.invitation_id is not null and new.definition_snapshot#>>'{scoring,method}' = 'rcads25_raw_tscore' then
    raise exception 'RCADS-25 is not available through anonymous invitations' using errcode = '42501';
  end if;
  return new;
end; $$;
revoke all on function private.enforce_rcads25_collection_boundary() from public, anon, authenticated;

create trigger measurement_sessions_rcads25_collection_boundary
before insert or update of invitation_id, definition_snapshot on public.measurement_sessions
for each row execute function private.enforce_rcads25_collection_boundary();

revoke all on function public.start_measurement_session(uuid,uuid,text,jsonb), public.submit_measurement_session(uuid,date) from public, anon;
grant execute on function public.start_measurement_session(uuid,uuid,text,jsonb), public.submit_measurement_session(uuid,date) to authenticated;
