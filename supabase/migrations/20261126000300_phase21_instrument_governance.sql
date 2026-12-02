alter table public.instrument_definitions
  add column family_key text not null default 'legacy',
  add column technical_status text not null default 'implemented' check (technical_status in ('planned', 'definition_in_progress', 'implemented', 'validated')),
  add column availability_scope text not null default 'unavailable' check (availability_scope in ('unavailable', 'synthetic_only', 'clinical')),
  add column release_date date,
  add column source_references jsonb not null default '[]'::jsonb check (jsonb_typeof(source_references) = 'array'),
  add column activated_at timestamptz,
  add column activated_by uuid references public.profiles(id) on delete restrict,
  add column deactivated_at timestamptz,
  add column deactivated_by uuid references public.profiles(id) on delete restrict;

create table public.instrument_catalogue (
  family_key text primary key,
  display_order smallint not null unique,
  full_name text not null,
  abbreviated_name text not null,
  measurement_domain text not null,
  purpose text not null,
  description text not null,
  eligible_informants jsonb not null default '[]'::jsonb check (jsonb_typeof(eligible_informants) = 'array'),
  age_groups jsonb not null default '[]'::jsonb check (jsonb_typeof(age_groups) = 'array'),
  intended_uses jsonb not null default '[]'::jsonb check (jsonb_typeof(intended_uses) = 'array'),
  technical_status text not null check (technical_status in ('planned', 'definition_in_progress', 'implemented', 'validated')),
  licensing_status text not null check (licensing_status in ('not_assessed', 'investigating', 'pending', 'approved_with_limits', 'approved', 'expired', 'not_permitted')),
  clinical_status text not null check (clinical_status in ('not_reviewed', 'pending', 'approved', 'restricted', 'suspended')),
  lifecycle_status text not null check (lifecycle_status in ('planned', 'draft_definition', 'synthetic_testing', 'pending_clinical_review', 'approved', 'active', 'suspended', 'retired')),
  availability text not null check (availability in ('unavailable', 'synthetic_only', 'clinical')),
  current_definition_version text,
  authoritative_source_url text,
  outstanding_issues jsonb not null default '[]'::jsonb check (jsonb_typeof(outstanding_issues) = 'array'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.instrument_licensing_records (
  id uuid primary key default gen_random_uuid(),
  family_key text not null references public.instrument_catalogue(family_key) on delete restrict,
  instrument_version text,
  copyright_owner text not null default '',
  official_source_url text not null default '',
  permission_status text not null check (permission_status in ('not_assessed', 'investigating', 'pending', 'approved_with_limits', 'approved', 'expired', 'not_permitted')),
  permission_request_id text,
  application_date date,
  approval_date date,
  approved_organisation text not null default '',
  approved_products jsonb not null default '[]'::jsonb check (jsonb_typeof(approved_products) = 'array'),
  approved_intended_uses jsonb not null default '[]'::jsonb check (jsonb_typeof(approved_intended_uses) = 'array'),
  approved_versions jsonb not null default '[]'::jsonb check (jsonb_typeof(approved_versions) = 'array'),
  approved_languages jsonb not null default '[]'::jsonb check (jsonb_typeof(approved_languages) = 'array'),
  digital_reproduction_rights text not null default '',
  scoring_rights text not null default '',
  commercial_use_rights text not null default '',
  modification_restrictions text not null default '',
  attribution_requirements text not null default '',
  geographic_restrictions text not null default '',
  expiry_or_renewal text not null default '',
  supporting_documents jsonb not null default '[]'::jsonb check (jsonb_typeof(supporting_documents) = 'array'),
  outstanding_questions jsonb not null default '[]'::jsonb check (jsonb_typeof(outstanding_questions) = 'array'),
  responsible_person text not null default '',
  last_verified_on date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (family_key, instrument_version)
);

alter table public.instrument_catalogue enable row level security;
alter table public.instrument_licensing_records enable row level security;

create policy instrument_catalogue_admin_read on public.instrument_catalogue for select to authenticated using (private.is_admin());
create policy instrument_licensing_admin_read on public.instrument_licensing_records for select to authenticated using (private.is_admin());

drop policy instrument_definitions_read on public.instrument_definitions;
create policy instrument_definitions_governed_read on public.instrument_definitions for select to authenticated
  using (private.is_admin() or (private.can_use_app() and is_active and availability_scope in ('synthetic_only', 'clinical')));

grant select on public.instrument_catalogue, public.instrument_licensing_records to authenticated;

insert into public.instrument_catalogue(family_key, display_order, full_name, abbreviated_name, measurement_domain, purpose, description, eligible_informants, age_groups, intended_uses, technical_status, licensing_status, clinical_status, lifecycle_status, availability, current_definition_version, authoritative_source_url, outstanding_issues) values
('snap5', 1, 'SNAP-5', 'SNAP-5', 'ADHD symptoms', 'Preferred long-term core ADHD symptom measurement.', 'Awaiting an authoritative definition, licensing agreement and confirmed scoring and longitudinal methodology.', '["parent","teacher"]', '["Authoritative age range pending"]', '["Screening where validated","Baseline","Longitudinal monitoring where validated"]', 'planned', 'pending', 'not_reviewed', 'planned', 'unavailable', null, null, '["Authoritative definition pending","Licensing agreement pending","Do not assume equivalence with SNAP-IV or SWAN"]'),
('swan', 2, 'Strengths and Weaknesses of ADHD Symptoms and Normal Behavior Scale', 'SWAN', 'ADHD-related behaviours and abilities', 'Interim core ADHD measure across a strengths-to-difficulties continuum.', 'The authorised interim definition is available only for the private synthetic demonstrator.', '["parent","teacher"]', '["Child under 18, subject to source conditions"]', '["Synthetic baseline","Synthetic longitudinal monitoring"]', 'validated', 'approved_with_limits', 'not_reviewed', 'synthetic_testing', 'synthetic_only', 'phenx-px121502', 'https://www.phenxtoolkit.org/protocols/view/121502', '["Confirm digital and wider-distribution rights before broader release","No clinical approval assigned"]'),
('rcads25', 3, 'Revised Children''s Anxiety and Depression Scale, 25-item version', 'RCADS-25', 'Emotional wellbeing', 'Measure anxiety and depressive symptoms where relevant to the child''s needs.', 'UCLA permission request 810 covers English Youth and Caregiver versions for EHR incorporation. No questionnaire content is stored in this catalogue release.', '["youth","caregiver"]', '["Typically ages 8 to 18; verify official version conditions"]', '["Electronic Health Record incorporation","Wellbeing measurement subject to confirmed Monitor coverage"]', 'planned', 'approved_with_limits', 'not_reviewed', 'planned', 'unavailable', null, 'https://rcads.ucla.edu/digitaladministrationresources', '["Confirm longitudinal Monitor use is within request 810","Import and validate UCLA digital definitions through code review","Authorise scoring and norm use separately"]'),
('sdq', 4, 'Strengths and Difficulties Questionnaire', 'SDQ', 'Broader psychosocial functioning', 'Periodic assessment of emotional, behavioural, peer and prosocial outcomes.', 'Metadata-only target. Authoritative versions, repeated-measurement suitability and digital rights require investigation.', '[]', '["Authoritative age ranges pending"]', '["Periodic psychosocial assessment"]', 'planned', 'investigating', 'not_reviewed', 'planned', 'unavailable', null, null, '["Digital reproduction and commercial-use permission pending","Scoring and eligible versions pending"]'),
('wfirsp', 5, 'Weiss Functional Impairment Rating Scale, Parent Report', 'WFIRS-P', 'Functional impairment', 'Measure real-world functioning across everyday life domains.', 'Metadata-only target. Administration, domain scoring and licensing must be confirmed before implementation.', '["parent"]', '["Authoritative age range pending"]', '["Functional baseline","Compatible longitudinal monitoring"]', 'planned', 'investigating', 'not_reviewed', 'planned', 'unavailable', null, null, '["Authoritative administration and scoring methodology pending","Licensing pending"]'),
('cgi', 6, 'Clinical Global Impression, Severity and Improvement', 'CGI-S / CGI-I', 'Clinical global assessment', 'Brief clinician-rated overall severity and improvement during structured reviews.', 'Metadata-only family containing two distinct clinician measures. Monitor will never generate these ratings automatically.', '["clinician"]', '["Clinical applicability requires review"]', '["Baseline severity","Structured review improvement rating"]', 'planned', 'investigating', 'not_reviewed', 'planned', 'unavailable', null, null, '["Authoritative definitions and usage rights pending","CGI-S and CGI-I must remain distinct","Reference point requirements pending"]'),
('pittsburgh_side_effects', 7, 'Pittsburgh Side Effects Rating Scale', 'Pittsburgh Side Effects', 'Treatment tolerability', 'Record potential treatment-related symptoms and tolerability without causal attribution.', 'Metadata-only target. Exact title, version, provenance, administration and licensing require confirmation.', '["Authoritative informants pending"]', '["Authoritative age range pending"]', '["Pre-treatment baseline","Treatment optimisation","Continuing care"]', 'planned', 'investigating', 'not_reviewed', 'planned', 'unavailable', null, null, '["Exact authoritative instrument identity pending","Licensing and scoring pending","No automated medication attribution or recommendations"]');

insert into public.instrument_licensing_records(family_key, instrument_version, copyright_owner, official_source_url, permission_status, permission_request_id, approved_organisation, approved_products, approved_intended_uses, approved_versions, approved_languages, digital_reproduction_rights, scoring_rights, commercial_use_rights, modification_restrictions, attribution_requirements, geographic_restrictions, expiry_or_renewal, supporting_documents, outstanding_questions, responsible_person, last_verified_on) values
('snap5', null, 'Pending formal agreement', '', 'pending', null, 'Threadline', '["Monitor"]', '[]', '[]', '[]', 'Not approved', 'Not approved', 'Not approved', 'No definition may be reproduced or modified until authorised.', '', '', '', '[]', '["Obtain authoritative definition and formal agreement"]', 'Unassigned', null),
('swan', 'phenx-px121502', 'Dr. James Swanson', 'https://www.phenxtoolkit.org/protocols/view/121502', 'approved_with_limits', null, 'Threadline', '["Monitor private demonstrator"]', '["Private synthetic demonstration"]', '["PhenX protocol 121502"]', '["English"]', 'PhenX reports permission is not required for use; owner authorised the private demonstrator.', 'Domain means only under the approved private demonstration boundary.', 'Wider commercial distribution not confirmed.', 'Preserve source wording and attribution; adapted presentation requires wider-release confirmation.', '© Dr. James Swanson; PhenX Toolkit protocol 121502', '', 'Confirm before wider distribution.', '[]', '["Confirm digital and wider-distribution rights in writing"]', 'Unassigned', '2026-11-26'),
('rcads25', null, 'Bruce F. Chorpita and Susan H. Spence', 'https://rcads.ucla.edu/digitaladministrationresources', 'approved_with_limits', '810', 'Threadline', '["Monitor, subject to confirmation of request scope"]', '["Electronic Health Record incorporation"]', '["RCADS-25 Youth","RCADS-25 Caregiver"]', '["English"]', 'Approved for EHR incorporation under request 810; retain official distribution restrictions.', 'Requires separate implementation and validation against authoritative UCLA scoring resources.', 'Commercial distribution is prohibited by UCLA terms.', 'Do not modify items or publish RCADS content publicly. Use UCLA official version identifiers.', 'Attribution required under UCLA terms.', '', 'Reconfirm if intended use changes.', '[{"label":"UCLA approval request 810","storagePath":"restricted-reference-storage","checksum":"not-recorded"}]', '["Confirm that longitudinal Monitor use is covered","Confirm scoring and norm implementation scope"]', 'Unassigned', '2026-11-26'),
('sdq', null, 'To be verified', '', 'investigating', null, 'Threadline', '["Monitor"]', '[]', '[]', '[]', 'Not established', 'Not established', 'Not established', 'Do not reproduce content.', '', '', '', '[]', '["Investigate digital, scoring and commercial-use permissions"]', 'Unassigned', null),
('wfirsp', null, 'To be verified', '', 'investigating', null, 'Threadline', '["Monitor"]', '[]', '[]', '[]', 'Not established', 'Not established', 'Not established', 'Do not reproduce content.', '', '', '', '[]', '["Identify licensor and obtain administration and scoring permission"]', 'Unassigned', null),
('cgi', null, 'To be verified', '', 'investigating', null, 'Threadline', '["Monitor"]', '[]', '[]', '[]', 'Not established', 'Not established', 'Not established', 'Do not reproduce content.', '', '', '', '[]', '["Verify authoritative definitions and usage rights for CGI-S and CGI-I"]', 'Unassigned', null),
('pittsburgh_side_effects', null, 'To be verified', '', 'investigating', null, 'Threadline', '["Monitor"]', '[]', '[]', '[]', 'Not established', 'Not established', 'Not established', 'Do not reproduce content.', '', '', '', '[]', '["Confirm exact title, provenance, version and licensing"]', 'Unassigned', null);

update public.instrument_definitions set
  family_key = 'swan', technical_status = 'validated', availability_scope = 'synthetic_only', release_date = '2010-05-12',
  source_references = '[{"label":"PhenX Toolkit protocol 121502","url":"https://www.phenxtoolkit.org/protocols/view/121502"}]'::jsonb,
  activated_at = coalesce(activated_at, now())
where instrument_key = 'swan' and instrument_version = 'phenx-px121502';

create function public.get_instrument_usage_summary()
returns table(family_key text, started_count bigint, submitted_count bigint, last_used_at timestamptz)
language plpgsql security definer set search_path = '' as $$
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode = '42501'; end if;
  return query
    select coalesce((select d.family_key from public.instrument_definitions d where d.instrument_key = s.instrument_key order by d.created_at desc limit 1), s.instrument_key),
      count(*)::bigint, count(*) filter (where s.status = 'submitted')::bigint, max(coalesce(s.submitted_at, s.started_at))
    from public.measurement_sessions s group by s.instrument_key;
end; $$;

create function public.set_instrument_synthetic_availability(p_definition_id uuid, p_active boolean, p_reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare definition_row public.instrument_definitions%rowtype; catalogue_row public.instrument_catalogue%rowtype; remaining_active boolean;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode = '42501'; end if;
  if btrim(p_reason) = '' then raise exception 'a governance reason is required'; end if;
  select * into definition_row from public.instrument_definitions where id = p_definition_id for update;
  if definition_row.id is null then raise exception 'instrument definition not found'; end if;
  select * into catalogue_row from public.instrument_catalogue where family_key = definition_row.family_key for update;
  if p_active and definition_row.technical_status not in ('implemented', 'validated') then raise exception 'definition has not passed technical implementation'; end if;
  if p_active and catalogue_row.licensing_status not in ('approved_with_limits', 'approved') then raise exception 'licensing status does not permit synthetic activation'; end if;
  if p_active and catalogue_row.lifecycle_status in ('suspended', 'retired') then raise exception 'instrument lifecycle does not permit activation'; end if;
  update public.instrument_definitions set is_active = p_active, availability_scope = case when p_active then 'synthetic_only' else 'unavailable' end,
    activated_at = case when p_active then now() else activated_at end, activated_by = case when p_active then auth.uid() else activated_by end,
    deactivated_at = case when p_active then null else now() end, deactivated_by = case when p_active then null else auth.uid() end
    where id = p_definition_id;
  select exists(select 1 from public.instrument_definitions where family_key = definition_row.family_key and id <> p_definition_id and is_active) into remaining_active;
  update public.instrument_catalogue set current_definition_version = case when p_active then definition_row.instrument_version else current_definition_version end,
    availability = case when p_active or remaining_active then 'synthetic_only' else 'unavailable' end,
    lifecycle_status = case when p_active or remaining_active then 'synthetic_testing' else 'pending_clinical_review' end, updated_at = now()
    where family_key = definition_row.family_key;
  insert into public.audit_events(actor_id, action, detail) values (auth.uid(), 'instrument_availability_changed', jsonb_build_object('family_key', definition_row.family_key, 'definition_id', p_definition_id, 'version', definition_row.instrument_version, 'active', p_active, 'scope', 'synthetic_only', 'reason', btrim(p_reason)));
end; $$;

create function public.record_instrument_license_review(p_license_id uuid, p_status text, p_responsible_person text, p_outstanding_questions jsonb)
returns void language plpgsql security definer set search_path = '' as $$
declare license_row public.instrument_licensing_records%rowtype;
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode = '42501'; end if;
  if p_status not in ('not_assessed', 'investigating', 'pending', 'approved_with_limits', 'approved', 'expired', 'not_permitted') then raise exception 'invalid licensing status'; end if;
  if jsonb_typeof(p_outstanding_questions) <> 'array' then raise exception 'outstanding questions must be an array'; end if;
  select * into license_row from public.instrument_licensing_records where id = p_license_id for update;
  if license_row.id is null then raise exception 'licensing record not found'; end if;
  update public.instrument_licensing_records set permission_status = p_status, responsible_person = btrim(p_responsible_person), outstanding_questions = p_outstanding_questions, last_verified_on = current_date, updated_at = now() where id = p_license_id;
  update public.instrument_catalogue set licensing_status = p_status, updated_at = now() where family_key = license_row.family_key;
  insert into public.audit_events(actor_id, action, detail) values (auth.uid(), 'instrument_license_reviewed', jsonb_build_object('family_key', license_row.family_key, 'license_id', p_license_id, 'from', license_row.permission_status, 'to', p_status, 'responsible_person', btrim(p_responsible_person)));
end; $$;

revoke all on function public.get_instrument_usage_summary(), public.set_instrument_synthetic_availability(uuid, boolean, text), public.record_instrument_license_review(uuid, text, text, jsonb) from public, anon;
grant execute on function public.get_instrument_usage_summary(), public.set_instrument_synthetic_availability(uuid, boolean, text), public.record_instrument_license_review(uuid, text, text, jsonb) to authenticated;
