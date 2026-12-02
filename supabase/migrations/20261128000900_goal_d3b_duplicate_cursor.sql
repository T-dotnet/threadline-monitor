-- Goal D3B duplicate-origin cursor progression.

do $migration$
declare
  prior_definition text;
  corrected_definition text;
  prior_branch text:='update public.sync_inbox set status=''committed'',lease_id=null,lease_expires_at=null,committed_at=clock_timestamp(),acknowledgement_status=''duplicate'',acknowledgement_reason=''origin_version_already_received'' where id=inbox.id;
    return result;';
  corrected_branch text:='update public.sync_inbox set status=''committed'',lease_id=null,lease_expires_at=null,committed_at=clock_timestamp(),acknowledgement_status=''duplicate'',acknowledgement_reason=''origin_version_already_received'' where id=inbox.id;
    update public.product_connections set feed_cursor=greatest(feed_cursor,inbox.seq),last_successful_sync_at=clock_timestamp(),failure_since=null where id=connection.id;
    return result;';
begin
  select pg_get_functiondef('public.commit_thread_item(uuid,jsonb,jsonb,jsonb)'::regprocedure)
    into prior_definition;
  if position(prior_branch in prior_definition)=0 then
    raise exception 'unexpected duplicate commit branch';
  end if;
  corrected_definition:=replace(prior_definition,prior_branch,corrected_branch);
  if corrected_definition=prior_definition or position('feed_cursor=greatest(feed_cursor,inbox.seq)' in corrected_definition)=0 then
    raise exception 'duplicate cursor correction failed';
  end if;
  execute corrected_definition;
end;
$migration$;

with committed as (
  select connection_id,max(seq) as committed_cursor,max(committed_at) as last_commit
  from public.sync_inbox
  where status='committed'
  group by connection_id
)
update public.product_connections connection
set feed_cursor=greatest(connection.feed_cursor,committed.committed_cursor),
    last_successful_sync_at=greatest(connection.last_successful_sync_at,committed.last_commit),
    failure_since=null
from committed
where connection.id=committed.connection_id and connection.feed_cursor<committed.committed_cursor;
