# Phase 7.5 engineering security review

Date: 26 November 2026

Status: internal, non-destructive engineering assessment of synthetic services. This is not an independent penetration test or certification.

## Result

No critical or high-severity dependency vulnerability was reported by `pnpm audit --prod --audit-level high`. The review found one material defence-in-depth gap: teacher participation acknowledgement was required by the interface but not by the underlying anonymous RPC. Migration `20261126002800_phase75_external_participation_enforcement.sql` now requires this acknowledgement at the database boundary and retains the existing child assent, sharing and assistance checks.

## Control assessment

| Area | Implemented evidence | Residual gate |
|---|---|---|
| Authentication and session | Supabase password authentication, PKCE client, role and account status checks, separate signed private-gate cookie | MFA, privileged-session policy and independent abuse review before real use |
| Password recovery and enumeration | Generic recovery response and Supabase-managed token flow | Independent abuse and rate-limit testing |
| Invitations | Random teacher or child token, SHA-256 hash at rest, expiry, revocation, single use and patient scope | External penetration testing and operational recipient-verification policy |
| Teacher and child participation | UI notice, child assent and sharing disclosure, server-enforced participation context, audit event | Clinical, safeguarding and legal review of wording and authority |
| Patient access | Relationship-based RLS, no practice-wide patient access, patient-scoped clinician and guardian relationships | Periodic access recertification and separated-family operating procedure |
| Administrator isolation | Admin can govern accounts but does not receive blanket patient access | Break-glass design and privileged-access monitoring |
| Supabase RLS | Automated test enumerates every public table and verifies explicit or governed dynamic RLS enablement | Independent database policy review before clinical pilot |
| Input and injection | Parameterised Supabase queries, typed validation, frozen instrument definitions, escaped HL7 and email content, bounded RPC inputs | Fuzz testing and independent application security review |
| XSS and CSRF | React escaping, HTML email escaping, strict origin and signed gate token for outer login, CSP, same-site cookies | CSP retains inline styles for the current design system; reassess if script or third-party content changes |
| Upload and export | No general file upload; structured JSON import validation; patient export is authenticated, scoped, checksummed and audited | Download-device guidance, retention policy and malware controls if uploads are later added |
| Reports | Patient RLS, immutable approval records, audience-specific family content and explicit sharing | PDF/UA work and local device protection |
| Secrets | Environment and Worker secrets, repository secret-pattern scan, no service-role key in browser | Formal rotation exercise and account inventory |
| Audit | Append-only clinical records, audit events for privileged and clinical workflows, provenance snapshots | Central alerting, retention and named reviewer |
| Rate limiting and abuse | Durable Object private-gate limiter, communication quotas, retry limits, idempotency and provider limit | Independent endpoint load and abuse testing |
| Deployment | HTTPS redirect, HSTS, no-store, noindex, frame denial, content-type protection, restrictive permission policy and CSP | Custom-domain zone authority remains blocked |

## Privacy and consent regression scope

The live Phase 7.4 suite covers applicable policy acceptance, own-record RLS, purpose-specific grant and append-only withdrawal, administrator-only professional review and audit creation. Phase 7.5 adds static enforcement for every public-table RLS boundary and server-enforced invited-participant notices. Existing suites cover patient invitations, revocation, family report sharing, structured imports, data export and account closure requests.

Account closure remains a request lifecycle. It is not described as immediate deletion of clinical, safeguarding, audit or legally retained records. Retention, erasure exceptions, safeguarding and authority disputes remain formal release gates.

## Testing boundary

Testing used only synthetic identities and non-destructive requests. No credential attack, denial-of-service test, production secret disclosure, external recipient delivery or third-party penetration activity was performed.
