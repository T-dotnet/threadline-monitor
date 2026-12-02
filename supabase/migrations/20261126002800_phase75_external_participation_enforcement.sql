-- Phase 7.5 closes a defence-in-depth gap between the external collection UI
-- and the database boundary. Participation notices must be acknowledged at the
-- server boundary and cannot be bypassed with a direct RPC call.
create or replace function public.start_invited_measurement_session(p_token text, p_assistance jsonb) returns uuid
language plpgsql security definer set search_path = '' as $$
declare invitation_row public.collection_invitations%rowtype; request_row public.measurement_requests%rowtype; definition_row public.instrument_definitions%rowtype; result uuid;
begin
  invitation_row := private.invitation_for_token(p_token);
  if invitation_row.id is null or invitation_row.revoked_at is not null or invitation_row.used_at is not null or invitation_row.expires_at <= now() then raise exception 'invitation is invalid or unavailable' using errcode = '42501'; end if;
  if p_assistance is null or jsonb_typeof(p_assistance) <> 'object' then raise exception 'participation context must be an object'; end if;
  if invitation_row.recipient_role = 'teacher' and coalesce((p_assistance->>'participationNoticeAcknowledged')::boolean, false) is not true then
    raise exception 'teacher participation notice acknowledgement is required' using errcode = '42501';
  end if;
  if invitation_row.recipient_role = 'child' and (
    coalesce((p_assistance->>'assentConfirmed')::boolean, false) is not true
    or coalesce((p_assistance->>'sharingAcknowledged')::boolean, false) is not true
    or coalesce(jsonb_typeof(p_assistance->'assistanceProvided'), '') <> 'boolean'
  ) then raise exception 'child assent, sharing acknowledgement and assistance status are required' using errcode = '42501'; end if;
  select * into request_row from public.measurement_requests where id = invitation_row.request_id for update;
  if request_row.status not in ('issued', 'pending', 'in_progress', 'overdue') then raise exception 'request is not open'; end if;
  select id into result from public.measurement_sessions where invitation_id = invitation_row.id and status in ('draft', 'in_progress');
  if result is not null then return result; end if;
  select * into definition_row from public.instrument_definitions where id = request_row.instrument_definition_id and is_active;
  if definition_row.id is null or not ((definition_row.definition->'eligibleInformants') ? invitation_row.recipient_role) then raise exception 'active eligible definition not found'; end if;
  insert into public.measurement_sessions(patient_id, request_id, instrument_key, instrument_version, definition_hash, definition_snapshot,
    informant, contributor_id, invitation_id, contributor_label, assistance, context)
    values (request_row.patient_id, request_row.id, request_row.instrument_key, request_row.instrument_version, definition_row.content_hash, definition_row.definition,
      invitation_row.recipient_role, null, invitation_row.id, 'Invited ' || invitation_row.recipient_role, p_assistance, jsonb_build_object('source', 'scoped_invitation', 'purpose', request_row.request_kind)) returning id into result;
  update public.measurement_requests set status = 'in_progress' where id = request_row.id;
  insert into public.audit_events(actor_id, patient_id, action, detail) values
    (null, request_row.patient_id, 'invited_measurement_started', jsonb_build_object('invitation_id', invitation_row.id, 'session_id', result, 'recipient_role', invitation_row.recipient_role, 'participation_context_recorded', true));
  return result;
end; $$;

revoke all on function public.start_invited_measurement_session(text,jsonb) from public;
grant execute on function public.start_invited_measurement_session(text,jsonb) to anon,authenticated;
