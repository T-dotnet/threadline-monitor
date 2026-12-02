-- Goal D3B item commit status variable disambiguation.
-- This guarded replacement preserves the already reviewed function body.

do $migration$
declare
  prior_definition text;
  corrected_definition text;
begin
  select pg_get_functiondef('public.commit_thread_item(uuid,jsonb,jsonb,jsonb)'::regprocedure)
    into prior_definition;
  if position('; clinical_status text;' in prior_definition)=0
    or position('clinical_status:=case' in prior_definition)=0
    or position(',clinical_status,p_item,' in prior_definition)=0
    or position('''clinical_status'',clinical_status,' in prior_definition)=0 then
    raise exception 'unexpected commit_thread_item definition';
  end if;
  corrected_definition:=replace(prior_definition,'; clinical_status text;','; v_clinical_status text;');
  corrected_definition:=replace(corrected_definition,'clinical_status:=case','v_clinical_status:=case');
  corrected_definition:=replace(corrected_definition,',clinical_status,p_item,',',v_clinical_status,p_item,');
  corrected_definition:=replace(corrected_definition,'''clinical_status'',clinical_status,','''clinical_status'',v_clinical_status,');
  if corrected_definition=prior_definition
    or position('v_clinical_status' in corrected_definition)=0
    or position(' clinical_status:=case' in corrected_definition)>0 then
    raise exception 'commit_thread_item status correction failed';
  end if;
execute corrected_definition;
end;
$migration$;
