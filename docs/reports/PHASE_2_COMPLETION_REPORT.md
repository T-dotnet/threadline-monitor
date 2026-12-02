# Phase 2 completion report

Date: 26 November 2026

## Outcome

Phase 2 is deployed to the existing private demonstrator at `https://threadline-monitor-private.oliver-136.workers.dev`. The canonical custom domain remains a separate DNS-zone task and did not block development. The deployment remains protected by the private demonstration gate, Supabase application authentication, RLS and synthetic-only data restrictions.

## Implemented acceptance path

- Open Priya's persistent synthetic record.
- Review the immutable synthetic Evidence Package and historical SWAN response import.
- Mark a historical measurement as a historical reference or establish a separate treatment baseline as lead clinician.
- Start, autosave, leave and resume a configurable questionnaire.
- Record explicit missing states without converting them to zero.
- Submit a complete questionnaire and retain its frozen definition, definition hash, raw responses and scoring provenance.
- Review historical and collected measurements in one history while retaining source and date distinctions.
- Distinguish parent and teacher contributions.
- Expand a result to inspect the original responses underlying its derived domain means.
- Reload and sign in again without losing data.

## Test evidence

- TypeScript compile: pass.
- Vitest: 7 files, 25 tests, all passed.
- Production Vite build: pass. One non-blocking bundle-size advisory remains.
- Live private gate: pass, including invalid-password rejection, signed access, synthetic-only health response and required security headers.
- Live Supabase workflow: pass for three synthetic identities, patient isolation, optional-practice neutrality, family privilege rejection, definition hash, draft resume across authenticated clients, 18-response submission, domain scoring, source-response retention, historical baseline and audit actions.
- Browser workflow: pass for clinician history, family request visibility, family parent autosave and full-reload resume at the next item.

## Screenshots

- `docs/screenshots/phase2-clinician-measurements.png`
- `docs/screenshots/phase2-family-questionnaire.png`

## Known limitations and decisions

- `monitor.threadline.com.au` still requires the correct Cloudflare zone or delegated DNS access. The Worker URL is operational.
- Interim SWAN remains private-demonstrator content. Written confirmation is still recommended before wider distribution or public release.
- The active interim definition requires all 18 responses for scoring. Missing states can be saved in a draft but block submission and are never treated as zero.
- No cut-offs, norms, percentiles, total score, SNAP alignment transform or clinical interpretation are implemented.
- Additional instruments remain inactive until authoritative wording, rights, scoring and clinical review are approved.
- The 578 kB JavaScript bundle produces a non-blocking code-splitting advisory.
- The repository-wide native `node --test` discovery also attempts to execute Vitest TypeScript files and the live-auth utility. The configured Vitest suite and the focused Phase 0 Node test are the valid test entry points.
