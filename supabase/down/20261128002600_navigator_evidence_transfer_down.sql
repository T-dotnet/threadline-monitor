do $$ begin
  if to_regclass('storage.objects') is not null then
    execute 'drop policy if exists navigator_evidence_report_read on storage.objects';
    execute 'delete from storage.objects where bucket_id=''navigator-evidence-reports''';
  end if;
end $$;
delete from storage.buckets where id='navigator-evidence-reports';
drop trigger if exists evidence_document_patient_binding on public.evidence_import_documents;
drop function if exists private.enforce_evidence_document_patient_binding();
drop function if exists public.cancel_navigator_transfer_request(uuid);
drop function if exists public.commit_navigator_import(uuid,jsonb,text);
drop function if exists public.fail_navigator_import(uuid,text);
drop function if exists public.stage_navigator_import(uuid,uuid,uuid,text,text,integer,text,jsonb,jsonb);
drop function if exists public.create_navigator_transfer_request(uuid,text);
drop table if exists public.evidence_import_instrument_definitions;
drop table if exists public.evidence_import_documents;
drop table if exists public.navigator_import_attempts;
drop table if exists public.navigator_transfer_requests;
drop type if exists public.navigator_attempt_state;
drop type if exists public.navigator_transfer_state;
alter table public.evidence_import_items drop column if exists visibility;
alter table public.patients drop constraint if exists patients_birth_year_matches_dob;
alter table public.patients drop column if exists date_of_birth;
