# MON-011 founder product acceptance checklist

Date: 1 December 2026

Owner: Oli

Purpose: Product acceptance of the isolated synthetic hosted candidate. This is not clinical approval or production authorisation.

## Before the walkthrough

- Confirm the URL, source SHA and Worker version shown in the release record.
- Use the dedicated founder clinician and family accounts supplied through the secure local credential file.
- Confirm the private gate, synthetic-only notice and no-index controls.
- Do not use or modify shared read-only reference cases.

## Clinician walkthrough

| Task | Expected outcome | Record |
| --- | --- | --- |
| Sign in as an approved clinician | Home loads only authorised patients and actions. | Pass, fail, notes |
| Review zero, one and fifty-client fixtures | Empty, normal and high-density states remain understandable and responsive. | Pass, fail, notes |
| Open the writable Anika case | Now explains current state, next actions and review date without exposing unrelated records. | Pass, fail, notes |
| Review Earlier chapters and Story | Chronology, source and correction state remain clear. | Pass, fail, notes |
| Review treatment, physical health and tolerability | Factual history is visible without causality or unsupported alerting. | Pass, fail, notes |
| Configure a measurement plan | Save is transactional, dates are clear and an intentional failed save can recover safely. | Pass, fail, notes |
| Request RCADS-25 Caregiver and Youth | Correct version and informant are selected and the governed Youth prerequisites are enforced. | Pass, fail, notes |
| Review trajectories | Youth and Caregiver remain separate; raw and T-scores and provenance can be inspected. | Pass, fail, notes |
| Prepare a clinical review | Dynamic facts, goals, treatment, physical data and measurement context remain concise. | Pass, fail, notes |
| Generate and approve a report | Clinician authorship and approval are explicit; unchanged approved artifacts remain byte-identical. | Pass, fail, notes |
| Review Connected Products | SNAP-5 is voluntary, response-only and unscored; Navigator boundaries are explicit. | Pass, fail, notes |

## Family and Youth walkthrough

| Task | Expected outcome | Record |
| --- | --- | --- |
| Sign in as the dedicated family member | Only the assigned writable child and authorised read-only cases appear. | Pass, fail, notes |
| Review Family home and Story | Language is warm, concise and consistent with clinician-approved sharing. | Pass, fail, notes |
| Resume a caregiver questionnaire | Autosave persists and explicit missingness is preserved. | Pass, fail, notes |
| Complete a caregiver questionnaire | Submission cannot be edited as an untracked original response. | Pass, fail, notes |
| Open the Youth invitation | Guardian authority, notice, assent, sharing acknowledgement, expiry and one-use boundaries are clear. | Pass, fail, notes |
| Review a shared family report | Only the approved family artifact is accessible. | Pass, fail, notes |

## Founder decisions

Record decisions without changing the benchmark until approval is explicit:

1. Whether governed Healthdirect and medicine links satisfy 05.18 or authored sheets are required.
2. Whether the Expert Evaluation Pack is sufficient training for the synthetic phase.
3. Private-evaluation support hours, response target and cover arrangements.
4. Participants and date for the incident tabletop.
5. Whether oppositional, validated sleep, SDQ, validated tolerability, BP centile and chart reference-line requirements should proceed after expert review or be formally deferred.

## Acceptance statement

Product acceptance requires all material defects to be classified and any safety, permission, scoring, identity or data-integrity failure to be corrected and retested. Acceptance does not authorise real-patient use, commercial release, external messaging or primary integration.
