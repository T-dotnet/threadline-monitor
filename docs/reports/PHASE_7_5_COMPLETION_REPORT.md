# Phase 7.5 completion report

Date: 26 November 2026

Status: completed for the private synthetic demonstrator. Phase 7.6 has not commenced.

## Delivered outcome

Phase 7.5 closes the engineering-quality and evaluation-preparation assignment without expanding Monitor's intended purpose. It preserves the approved simple UX, strengthens server-side participation and patient-creation boundaries, raises risk-based test coverage, reconciles every canonical requirement, establishes a coherent multi-state synthetic dataset and supplies independent evaluation, recovery, security, accessibility, provenance and release-gate evidence.

Private demonstrator: `https://threadline-monitor-private.oliver-136.workers.dev`

Frozen identifiers:

- Implementation commit: `e22334bc6fa6e90911bd0753620d98e0fdc57109`
- Cloudflare Worker version: `4041bd99-a1fb-4d1c-9403-0469cb182905`
- Supabase migrations: through `20261126002900_phase75_synthetic_patient_request_fix.sql`

The Worker and Workers.dev trigger deployed successfully. The same deployment again returned Cloudflare code 10082 for the custom domain because the deployment identity cannot infer or administer the parent zone. Successful trigger changes were retained. The custom domain remains blocked by parent-zone authority and does not block the private release.

## Engineering quality assessment

- 21 test files and 105 automated tests pass.
- Coverage is 47.66% statements, 34.99% branches, 32.96% functions and 58.02% lines.
- Enforced thresholds increased to 46% statements, 34% branches, 32% functions and 57% lines.
- Production domain logic is 92.32% line covered.
- Professional reporting is 96.55% line and 67.26% branch covered.
- Worker code is 93.15% line and 65.44% branch covered.
- External teacher and child collection is 72.88% line and 60% branch covered.
- All production source remains in the denominator. Only the Vite entry point, type declarations, tests and static synthetic fixture data are excluded where execution coverage is not meaningful.
- Production dependency audit reports no known vulnerabilities.
- TypeScript, production build, Phase 0 validation, repository quality scan and migration application pass.

The 80% line and 70% branch aspirations are not reached at whole-repository level. Remaining low coverage is concentrated in the large authenticated data hook and several interaction-heavy application panels. Safety-critical domain, report, exchange, scoring and Worker areas have materially stronger evidence. Coverage is reported honestly rather than improved through broad exclusions.

## Functional completeness

All 269 requirements remain in the authoritative register:

| Status | Count |
|---|---:|
| Verified | 124 |
| Partial | 57 |
| Not started | 30 |
| Excluded | 36 |
| Decision required | 12 |
| Deferred | 9 |
| Blocked | 1 |

All 91 baseline Partial or Not started requirements have a Phase 7.5 category and row-level explanation. The audit does not mark clinical, licensing, regulatory or external work verified. Details are in `PHASE_7_5_FUNCTIONAL_COMPLETENESS.md` and `PHASE_7_5_OUTSTANDING_REQUIREMENTS.csv`.

## Implemented remediation

1. Database enforcement now requires teacher participation acknowledgement and preserves the existing child assent, sharing and assistance checks. Direct RPC callers cannot bypass the UI notice.
2. The clinician synthetic-patient RPC was corrected to the current request lifecycle. It now creates `pending` requests with the governed definition, issue time and creator provenance instead of the retired `requested` status.
3. Professional report tests execute clinical and family generation, multi-page layout, separated informants, physical health, growth, evidence provenance, amendment context, sharing restrictions and draft marking.
4. Communication tests cover authentication, provider configuration, allowlists, sensitive content, invalid payloads, bounded queue claims, provider acceptance and fail-closed empty-recipient behaviour.
5. Security invariants enumerate public-table RLS, hardened `security definer` search paths, private-gate headers, locked delivery and disabled synthetic observability.
6. A representative 5,000-measurement, 10,000-point history confirms informant and domain separation and deterministic ordering.

## Live verification

All 12 live suites pass against the independent Monitor services: authentication, Phases 3, 4, 5, 5.1, 5.2, 5.3, 6, 7.1, 7.2, 7.4 and 7.5.

The Phase 7.5 live suite confirms:

- family cross-patient access is rejected;
- administrator blanket patient access returns zero rows;
- family access to clinician-only imported evidence returns zero rows;
- missing teacher notice acknowledgement is rejected at the RPC boundary;
- acknowledged teacher participation starts correctly and the test invitation is revoked;
- patient export includes schema, checksum and synthetic provenance;
- family reports are limited to approved, explicitly shared family versions;
- account closure is a cancellable request lifecycle, not immediate clinical-record deletion;
- no external delivery occurs.

## Synthetic demonstration environment

- Priya: flagship complex longitudinal record.
- Anika and Aria: independent family monitoring.
- Eli: initial clinical baseline with open parent and teacher requests.
- Noah: clinician-only active synthetic treatment and tolerability monitoring.
- Zoe: established continuing-care context with family access and a goal.

