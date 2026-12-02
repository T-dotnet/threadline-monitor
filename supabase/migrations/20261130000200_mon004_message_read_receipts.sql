-- MON-004 persistent per-user message read state.

create table public.care_message_read_receipts (
  id uuid primary key default gen_random_uuid(),
  thread_id uuid not null references public.care_communication_threads(id) on delete cascade,
  patient_id uuid not null references public.patients(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  read_through_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(thread_id, user_id)
);

create index care_message_read_receipts_user_idx
  on public.care_message_read_receipts(user_id, patient_id, updated_at desc);
alter table public.care_message_read_receipts enable row level security;
create policy care_message_read_receipts_read on public.care_message_read_receipts
  for select to authenticated using (
    user_id = auth.uid() and private.can_access_patient(patient_id)
  );
revoke all on public.care_message_read_receipts from public, anon, authenticated;
grant select on public.care_message_read_receipts to authenticated;

create function public.mark_care_communication_read(p_thread_id uuid) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  thread public.care_communication_threads%rowtype;
  latest_entry_at timestamptz;
  prior_read_at timestamptz;
  result uuid;
begin
  perform pg_advisory_xact_lock(hashtextextended(p_thread_id::text || ':' || coalesce(auth.uid()::text, ''), 42005));
  select * into thread from public.care_communication_threads where id = p_thread_id;
  if thread.id is null or not private.can_access_patient(thread.patient_id) then
    raise exception 'communication access denied' using errcode = '42501';
  end if;
  if not exists (
    select 1 from public.profiles
    where id = auth.uid() and role in ('clinician','family') and status in ('active','approved')
  ) then raise exception 'communication access denied' using errcode = '42501'; end if;
  select max(created_at) into latest_entry_at
  from public.care_communication_entries where thread_id = thread.id;
  if latest_entry_at is null then raise exception 'communication has no entries'; end if;

  select read_through_at into prior_read_at
  from public.care_message_read_receipts
  where thread_id = thread.id and user_id = auth.uid()
  for update;
  insert into public.care_message_read_receipts(thread_id, patient_id, user_id, read_through_at)
  values(thread.id, thread.patient_id, auth.uid(), latest_entry_at)
  on conflict(thread_id, user_id) do update
    set read_through_at = greatest(public.care_message_read_receipts.read_through_at, excluded.read_through_at),
        updated_at = case
          when excluded.read_through_at > public.care_message_read_receipts.read_through_at then now()
          else public.care_message_read_receipts.updated_at
        end
  returning id into result;

  if prior_read_at is null or latest_entry_at > prior_read_at then
    insert into public.audit_events(actor_id, patient_id, action, detail)
    values(auth.uid(), thread.patient_id, 'care_communication_read_state_advanced', jsonb_build_object(
      'thread_id', thread.id,
      'read_through_at', latest_entry_at,
      'acknowledged', false,
      'action_completed', false,
      'clinical_reviewed', false
    ));
  end if;
  return result;
end; $$;

revoke all on function public.mark_care_communication_read(uuid) from public, anon;
grant execute on function public.mark_care_communication_read(uuid) to authenticated;
