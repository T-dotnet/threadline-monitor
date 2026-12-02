# Phase 1 completion report

Date: 26 November 2026

Status: Application implementation and private deployment verified. Canonical-domain attachment is outstanding.

## Deployment

- Temporary private origin: `https://threadline-monitor-private.oliver-136.workers.dev`
- Canonical origin: `https://monitor.threadline.com.au`
- Cloudflare Worker: independent `threadline-monitor-private`
- Supabase: independent Monitor project in Sydney `ap-southeast-2`, MICRO plan
- Data mode: synthetic only
- Public indexing: blocked by `robots.txt`, `X-Robots-Tag`, and private authentication gates

The temporary origin is enabled because the signed-in Cloudflare account does not contain the `threadline.com.au` DNS zone. The application must remain private. It is not clinically approved and is not suitable for patient care.

## Implemented acceptance criteria

| Criterion | Result |
|---|---|
| Independent infrastructure | Pass. Separate Worker, secrets, Durable Object, Supabase database, Auth, Storage service, RLS, and credentials |
| Threadline design system | Pass. Authorised tokens and primitives, live primary green `#108560`, Threadline interaction patterns |
| Genuine authentication | Pass. Supabase email and password identities, confirmed synthetic emails, persistent sessions |
| Clinician approval | Pass. Pending restriction, administrator approval, approved access, suspension and rejection states, audit event |
| Professional verification distinction | Pass. UI and audit reason state that demonstrator approval is not identity or professional registration verification |
| Optional practice membership | Pass. Independent practice and membership records; no practice-wide patient grant |
| Patient and care team | Pass. Persistent synthetic patient, lead clinician, explicit family relationship, patient-scoped RLS |
| Clinician home and overview | Pass. Action-oriented home, patient list, current picture, evidence status, care team, timeline and profile sections |
| Family shell | Pass. Only explicitly linked patient is visible; no clinician navigation |
| Instrument independence | Pass. Interim SWAN identity and version remain distinct; no SNAP-5 equivalence claim |
| Versioned imports | Pass. Synthetic Evidence Package and measurement import stored with original structured payloads and audit events |
| Private demonstration gate | Pass. Password, rate limiting, signed request token, signed session cookie, no-cache and defensive headers |

## Synthetic identities

- `admin.monitor@threadline.com.au`: active administrator with account-review authority
- `clinician.monitor@threadline.com.au`: approved synthetic clinician
- `family.monitor@threadline.com.au`: active synthetic family identity linked only to Priya

All three identities and the Priya record are synthetic. They exist only in the independent Monitor Supabase project.

## Test evidence

- Vitest: 6 files, 21 tests passed
- TypeScript: `tsc --noEmit` passed
- Vite production build: passed
- Phase 0 validation: retained and rerun before final handoff
- Live gate: private page `200`, invalid password `401`, authenticated application `200`, health `200`, security headers passed
- Hosted authentication and RLS: admin active, clinician approved, family active
- Family scope: zero patients before explicit relationship on the first run, one matching synthetic patient after relationship
- Practice membership: did not change patient visibility
- Privilege escalation: family practice creation rejected
- Imports: one versioned Evidence Package and one versioned SWAN measurement import verified
- Audit: registration, administrator bootstrap, clinician status, synthetic patient, practice, family relationship, and import events present
- Browser: pending clinician restriction, administrator approval, clinician home, patient overview, care team, and linked family home verified in Chrome

## Screenshots

Browser screenshots were captured during live verification for:

- pending clinician restriction with professional-verification disclaimer
- administrator clinician-access screen
- approved clinician home
- synthetic patient list and Priya overview
- family home for the linked Priya record

The screenshots contain only synthetic data and were delivered as live verification evidence in the Phase 1 work session.

## Outstanding issues and decisions

1. Provide DNS zone ownership or delegated Cloudflare access for `monitor.threadline.com.au`. Do not change the root nameservers without a reviewed migration plan.
2. Confirm Supabase log retention, backup location, support access, and subprocessor handling before any real-data proposal.
3. Confirm the Priya historical report is entirely synthetic and its historical instrument wording may lawfully remain in restricted reference storage.
4. Assign clinical, privacy, safety, retention, and regulatory ownership before any patient-care use.
5. Complete rights review for interim SWAN reuse before any release beyond this synthetic demonstrator.
6. The production JavaScript bundle is about 563 kB minified and triggers a non-blocking code-splitting warning.
