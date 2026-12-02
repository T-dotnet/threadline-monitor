do $presentation$
begin
  if exists (
    select 1
    from public.patients
    where id = 'c41991c5-4384-4c25-b248-0792f7e18bc3'
      and is_synthetic = true
  ) then
    insert into public.patient_actions (
      id,
      patient_id,
      title,
      detail,
      due_date,
      status,
      audience,
      created_at
    ) values (
      '8e09100b-1ca7-482c-ab19-4b7c9dd97ad1',
      'c41991c5-4384-4c25-b248-0792f7e18bc3',
      'Prepare Priya''s planned review',
      'Review the latest parent and teacher contributions before the next appointment.',
      '2026-11-25',
      'open',
      'clinician',
      '2026-11-25T08:30:00.000Z'
    )
    on conflict (id) do update set
      title = excluded.title,
      detail = excluded.detail,
      due_date = excluded.due_date,
      status = excluded.status,
      audience = excluded.audience;
  end if;
end
$presentation$;
