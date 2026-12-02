# UX draft: record structure and Care

2 December 2026. Owner-authorised frontend work on `ux-dan-experience-redesign`, starting at `79b242f77feacdf115b378bc5f65d9a2d17b7240`.

The draft makes Care a place to read dated care records, with one patient-level Record action and a separate Care setup dialog. Current monitoring-plan facts appear in Overview, with compact plan context also available in Evidence. This follows the owner's latest feedback and supersedes the earlier proposal for a Current care tab inside Care.

This is a reviewable implementation slice, not completion of the six-phase rebuild or acceptance of all 44 Review v5 issue groups. The [baseline](phase0-baseline.md), [per-finding draft coverage](v5-draft-coverage.csv) and [capability preservation record](feature-preservation.csv) distinguish implemented UI changes from outstanding work. Historical benchmark and feature-register statuses are unchanged.

## Page responsibilities

| Destination | Main question | Default and deliberate actions |
| --- | --- | --- |
| Home | What work is available? | Explicit worklist actions. Start review reaches the review workflow. |
| Clients | Where is the child's record? | Search, open-request filter and sort, retained on return within the session. |
| Overview | What is the current situation? | Current chapter context, goals, recent contributions and the saved monitoring plan, stage, version and status. |
| Story | What has happened over time? | Current contributions before earlier chapters, with dates and source detail. The contribution graphic is secondary. |
| Care | Which care events have been recorded? | Dated records, local search, topic views and bounded initial history. Configuration is excluded from event history. |
| Care setup | How is care organised? | Monitoring, physical-check requirements, child participation and diary activation. A single dialog changes to one labelled form at a time. |
| Evidence | What was measured, by whom and when? | Results and Questionnaires are the two views. Each latest result includes its compatible trajectory, with separate History and Source controls. Original responses and imports remain available in the same Results view. |
| Reviews | What review work or history is available? | Visible record destination using the existing governed review workflow and report history. |
| Sharing | What communication, resources and access apply? | Separate messages, resources, connections and permissions, using existing enforcement. |

The global Record menu creates care events and contributions. It does not configure child participation, a monitoring stage, physical-check requirements or diary activation. Topic views read existing data; adding and updating uses protected modal forms. The recording checklist remains secondary and does not determine clinical readiness.

Existing questionnaire status, due date, Reminder, Extend, Cancel and invitation actions now share one row in Evidence. Care setup no longer repeats the operational request list. Teacher and youth invitation fields use protected modals, with the existing consent, norm-reference and role checks. Filters and Start/Resume lock while a request action is pending. Filtered rows remain mounted but hidden so an uncopied one-use link survives filtering. This is transient page state, not durable token recovery. The Add or request measure modal retains existing add-to-plan, one-off and review operations; legacy combined callers retain that authoring capability.

Evidence brings latest and earlier results together rather than repeating them across tabs. Each reporter's series retains its own dates, values, instrument and scoring identity. Inline charts use the unchanged date positions and scales, provide an equivalent dated value table and show one observation without inventing a trajectory. History opens the exact selected submission's responses. The old `/evidence/history` address remains an alias that opens history within Results.

Care histories retain numeric goal values and their accompanying notes, dated status changes, everyday observations and source metadata. Physical records entered in error remain visible as history and explicitly excluded from active summaries. Configuration changes are not relabelled as clinical events. Date-only ties use a deterministic display order and are not represented as verified event chronology.

## Feature-register delta and preservation

No new clinical capability, instrument, scoring rule, threshold, schedule, diagnostic logic or treatment advice is introduced. This draft changes the presentation and entry points of existing capabilities. The preservation CSV records the relevant UI routes, form contracts and checks without changing the canonical denominator or re-certifying historical Verified rows.

The forms preserve existing method names, fields, clinical record types and statuses. The existing plan action implementation is reused by Care setup and inline Evidence plan controls; stage changes still require Apply stage. Scheduled request matching includes request purpose and the exact plan version; unmatched open requests retain their own controls in Evidence. Request purpose and plan version remain available in each row and its details. Existing imports, original responses, teacher and youth collection controls, report approval and sharing enforcement remain in their owning components.

Navigation retains account approval, suspension, recovery, legal and policy gates, administrative and external-invitation paths, patient access checks and family-specific views. Role-safe route normalisation does not replace backend authorisation. No change is made to `src/domain`, `src/lib`, `src/app/use-demo.tsx`, Worker code, database migrations, policies, deployment configuration or dependencies.

The feature flag remains as configured by the environment. The redesigned clinician record is used when `VITE_THREAD_CHAPTERS=true`; the legacy path is retained. Existing flag-dependent gaps, including legacy-only profile/export, care-team and care-mode surfaces, are recorded as limitations rather than claimed to be complete UI parity.

## Interaction protection

