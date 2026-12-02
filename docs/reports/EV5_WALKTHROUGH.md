# EV5 authenticated walkthrough

Date: 28 November 2026

Application: `https://monitor.threadline.com.au`
Accounts: approved local synthetic clinician and family evaluation accounts

The checks below used the genuine private gate, Supabase authentication, hosted persistence and role policies. Screenshot names refer to `docs/screenshots/expert-evaluation/`.

## Journey 1: Priya

| Step | Result | Actual label or evidence |
| --- | --- | --- |
| Clinician home and planned review | Yes | Priya is surfaced by the dedicated presentation review date. `fig-clinician-home.png` |
| Read the Now chapter | Yes | Priya's story and separate contributions. `fig-now-chapter.png` |
| Show trajectories and source evidence | Yes | Evidence retains distinct raters and missing data. `fig-trajectory-treatment.png` |
| Review background and assessment history | Yes | Record information preserves sources and review state. |
| Find family goals | Yes | Goals remain prominent in the story and structured record. |
| Start or continue review | Yes | A resumable governed workflow is available. The Noah reference workflow is shown in `fig-review-steps.png`; Priya uses the same controlled eight-section configuration. |
| Reports and export | Yes | Approved family summary and controlled report history are available. |

## Journey 2: Noah

| Step | Result | Actual label or evidence |
| --- | --- | --- |
| Describe current situation | Yes | Story shows current treatment, physical record and tolerability. |
| Describe change since 23 September | Yes | Source-attributed developments are visible without causal claims. |
| Follow trajectories through dose levels | Yes | `fig-trajectory-treatment.png`, `fig-noah-trajectories.png` |
| Review functioning, tolerability and physical health | Yes | `fig-noah-tolerability.png` |
| Inspect the 12 August correction | Yes | `fig-weight-correction.png` |
| Open contextual evidence | Yes | `fig-explainer.png` |
| Confirm no causal or dose recommendation claim | Yes | Presentation and reports use factual temporal context only. |

## Journey 3: Anika

| Step | Result | Actual label or evidence |
| --- | --- | --- |
| Open Anika's story on mobile | Yes | `fig-family-story.png` |
| Open Add a note | Yes | The hosted form opens and is usable. `fig-family-note.png` |
| Complete a due check-in | Partly | The due task and expected effort are visible. The baseline presentation record was not changed solely to manufacture evidence. Questionnaire completion remains covered by automated persistent-service tests. |
| Review July and August chapters | Yes | Seven diary nights retain two explicit missing nights and contextual dates. |
| Inspect sharing and authority | Yes | `fig-family-authority.png` |
| Inspect the same record as clinician | Yes | Dr Lin sees the source-attributed family history and awaiting-review state. |

## Role boundaries

| Boundary | Result |
| --- | --- |
| Dr Lin cannot read Ruby | Pass |
| Dr Rossi cannot read Priya | Pass |
| Sam is scoped to Priya | Pass |
| Grace is scoped to Noah | Pass |
| Meera is scoped to Anika | Pass |
| Kai's clinician-only contribution is absent from family-facing content | Pass |
| Priya family summary is shared only to the individually authorised family account | Pass |
| Approved clinician report is not available to the family role | Pass |
| Previous Ruby clinician relationship is revoked | Pass |

## Teacher link qualification

Priya's active scoped teacher invitation remains unchanged and its plaintext token remains intentionally unrecoverable from storage. A fresh dedicated synthetic QA patient and teacher invitation were created for acceptance instead. The hosted browser journey acknowledged the participation notice, answered an item, verified automatic saving, closed and reopened the session, resumed the saved questionnaire, completed all 18 items and submitted successfully. `fig-teacher-invite.png` records the scoped invitation experience. Expired, revoked and unauthorised link rejection remains covered by automated and prior live acceptance tests.

The dedicated QA clinician relationship was revoked after capture. No curated patient, report or invitation was changed.
