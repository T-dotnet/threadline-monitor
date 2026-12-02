do $presentation$
begin
  if exists (select 1 from public.patients where id = 'c41991c5-4384-4c25-b248-0792f7e18bc3') then
    update public.patients
    set next_review_date = '2026-11-25'
    where id = 'c41991c5-4384-4c25-b248-0792f7e18bc3'
      and is_synthetic = true;
  end if;
end
$presentation$;
