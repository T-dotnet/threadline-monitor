# Threadline Monitor – foundations and reference handoff v0.2
26 November 2026 | Private synthetic-data demonstrator | For Codex

## Start here
This archive consolidates the product discovery, original source materials and technical direction for Threadline Monitor. It is an **additive handoff** to the existing Phase 0 local repository, not a new application or a replacement for the existing engineering documentation. Phase 0 was reported committed at `129c20e`, tagged `phase-0-2026-11-26`. Preserve that history. Read all files in `foundations/` and the original references before proceeding; reconcile them with the local Phase 0 findings and decision log. Treat explicit owner decisions as authoritative, and distinguish proposed implementation defaults from confirmed decisions. Do not silently overwrite existing files or undo Phase 0 work.

## Mission and four principles
Build a genuinely functioning, standalone measurement-based care platform, initially configured for paediatric ADHD, with an extensible measurement engine. Clinical rigour; functional completeness; radical simplicity; seamless interoperability. ADMiRE informs what we build; Threadline determines how it feels. Demonstrate with persistent synthetic data, not static screens. Clinical decisions remain with clinicians.

## Reference hierarchy and included originals
- **Scientific Foundation** – `references/academic/Dundee Model 13034_2015_Article_83.pdf`
- **Clinical Reference** – `references/academic/the-clinical-pathway-in-admire-irelands-first-public-specialist-service-for-children-and-adolescents-with-attention-deficit-hyperactivity-disorder.pdf`
- **Functional Benchmark** – `references/academic/a-digital-platform-for-adhd-assessment-and-management-stakeholder-informed-development-and-clinical-implications 1(1).pdf`
- **Historical Product Concept** – `references/product/Threadline_Monitor_Demonstrator_Spec_v0.5_for_Jesse(1).docx`
- **Interoperability Strategy** – `references/product/Threadline_Integrated_MBC_Concept_v0.4(1).pptx`
- **Evidence continuity and synthetic example** – `references/product/Assessment Evidence Report . Sample v5 (Priya) 1.pdf`
- **Onboarding and evidence collection patterns** – `references/product/Threadline Navigator Beta v0.1 Overview 1.pdf`

Dundee is the scientific basis; ADMiRE 2024 the clinical workflow reference; ADMiRE 2026 the functional benchmark (not a licence to reproduce its software). Focus on ongoing MBC, not diagnostic/referral functions. The historical Threadline documents are not current build requirements; preserve them unchanged for provenance. Priya's sample report contains historical SNAP-IV; do not relabel it as SNAP-5. The Navigator overview is a snapshot, not proof of current implementation.

## Online and code references (not bundled)
- Design Authority: https://threadline-nav-5-4a.vercel.app/style-guide – inspect actual tokens and authorised components.
- Technical Foundation: https://github.com/Threadline-Org/snap5 – Phase 0 reports interim SWAN.
- Onboarding, evidence model and UI: https://github.com/Threadline-Org/threadline-navigator – read only; verify reuse rights.
- Australian guideline: https://adhdguideline.aadpa.com.au/pharmacological/monitoring-treatments/ – verify current guidance before selecting clinical schedules.
- ICHOM ADHD outcomes framework: supplemental candidate; verify authoritative publication and instrument rights before adoption.

No Yonder code, screenshots or assets are included; do not retrieve them. Abstract design principles are captured in UX_SPEC.md. Latest separate Evidence Package HTML prototype was not available in the current file set; use the included Navigator overview and Priya report as the current reference baseline and request the prototype only if necessary. No source repo clones, credentials, patient data or external integration specifications are bundled. Local Phase 0 findings files were not accessible to the author; use the existing local copies.

## How to integrate this archive
1. Extract into a temporary directory; inspect the files. Keep the existing repository and its history intact.
2. Place authorised originals in the project's `references/academic/` and `references/product/` directories, preserving names and bytes. Verify hashes in MANIFEST.sha256. If redistribution or repo storage rights are uncertain, retain a citation/link instead of committing the file. Do not upload restricted material to public services.
3. Keep these discovery documents under a clearly labelled `docs/foundations/` directory, or reconcile with the existing equivalent documents. Update the root AGENTS.md, reference register, decision log and provenance register without losing the current Phase 0 findings. Do not blindly overwrite newer local engineering documents.
4. Read `foundations/PHASE_0_HANDOFF.md` for newer findings, constraints and proposed Phase 1 direction. Verify the private remote exists, push the existing baseline and tag when authorised, and commit the reference handoff separately.
5. Review the original references for gaps against functional scope; report material conflicts before changing agreed decisions. Proceed with Phase 1 only within approved boundaries. Test persistence, access control and negative paths; report actual test results and blockers. No production integration or real clinical use.

## Key implementation boundaries
Standalone family and clinician experience now; future unification. Three entry paths: synthetic Evidence Package import, authorised measurement import when feasible, or direct entry. Family monitoring can start independently; formal MBC begins with a clinician relationship. Multiple authorised clinicians, designated lead, optional practice membership, secure teacher links. Clinician home is action-oriented; patient overview concise. Configurable code-defined instruments, custom goals, default schedules subject to clinical review. HealthLink: Inform (secure messaging), Contribute (SmartForms), Interact (SMART on FHIR), all future and unverified for Monitor. No speculative integration. No prescribing, diagnosis, treatment recommendations, billing or appointment booking. Factual AI summaries only, with source attribution and clinician approval.

## Deliverables
`foundations/` contains the consolidated discovery baseline, updated active reference policy and Phase 0 handoff. Original documents are preserved byte-for-byte. `MANIFEST.sha256` records original source checksums. This package does not provision infrastructure or create a repository.
