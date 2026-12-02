drop policy if exists evidence_read on public.evidence_imports;
create policy evidence_read on public.evidence_imports for select to authenticated using (
  private.can_access_patient(patient_id)
  and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved')
);

drop policy if exists evidence_import_items_read on public.evidence_import_items;
create policy evidence_import_items_read on public.evidence_import_items for select to authenticated using (
  private.can_access_patient(patient_id)
  and exists(select 1 from public.profiles where id=auth.uid() and role='clinician' and status='approved')
);
