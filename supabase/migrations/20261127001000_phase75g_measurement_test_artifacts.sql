-- Preserve synthetic regression results without presenting them as current
-- showcase clinical measurements or conflating distinct rater identities.
alter table public.measurement_result_corrections
  drop constraint if exists measurement_result_corrections_correction_type_check,
  drop constraint if exists measurement_result_corrections_check,
  alter column canonical_result_id drop not null,
  add constraint measurement_result_corrections_kind check (correction_type in ('duplicate','test_artifact')),
  add constraint measurement_result_corrections_source check (
    (correction_type='duplicate' and canonical_result_id is not null and result_id<>canonical_result_id)
    or (correction_type='test_artifact' and canonical_result_id is null)
  );

create function public.mark_synthetic_measurement_test_artifact(p_result_id uuid,p_reason text) returns uuid
language plpgsql security definer set search_path='' as $$
declare source_row public.measurement_results%rowtype; patient_row public.patients%rowtype; result uuid;
begin
  select * into source_row from public.measurement_results where id=p_result_id;
  if source_row.id is null then raise exception 'measurement result not found' using errcode='P0002'; end if;
  perform private.require_patient_writer(source_row.patient_id,false);
  select * into patient_row from public.patients where id=source_row.patient_id;
  if not patient_row.is_synthetic then raise exception 'correction is restricted to synthetic records' using errcode='42501'; end if;
  if btrim(coalesce(p_reason,''))='' then raise exception 'correction reason required'; end if;
  insert into public.measurement_result_corrections(patient_id,result_id,canonical_result_id,correction_type,reason,corrected_by)
  values(source_row.patient_id,p_result_id,null,'test_artifact',btrim(p_reason),auth.uid())
  on conflict(result_id) do nothing returning id into result;
  if result is not null then
    insert into public.audit_events(actor_id,patient_id,action,detail)
    values(auth.uid(),source_row.patient_id,'measurement_result_marked_test_artifact',jsonb_build_object('correction_id',result,'result_id',p_result_id,'reason',btrim(p_reason),'source_result_retained',true,'rater_identity_preserved',true));
  end if;
  return result;
end; $$;

revoke all on function public.mark_synthetic_measurement_test_artifact(uuid,text) from public,anon;
grant execute on function public.mark_synthetic_measurement_test_artifact(uuid,text) to authenticated;