The seed is idempotent and refuses non-synthetic records. Existing immutable Priya test history is retained rather than destructively reset.

## Sonar status

`sonar-project.properties`, LCOV and conditional GitHub Actions integration are ready. No external Sonar analysis or enforced quality gate has been observed. Owner action is required to approve the processing service, provision the independent project and add `SONAR_TOKEN` and `SONAR_HOST_URL`. The repository checks are not described as Sonar. Exact steps are in `docs/quality/SONAR_SETUP.md`.

## Security, privacy and consent

The internal assessment found and remediated the server-side teacher acknowledgement gap. No known high-severity production dependency vulnerability was found. RLS, invitation, role, audit, private-gate, export and communications controls pass positive and negative tests. Phase 7.4 policy acceptance, purpose-specific consent, append-only withdrawal and professional-review separation were reverified live.

This is not a penetration test, security certification, approved DPIA or legal review. MFA, privileged access, named responders, independent testing, retention, child safeguarding and separated-family policies remain pre-pilot gates.

## Accessibility and responsive design

The clinician, family, teacher and administrator experiences were reviewed against WCAG 2.2 AA engineering criteria. Semantic controls, labels, keyboard-operable native elements, textual status, progressive disclosure, mobile layouts and non-colour summaries are present. Current family, clinician, Priya, administrator and Instrument Library routes were visually checked on the deployed Worker.

No formal WCAG conformance is claimed. Screen-reader, keyboard-only, zoom, device, representative-user and complete contrast evidence remain outstanding. PDFs are searchable and readable but untagged; formal PDF/UA or an accessible HTML alternative remains a release decision.

## Performance and reliability

PDF and font tooling remains dynamically loaded, so the 711 kB fontkit advisory does not affect the default route. The default application and role routes remain split. No extra architecture was introduced solely to silence the advisory.

Large history separation, immutable imports, duplicate prevention, resumed sessions, report amendment, negative acknowledgements, retries, suppression and cross-session persistence pass. Formal production load, concurrency, browser-device and service-level tests remain outstanding.

## Backup and continuity

Supabase's documented paid-plan capability is daily database backup with seven-day Pro retention. Storage object contents are excluded. Proposed synthetic-review objectives are RPO 24 hours and RTO one business day, subject to owner approval.

An isolated restore was not executed because it creates a separately billed project. A precise no-overwrite exercise is prepared in `PHASE_7_5_BACKUP_AND_RESTORATION_PLAN.md`. The active demonstrator was not restored or modified destructively.

## Operational, provenance and science findings

Existing onboarding, approval, family access, support, incident, breach, complaint, suspension, revocation, closure, release, content-change, evidence-update, supplier and continuity procedures were reconciled. Implemented workflows are distinguished from responsibilities requiring appointed personnel.

The instrument audit found no Vanderbilt content, Yonder material, NovoPsych item bank or unapproved SNAP-IV or SNAP-5 wording in application screens, fixtures, reports, assets or Evidence Library content. Every instrument remains behind separate technical, licensing and clinical gates.

All 15 contextual evidence opportunities remain versioned, mapped, linked, limited and `in_review`. General science does not interpret an individual measurement or recommend treatment. Existing versioned configurations, scoring provenance, exports, evidence versions and audit history support future governed research translation without adding speculative research infrastructure.

## Independent evaluation materials

- role-specific accounts and restrictions;
- synthetic patient descriptions and task starting states;
- repeatable clinician, family, teacher, child and administrator tasks;
- SNAP, Evidence Package and synthetic HealthLink fixture locations;
- representative report and Evidence Library paths;
- reset and contamination-control procedure;
- stable desktop and mobile screenshot manifest;
- known limitations and demonstration restrictions.

These are in `docs/evaluation`. They make the actual application independently reviewable without relying only on this report.

## Strategic differentiators

- Radical Simplicity: no new top-level navigation or default-screen complexity; evidence, histories and administration remain progressively disclosed.
- Embedded Science: instrument, scoring, evidence and report versions retain source, limitation and review provenance.
- Connected Ecosystem: synthetic SNAP and Evidence Package contracts preserve source identity and independent product boundaries.
- Seamless Integration: provider-independent communication and secure-messaging lifecycles remain testable while Monitor operates standalone.

## Planning integrity

Phase 7.5 remained within authorised scope. No real data, external communication, live HealthLink, new recurring charge, destructive restore, public release or Phase 7.6 work occurred. Reference repositories were not modified. The private gate, production delivery locks, IP provenance and Git history remain intact.

## Decisions and dependencies

The prioritised decision register is `docs/governance/PHASE_7_5_RELEASE_GATE_AND_DECISION_REGISTER.md`. The immediate decisions are accountable owner appointments, specialist regulatory and legal determinations, instrument permissions, requirement 14.06 definition, Sonar processing approval, recovery objectives and exercise funding, independent evaluation scope, and Cloudflare parent-zone authority.