The observation sheet and Care dialogs manage initial focus, keyboard containment, Escape, background inertness and focus return. Dirty dismissal requires a deliberate discard. Busy forms disable editing and dismissal; successful single-record saves wait for Done. Accepted navigation dismisses the old overlay, while cancelled or busy navigation retains it. Care setup has a separate navigation dismissal callback so closing a route-backed dialog cannot recursively navigate.

New Care forms begin substantive choices without an answer selected, mark required inputs and preserve multiline narratives. Saved participation settings prefill from the stored profile. Observation informants also require an explicit choice. Failed or unconfirmed saves retain input and avoid claiming that an acknowledged write did not happen. This frontend wording does not fix the underlying write-plus-refresh acknowledgement contract or establish idempotency. The observation and participation forms offer a read refresh before another submission.

## Strategic evaluation

| Pillar | Support and limit |
| --- | --- |
| Story First | Child identity, goals and current contributions remain visible before deeper history. Sources and dates are retained. No causal meaning is inferred. |
| Radical Simplicity | Default Care is a reading surface. One global Record action, one setup entry, bounded history and progressive disclosure reduce competing decisions. Findability and time targets remain hypotheses. |
| Embedded Science | Instrument, domain, person reporting, scoring and source identities remain distinct. Real zero values are displayed. Existing clinical and licensing gates remain authoritative. |
| Seamless Thread | Typed addresses, browser Back, current navigation state, retained client retrieval and protected drafts support continuity. Same-day persistence and end-to-end care-cycle acceptance remain pending. |
| Connected Ecosystem | Existing source responses, imports, connection and consent controls remain available. Independent operation is preserved. No new live integration, partner endorsement or continuous clinical oversight is claimed. |

## Verification and evidence boundary

The final executed technical checks are recorded in [verification.json](verification.json). Tests use synthetic fixtures and injected failures. Browser checks use the actual edited components in a separate, labelled local harness at port 5187. Desktop and 390 by 844 checks cover populated Care history, a single Record action, setup and nested participation dialogs, return navigation, record read-back, Overview plan facts and Evidence navigation. The checked Care and modal states have no horizontal overflow at 390 px. This does not establish physical-device, screen-reader or whole-product accessibility acceptance.

The QA harness is ignored local tooling, uses in-memory synthetic data and makes no live database calls. Example care records are labelled as examples. Evidence examples use the existing authorised synthetic instrument definition and scoring implementation, without adding wording, norms or a scoring method. Refresh resets the examples. The harness, screenshots, restricted materials and environment values are not part of the application PR.

Raw baseline and draft screenshots are retained in the local review workspace at `rebuild-plan/phase-0/evidence`. Final Care evidence includes `redesign/care-final-desktop.jpg`, `redesign/care-final-mobile.jpg`, `redesign/care-settings-final-mobile.jpg` and `redesign/overview-final-desktop.jpg`. These captures do not prove hosted source parity or backend durability.

## Dependencies, decisions and exclusions

The supplied Value Proposition and Brand Promise was read successfully. The Clinical Product Brochure returned 404 and the UX Principles and Acceptance Framework returned 403. Those documents and Dave and Mel's feedback remain inputs for the next review. The current style-guide file was not recovered; the implementation preserves incumbent Threadline tokens, fonts and approved shared components.

The environment configuration has not been supplied. An ignored `.env.local` path was prepared with blank values. Authenticated local backend, durable saves, scheduling, report handoff and revocation, questionnaire observation-date persistence, missing-response completion and same-day ordering need isolated end-to-end verification. Questionnaire answer semantics, effort estimation and the complete mobile questionnaire editor remain outside this slice. Overview now distinguishes absent tolerability records from existing observations without interpreting uncertain responses as an explicit negative.

No real clinical use, database or security redesign, content activation, instrument permission, clinical approval, regulatory determination, production deployment, merge or release acceptance is authorised by these results. SNAP-5 and interoperability remain existing strategic directions; no interface, endorsement or new research access is added. The historical frozen demonstrator and curated records are unchanged.

Owner-authorised IA decisions and design provenance are appended to the [decision log](../../governance/DECISION_LOG.md) and [IP provenance record](../../governance/IP_PROVENANCE.md). No additional approval was needed for this branch work. Clinical, security, licensing and release decisions remain with their respective owners.

## Design references

Mobbin research informed the read-view plus deliberate edit-overlay structure: [Copilot client detail](https://mobbin.com/flows/d2652c8f-f9ba-4b9b-9bc1-a19c39a42d4f?tab=screens), [Heidi patient-profile modal](https://mobbin.com/screens/fb08a103-00c6-4d6b-94a4-f3ee2bc88b30) and [Fresha specific-entry modal](https://mobbin.com/screens/8854cea4-c75c-4fab-a4a8-061fb6f4a769). These were inspected as composition references. No third-party code, assets, clinical vocabulary or instrument content was copied, and static screenshots are not evidence of their persistence, keyboard or accessibility behaviour. The code is new Threadline-authored work using existing components; no shadcn dependency was needed.
