# Product Completion Programme Goal D2 completion report

Date: 27 November 2026

Branch: `goal-d2-final-functional-completion`

Starting commit: `cfa5a97cb3db2e228a042bf1e56bf9d982c918e3`

Implementation commit: `967c155ff117903a9ad507f075f6c1e934e0f919`

Preserved historical freeze commit: `48a69a62ebebb052967ec58f8bfffa90e8f7208d`

Preserved freeze tag: `expert-demonstrator-freeze-2026-11-27`

Deployed Worker version: `87be4948-9efc-470b-91fa-ae325624c34b`

## Outcome

Goal D2 completes all independently achievable category A engineering work in the approved paediatric product scope. The cumulative Goal A to D2 migrations and application are deployed to the existing private synthetic Monitor environment. The private gate, no-index controls, production communication lock, clinical-use prohibition, instrument gates and historical freeze remain in place.

The product is functionally complete at the provisional synthetic evaluation boundary. It is not clinically approved, licensed for every instrument, suitable for real patient care or commercially released.

## Implemented functionality

- one longitudinal sleep domain with routine observations, original response states, treatment context and immutable provenance;
- clinician-activated seven-night sleep diary with explicit missingness and no imputation;
- rights-gated PROMIS sleep and CSHQ catalogue shells without item content or scoring;
- seven-stage provisional paediatric ADHD monitoring programme;
- parent and child check-in budgets, expected times, rotation and clinician-directed exception handling;
- child participation through age 17 with separate source, age eligibility, assent, guardian authority, confidentiality scope and clinician-facilitated contributions;
- remote child collection structurally disabled pending safeguarding and legal approval;
- preservation of family-independent records during an authorised transition to clinician-directed care;
- server-controlled AAP simplified blood-pressure screening comparisons and RCH heart-rate guide comparisons with explicit non-diagnostic limitations;
- physical, sleep, child and transition information in governed review snapshots;
- Clinical Review, Family Review, GP Progress, Discharge and School Monitoring report templates and representative synthetic PDF examples;
- layered Embedded Science coverage across the major paediatric monitoring domains; and
- deployment support for source CSV assets used by server-controlled growth calculations.

## Strategic differentiators

- Radical Simplicity: new functionality appears within the existing Care, Measures and Profile views. Routine sleep adds a small factual layer and optional assessments remain off by default.
- Embedded Science: each major clinical domain has a point-of-care explanation, governed evidence record or an explicit unresolved evidence gate.
- Connected Ecosystem: Monitor-side contracts, provenance, withdrawal and producer handovers are executable and ready for Goal D3 work in the other products.
- Seamless Integration: the provider-independent contract, FHIR, SMART and secure-messaging foundations remain intact without creating live partner dependencies.

## Simple UX preservation

No primary navigation item was added. Long histories and advanced controls remain progressively disclosed. Validated instruments remain atomic, while optional measures rotate to avoid routine questionnaire stacking. Parent and child estimates are calculated separately, and longer clinically justified work is clearly identified before it starts.

## Benchmark reconciliation

Starting counts:

- 168 Verified
- 56 Partial
- 2 Not started
- 6 Decision required
- 3 Deferred
- 1 Blocked
- 33 Excluded

Goal D2 counts:

- 187 Verified
- 43 Partial
- 2 Decision required
- 2 Deferred
- 1 Blocked
- 1 Not started
- 33 Excluded

Open non-excluded requirements reduced from 68 to 49. All 269 identifiers and all 33 accepted exclusions are preserved. The remaining 49 rows comprise 24 genuine external dependencies, 23 clinical, scientific, legal or regulatory release gates, and 2 approved future-roadmap items. No category A independently achievable engineering work remains.

Detailed records:

- `docs/strategy/FEATURE_RECONCILIATION.csv`
- `docs/reports/GOAL_D2_BENCHMARK_DELTA.csv`
- `docs/reports/GOAL_D2_REMAINING_REQUIREMENT_BACKLOG.csv`
- `docs/product/GOAL_D2_SUPPLEMENTARY_REQUIREMENTS.csv`

## Reconciliation of the 21 approved decisions

| Decision | Goal D2 disposition |
|---|---|
| 1. Synthetic SNAP-5, Navigator and Monitor integration | Monitor-side contracts and handovers are complete. Other-product producer work is reserved for Goal D3. |
| 2. Adult ADHD | Recorded as a future-roadmap item. |
| 3. Ambient transcription | Recorded as a future-roadmap item. |
| 4. Paediatric sleep | Implemented as one factual longitudinal domain. |
| 5. Parent burden | Implemented with a 3 to 5 minute target and 10 minute routine ceiling. |
| 6. Child participation | Implemented with a focused clinician-facilitated content set. |
| 7. Age through 17 | Implemented with instrument-specific eligibility. |
| 8. Existing hosted environment | Reused without a duplicate paid environment. |
| 9. Email and SMS | Provider configuration and application controls remain functional. External testing awaits verified recipient details. |
| 10. Factual and clinician-directed boundary | Preserved throughout calculations, sleep, reports and monitoring. |
| 11. Commercial model | Retained as a future-roadmap decision. |
| 12. Technical assurance | Cumulative local, database, hosted, security and dependency checks passed. External penetration testing remains pre-release. |
| 13. Private demonstration within rights | Implemented with instrument activation and content gates. |
| 14. Both family operating modes | Implemented with a record-preserving transition. |
| 15. Clinical references | Provisional server-controlled growth, AAP screening and RCH guide comparisons are implemented. |
| 16. Paediatric programme | Seven versioned provisional stages are implemented. |
| 17. Custom measures | Retained as a future-roadmap item. |
| 18. Five reports | Five code-controlled templates and representative synthetic PDFs are complete. |
| 19. Embedded Science | Coverage register completed across major domains. |
| 20. Custom domain | Worker route is configured, but parent-zone authority is still unavailable. Exact action is recorded below. |
| 21. Complete before expert guide | All independent category A work is complete. Expert engagement remains stopped. |

