# MON-015 Clinical Example Review Sheet

Status: product-owner and clinical review required before the MON-015 candidate is accepted.

Scope: private synthetic expert evaluation only. Nothing in this sheet is a treatment recommendation, clinical protocol, or claim of approval.

## Noah treatment timeline

The active synthetic timeline uses methylphenidate modified-release capsules as a coherent example:

| Date | Recorded event | Dose and schedule | Synthetic rationale |
|---|---|---|---|
| 1 July 2026 | Started | 10 mg each morning | Treatment commenced following the recorded clinical decision. |
| 22 July 2026 | Dose changed | 20 mg each morning | Response and tolerability were reviewed during monitored titration. |
| 12 August 2026 | Dose changed | 30 mg each morning | Response and tolerability were reviewed during monitored titration. |
| 2 September 2026 | Adherence recorded | 30 mg each morning | Family reported doses were taken as agreed. |
| 23 September 2026 | Dose changed | 20 mg each morning | Dose reduced after appetite and physical measures were reviewed. |
| 21 October 2026 | Adherence recorded | 20 mg each morning | Current dose and adherence were recorded at continuing-care review. |
| 4 November 2026 | Current dose confirmed | 20 mg each morning | The conflicting restart entry is superseded by an append-only correction. No dose change is documented. |
| 25 November 2026 | Current dose confirmed | 20 mg each morning | The conflicting increase entry is superseded by an append-only correction. No dose change is documented. |

Review questions:

1. Is the example clinically plausible without implying a preferred titration protocol?
2. Is the distinction between recorded event, reported adherence, and clinician-authored decision sufficiently clear?
3. Should the synthetic rationale use less medication-specific detail for expert evaluation?

Original placeholder values and the two conflicting late entries are retained in their source records, correction snapshots and audit events. They are not shown as treatment restarts or dose changes in the active timeline. This corrected synthetic example remains pending qualified clinical approval.

## Synthetic GP sign-off

The demonstration clinician profile contains no professional registration or provider number. The corrected GP Progress Letter therefore displays "Provider number: Not applicable in synthetic evaluation" rather than inventing a credential. A real provider number remains mandatory for any future clinical-use configuration.

## CDC growth references

Noah's synthetic height, weight, and BMI centiles are calculated from the pinned CDC reference datasets using the selected linear age interpolation methodology. Values are descriptive only. The interface applies no target, threshold, diagnosis, alert, or treatment recommendation.

Review questions:

1. Is provisional display of US-reference centiles appropriate in an Australian expert evaluation?
2. Is the reference limitation prominent enough without obscuring the clinical record?
3. Should commercial release retain these centiles pending Australian clinical endorsement?

## Report generation

Clinical and family report drafts use deterministic structured synthesis from a frozen source snapshot. Clinicians can edit drafts before approval. Approval binds an immutable PDF artifact, provenance, author, approver, version, and checksum. No external generative AI service is called.

Review questions:

1. Does the generated structure accurately separate factual source material from clinician-authored findings and decisions?
2. Are family-visible and clinician-only boundaries appropriate?
3. Are the limitations and provenance explanations clear enough for expert review?

## Purpose-specific v2.0 report examples

The v2.0 reference set contains bounded clinician-authored synthetic wording that requires review before any use beyond the private evaluation:

| Report | Synthetic wording for review |
|---|---|
| GP Progress Letter | Summary of reviewed information, titration rationale and follow-up plan. |
| Transfer of Care Summary | Reason for transfer, summary of care, receiving service and handover actions. |
| School Progress Summary | Classroom supports, clinician note and requests to school. |

Review questions:

1. Does each report include the appropriate clinical detail for its intended audience without implying an automated recommendation?
2. Is the GP letter concise enough for shared care while retaining the necessary monitoring context?
3. Does the transfer summary distinguish factual record transfer from advice that requires clinician authorship?
4. Are the school supports and requests suitable for educational communication, and is the privacy boundary sufficiently clear?

## SNAP-5 and Navigator boundaries

The demonstrator shows synthetic, consent-governed connection pathways. It does not claim public SNAP-5 availability, live Navigator production connectivity, or equivalence between SNAP-5, SNAP-IV, SWAN, or other instruments. Instrument item wording remains restricted where required.

Review questions:

1. Are source identity, consent, and clinical confirmation boundaries clear?
2. Could any screen be misread as representing live production interoperability?
3. Is the distinction between historical evidence and a clinician-confirmed treatment baseline clear?
