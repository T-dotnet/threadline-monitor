-- Goal D3B receiver disconnection column correction.

do $migration$
declare
  prior_definition text;
  corrected_definition text;
begin
  select pg_get_functiondef('public.commit_thread_control_event(uuid)'::regprocedure)
    into prior_definition;
  if position('disconnected_reason=' in prior_definition)=0 then
    raise exception 'unexpected commit_thread_control_event definition';
  end if;
  corrected_definition:=replace(prior_definition,'disconnected_reason=','disconnect_reason=');
  if corrected_definition=prior_definition or position('disconnected_reason=' in corrected_definition)>0 then
    raise exception 'disconnect column correction failed';
  end if;
execute corrected_definition;
end;
$migration$;
