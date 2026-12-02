# Phase 2.1 completion report

Date: 26 November 2026

Environment: private synthetic demonstrator

Deployment: `https://threadline-monitor-private.oliver-136.workers.dev`

## Outcome

Phase 2.1 is deployed to the existing independent Monitor Worker and Sydney Supabase project. The release adds the governed Instrument Library, preserves Phase 2 collection and evidence behavior, applies the approved common Threadline branding, and retains the two-layer private access model.

## Implemented functionality

- administrator-only searchable and filterable Instrument Library;
- exactly seven target families, with Vanderbilt excluded;
- persistent family-level catalogue and licensing records;
- separate technical, licensing, clinical, lifecycle and availability states;
- immutable code-deployed definition versions with release date, SHA-256 checksum and source links;
- read-only questionnaire previews using the same renderer as live collection;
- read-only scoring-method and algorithm-version display;
- governed synthetic activation and deactivation with server-side gates and required reason;
- immutable administrative audit events;
- aggregate usage without patient identifiers;
- RCADS-25 permission request 810 registered with limits and no questionnaire content stored;
- response-schema readiness for single choice, multiple choice, number, boolean, text and structured inputs;
- official Threadline logo, brandmark, favicon and application icons across public gate, sign-in and authenticated experiences;
- privacy-safe contextual browser titles;
- route-level code splitting for major views.

## Production build

Vite emitted separate chunks for the Instrument Library administration, patient workspace, clinician home, family home, patients, settings and question renderer. The prior monolithic bundle advisory is no longer emitted. No routing framework or new runtime dependency was added.

## Automated verification

| Check | Result |
|---|---|
| TypeScript `tsc --noEmit` | Passed |
| Vitest | 7 files, 30 tests passed |
| Vite production build | Passed, no bundle advisory |
| Phase 0 validator | Passed |
| Focused Node Phase 0 test | Passed |
| Live private gate | 200 gate, 401 invalid credential, 200 authenticated application, 200 health |
| Worker security headers | Passed |
| Live authentication and workflow | Administrator, clinician and family identities passed |
| Live RLS | Catalogue and licensing invisible to clinician and family; administrator patient count zero |
| Governance mutation | Clinician rejected; administrator synthetic deactivation and reactivation passed |
| Historical integrity | Results retained while the definition was inactive |
| Audit | Deactivation and reactivation audit records present |
| Branding assets | Logo, SVG favicon, ICO, touch icon and manifest return 200 with correct content types |

The repository instruction's broad `node --test` command was also invoked. Node's native discovery attempts to execute the Vitest TypeScript suites without the Vite loader and treats the credentialed live verification script as a test, so that broad command is not a valid all-suite runner in this repository. The authoritative application suite is `vitest run`, which passed all 30 tests. The native Node Phase 0 test was run explicitly and passed.

## Live governance evidence

- Catalogue families: SNAP-5, SWAN, RCADS-25, SDQ, WFIRS-P, CGI-S / CGI-I, Pittsburgh Side Effects.
- Licensing records: 7.
- RCADS permission request: 810, approved with limits.
- Vanderbilt catalogue records: 0.
- Clinical approvals: 0.
- Active definition: interim SWAN `phenx-px121502`, synthetic-only.
- SWAN definition hash: `de0b805c121089661c98ecf5148a04cfff89d1364fd748dbf8920d873aea93e0`.
- Administrator patient records visible: 0.
- Ordinary-user governance records visible: 0.

## Screenshot evidence

- `docs/screenshots/branding-desktop-sign-in.jpg`
- `docs/screenshots/branding-mobile-sign-in.jpg`
- `docs/screenshots/branding-clinician-home.jpg`
- `docs/screenshots/branding-patient-overview.jpg`
- `docs/screenshots/phase21-mobile-family-home.jpg`
- `docs/screenshots/branding-administrator-home.jpg`
- `docs/screenshots/phase21-instrument-library.jpg`
- `docs/screenshots/phase21-rcads-governance.jpg`

## Known limitations and decisions required

1. UCLA request 810 covers the recorded English Youth and Caregiver EHR incorporation use. Confirmation is still required for longitudinal Monitor use and the intended scoring and norm implementation.
2. No RCADS wording, response options, digital definition, scoring table or norm data is stored or active.
3. A clinical approving authority and workflow are required before any clinical approval or clinical activation can be recorded.
4. Restricted permission-document upload remains disabled until retention, access, malware scanning and deletion controls are approved.
5. SWAN remains private synthetic demonstrator only pending wider digital presentation and distribution confirmation.
6. Conditional questionnaire logic, programme availability and default schedules are not included in this foundation.
7. `monitor.threadline.com.au` remains blocked by unavailable Cloudflare zone ownership or delegation. The Worker deployment succeeded, while Wrangler again reported that it could not infer the zone for the custom domain.

Phase 3 has not commenced.