## Hosted deployment

- Application: `https://threadline-monitor-private.oliver-136.workers.dev`
- Worker version: `87be4948-9efc-470b-91fa-ae325624c34b`
- Deployment time: 27 November 2026 at approximately 8:38 pm AEDT
- Supabase project: independent Monitor project `qpgapsftokybjthwlmrb`, Sydney region
- Hosted migrations: cumulative Goal A, Goal B, Goal C, Goal D and Goal D2 migrations applied
- Private gate: unauthenticated request returned 401
- Indexing: `X-Robots-Tag: noindex, nofollow` and `robots.txt` disallows all crawlers
- Communications: synthetic mode and unrestricted production delivery disabled

The live Goal D2 workflow test wrote only to the dedicated synthetic `QA Regression` patient. It recorded and re-read a sleep observation, diary activation and entry, child participation profile and bounded contribution. A fresh authenticated session confirmed persistence. Administrator and unrelated-family patient access were denied. Priya and all other curated showcase records were not modified.

## Backup and recovery basis

The hosted Supabase project reported completed managed backups on 26 November 2026 at 10:01 pm UTC and 25 November 2026 at 10:28 pm UTC in `ap-southeast-2`. The latest completed backup was less than 24 hours old before migration. Point-in-time recovery is not enabled.

The existing Goal D isolated restore procedure remains the verified application recovery evidence. It restored the schema, synthetic records, audit history and approved artifact fixture and passed 15 integrity assertions. A new manual hosted CLI dump was not created because the Supabase CLI dump path requires Docker, which is not installed. This is a documented assurance limitation, not a claim of completed hosted restoration.

## Controlled communication status

SMTP2GO email and SMS provider configuration, template catalogue, preferences, scheduling, suppression, retries, delivery history, provider limits and application limits remain implemented. No external message was sent during Goal D2.

External delivery was withheld because this assignment did not provide both a currently verified recipient destination and receipt-confirmation path. SMS additionally requires a confirmed Australian sender identity and an approved test mobile number. To complete controlled evidence, the product owner must designate one verified test email inbox and one verified test mobile number, confirm the registered SMS sender identity, and authorise a specific non-clinical message to each destination. Delivery must then be returned to synthetic mode immediately after verification.

## Custom domain blocker

`monitor.threadline.com.au` is present in `wrangler.jsonc` as a custom-domain route. During deployment, Cloudflare accepted the Worker version but returned HTTP 400 for both custom-domain record operations. Public DNS currently returns `SERVFAIL`, and the hostname cannot be resolved.

Required owner action: make the `threadline.com.au` zone visible to Cloudflare account `1367e2037a7acf5f4335cdba64187c2d`, or grant the signed-in Threadline user sufficient zone and DNS permission in the account that owns that zone. The parent zone must not be transferred and unrelated records must not be changed. Once authority is available, redeploy the unchanged Worker configuration and confirm DNS, TLS, private-gate and no-index behaviour at the custom hostname.

## Representative evidence

- screenshots: `docs/screenshots/goal-d2/`
- five PDFs and checksum manifest: `docs/reports/artifacts/goal-d2/`
- Embedded Science: `docs/clinical/EMBEDDED_SCIENCE_COVERAGE_REGISTER.md`
- test evidence: `docs/reports/GOAL_D2_TEST_RESULTS.md`

## Remaining dependencies and owner actions

1. Provide Cloudflare zone visibility or delegated DNS authority for `monitor.threadline.com.au`.
2. Designate verified email and SMS test recipients and confirm the registered Australian SMS sender identity.
3. Obtain authoritative instrument definitions, permissions, scoring rights and clinical approval for rights-gated instruments.
4. Appoint clinical, evidence, privacy, safety, support and incident owners and approve the provisional monitoring configuration.
5. Complete legal, regulatory, safeguarding, accessibility and independent security release reviews before real-world use.
6. Authorise Goal D3 before changing SNAP-5 or Navigator producers.

## Restrictions preserved

- synthetic data only;
- private demonstration access only;
- no real-world clinical use;
- no public release or expert distribution;
- no restricted questionnaire content;
- no unrestricted external messaging;
- no live HealthLink transmission or compliance testing;
- no payment or added recurring charge;
- no SNAP-5 or Navigator repository modification;
- no Goal D3 or Goal E work; and
- original freeze tag unchanged.
