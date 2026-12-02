-- Goal D3B source disconnection accountability.

do $migration$
declare
  prior_definition text;
  corrected_definition text;
  prior_update text:='update public.external_subject_links set status=''revoked'',revoked_at=clock_timestamp() where id=connection.external_subject_link_id and status=''active'';';
  corrected_update text:='update public.external_subject_links set status=''revoked'',revoked_at=clock_timestamp(),revoked_by=connection.established_by,revocation_reason=left(coalesce(control->>''reason'',''Disconnected at source''),500) where id=connection.external_subject_link_id and status=''active'';';
begin
  select pg_get_functiondef('public.commit_thread_control_event(uuid)'::regprocedure)
    into prior_definition;
  if position(prior_update in prior_definition)=0 then
    raise exception 'unexpected commit_thread_control_event link update';
  end if;
  corrected_definition:=replace(prior_definition,prior_update,corrected_update);
  if corrected_definition=prior_definition or position('revoked_by=connection.established_by' in corrected_definition)=0 then
    raise exception 'link revocation actor correction failed';
  end if;
execute corrected_definition;
end;
$migration$;
