-- The Phase 1 patient creator predated the expanded Phase 3 request lifecycle.
-- Keep the public workflow usable by creating valid pending requests with the
-- current governed definition and provenance fields.
create or replace function public.create_synthetic_patient(p_given_name text, p_age smallint) returns uuid
language plpgsql security definer set search_path = '' as $$
declare result uuid; actor public.profiles%rowtype; definition_row public.instrument_definitions%rowtype;
begin
  select * into actor from public.profiles where id = auth.uid();
  if actor.role <> 'clinician' or actor.status <> 'approved' then raise exception 'approved clinician access required' using errcode = '42501'; end if;
  if btrim(p_given_name) = '' or p_age not between 1 and 17 then raise exception 'invalid synthetic patient input'; end if;
  select * into definition_row from public.instrument_definitions where instrument_key = 'swan' and instrument_version = 'phenx-px121502' and is_active;
  if definition_row.id is null then raise exception 'active interim SWAN definition is unavailable'; end if;
  insert into public.patients(given_name, birth_year, date_of_birth, tracking_mode, created_by, next_review_date)
    values (btrim(p_given_name), extract(year from current_date)::smallint - p_age, make_date(extract(year from current_date)::integer - p_age, 7, 1), 'clinician_connected', auth.uid(), current_date + 14) returning id into result;
  insert into public.care_relationships(patient_id, clinician_id, care_role) values (result, auth.uid(), 'lead_clinician');
  insert into public.patient_actions(patient_id, title, detail, due_date, audience) values
    (result, 'Prepare the next review', 'Check outstanding responses before the review.', current_date + 14, 'clinician');
  insert into public.timeline_events(patient_id, occurred_at, title, detail, source_label) values
    (result, now(), 'Synthetic record created', 'A synthetic patient record and lead clinician relationship were created.', 'System record');
  insert into public.measurement_requests(patient_id, instrument_key, instrument_version, display_name, respondent, status, due_date, instrument_definition_id, request_kind, issued_at, created_by) values
    (result, definition_row.instrument_key, definition_row.instrument_version, definition_row.display_name, 'parent', 'pending', current_date + 5, definition_row.id, 'ad_hoc', now(), auth.uid()),
    (result, definition_row.instrument_key, definition_row.instrument_version, definition_row.display_name, 'teacher', 'pending', current_date + 5, definition_row.id, 'ad_hoc', now(), auth.uid());
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (auth.uid(), result, 'synthetic_patient_created', jsonb_build_object('age', p_age, 'definition_id', definition_row.id, 'request_status', 'pending'));
  return result;
end; $$;

revoke all on function public.create_synthetic_patient(text,smallint) from public,anon;
grant execute on function public.create_synthetic_patient(text,smallint) to authenticated;
