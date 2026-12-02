# Goal D accessibility report

Status: automated and engineering review only

Date: 27 November 2026

## Scope

Goal D reviewed the new organisation, session, support, governance and operations interfaces together with the cumulative semantic patterns used by clinician, family, teacher and administrator experiences.

## Improvements and checks

- New functionality remains inside existing navigation and uses semantic headings, forms, labels, buttons, details and status text.
- Mobile actions stack without requiring horizontal control rows.
- Destructive organisation and session actions have explicit labels.
- Status is not conveyed by colour alone.
- Support and correction forms preserve visible labels and native validation.
- Health and metrics have textual presentations rather than chart-only output.
- Questionnaire wording and existing administration restrictions are unchanged.
- `axe-core` automated checks run against representative Goal D account and operations content.
- Behavioural tests verify details disclosure, labelled inputs, mobile-safe controls and absence of automated accessibility violations in the tested rendering.

## Evidence

The automated accessibility suite is `test/goal-d-accessibility.test.tsx`. Representative captures are:

- `docs/screenshots/goal-d/platform-operations.png`
- `docs/screenshots/goal-d/account-operations-mobile.png`

## Limitations

Automated checks cannot establish complete accessibility conformance. Formal review must include keyboard-only journeys, screen-reader combinations, zoom and reflow, contrast measurement across all states, accessible report-PDF structure, representative users and any instrument-specific administration constraints.

No formal certification or representative-user validation is claimed.
