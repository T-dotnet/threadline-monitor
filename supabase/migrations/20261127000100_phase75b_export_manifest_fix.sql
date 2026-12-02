-- Qualify the structured export manifest variable after the Phase 7.5B wrapper.
create or replace function public.create_patient_data_export(p_patient_id uuid) returns jsonb language plpgsql security definer set search_path='' as $$
declare actor public.profiles%rowtype; payload jsonb; filtered_sessions jsonb; filtered_results jsonb; manifest_value jsonb; checksum_value text; export_id uuid;
begin
  select * into actor from public.profiles where id=auth.uid();
  if actor.id is null or not private.can_access_patient(p_patient_id) then raise exception 'patient export access denied' using errcode='42501'; end if;
  if actor.role='family' and private.latest_consent_decision(p_patient_id,auth.uid(),'data_export')<>'granted' then raise exception 'current structured export authorisation is required' using errcode='42501'; end if;
  if actor.role='clinician' and not private.patient_has_guardian_authorisation(p_patient_id,'data_export') then raise exception 'current guardian structured export authorisation is required' using errcode='42501'; end if;
  payload:=private.create_patient_data_export(p_patient_id);
  if actor.role='family' then
    select coalesce(jsonb_agg(item),'[]'::jsonb) into filtered_sessions from jsonb_array_elements(payload->'measurementSessions') item where item->>'informant'<>'teacher';
    select coalesce(jsonb_agg(item),'[]'::jsonb) into filtered_results from jsonb_array_elements(payload->'measurementResults') item where item->>'informant'<>'teacher';
    payload:=jsonb_set(jsonb_set(payload,'{measurementSessions}',filtered_sessions),'{measurementResults}',filtered_results);
    payload:=payload||jsonb_build_object('restrictedInformation',jsonb_build_object('teacherResponsesIncluded',false,'reason','Raw teacher contributions are restricted to authorised clinicians by default'));
  end if;
  manifest_value:=coalesce(payload->'manifest','{}'::jsonb)||jsonb_build_object('measurementSessions',jsonb_array_length(payload->'measurementSessions'),'measurementResults',jsonb_array_length(payload->'measurementResults'));
  payload:=jsonb_set(payload,'{manifest}',manifest_value);
  export_id:=(payload->>'exportId')::uuid;
  checksum_value:=encode(extensions.digest(convert_to((payload-'exportId'-'checksum')::text,'UTF8'),'sha256'),'hex');
  update public.data_export_records record set manifest=manifest_value,checksum=checksum_value where record.id=export_id and record.requested_by=auth.uid();
  payload:=payload||jsonb_build_object('checksum',checksum_value);
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),p_patient_id,'patient_data_export_authority_enforced',jsonb_build_object('requester_role',actor.role,'teacher_responses_included',actor.role='clinician'));
  return payload;
end; $$;
revoke all on function public.create_patient_data_export(uuid) from public,anon;
grant execute on function public.create_patient_data_export(uuid) to authenticated;
