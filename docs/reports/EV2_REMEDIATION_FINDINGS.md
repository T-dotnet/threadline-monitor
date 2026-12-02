# EV2 remediation findings

Date: 28 November 2026

| Finding | Investigation and cause | Resolution | Verification |
| --- | --- | --- | --- |
| ER-01 | Confirmed application scoping defect. The Connected Products panel defaulted to the first patient in the loaded state when rendered inside another patient's workspace. The issue could display a different authorised child's summary to a multi-patient clinician or family account. RLS still prevented access outside the signed-in user's authorised patient set, but this remained a serious in-account confidentiality and integrity defect. | The workspace now supplies and locks the patient identifier. All connection, item, activity and summary queries use that scoped patient. | Component isolation test plus hosted Anika family capture. |
| ER-02 | The Now chapter rendered an empty What has changed card. | The card is omitted when no developments exist. Submitted measurement developments are now included when present. | `test/story-first.test.ts`; hosted story captures. |
| ER-03 | Raw informant and domain keys produced inconsistent lowercase labels. | Central sentence-style label normalisation is used for story and trajectory presentation. | Unit tests and hosted screenshots. |
| ER-04 | An overdue label could be prefixed with a second Overdue. | A guarded formatter produces one concise overdue statement. | Accessibility component test and story test. |
| ER-05 | Medication units could display as Mg. | Common dose units are normalised to lowercase without altering unknown units. | Unit test and Noah treatment context capture. |
| ER-06 | End labels overlapped on multi-rater charts, and blood-pressure dates could collide. | Final value labels are staggered by series. Blood-pressure dates use added vertical space and angled labels. | Production build and hosted Noah captures. |
| ER-07 | CGI appeared unavailable even though governed technical definitions existed. | The synthetic presentation migration records validated technical status, synthetic-only availability and the provisional clinical-release restriction. No unrestricted CGI questionnaire was activated. | Hosted CGI results and catalogue metadata. |
| ER-08 | Goal E harness text was generic. | The presentation loader uses the approved patient catalogue histories, goals, strengths, observations and treatment events. | Hosted inventory and presentation screenshots. |
| ER-09 | Internal test terminology appeared in presentation surfaces. | Visible story and treatment copy uses patient-facing terms. Required synthetic-data and provisional-method boundaries remain visible. | Hosted screenshot review. |
| ER-10 | Earlier screenshots were harness-oriented or poorly framed. | A fresh hosted Chromium set was captured at device pixel ratio 2 for desktop and mobile, with no harness badge, focus ring, horizontal overflow or console error. | `docs/screenshots/expert-evaluation/manifest.json`. |

## Additional correction provenance remediation

The database already retained Noah's 12 August physical-health entry marked entered in error, but the application loaded active records only. The clinician record now shows a separate Correction history section with the original date, error status and reason. That record remains excluded from active charts, summaries and report calculations.

No clinical thresholds, automated treatment recommendations or restricted instrument content were introduced.
