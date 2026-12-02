# Goal A scientific and calculation provenance

Date: 27 November 2026  
Programme: Product Completion Programme, Goal A  
Status: Engineering implementation for synthetic evaluation, not clinical release approval

## Purpose

This record describes the scientific sources, calculation controls and limitations introduced or clarified by Goal A. It does not approve a clinical methodology, instrument, alert threshold or treatment protocol.

## Calculation provenance

| Capability | Implemented method | Provenance and controls | Current limitation |
|---|---|---|---|
| Precise age | Difference between date of birth and observation date expressed in months | Existing `preciseAgeMonths` implementation and deterministic unit tests | Does not determine clinical eligibility or significance |
| Height-for-age | CDC 2000 LMS reference with linear interpolation | Pinned source data, dataset checksum, reference identity, version and method persisted with the derived value | Provisional for evaluation. Australian clinical suitability and independent specialist validation remain pending |
| Weight-for-age | CDC 2000 LMS reference with linear interpolation | Pinned source data, dataset checksum, reference identity, version and method persisted with the derived value | Provisional for evaluation. Australian clinical suitability and independent specialist validation remain pending |
| BMI-for-age | CDC 2000 LMS at and below the 95th percentile, with the CDC 2022 extended BMI half-normal method above the 95th percentile | Pinned source data and deterministic boundary tests, including the high-BMI finite-calculation boundary | Provisional for evaluation. It is not an alert, diagnosis or treatment recommendation |
| Blood pressure | Raw systolic and diastolic values only | Pair validation and source attribution | No paediatric centile, reference line, abnormal flag or urgency logic is implemented |
| Heart rate | Raw value only | Source attribution and longitudinal display | No age-adjusted reference, abnormal flag or urgency logic is implemented |

The active configuration identity is `cdc-child-growth-provisional`, version `2026-11-27`, with lifecycle `provisional_evaluation`. Configuration is versioned and reversible. Only the Worker service role can request patient context and persist derived growth results. Browser-authenticated callers cannot call those service functions directly.

Pinned dataset checksums:

- Height: `45130d2a9d7c50c54a47e7ba626b66c61d4554bc2d901198cedd9419a53f7251`
- Weight: `3406c9d125bcb69c062a9e84eb8c0209bfe9346542bdc1d308643750dcc241b7`
- BMI: `7f416a213157a5209bb6cbfd1b19292510248f3f31fe43c9ff63f6d8e39f7890`

If an active configuration is not recognised by the Worker implementation, Monitor preserves the raw observation and returns a `reference_not_eligible` outcome. It does not silently calculate with a different reference.

## Measurement and scoring provenance

Goal A did not activate a new clinical instrument. The instrument-independent engine can calculate configured aggregate outputs only when a governed, versioned definition supplies the required items and scoring rule. Automated tests use synthetic technical definitions to prove total-score and separate-domain behaviour. Those fixtures are not clinical instruments and are not available in the application catalogue.

The following remain unavailable for clinical collection until their own rights and governance gates are satisfied:

- youth ADHD content and scoring
- SNAP-5 authoritative definition and authorised Monitor integration
- RCADS-25 authoritative digital definition and permissions
- SDQ authoritative digital definition, reproduction rights and scoring permission
- a validated side-effect instrument

Missing responses are never converted to zero. Informants, instrument identities, versions, source responses and derived outputs remain distinct and traceable.

## Structured tolerability provenance

The Goal A tolerability definition is a Threadline structured factual record, version `1.0.0`. It captures observation category, response state, severity, reported impact, informant, context, notes and baseline status. It is explicitly not a validated side-effect questionnaire. It does not infer medication causality, calculate a risk score, provide triage, recommend treatment or establish urgency.

## Contextual evidence mapping

| Existing use case | Goal A mapping | Limitation retained |
|---|---|---|
| UC-01 Weight | Raw weight and eligible provisional reference result now have controlled calculation provenance | Expert review and clinical release approval remain pending |
| UC-02 Height and growth | Raw height, BMI and eligible provisional reference results now have controlled calculation provenance | The contextual explanation remains general information and does not interpret an individual result |
| UC-03 Blood pressure and heart rate | Raw-value recording remains available | No reference calculation, flag, reassurance, warning or triage is introduced |
| UC-08 Tolerability | Versioned factual observation structure and explicit missingness are implemented | No validated instrument, causality inference, risk score or treatment advice is introduced |
| UC-09 Baseline | Baseline status is recorded separately from later observations | Historical evidence is not silently promoted to a treatment baseline |
| UC-10 Scheduling | No scientific scheduling rule was added | Existing schedules remain clinician-selected or configured and provisional |
| UC-13 Child perspective | Existing child-contribution infrastructure remains instrument-independent | Activation still requires authorised content, eligibility and assent policy |

Goal A does not publish or clinically approve new contextual explanations. Existing explanation records remain subject to their recorded review states and must-not-say controls.

## Verification boundary

Application unit, component and Worker tests cover deterministic calculation behaviour, access boundaries, explicit missingness, report separation and unsupported-configuration failure. A dedicated pgTAP suite covers the intended database permissions, audit and provenance behaviour, but it has not been executed because no isolated PostgreSQL or non-frozen Supabase development environment is available. The frozen demonstrator was not changed or used for write testing.

