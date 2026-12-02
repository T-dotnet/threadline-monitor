-- MON-004 E18b append-only personalised goal lifecycle.

create table public.personalised_goal_status_events (
  id uuid primary key default gen_random_uuid(),
  goal_id uuid not null references public.personalised_goals(id) on delete restrict,
  patient_id uuid not null references public.patients(id) on delete restrict,
  sequence integer not null check (sequence > 0),
  from_status text not null check (from_status in ('active','achieved','paused','closed')),
  to_status text not null check (to_status in ('active','achieved','paused','closed')),
  reason text not null default '',
  actor_id uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  unique(goal_id, sequence)
);

create index personalised_goal_status_events_patient_idx
  on public.personalised_goal_status_events(patient_id, created_at desc);
alter table public.personalised_goal_status_events enable row level security;
create policy personalised_goal_status_events_read on public.personalised_goal_status_events
  for select to authenticated using (private.can_access_patient(patient_id));
revoke all on public.personalised_goal_status_events from public, anon, authenticated;
grant select on public.personalised_goal_status_events to authenticated;
create trigger personalised_goal_status_events_immutable
  before update or delete on public.personalised_goal_status_events
  for each row execute function private.prevent_longitudinal_change();

create function public.transition_personalised_goal_status(
  p_goal_id uuid,
  p_to_status text,
  p_reason text default ''
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  goal public.personalised_goals%rowtype;
  current_status text;
  next_sequence integer;
  result uuid;
begin
  select * into goal from public.personalised_goals where id = p_goal_id for update;
  if goal.id is null then raise exception 'goal not found' using errcode = 'P0002'; end if;
  perform private.require_patient_writer(goal.patient_id, true);
  if p_to_status not in ('active','achieved','paused','closed') then raise exception 'invalid goal status'; end if;

  select to_status, sequence into current_status, next_sequence
  from public.personalised_goal_status_events
  where goal_id = goal.id order by sequence desc limit 1;
  current_status := coalesce(current_status, goal.status);
  next_sequence := coalesce(next_sequence, 0) + 1;
  if current_status = p_to_status then raise exception 'goal is already in the requested status'; end if;
  if not (
    (current_status = 'active' and p_to_status in ('achieved','paused','closed'))
    or (current_status = 'paused' and p_to_status in ('active','achieved','closed'))
    or (current_status = 'achieved' and p_to_status = 'active')
    or (current_status = 'closed' and p_to_status = 'active')
  ) then raise exception 'invalid goal status transition'; end if;

  insert into public.personalised_goal_status_events(
    goal_id, patient_id, sequence, from_status, to_status, reason, actor_id
  ) values(
    goal.id, goal.patient_id, next_sequence, current_status, p_to_status,
    btrim(coalesce(p_reason, '')), auth.uid()
  ) returning id into result;
  insert into public.audit_events(actor_id, patient_id, action, detail)
  values(auth.uid(), goal.patient_id, 'personalised_goal_status_changed', jsonb_build_object(
    'goal_id', goal.id,
    'event_id', result,
    'sequence', next_sequence,
    'from_status', current_status,
    'to_status', p_to_status,
    'reason', btrim(coalesce(p_reason, '')),
    'original_goal_preserved', true,
    'progress_preserved', true
  ));
  return result;
end; $$;

revoke all on function public.transition_personalised_goal_status(uuid,text,text) from public, anon;
grant execute on function public.transition_personalised_goal_status(uuid,text,text) to authenticated;
