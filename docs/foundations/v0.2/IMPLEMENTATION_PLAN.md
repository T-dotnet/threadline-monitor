# Implementation plan v0.1

> Handoff note (26 November 2026): read ../README.md and PHASE_0_HANDOFF.md for newer findings and implementation decisions. This is the discovery baseline, not a replacement for the engineering project’s existing documents.

## Phase 0 – establish
Create new private repo only with approval; import this pack, audit reference repos (read-only), record commits and licence provenance; inspect SNAP-5 definition, Navigator data and design components; ADR for chosen stack and isolated environments; generate schema and test plan; no secrets or real data. Gate: build/test skeleton and approved boundaries.
## Phase 1 – foundation
Auth, patient registration, family/clinician roles, care relationships, optional practice membership, scoped permission and audit, navigation and synthetic fixtures. Gate: cross-patient and revoked access tests pass, role-specific UX works after reload.
## Phase 2 – evidence and measures
Implement versioned contract validator, preview/confirm import, synthetic Priya fixture, direct onboarding, baseline workflow, instrument engine and approved/test instruments. Gate: repeated import idempotent, mismatched patients rejected, historical sources preserved, scores traceable, missing values not zero.
## Phase 3 – collection
Family mobile screens, scoped teacher links, child perspective, requests/scheduling, save/resume, simulated reminders. Gate: real submissions persist, link scope/expiry tested, actual respondent and provenance retained.
## Phase 4 – monitoring and care
Separate series, treatment timeline, tolerability/adherence, physical measures, goals, observations and source-linked detail. Gate: every change updates persistent record; no invalid cross-version comparisons; no causal claims.
## Phase 5 – review/report
Guided review draft, prefill, decisions, plan and next cycle; factual summary (deterministic fallback), approved report and family view; curated resources. Gate: editable report, source mapping, immutable approved version, permission-aware sharing.
## Phase 6 – integrations
SNAP-5 authorised synthetic live transport only if feasible; else tested fixture adapter. Structured exports, HealthLink/FHIR interface stubs and simulated delivery. Gate: no live status claim for mock; test retry, failure, duplicate and consent revocation.
## Phase 7 – release
Private deployment, synthetic labels, browser/mobile/a11y checks, automated security/integration/E2E tests, dependency scan, rollback and reset, README walkthrough and known limitations. Demonstrate full Priya journey plus independent family, fresh patient and shared care. No clinical release.

Each phase requires reviewable commit, test commands/results, screenshots where useful, unresolved issues and decision log update. Prioritise vertical slices, not disconnected screens. Stop before paid or production provisioning unless explicitly authorised.
