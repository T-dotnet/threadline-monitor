# Phase 7.5G completion report

Date: 27 November 2026  
Status: complete for the private synthetic demonstrator  
Phase 7.6: not commenced

## Outcome

Phase 7.5G closes the two failed Phase 7.5F acceptance cases, restores Priya as a coherent flagship demonstration record, corrects baseline selection, regenerates governed report artifacts and reconciles the full 269-row benchmark. The private gate, synthetic-only boundary, communication locks, instrument gates and no-spend constraint remain in force.

## Implemented corrections

### Invitation-linked guardian withdrawal

- WDR-04 and WDR-05 now pass through the full legitimate workflow: verified family identity, current policy acceptance, patient-scoped invitation, subject-recorded care-team consent, invitation acceptance and subject withdrawal.
- Withdrawal revokes only the withdrawing guardian relationship and future individual report grants.
- The accepted invitation retains `accepted` status and its acceptance timestamp.
- Consent lineage, audit history and unrelated guardian relationships remain intact.
- A withdrawn guardian cannot read the patient. An unrelated active guardian retains access.

### Demonstration data integrity

- Four repeated synthetic 90 kg records remain preserved with `entered_in_error` status, correction reason, actor and timestamp.
- Thirteen measurement results remain preserved with duplicate or test-artifact correction records.
- Seven coherent current measurement results and three valid physical-health records remain visible for Priya.
- A separate synthetic `QA Regression` patient is established for repeated, extreme and boundary-condition testing.
- The permanent rule is documented in `docs/operations/DEMONSTRATION_DATA_INTEGRITY.md`.

### Baseline comparison

- Comparison uses the latest eligible clinician-confirmed treatment baseline at or before the result date.
- Compatibility is exact across instrument, instrument version, scoring key, scoring version, subscale, informant and individual-rater identity.
- Revoked, future-dated and incompatible baselines are not used.
- Baselines are never created automatically.

### Professional reports

- A replacement clinician report and family summary were generated from corrected persisted Priya data through the normal review workflow.
- Both artifacts were approved and bound to their exact PDF bytes, renderer version and SHA-256 checksum.
- The family summary was shared through the governed application path. The family account can retrieve only that summary and is denied the clinician artifact.
- Earlier Phase 7.5G artifacts remain retained as revoked history.
- The ADMiRE 2026 competitive benchmark is excluded from scientific report references. It remains a functional benchmark only.
- All six clinician pages and both family pages were rendered and visually inspected.

## Verification

| Gate | Result |
|---|---:|
| Repository quality gate | Passed |
| Application test files | 21 passed |
| Application tests | 121 passed |
| Statement coverage | 47.45% |
| Branch coverage | 35.19% |
| Function coverage | 33.48% |
| Line coverage | 57.91% |
| Isolated database suites | 16 passed |
| Real database assertions | 349 passed |
| Production build | Passed |
| Phase 0 validation | Passed |
| Production dependency vulnerabilities | 0 known |
| Clinician PDF pages visually inspected | 6 of 6 |
| Family PDF pages visually inspected | 2 of 2 |
| External communications sent | 0 |
| Additional recurring charge | None |

Machine-readable evidence is retained in `output/phase75g/database-tests.json`, `output/phase75g/quality-verification.json`, `output/phase75g/showcase-verification.json`, `output/phase75g/measurement-corrections.json` and `output/phase75g/live-verification.json`.

## Benchmark reconciliation

All 269 canonical rows remain present.

| Status | Count |
|---|---:|
| Verified | 140 |
| Partial | 47 |
| Not started | 27 |
| Excluded | 33 |
| Decision required | 12 |
| Deferred | 9 |
| Blocked | 1 |

- 07.16 remains Verified with expanded multiple-baseline and exact-compatibility regressions.
- 10.07 remains Verified with the complete invitation-linked withdrawal regression.
- 04.12 is corrected from Verified to Partial because the bounded implemented support does not establish complete production accessibility, burden and school-transition acceptance evidence.

## Strategic differentiators

- Radical Simplicity: no new navigation or default-screen complexity was added. Corrections operate through existing workflows and progressive disclosure.
- Embedded Science: measurement identities and scoring provenance remain distinct; the report evidence snapshot excludes a competitive benchmark from clinical references.
- Connected Ecosystem: governed consent, invitation and report-sharing records remain patient-scoped and versioned without coupling to another product.
- Seamless Integration: existing versioned contracts and standalone operation are preserved. No unsupported external integration was introduced.

## Deployment and source control

- Private demonstrator: `https://threadline-monitor-private.oliver-136.workers.dev`
- Worker version: `958433b6-b226-4d52-9948-0e574a3c2c39`.
- Worker assets and the private `workers.dev` trigger deployed successfully on 27 November 2026.
- The custom-domain trigger remained unapplied because Cloudflare could not infer the `threadline.com.au` zone. This did not roll back the successful private Worker deployment.
- Implementation commit: `7e34b45`.
- Final remote commit: reported in the delivery handoff because this report is itself part of that commit.
- Canonical custom domain remains a separate account-authority task and does not block the private demonstrator.

## Outstanding gates

- Formal Sonar analysis remains unprovisioned. The repository quality gate is enforced.
- Named clinical, legal, privacy, safety, support and incident owners remain required.
- Instrument licensing and clinical release gates remain open.
- Independent accessibility assessment, backup restoration exercise and commercial release approval remain open.
- `monitor.threadline.com.au` still requires the necessary Cloudflare zone authority.
- Phase 7.6 remains unauthorised.
