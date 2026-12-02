create table public.evidence_references (
  id text primary key check (id ~ '^[a-z0-9][a-z0-9-]+$'),
  full_citation text not null,
  publication_title text not null,
  authors text[] not null default '{}',
  publication_date date,
  doi text,
  authoritative_url text,
  evidence_category text not null check (evidence_category in ('published_evidence','clinical_guideline','instrument_methodology','reference_dataset','product_rationale','proposed_configuration','monitor_validation')),
  clinical_topics text[] not null default '{}',
  relevant_findings text not null default '',
  evidence_summary text not null default '',
  product_rationale text not null default '',
  applicability_limitations text not null default '',
  source_version text not null,
  review_status text not null default 'draft' check (review_status in ('draft','in_review','reviewed','rejected','superseded')),
  reviewed_on date,
  provenance jsonb not null default '{}'::jsonb,
  related_publication_ids text[] not null default '{}',
  is_active boolean not null default true,
  created_by uuid references public.profiles(id),
  updated_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.evidence_features (
  feature_key text primary key check (feature_key ~ '^[a-z0-9][a-z0-9-]+$'),
  label text not null,
  description text not null default '',
  feature_type text not null check (feature_type in ('product_capability','instrument','protocol','reference_method')),
  is_active boolean not null default true
);

create table public.evidence_feature_mappings (
  reference_id text not null references public.evidence_references(id) on delete restrict,
  feature_key text not null references public.evidence_features(feature_key) on delete restrict,
  relationship_type text not null check (relationship_type in ('supports_rationale','informs_method','guideline_alignment','instrument_source','reference_source','validation_evidence')),
  rationale text not null,
  status text not null default 'reviewed' check (status in ('draft','in_review','reviewed','rejected')),
  reviewed_on date,
  created_by uuid references public.profiles(id),
  updated_at timestamptz not null default now(),
  primary key (reference_id, feature_key, relationship_type)
);

create table public.contextual_explanations (
  explanation_key text primary key check (explanation_key ~ '^[a-z0-9][a-z0-9-]+$'),
  title text not null,
  concise_rationale text not null,
  feature_key text not null references public.evidence_features(feature_key),
  reference_ids text[] not null default '{}',
  audiences text[] not null default '{clinician}',
  version integer not null default 1 check (version > 0),
  review_status text not null default 'draft' check (review_status in ('draft','in_review','reviewed','rejected','superseded')),
  reviewed_on date,
  provenance jsonb not null default '{}'::jsonb,
  is_active boolean not null default true,
  created_by uuid references public.profiles(id),
  updated_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.evidence_suggestions (
  id uuid primary key default gen_random_uuid(),
  doi_or_url text not null,
  publication_title text not null default '',
  relevance text not null,
  potential_implications text not null,
  status text not null default 'suggested' check (status in ('suggested','triaged','accepted_for_review','declined')),
  triage_note text not null default '',
  suggested_by uuid not null references public.profiles(id),
  reviewed_by uuid references public.profiles(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.review_reports
  add column reviewer_id uuid references public.profiles(id),
  add column author_id uuid references public.profiles(id),
  add column evidence_snapshot jsonb not null default '[]'::jsonb;

update public.review_reports r set reviewer_id=i.reviewer_id, author_id=r.created_by,
  evidence_snapshot=coalesce(r.content->'evidenceSnapshot','[]'::jsonb)
from public.review_instances i where i.id=r.review_id and r.status='draft';

create function private.set_report_governance_fields() returns trigger language plpgsql security definer set search_path='' as $$
begin
  select reviewer_id into new.reviewer_id from public.review_instances where id=new.review_id;
  new.author_id := coalesce(new.author_id,new.created_by,auth.uid());
  new.evidence_snapshot := coalesce(new.content->'evidenceSnapshot','[]'::jsonb);
  return new;
end; $$;
create trigger review_reports_governance_fields before insert on public.review_reports for each row execute function private.set_report_governance_fields();
revoke all on function private.set_report_governance_fields() from public;

alter table public.evidence_references enable row level security;
alter table public.evidence_features enable row level security;
alter table public.evidence_feature_mappings enable row level security;
alter table public.contextual_explanations enable row level security;
alter table public.evidence_suggestions enable row level security;

create policy evidence_references_read on public.evidence_references for select to authenticated using (
  private.is_admin() or (private.can_use_app() and is_active and review_status='reviewed')
);
create policy evidence_features_read on public.evidence_features for select to authenticated using (private.can_use_app() and is_active or private.is_admin());
create policy evidence_mappings_read on public.evidence_feature_mappings for select to authenticated using (
  private.is_admin() or (private.can_use_app() and status='reviewed' and exists (
    select 1 from public.evidence_references r where r.id=reference_id and r.is_active and r.review_status='reviewed'
  ))
);
create policy contextual_explanations_read on public.contextual_explanations for select to authenticated using (
  private.is_admin() or (private.can_use_app() and is_active and review_status='reviewed')
);
create policy evidence_suggestions_admin_read on public.evidence_suggestions for select to authenticated using (private.is_admin());

insert into public.evidence_features(feature_key,label,description,feature_type) values
('measurement-based-care','Measurement-based care','Structured reassessment using recorded outcomes alongside clinical judgement.','product_capability'),
('multi-informant-monitoring','Multi-informant monitoring','Parent, teacher, child and clinician contributions remain separate.','product_capability'),
('swan-adhd-measurement','SWAN and ADHD measurement','Interim dimensional ADHD symptom measurement.','instrument'),
('functional-impairment','Functional impairment measurement','Functional outcomes complement symptom ratings.','instrument'),
('emotional-wellbeing','Emotional wellbeing measurement','Governed youth and caregiver emotional wellbeing measurement.','instrument'),
('clinical-global-assessment','Clinical global assessment','Separate clinician-rated severity and change.','instrument'),
('medication-tolerability','Medication and tolerability monitoring','Structured factual treatment and tolerability history.','product_capability'),
('physical-health-growth','Physical health and growth monitoring','Longitudinal physical measures with explicit calculation provenance.','reference_method'),
('measurement-scheduling','Measurement scheduling','Versioned monitoring occasions and review preparation.','protocol'),
('personalised-goals','Personalised goals','Individual goals tracked separately from standardised measures.','product_capability'),
('structured-clinical-reviews','Structured clinical reviews','Source-linked review preparation, decisions and follow-up.','product_capability'),
('clinical-reporting','Clinical reporting','Audience-specific immutable reports generated from approved snapshots.','product_capability');

insert into public.evidence_references(id,full_citation,publication_title,authors,publication_date,doi,authoritative_url,evidence_category,clinical_topics,relevant_findings,evidence_summary,product_rationale,applicability_limitations,source_version,review_status,reviewed_on,provenance) values
('dundee-2015','Coghill D, Seth S (2015). Effective management of ADHD through structured re-assessment: the Dundee ADHD Clinical Care Pathway. Child Adolesc Psychiatry Ment Health 9:52.','Effective management of ADHD through structured re-assessment: the Dundee ADHD Clinical Care Pathway',array['David Coghill','Shankar Seth'],'2015-12-11','10.1186/s13034-015-0083-2','https://doi.org/10.1186/s13034-015-0083-2','published_evidence',array['measurement-based care','structured reassessment','ADHD'],'Describes a structured reassessment pathway integrating symptom, impairment, adverse-effect and physical monitoring.','A scientific foundation for structured continuing-care review.','Supports source-linked review preparation and repeated measurement alongside clinical judgement.','A historical pathway from a different service context. It is not automatically a current Australian clinical protocol.','doi:10.1186/s13034-015-0083-2','reviewed','2026-11-26','{"source":"references/academic and Research Pack v1.1","license":"CC BY 4.0"}'::jsonb),
('admire-2024','McGrath J (2024). The clinical pathway in ADMiRE. Irish Journal of Psychological Medicine 41:497-504.','The clinical pathway in ADMiRE',array['John McGrath'],'2024-01-01','10.1017/ipm.2024.13','https://doi.org/10.1017/ipm.2024.13','published_evidence',array['clinical pathway','ADHD','monitoring'],'Describes the ADMiRE clinical pathway and its structured approach to ongoing ADHD care.','A clinical reference and functional comparison for continuing care.','Informs workflow completeness without authorising reuse of ADMiRE forms or software.','Descriptive reference from another jurisdiction. It does not validate Monitor or establish Australian protocol approval.','doi:10.1017/ipm.2024.13','reviewed','2026-11-26','{"source":"references/academic and Research Pack v1.1","license":"CC BY 4.0"}'::jsonb),
('admire-2026','McGrath J (2026). A digital platform for ADHD assessment and management. Irish Journal of Psychological Medicine 1-9.','A digital platform for ADHD assessment and management',array['John McGrath'],'2026-01-01','10.1017/ipm.2026.10227','https://doi.org/10.1017/ipm.2026.10227','published_evidence',array['digital platform','ADHD','measurement-based care'],'Describes functional characteristics of a digital ADHD assessment and management platform.','The agreed functional benchmark for Monitor.','Informs functional completeness while Monitor preserves independent architecture and radical simplicity.','A perspective and functional description, not proof of effectiveness or reusable implementation.','doi:10.1017/ipm.2026.10227','reviewed','2026-11-26','{"source":"references/academic and Research Pack v1.1","license":"CC BY 4.0"}'::jsonb),
('aadpa-2022','Australian ADHD Professionals Association (2022). Australian Evidence-Based Clinical Practice Guideline for ADHD, 1st edition.','Australian Evidence-Based Clinical Practice Guideline for ADHD',array['Australian ADHD Professionals Association'],'2022-07-30',null,'https://adhdguideline.aadpa.com.au/','clinical_guideline',array['ADHD','Australia','physical monitoring','treatment monitoring'],'Provides Australian guideline recommendations relevant to ADHD assessment, treatment and monitoring.','The Australian clinical guideline reference for provisional product alignment.','Informs candidate monitoring schedules and physical-health completeness checks.','Recommendations require current clinical verification and appointed clinical approval before product activation.','first-edition-2022','reviewed','2026-11-26','{"source":"Research Pack v1.1 source register","approval":"NHMRC 29 July 2022"}'::jsonb),
('swan-phenx','PhenX Toolkit protocol 121502; Swanson JM et al. (2012). Categorical and dimensional definitions and evaluations of symptoms of ADHD: history of the SNAP and the SWAN rating scales. Int J Educ Psychol Assess 10(1):51-70.','SWAN rating scale and dimensional ADHD symptom measurement',array['James M Swanson','PhenX Toolkit'],'2012-01-01',null,'https://www.phenxtoolkit.org/protocols/view/121502','instrument_methodology',array['SWAN','ADHD measurement','multi-informant'],'Supports dimensional parent and teacher ADHD symptom measurement and average-per-item scoring for the authorised interim definition.','Instrument methodology for the interim synthetic SWAN implementation.','Informs scoring provenance and separate parent and teacher series.','Interim synthetic use only. SWAN is not SNAP-5, SNAP-IV or a clinically approved Monitor instrument.','phenx-px121502','reviewed','2026-11-26','{"source":"Research Pack v1.1","definitionHash":"de0b805c121089661c98ecf5148a04cfff89d1364fd748dbf8920d873aea93e0"}'::jsonb),
('wfirs-p','Weiss MD. Weiss Functional Impairment Rating Scale, Parent Report instructions, May 2012; Weiss MD et al. (2018). Evid Based Ment Health 21(4):155-164.','Weiss Functional Impairment Rating Scale, Parent Report',array['Margaret D Weiss'],'2018-11-01','10.1136/ebmental-2018-300025','https://doi.org/10.1136/ebmental-2018-300025','instrument_methodology',array['functional impairment','WFIRS-P','ADHD'],'Provides a structured parent report of functional impairment across life domains.','Instrument methodology supporting function alongside symptom measurement.','Informs configured domain and total mean calculations with missing items excluded.','Commercial incorporation, paediatric suitability and clinical activation remain unresolved.','wfirs-p-2011-10/scoring-2012-05','reviewed','2026-11-26','{"source":"Research Pack v1.1 Tier A","rights":"approved with limits"}'::jsonb),
('cgi-1976','Guy W (1976). ECDEU Assessment Manual for Psychopharmacology. DHEW Publication (ADM) 76-338.','ECDEU Assessment Manual for Psychopharmacology',array['William Guy'],'1976-01-01',null,'https://archive.org/details/ecdeuassessmentm1933guyw','instrument_methodology',array['CGI','clinical global impression','clinician rating'],'Defines separate clinician-rated global severity and improvement scales.','Instrument methodology for distinct CGI-S and CGI-I records.','Informs clinician-entered global ratings that are never inferred from other data.','Clinical applicability and the CGI-I reference point require clinical approval. Published anchor wording is preserved where used.','guy-1976','reviewed','2026-11-26','{"source":"Research Pack v1.1 Tier A","rights":"public domain"}'::jsonb),
('cdc-growth','Centers for Disease Control and Prevention. CDC 2000 growth chart data files and 2022 extended BMI-for-age data.','CDC growth chart reference data',array['Centers for Disease Control and Prevention'],'2022-01-01',null,'https://www.cdc.gov/growthcharts/cdc-data-files.htm','reference_dataset',array['growth','height','weight','BMI','centiles'],'Provides sex-specific LMS reference data and the extended BMI method used by the implemented descriptive calculations.','Pinned reference data for calculation of descriptive height, weight and BMI centiles.','Informs stored calculation provenance and report reference curves only when eligibility and checksums are present.','Descriptive only. It does not provide BP or heart-rate interpretation, automated abnormality flags or clinical advice.','cdc-2000-plus-2022-extended-bmi','reviewed','2026-11-26','{"source":"references/datasets/cdc","checksums":"pinned in README"}'::jsonb),
('rcads-25-method','Ebesutani C et al. (2012). The Revised Child Anxiety and Depression Scale Short Version: scale reduction via exploratory bifactor modeling of the broad anxiety factor. Psychological Assessment 24(4):833-845.','The Revised Child Anxiety and Depression Scale Short Version',array['Chad Ebesutani'],'2012-12-01',null,'https://rcads.ucla.edu/','instrument_methodology',array['RCADS-25','emotional wellbeing','youth','caregiver'],'Describes development of the RCADS-25 short form for anxiety and depression symptom reporting.','A candidate emotional wellbeing instrument family in the governed catalogue.','Supports metadata readiness and future review of separate youth and caregiver forms.','Questionnaire content, scoring, digital demonstration scope and safeguarding remain unavailable pending UCLA permission clarification and clinical review.','ucla-request-810-pending','reviewed','2026-11-26','{"source":"Research Pack v1.1","permission":"approved with unresolved limits"}'::jsonb);

insert into public.evidence_feature_mappings(reference_id,feature_key,relationship_type,rationale,status,reviewed_on) values
('dundee-2015','measurement-based-care','supports_rationale','Supports structured repeated review using multiple outcome domains.','reviewed','2026-11-26'),
('dundee-2015','structured-clinical-reviews','supports_rationale','Informs the continuing-care review loop.','reviewed','2026-11-26'),
('admire-2024','measurement-scheduling','guideline_alignment','Provides a clinical pathway reference for staged monitoring.','reviewed','2026-11-26'),
('admire-2026','clinical-reporting','supports_rationale','Provides a functional benchmark for longitudinal digital reporting.','reviewed','2026-11-26'),
('aadpa-2022','physical-health-growth','guideline_alignment','Informs provisional physical-health monitoring completeness.','reviewed','2026-11-26'),
('aadpa-2022','medication-tolerability','guideline_alignment','Informs provisional treatment monitoring requirements.','reviewed','2026-11-26'),
('swan-phenx','swan-adhd-measurement','instrument_source','Informs the interim SWAN definition and scoring provenance.','reviewed','2026-11-26'),
('swan-phenx','multi-informant-monitoring','supports_rationale','Supports separate parent and teacher reports.','reviewed','2026-11-26'),
('wfirs-p','functional-impairment','instrument_source','Informs parent-rated functional impairment domains and scoring.','reviewed','2026-11-26'),
('rcads-25-method','emotional-wellbeing','instrument_source','Informs metadata readiness only while content remains unavailable.','reviewed','2026-11-26'),
('cgi-1976','clinical-global-assessment','instrument_source','Defines separate CGI-S and CGI-I ratings.','reviewed','2026-11-26'),
('cdc-growth','physical-health-growth','reference_source','Provides the pinned LMS and extended BMI reference data.','reviewed','2026-11-26'),
('dundee-2015','personalised-goals','supports_rationale','Supports individualised treatment objectives within continuing care.','reviewed','2026-11-26'),
('dundee-2015','clinical-reporting','supports_rationale','Supports concise structured review records with multiple outcome domains.','reviewed','2026-11-26');

insert into public.contextual_explanations(explanation_key,title,concise_rationale,feature_key,reference_ids,audiences,review_status,reviewed_on,provenance) values
('separate-informants','Why parent and teacher ratings remain separate','Different informants observe the child in different settings. Monitor preserves each contribution as its own series and never averages them into a single account.','multi-informant-monitoring',array['dundee-2015','swan-phenx'],array['clinician','family'],'reviewed','2026-11-26','{"method":"product-owner-approved Phase 5.2 seed"}'::jsonb),
('physical-monitoring','Why physical health monitoring matters','Height, weight, blood pressure and heart rate provide factual context during ongoing ADHD care. Monitor records measurements and provenance without automatically interpreting clinical significance.','physical-health-growth',array['aadpa-2022','cdc-growth'],array['clinician','family'],'reviewed','2026-11-26','{"method":"product-owner-approved Phase 5.2 seed"}'::jsonb),
('measurement-intervals','Why measurements happen at particular intervals','A versioned monitoring plan makes the reason for each request explicit. Timing can reflect treatment stage, review preparation or an agreed clinical plan, but remains provisional until clinically approved.','measurement-scheduling',array['aadpa-2022','admire-2024'],array['clinician','family'],'reviewed','2026-11-26','{"method":"product-owner-approved Phase 5.2 seed"}'::jsonb),
('function-and-symptoms','Why function complements symptom scores','Symptom ratings and everyday functioning describe different aspects of a child''s experience. Monitor presents both without treating either as a diagnosis or proof of treatment effect.','functional-impairment',array['dundee-2015','wfirs-p'],array['clinician','family'],'reviewed','2026-11-26','{"method":"product-owner-approved Phase 5.2 seed"}'::jsonb),
('pretreatment-context','Why pre-treatment observations matter','Observations recorded before treatment help distinguish earlier experiences from later reports. They provide context but do not establish what caused a change.','medication-tolerability',array['dundee-2015','aadpa-2022'],array['clinician'],'reviewed','2026-11-26','{"method":"product-owner-approved Phase 5.2 seed"}'::jsonb),
('personalised-goals','Why personalised goals matter','Individual goals capture priorities that standardised questionnaires may not reflect. They remain separate from validated instrument scores.','personalised-goals',array['dundee-2015'],array['clinician','family'],'reviewed','2026-11-26','{"method":"product-owner-approved Phase 5.2 seed"}'::jsonb),
('version-compatibility','Why instrument versions are not automatically comparable','Question wording, response options and scoring can change between versions. Monitor compares results only when the instrument, form and scoring methodology are compatible.','measurement-based-care',array['swan-phenx','wfirs-p'],array['clinician'],'reviewed','2026-11-26','{"method":"product-owner-approved Phase 5.2 seed"}'::jsonb);

create function public.upsert_evidence_reference(p_reference jsonb) returns text language plpgsql security definer set search_path='' as $$
declare result text := btrim(p_reference->>'id');
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if result='' or btrim(coalesce(p_reference->>'fullCitation',''))='' or btrim(coalesce(p_reference->>'publicationTitle',''))='' then raise exception 'reference identity, citation and title are required'; end if;
  insert into public.evidence_references(id,full_citation,publication_title,authors,publication_date,doi,authoritative_url,evidence_category,clinical_topics,relevant_findings,evidence_summary,product_rationale,applicability_limitations,source_version,review_status,reviewed_on,provenance,related_publication_ids,is_active,created_by,updated_by)
  values(result,p_reference->>'fullCitation',p_reference->>'publicationTitle',coalesce(array(select jsonb_array_elements_text(p_reference->'authors')),'{}'),nullif(p_reference->>'publicationDate','')::date,nullif(p_reference->>'doi',''),nullif(p_reference->>'authoritativeUrl',''),p_reference->>'evidenceCategory',coalesce(array(select jsonb_array_elements_text(p_reference->'clinicalTopics')),'{}'),coalesce(p_reference->>'relevantFindings',''),coalesce(p_reference->>'evidenceSummary',''),coalesce(p_reference->>'productRationale',''),coalesce(p_reference->>'applicabilityLimitations',''),p_reference->>'sourceVersion',coalesce(p_reference->>'reviewStatus','draft'),nullif(p_reference->>'reviewedOn','')::date,coalesce(p_reference->'provenance','{}'::jsonb),coalesce(array(select jsonb_array_elements_text(p_reference->'relatedPublicationIds')),'{}'),coalesce((p_reference->>'isActive')::boolean,true),auth.uid(),auth.uid())
  on conflict(id) do update set full_citation=excluded.full_citation,publication_title=excluded.publication_title,authors=excluded.authors,publication_date=excluded.publication_date,doi=excluded.doi,authoritative_url=excluded.authoritative_url,evidence_category=excluded.evidence_category,clinical_topics=excluded.clinical_topics,relevant_findings=excluded.relevant_findings,evidence_summary=excluded.evidence_summary,product_rationale=excluded.product_rationale,applicability_limitations=excluded.applicability_limitations,source_version=excluded.source_version,review_status=excluded.review_status,reviewed_on=excluded.reviewed_on,provenance=excluded.provenance,related_publication_ids=excluded.related_publication_ids,is_active=excluded.is_active,updated_by=auth.uid(),updated_at=now();
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'evidence_reference_upserted',jsonb_build_object('reference_id',result,'review_status',coalesce(p_reference->>'reviewStatus','draft')));
  return result;
end; $$;

create function public.suggest_evidence_reference(p_doi_or_url text,p_title text,p_relevance text,p_implications text) returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid;
begin
  if not private.can_use_app() then raise exception 'application access required' using errcode='42501'; end if;
  if btrim(coalesce(p_doi_or_url,''))='' or btrim(coalesce(p_relevance,''))='' or btrim(coalesce(p_implications,''))='' then raise exception 'source, relevance and implications are required'; end if;
  insert into public.evidence_suggestions(doi_or_url,publication_title,relevance,potential_implications,suggested_by) values(btrim(p_doi_or_url),btrim(coalesce(p_title,'')),btrim(p_relevance),btrim(p_implications),auth.uid()) returning id into result;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'evidence_reference_suggested',jsonb_build_object('suggestion_id',result));
  return result;
end; $$;

create function public.update_draft_report_content(p_report_id uuid,p_content jsonb) returns void language plpgsql security definer set search_path='' as $$
declare report public.review_reports%rowtype; review public.review_instances%rowtype;
begin
  select * into report from public.review_reports where id=p_report_id;
  if report.id is null then raise exception 'report not found' using errcode='P0002'; end if;
  select * into review from public.review_instances where id=report.review_id;
  perform private.require_patient_writer(report.patient_id,false);
  if report.status <> 'draft' or review.reviewer_id <> auth.uid() then raise exception 'editable draft owned by the reviewing clinician required' using errcode='42501'; end if;
  update public.review_reports set content=coalesce(p_content,'{}'::jsonb), evidence_snapshot=coalesce(p_content->'evidenceSnapshot','[]'::jsonb), updated_at=now() where id=p_report_id;
  insert into public.audit_events(actor_id,patient_id,action,detail) values(auth.uid(),report.patient_id,'draft_review_report_edited',jsonb_build_object('report_id',report.id,'audience',report.audience,'version',report.version));
end; $$;

create function public.upsert_evidence_mapping(p_reference_id text,p_feature_key text,p_relationship_type text,p_rationale text,p_status text default 'draft') returns void language plpgsql security definer set search_path='' as $$
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if not exists(select 1 from public.evidence_references where id=p_reference_id) or not exists(select 1 from public.evidence_features where feature_key=p_feature_key) then raise exception 'valid reference and feature are required'; end if;
  if btrim(coalesce(p_rationale,''))='' then raise exception 'mapping rationale is required'; end if;
  insert into public.evidence_feature_mappings(reference_id,feature_key,relationship_type,rationale,status,reviewed_on,created_by)
  values(p_reference_id,p_feature_key,btrim(p_relationship_type),btrim(p_rationale),p_status,case when p_status='reviewed' then current_date else null end,auth.uid())
  on conflict(reference_id,feature_key,relationship_type) do update set rationale=excluded.rationale,status=excluded.status,reviewed_on=excluded.reviewed_on,updated_at=now();
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'evidence_mapping_upserted',jsonb_build_object('reference_id',p_reference_id,'feature_key',p_feature_key,'relationship_type',p_relationship_type,'status',p_status));
end; $$;

create function public.upsert_contextual_explanation(p_explanation jsonb) returns text language plpgsql security definer set search_path='' as $$
declare result text := btrim(p_explanation->>'key');
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if result='' or btrim(coalesce(p_explanation->>'title',''))='' or btrim(coalesce(p_explanation->>'rationale',''))='' then raise exception 'explanation key, title and rationale are required'; end if;
  if not exists(select 1 from public.evidence_features where feature_key=p_explanation->>'featureKey') then raise exception 'valid feature is required'; end if;
  insert into public.contextual_explanations(explanation_key,title,concise_rationale,feature_key,reference_ids,audiences,version,review_status,reviewed_on,provenance,created_by,updated_by)
  values(result,p_explanation->>'title',p_explanation->>'rationale',p_explanation->>'featureKey',coalesce(array(select jsonb_array_elements_text(p_explanation->'referenceIds')),'{}'),coalesce(array(select jsonb_array_elements_text(p_explanation->'audiences')),'{}'),coalesce((p_explanation->>'version')::integer,1),coalesce(p_explanation->>'reviewStatus','draft'),case when p_explanation->>'reviewStatus'='reviewed' then current_date else null end,coalesce(p_explanation->'provenance','{}'::jsonb),auth.uid(),auth.uid())
  on conflict(explanation_key) do update set title=excluded.title,concise_rationale=excluded.concise_rationale,feature_key=excluded.feature_key,reference_ids=excluded.reference_ids,audiences=excluded.audiences,version=public.contextual_explanations.version+1,review_status=excluded.review_status,reviewed_on=excluded.reviewed_on,provenance=excluded.provenance,updated_by=auth.uid(),updated_at=now();
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'contextual_explanation_upserted',jsonb_build_object('explanation_key',result,'review_status',coalesce(p_explanation->>'reviewStatus','draft')));
  return result;
