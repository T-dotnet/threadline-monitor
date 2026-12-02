create or replace function private.enforce_evidence_document_patient_binding() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if not exists(
    select 1 from public.evidence_imports
    where id=new.evidence_import_id and patient_id=new.patient_id
  ) then
    raise exception 'evidence import patient binding mismatch' using errcode='23514';
  end if;
  return new;
end; $$;

drop trigger if exists evidence_document_patient_binding on public.evidence_import_documents;
create trigger evidence_document_patient_binding
before insert or update on public.evidence_import_documents
for each row execute function private.enforce_evidence_document_patient_binding();
