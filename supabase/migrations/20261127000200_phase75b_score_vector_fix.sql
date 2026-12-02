-- Allow the administrator-only score harness to exercise the production scorer
-- without granting administrators patient-record access.
create or replace function public.verify_measurement_scoring(p_patient_id uuid,p_definition_id uuid,p_informant text,p_responses jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare definition_row public.instrument_definitions%rowtype; temp_session uuid; response jsonb; calculated jsonb;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if not exists(select 1 from public.patients where id=p_patient_id and is_synthetic) then raise exception 'synthetic patient required'; end if;
  select * into definition_row from public.instrument_definitions where id=p_definition_id;
  if definition_row.id is null then raise exception 'instrument definition required'; end if;
  if p_informant not in ('parent','teacher','clinician','child') or not ((definition_row.definition->'eligibleInformants')?p_informant) then raise exception 'eligible informant required'; end if;
  if jsonb_typeof(p_responses)<>'array' then raise exception 'response array required'; end if;
  insert into public.measurement_sessions(patient_id,instrument_key,instrument_version,definition_hash,definition_snapshot,informant,contributor_id,status,context)
  values(p_patient_id,definition_row.instrument_key,definition_row.instrument_version,definition_row.content_hash,definition_row.definition,p_informant,auth.uid(),'draft','{"purpose":"admin_score_verification","temporary":true}'::jsonb) returning id into temp_session;
  for response in select value from jsonb_array_elements(p_responses) loop
    if not exists(select 1 from jsonb_array_elements(definition_row.definition->'items') item where item->>'key'=response->>'itemKey') then raise exception 'response item is not present in the definition'; end if;
    if response->>'state' not in ('answered','nil','not_applicable','not_collected') then raise exception 'invalid response state'; end if;
    if response->>'state'='answered' and response->'rawValue' is null then raise exception 'answered response requires a value'; end if;
    insert into public.measurement_responses(session_id,item_key,state,raw_value) values(temp_session,response->>'itemKey',(response->>'state')::public.response_state,case when response->>'state'='answered' then response->'rawValue' else null end);
  end loop;
  calculated:=private.calculate_measurement_score(temp_session);
  delete from public.measurement_responses where session_id=temp_session;
  delete from public.measurement_sessions where id=temp_session;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'measurement_scoring_vector_verified',jsonb_build_object('definition_id',p_definition_id,'definition_hash',definition_row.content_hash,'response_count',jsonb_array_length(p_responses),'calculated',calculated));
  return calculated;
end; $$;
revoke all on function public.verify_measurement_scoring(uuid,uuid,text,jsonb) from public,anon;
grant execute on function public.verify_measurement_scoring(uuid,uuid,text,jsonb) to authenticated;
