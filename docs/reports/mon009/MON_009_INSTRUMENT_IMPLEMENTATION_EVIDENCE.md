# MON-009 Instrument Implementation and Verification Evidence

Date: 1 December 2026

Branch: `mon-009-instrument-readiness`

Starting baseline: `1a01761b1473b67af1eb08d7fce609b4a707a883`

Environment boundary: local and disposable synthetic verification only

## Outcome

The universal measurement engine now has code-controlled support for RCADS-25 Youth and Caregiver definitions without committing permission-gated questionnaire wording or norm tables to Git. The implementation keeps raw and standardised scores distinct, preserves informant identity, applies the official missing-response policy, records calculation provenance and produces no clinical interpretation or automated alert.

SNAP-5 is not activated. A fail-closed readiness inspection confirms that the six existing SNAP-5 definitions remain provisional and contain no authoritative scoring methodology. Existing SWAN measurements, scores, versions and provenance remain unchanged and are not mapped to SNAP-5.

WFIRS-P and CGI-S/CGI-I are unchanged.

## RCADS-25 implementation

### Implemented

- Separate Youth and Caregiver definition identities.
- Authoritative 25-item digital definitions are consumed only from restricted local source files.
- Response values are limited to the official 0 to 3 scale.
- Depression, Anxiety and Total raw scores remain separate.
- Missing responses are explicit. They are never treated as zero.
- Depression permits at most two missing responses and Anxiety permits at most three.
- Permitted incomplete subscales are prorated using the official formula and rounded before norm lookup.
- T-scores are selected by form, US grade band and reference group, and are stored separately from raw scores.
- Each result records the definition hash, scoring key and version, reference table, norm context, answered and missing counts, proration status and calculation time.
- Parent and child contributions remain separate longitudinal series.
- A child questionnaire is clinician-facilitated for this evaluation boundary. Anonymous remote youth submission remains rejected.
- No threshold, diagnosis, treatment recommendation, efficacy claim or safeguarding disposition is generated.

### Restricted source controls

Questionnaire wording and norm tables are excluded by `.gitignore` and are not present in the repository. The restricted generation pipeline produces:

- two inactive definition records;
- an inactive staging SQL file;
- a forward-containment SQL file that deactivates availability while preserving records;
- a checksum manifest; and
- a verification result containing hashes and test outcomes but no questionnaire wording or norm table values.

Inactive staging cannot set `is_active` to true. Activation remains a separate governed decision.

### Authoritative sources and checks

The implementation was reconciled against UCLA's [manual scoring instructions](https://rcads.ucla.edu/manualscoring), [scoring resources](https://rcads.ucla.edu/Scoring), [digital administration resources](https://rcads.ucla.edu/digitaladministrationresources) and [permissions overview](https://rcads.ucla.edu/permissionsoverview).

Restricted source hashes:

| Source | SHA-256 |
|---|---|
| Youth digital definition | `F7E854C2BD729EBC041EEFB67FE5BD8A9F91F07425BEC16491EAA340B323B695` |
| Caregiver digital definition | `4EEE70F87B1B073E4447934414ADB282E9C2C8622CB5EE373011A7114DBA591B` |
| Official RCADS-25 T-score tables | `4B6D6A1F7937CB23587F043221C299F0A62F9CAF04B48B869FD9C392283A6BAE` |

Generated definition content hashes:

| Definition | Version | Content hash |
|---|---|---|
| RCADS-25 Youth | `ucla-digital-en-us-2024-07` | `12b40e44e0c70bc9844f528f5f901a7bafaa3a306f532105768cac7aa76c9373` |
| RCADS-25 Caregiver | `ucla-digital-en-us-2024-07` | `830fed5d0033e55648e5cbd0ff49a99fc88584e470124666c4249e75fca4d575` |

Verified reference examples include the UCLA example in which the Youth boys grade 7 Depression raw score 13 maps to T-score 65. Five additional boundary and form checks passed against the extracted authoritative tables.

### Permission boundary

UCLA request 810 is recorded as approved with limits for Threadline EHR incorporation. The product owner has authorised work within that scope for private synthetic evaluation. The permission evidence must still be checked by the responsible human owner before external expert access, broader distribution or commercial activation. UCLA's published terms prohibit commercial distribution without further permission. This engineering record does not expand those rights.

## SNAP-5 readiness

The read-only SNAP-5 inspection found six provisional definitions:

- child parent, 26 items;
- child teacher, 26 items;
- adolescent parent, 26 items;
- adolescent teacher, 26 items;
- adolescent self, 18 items; and
- adult self, 18 items.

None contains an authoritative scoring key or scoring methodology. The readiness manifest therefore reports `activationReady: false`. Existing direct SNAP-5 to Monitor integration can transfer versioned responses and provenance within its approved boundary, but Monitor must not derive a SNAP-5 score until an authoritative methodology and evaluation-use permission are supplied.

The implementation does not imply equivalence between SNAP-5, SNAP-IV and SWAN. Historical SWAN records remain under their original instrument identity and scoring provenance.

## Verification status

| Check | Result |
|---|---|
| RCADS-25 domain tests | Passed, 4 tests |
| Existing instrument scorer regression tests | Passed, 4 tests |
| RCADS-25 pgTAP suite | Passed, 10 assertions |
| Cumulative database suite | Passed, 32 suites and 762 assertions |
| TypeScript | Passed |
| Restricted definition validation | Passed |
| Authoritative scoring example checks | Passed, 6 checks |
| Inactive staging manifest | Generated, activation prohibited |
| Hosted activation | Not performed |
| External expert permission review | Outstanding human decision |
| Clinical approval | Not assigned |

The first cumulative database run detected that an early MON-009 submission-function replacement had dropped existing teacher timeline metadata. The clean baseline proved the failure was new. The migration was corrected to preserve the established invited-submission function and enforce the RCADS-25 remote boundary through a narrow database trigger. The final cumulative run passed all 32 suites and 762 assertions, including the 10 new MON-009 assertions and the existing teacher visibility checks.

## Activation gates

RCADS-25 may be staged in an isolated synthetic database only after the restricted source bundle and checksum manifest are reviewed. It must remain inactive until all of the following are recorded:

1. permission scope is confirmed for the intended expert participants;
2. a clinical owner approves the use boundary and safeguarding procedure;
3. database, RLS and longitudinal-display tests pass with inactive and active states;
4. Youth participation remains clinician-facilitated unless a separately approved remote pathway exists; and
5. product-owner approval is given for isolated activation.

SNAP-5 requires an authoritative scoring definition and evaluation-use permission before scoring or activation.
