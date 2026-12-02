# MON-010 RCADS-25 implementation and verification

Date: 1 December 2026

Scope: private synthetic expert evaluation candidate

## Outcome

RCADS-25 Youth and Caregiver are fully implemented end to end on the isolated MON-010 branch. The authorised instrument content and norm tables remain in restricted local storage and are loaded through a checksum-controlled package. They are not committed to Git or reproduced in this report.

The implementation provides governed plan configuration, questionnaire requests, autosave and resumption, explicit missing-response states, authoritative raw and T-score calculation, separate Youth and Caregiver histories, clinical review facts, report inputs, versioning, provenance and audit history. It generates no diagnosis, automated risk interpretation, treatment recommendation or clinical threshold alert.

## Functional path

1. An authorised clinician selects an active definition and eligible informant.
2. The versioned plan item is added or updated transactionally and audited.
3. A Caregiver request uses the authenticated family workflow.
4. A Youth request requires current guardian sharing authority, a guardian consent reference, grade band, published norm group and a short-lived single-use link.
5. Youth access requires the current immutable child notice, assent and sharing acknowledgement.
6. Each response saves immediately. A contributor can resume an incomplete questionnaire.
7. Missing responses remain explicit and are never converted to zero. Published proration limits are applied only where the official method permits a score.
8. Submission scores on the server against the frozen definition and records the calculation provenance.
9. Raw Depression, Anxiety and Total scores remain distinct from T-scores. Youth and Caregiver series remain distinct.
10. Youth responses and results are available to the authorised clinical team and are not exposed through the family account.

## Restricted package

| Artifact | Value |
|---|---|
| Youth definition version | `ucla-digital-en-us-2024-07` |
| Youth content hash | `12b40e44e0c70bc9844f528f5f901a7bafaa3a306f532105768cac7aa76c9373` |
| Caregiver definition version | `ucla-digital-en-us-2024-07` |
| Caregiver content hash | `830fed5d0033e55648e5cbd0ff49a99fc88584e470124666c4249e75fca4d575` |
| Activation artifact hash | `ca7ccf7fa16e819f9d0170505d3fa96b19ce28aa8e88ebb1cfc102e878ce4750` |
| Forward-containment artifact hash | `a9b8c7c027976f4425899ded1439b660df5c074869e31b0ab07e25b681a02c82` |
| Synthetic history seed hash | `f1817d4fd0add0c6ed94883221609bc41bac37413b5b81e350b08a5bfddc5875` |

Forward containment deactivates new availability while preserving definitions, plans, responses, results, review facts and audit records.

## Synthetic reference histories

The disposable acceptance seed creates two dedicated reference children, Maya Thompson and Noah Williams. Each has three Youth and three Caregiver results across separate dates. The 12 results preserve form, version, informant, norm context and calculation provenance. The seed does not address or modify Priya or any curated showcase record.

## Verification

| Gate | Result |
|---|---|
| Focused application tests | Passed, 4 files and 29 tests |
| Full application suite | Passed, 45 files and 273 tests |
| Coverage thresholds | Passed, 48.38% statements, 38.92% branches, 37.35% functions and 58.82% lines |
| Cumulative database suite | Passed, 86 migrations, 33 pgTAP suites and 778 assertions |
| Official pgTAP dependency | Verified, version 1.3.3 and expected checksum |
| Disposable RCADS-25 end-to-end suite | Passed, 11 checks |
| Youth actual submission | Passed with raw and T-score provenance |
| Caregiver actual submission | Passed with raw and T-score provenance |
| Family RLS | Passed, Youth hidden and Caregiver visible |
| TypeScript and production build | Passed |
| Repository security check | Passed |
| Production dependency audit | Passed, no known vulnerabilities |
| Hosted acceptance | Not executed because MON-004 must remain unchanged |
| Human clinical acceptance | Not executed |

## Remaining release gates

The product owner has confirmed the necessary permission for this implementation, so licensing is not a separate MON-010 blocker. The final candidate still requires isolated migration and activation, authenticated hosted acceptance, independent QA, clinical review of participation and response pathways, and the general privacy, safety, security and regulatory release gates.

