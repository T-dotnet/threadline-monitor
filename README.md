# Threadline Monitor

Independent measurement-based care platform, initially configured for paediatric ADHD.

## Current local preview

This repository captures the Monitor app reviewed at <http://127.0.0.1:5187/> on 3 December 2026, including the current local interface changes and Storybook catalogue. The original application baseline is `6738b1f` from `Threadline-Org/threadline-monitor`, branch `ux-dan-experience-redesign`.

With Node.js 22 or newer and pnpm 11.25.0:

```sh
pnpm install --frozen-lockfile
pnpm dev:preview
```

Open <http://127.0.0.1:5187/> for the clinician view or <http://127.0.0.1:5187/?view=family> for the family view. The portable adapter lives in `preview/ux/`. It uses synthetic records held in memory, resets on refresh, and requires no account or environment file. Saving in this preview changes only the current browser session. It does not verify backend persistence or clinical suitability.

To build and serve the same preview:

```sh
pnpm build:preview
pnpm serve:preview
```

The build is written to `dist-preview/`. The backend-connected application continues to use the existing `dev` and `build` commands and requires its own environment configuration. The implementation history and platform documentation below describe that application.

The local [component catalogue and layout guide](docs/design/COMPONENT_SYSTEM.md) documents the shared divider system. Run `npm run storybook` for Storybook at `http://127.0.0.1:6007/`, and `npm run check:ui` to scan all application modules for component and divider consistency.

## Current status

Phase 0 is complete and published to the private GitHub repository. The baseline commit is `129c20e`, tagged `phase-0-2026-11-26`.

The consolidated Foundations and Reference Pack v0.2 has been added as an immutable discovery record and reconciled with the newer Phase 0 engineering documents. The owner approved Phase 1 implementation on 26 November 2026.

The Phase 2 evidence and measurement foundation is implemented and live behind the private Cloudflare gate. It uses React, Vite, an independent Cloudflare Worker, and an independent Sydney Supabase environment. It includes genuine authentication, clinician approval states, patient-scoped permissions, optional practice membership, clinician and family shells, persistent synthetic records, versioned and immutable instrument definitions, autosaved questionnaires, original-response traceability, calculation provenance, historical evidence review, clinician-confirmed baselines, audit records, and automated security checks. No real patient data is present. Attachment of `monitor.threadline.com.au` remains a separate DNS-zone task.

Phase 2.1 instrument governance and the common Threadline branding refinement are implemented and deployed. The Strategic Development Mandate v2.1 is reconciled across the active product, UX, architecture, measurement, interoperability and implementation documents. Its 269 feature IDs are preserved in an immutable source register with a separate evidence-based engineering reconciliation. This strategic update does not authorise Phase 3 or live partner, research or clinical work.

Phase 2 and Phase 2.1 completion evidence is recorded under `docs/reports`.

## Review order

1. `docs/product/PRODUCT_SPEC.md`
2. `docs/ux/UX_SPEC.md`
3. `docs/strategy/FEATURE_RECONCILIATION.md`
4. `docs/architecture/TECHNICAL_ARCHITECTURE.md`
5. `docs/measurement/MEASUREMENT_REGISTER.md`
6. `docs/interoperability/INTEROPERABILITY_SPEC.md`
7. `docs/planning/IMPLEMENTATION_PLAN.md`
8. `docs/governance/DECISION_LOG.md`
9. `docs/governance/IP_PROVENANCE.md`
10. `docs/governance/REFERENCE_REGISTER.md`

## Local development

```powershell
Copy-Item .env.example .env.local
pnpm install
pnpm dev
```

## Validation

```powershell
pnpm build
pnpm test
node scripts/validate-phase0.mjs
node scripts/reconcile-strategic-register.mjs
node scripts/test-live-auth.mjs <synthetic-test-password>
```


## Checkpoint 5188 component catalogue

The feature-parity preview remains at [port 5188](http://127.0.0.1:5188/). Its matching shared component catalogue runs at [port 6009](http://127.0.0.1:6009/) with `npm run storybook:5188` in this checkout. The toolbar identifies its source branch and commit. Use `npm run check:ui`, `npm run check:storybook`, `npm test` and `npm run build` to validate master changes. The preserved checkout and its catalogue on port 6007 remain separate.
