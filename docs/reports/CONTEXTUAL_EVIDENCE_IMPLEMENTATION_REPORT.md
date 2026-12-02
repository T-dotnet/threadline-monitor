# Contextual evidence implementation report

Date: 26 November 2026

Status: implemented, migrated, deployed and verified in the private synthetic demonstrator.

## Delivered

- Reconciled 44 supplied source records into the existing Evidence Library, preserving existing stable Monitor identifiers and avoiding a parallel registry.
- Added persistent evidence-status categories, limitations, design decisions, must-not-say controls, interface locations and visible review state to contextual explanations.
- Added a persistent 17-question expert-review register and included it in structured Evidence Library export.
- Implemented all 15 use cases at existing workflow locations.
- Implemented three-level progressive disclosure: Why this matters, Explore the evidence and Original research.
- Preserved the existing literature-suggestion workflow. Suggestions remain review-only and cannot become published content automatically.
- Applied the owner-approved editorial refinements against actual Monitor behaviour.
- Added RLS so private-demo-visible draft content is available only to authenticated application users and remains visibly pending expert review.

## Simplicity protection

No clinical navigation item was added. Related physical-health and measurement explanations are grouped beneath a single disclosure. Detailed rationale, limitations and governance controls remain in the existing Evidence Library. Default patient views remain unchanged until a user asks for scientific context.

## Regulatory boundary

The content is general education only. It does not interpret an individual record, identify clinical significance, reassure or warn an individual, recommend treatment, create a risk assessment, claim Monitor validation, or present proposed configuration as established science. These rules are stored with every explanation and are permanent product controls.

## Review status

All 15 explanations are `in_review` and marked `Expert review pending`. The five P1 questions are publication and clinical-release gates. No clinical approval is claimed.

## Verification completed

- Applied migration `20261126002500_contextual_evidence_v1.sql` to the independent Monitor Supabase project. The first attempt failed transactionally because a mapping relationship used an unsupported enum value. The migration was corrected to the existing `supports_rationale` value and then applied successfully. The failed transaction left no partial data.
- Passed the full repository quality gate: 17 test files and 82 tests, TypeScript, production build, coverage thresholds and Phase 0 validation.
- Passed five focused contextual-evidence tests covering the 15 use cases, three-level navigation, source reconciliation, review status, export and content boundaries.
- Confirmed no known production dependency vulnerabilities with `pnpm audit --prod`.
- Deployed the application to the existing private Cloudflare Worker and verified a fresh authenticated session against persisted Supabase content.
- Recorded deployed Worker version `045de785-556e-4565-aa89-8152d5230645`.
- Verified the private gate returns `401` without credentials, `robots.txt` disallows all indexing, and the response carries `X-Robots-Tag: noindex, nofollow`.
- Verified clinician workflow disclosures, direct Evidence Library navigation, original-source navigation, administrator governance controls and the literature-suggestion form in the live application.
- Verified the disclosure control is keyboard operable with Enter and returns to its original state.
- Verified the clinical-review and Evidence Library views at a 390 by 844 viewport with no horizontal overflow. The temporary viewport override was reset after testing.
- Confirmed no external communication was sent and no additional charge was incurred.

The production build retains the existing advisory for a lazy-loaded PDF and font chunk larger than 500 kB. It does not affect the default application route and was not introduced by contextual evidence.

## Screenshot coverage

| Evidence | Coverage |
|---|---|
| `care-all-contextual-locations.png` | UC-01 weight, UC-02 height and growth, UC-03 blood pressure and heart rate, UC-08 tolerability and UC-09 baseline context |
| `measures-all-contextual-locations.png` | UC-04 symptom scores, UC-05 informant comparison, UC-06 functional impairment, UC-07 emotional wellbeing readiness, UC-09 baseline, UC-10 scheduling, UC-11 history and outcomes and UC-14 Clinical Global Impression |
| `thread-all-contextual-locations.png` | UC-12 personalised goals and UC-13 child perspective |
| `review-all-contextual-locations.png` | UC-15 structured clinical reviews |
| `evidence-library-contextual-entry.png` | Level 2 rationale, limitations, categories and review status |
| `evidence-library-original-research.png` | Level 3 citations and authoritative-source controls |
| `admin-evidence-library-full.png` | Persistent governance, categories and review controls |
| `literature-suggestion-form.png` | Expert literature suggestion workflow |
| `mobile-clinical-review-evidence.png` and `mobile-evidence-library.png` | Responsive progressive disclosure and Evidence Library layout |

The screenshots are stored in `docs/screenshots/phase-7-3-contextual-evidence/`.

## Outstanding decisions

- Five P1 expert questions remain publication and clinical-release gates.
- All 15 new explanations remain `in_review` until an authorised clinical and scientific reviewer approves them.
- The unresolved `monitor.threadline.com.au` Cloudflare zone authority remains separate from this implementation. The existing private Workers.dev demonstrator is deployed and functional.
- The preliminary regulatory boundary remains subject to specialist review. The accompanying function-by-function assessment identifies Class I as plausible for narrowly bounded non-danger monitoring, with Class IIa a credible whole-product alternative where physical-health, tolerability or emotional-wellbeing information can indicate other danger.

Phase 7.4 remains unauthorised. No real patient data, external communication, new service or additional charge is introduced.

## Goal A mapping addendum, 27 November 2026

Goal A adds engineering provenance for eligible height, weight and BMI calculations, explicit structured tolerability missingness and bounded clinician-authored clinical information. It does not publish or approve a new scientific explanation. The existing UC-01, UC-02, UC-03, UC-08, UC-09, UC-10 and UC-13 explanations retain their recorded review states and must-not-say controls.

The detailed mapping, pinned dataset checksums and calculation limitations are recorded in `docs/reports/GOAL_A_SCIENTIFIC_AND_CALCULATION_PROVENANCE.md`. In particular, blood pressure and heart rate remain raw observations without reference lines or abnormal-value flags, and the structured tolerability record is not a validated instrument and does not infer medication causality.
