# Phase 1 security baseline

- Patient access requires an active guardian or clinician relationship.
- Care-team management requires an active lead-clinician relationship.
- Application checks and Postgres RLS both enforce patient scope.
- Anonymous database access is revoked.
- Hosted mutations use narrow RPCs rather than direct table writes.
- Synthetic patient creation is the only Phase 1 patient mutation in the schema.
- Audit events exclude clinical payloads and are append-only to application users.
- Scoped-link, storage, invitation, and report-sharing policies remain closed until their implementation phases.
- Worker responses disable caching and indexing and set defensive response headers.
- Production access, real data, external delivery, analytics, and AI services are not authorised.
- A signed, rate-limited Cloudflare password gate protects the private demonstrator before application authentication.
- The gate uses a short-lived HMAC-signed form token to prevent cross-site form submission, including browsers that send the privacy-preserving `Origin: null` value under the strict referrer policy.
- Supabase Auth uses PKCE, persistent secure browser sessions and the canonical HTTPS redirect origin.
- Clinician access requires an audited administrator transition from pending to approved.
- Practice membership never satisfies the patient-access predicate.
- Synthetic administrator authority is limited to account-status review and audit visibility. It does not grant patient access through the patient predicate and is not represented as professional verification.
- Live verification covers pending clinician denial, approved clinician access, family relationship scoping, practice neutrality, forbidden family practice creation, versioned imports, and audit creation.

## Phase 5.3 communications controls

- Production delivery cannot be selected in the database or Worker configuration.
- Restricted delivery requires a private-gate session, a Supabase administrator JWT and a separately configured Worker recipient allowlist.
- SMTP2GO API credentials are never returned to the browser or stored in Supabase.
- Template keys and versions are code-controlled; there is no unrestricted message authoring interface.
- Patient names, diagnoses, medication, scores, findings and treatment content are rejected at database and Worker boundaries.
- Event idempotency keys, row locks and claim leases prevent duplicate processing after retries or deployment restarts.
- Provider attempts and failures are persisted separately, while full provider responses and clinical payloads are not retained.
- SMS consent, availability, reminder preferences and timezone are persistent and auditable.
- Supabase enforces separate Australia/Sydney daily ceilings of 25 email and 5 single-unit SMS dispatch attempts. Failures and retries consume quota, while atomic claim reservations prevent concurrent processors from exceeding it. The 25-email ceiling complements the provider limit, while the SMS ceiling bounds the currently displayed daily cost at USD $0.25.
- The Worker direct-send endpoint requires a separate explicit enable flag in addition to restricted-test mode and its shared secret. The deployed configuration does not include that flag.
- The CI quality job runs tests with coverage, a production build, dependency audit and secret-pattern scanning. Sonar analysis is conditional on existing account secrets and introduces no recurring service automatically.

## Phase 7.3 production security gates

- The current controls are appropriate for a private synthetic demonstrator, not a production security certification.
- Real-patient use requires a formal threat model, independent penetration test, privileged-access and MFA policy, periodic access review, tested secret rotation, safe production monitoring and named incident responders.
- Family invitation, account recovery, shared-device, separated-family, report download and recipient-error scenarios require explicit abuse-case testing.
- Supplier contracts, subprocessors, support access, logging, retention, exit and security assurance require review before real data.
- No ACSC Essential Eight maturity level, ISO certification, privacy compliance or Australian-only processing claim is made.

## Product Completion Programme Goal D controls

- Organisation membership and patient authority remain separate predicates. Practice membership never grants broad patient access.
- Application sessions are registered against the authenticated JWT session identifier and may be revoked without changing clinical provenance.
- OpenID Connect metadata requires HTTPS and PKCE. External provider secrets are neither accepted by the browser nor stored in provider metadata.
- Operational-event validation rejects patient identifiers, names, clinical content, responses, medications and report content.
- Worker health responses expose configuration presence and safe status only, not credential values or infrastructure secrets.
- Communications HTML preview is rendered as text and no longer uses unsafe HTML insertion.
- Goal D tables have RLS and scoped policies. Administrative operations remain audited and do not create patient access.
- Automatic deletion and payment collection are constrained false.
- The repository security gate checks unsafe HTML injection, dynamic execution, wildcard CORS, client service credentials, Worker security headers and Goal D RLS coverage.
- Local security checks, dependency audit and database behaviour tests are engineering assurance only. No penetration test, formal certification or hosting-provider assurance is claimed.

## Goal D4C encrypted-storage verification

Verified on 28 November 2026 for canonical acceptance requirement 10.02:

- Supabase CLI 2.75 reported the independent linked project `threadline-monitor` (`qpgapsftokybjthwlmrb`) in `Oceania (Sydney)`.
- Supabase's current [Security page](https://supabase.com/security) and [Data Residency and Transfers FAQ](https://supabase.com/legal/privacy-resources/data-residency-and-transfers-faq) state that customer data, database data and backups are encrypted at rest with AES-256. The FAQ describes per-project keys protected by FIPS 140-2 compliant HSMs.
- Monitor persists synthetic clinical records, authentication records and storage objects only in the independent Supabase project. The Cloudflare Worker has no KV, D1 or R2 patient-data store. It serves application assets, enforces the private gate and invokes Supabase over HTTPS.
- HTTPS-only service URLs, Worker HSTS, no-store responses, database RLS and independent secrets remain verified repository controls.

This is provider and configuration evidence, not an independent audit of provider cryptography, account controls or the full processing chain. It does not support a production security certification, real-patient release or Australian-only processing claim.