end; $$;

create function public.triage_evidence_suggestion(p_suggestion_id uuid,p_status text,p_note text default '') returns void language plpgsql security definer set search_path='' as $$
begin
  if not private.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_status not in ('suggested','triaged','accepted_for_review','declined') then raise exception 'invalid suggestion status'; end if;
  update public.evidence_suggestions set status=p_status,triage_note=btrim(coalesce(p_note,'')),reviewed_by=auth.uid(),reviewed_at=case when p_status in ('accepted_for_review','declined') then now() else null end where id=p_suggestion_id;
  if not found then raise exception 'suggestion not found' using errcode='P0002'; end if;
  insert into public.audit_events(actor_id,action,detail) values(auth.uid(),'evidence_suggestion_triaged',jsonb_build_object('suggestion_id',p_suggestion_id,'status',p_status));
end; $$;

revoke all on function public.upsert_evidence_reference(jsonb), public.suggest_evidence_reference(text,text,text,text), public.update_draft_report_content(uuid,jsonb), public.upsert_evidence_mapping(text,text,text,text,text), public.upsert_contextual_explanation(jsonb), public.triage_evidence_suggestion(uuid,text,text) from public,anon;
grant execute on function public.upsert_evidence_reference(jsonb), public.suggest_evidence_reference(text,text,text,text), public.update_draft_report_content(uuid,jsonb), public.upsert_evidence_mapping(text,text,text,text,text), public.upsert_contextual_explanation(jsonb), public.triage_evidence_suggestion(uuid,text,text) to authenticated;
