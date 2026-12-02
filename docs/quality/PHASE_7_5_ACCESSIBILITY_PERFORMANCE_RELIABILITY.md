# Phase 7.5 accessibility, performance and reliability assessment

Date: 26 November 2026

## Accessibility engineering assessment

WCAG 2.2 Level AA is the engineering reference, not a conformance claim. Clinician, family, teacher and administrator routes use semantic headings, labelled native controls, visible focus treatment, status text in addition to colour, responsive layouts and restrained navigation. The external teacher and child questionnaire uses a fieldset and explicit participation labels. Error feedback is textual and actions remain keyboard-operable.

Automated component and browser journeys support name, role, label, responsive and route evidence. Remaining formal work includes keyboard-only observation across every journey, NVDA and VoiceOver testing, 200 and 400 percent zoom, contrast measurement of every state, focus recovery after asynchronous errors, representative cognitive-accessibility evaluation and touch-target measurement on physical devices.

Charts provide textual tables or summaries alongside visual marks. The charts themselves are not a sole source of meaning. Generated PDFs use embedded fonts, searchable text, strong contrast, page numbering and written chart context. They are not tagged PDFs and no PDF/UA or assistive-technology reading-order claim is made. A tagged-PDF implementation or an accessible HTML equivalent decision is required before clinical release.

## Performance assessment

The application keeps report PDF generation behind a dynamic import. This protects the default shell from the large `pdf-lib`, `fontkit` and embedded-font path. The production build advisory is therefore a known lazy-chunk advisory, not evidence that the default screen loads that code. Adding manual chunk rules would add complexity without changing when the report code is requested.

Representative performance risks and controls:

- patient, timeline and measurement histories use progressive disclosure rather than rendering every row by default;
- Evidence Library search is local over the governed small catalogue;
- structured imports validate before persistence and use immutable snapshots and idempotency keys;
- communications processing limits each claim to 30 records and enforces application and provider caps;
- report generation is client-side, deterministic and isolated from approved source records if generation fails;
- private-gate and health responses are small and do not expose clinical identifiers;
- no background analytics or session-replay payload is loaded.

No production-scale load test or real-user mobile performance study was performed. Before clinical pilot, agree patient and history volumes, run browser performance traces on supported low and mid-range devices, measure database query plans with representative synthetic volumes and define service-level objectives.

## Reliability and recovery verification

The automated and live suites exercise resume-after-interruption for measurement and review workflows, immutable source snapshots, missing-response rejection, duplicate import prevention, idempotent exchange, report amendment lineage, positive and negative acknowledgements, controlled communication retries, cancellation and completion suppression, account and relationship revocation and cross-session persistence.

Partial failures preserve source records. PDF failure does not change report approval. Provider failure records an attempt and does not mark delivery successful. Partner unavailability does not block standalone care. Approved reports remain immutable and amendments supersede rather than overwrite.

Remaining reliability work is operational: independent uptime monitoring, alert ownership, formal concurrency and load testing, isolated backup restoration, device and browser support matrix, and exercised supplier-outage and credential-rotation scenarios.
