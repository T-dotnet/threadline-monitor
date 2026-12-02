# EV1 presentation dataset and fidelity

Date: 28 November 2026

Environment: `monitor.threadline.com.au`

Worker: `70f3c792-162e-4201-ab9d-0352292a6265`
Classification: synthetic data only

## Loader controls

The presentation loader is `scripts/load-expert-presentation-data.mjs`. It uses deterministic identifiers in a dedicated Goal E namespace, requires the approved local evaluation-account mapping, and fails closed when an expected synthetic account is absent. It performs no destructive reset. Existing records are not deleted, and the historical demonstrator freeze is unchanged.

Migrations `20261128002200_expert_presentation_completion.sql` and `20261128002300_expert_presentation_walkthrough.sql` were applied to the independent Monitor project. The latter changes only the dedicated synthetic Priya presentation record so a planned review is visible on the clinician home screen.

## Hosted inventory

| Account scope | Synthetic patients |
| --- | --- |
| Dr Lin | Anika, ESTUARY, Eli, Kai, Mateo, Noah, Priya, WREN, Zoe |
| Dr Rossi | Ruby |
| Sam | Priya |
| Grace | Noah |
| Meera | Anika |

The account-scope query was executed through five genuine authenticated sessions. Dr Lin could not read Ruby, and Dr Rossi could not read Priya. Privilege isolation passed.

## Fidelity checks

| Record | Hosted evidence | Result |
| --- | --- | --- |
| Priya | Parent and teacher history, goals, school context and one active teacher request | Pass |
| Noah | 11 SWAN result records, 5 CGI result records, 6 medication events, 48 tolerability records, 7 active physical records and 1 retained entered-in-error record | Pass |
| Anika | 7 sleep diary nights with 2 explicit missing nights, family scope and clinician relationship | Pass |
| Eli | Separate family raters, work-up, CGI-S and treatment context | Pass |
| Zoe | Stable measurements, functioning, goals and school report context | Pass |
| Kai | Parent contribution, sleep context, declined youth request and clinician-only child contribution | Pass |
| Ruby | Previous clinician relationship revoked, current clinician relationship active, longitudinal history and discharge report | Pass |
| Mateo | Only shared synthetic content is shown | Pass |
| WREN | 12 longitudinal measurement records | Pass |
| ESTUARY | 18 longitudinal measurement records | Pass |

The hosted values are sourced from the approved Goal E v1.1 fixture. The loader preserves separate instruments, versions, informants and raters. Missing observations remain explicit. Entered-in-error physical data remain retained for audit and are excluded from active charts and summaries.

## Evidence

- `output/expert-presentation/hosted-verification.json`
- `supabase/migrations/20261128002200_expert_presentation_completion.sql`
- `supabase/migrations/20261128002300_expert_presentation_walkthrough.sql`
- `docs/screenshots/expert-evaluation/manifest.json`

No real patient data, external messaging or unrestricted instrument content was used.

The fresh teacher acceptance fixture used a separate QA patient and a new scoped invitation. It did not revoke, replace or modify Priya's curated invitation. After the acceptance run, the dedicated QA clinician relationship was revoked and the five evaluation-account mappings returned to their approved scopes.
