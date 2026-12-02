# Threadline Monitor measurement register

Version: 2.1
Date: 26 November 2026
Status: Active governed register for the synthetic demonstrator

A catalogue entry does not imply that questionnaire content, scoring, licensing or clinical use is approved.

Measurement governance supports Story First through contextual presentation, Radical Simplicity through reusable rendering, Embedded Science through controlled evidence and versioning, Seamless Thread through traceable longitudinal history, and Connected Ecosystem through explicit instrument identity, provenance and versioned contracts. These pillar terms do not alter licensing or clinical release gates.

| Family | Technical status | Licensing status | Clinical status | Availability | Key dependency |
|---|---|---|---|---|---|
| SNAP-5 | Planned | Pending | Not reviewed | Unavailable | Authoritative definition, rights, scoring and longitudinal validity |
| SWAN | Validated interim definition | Approved with limits | Not reviewed | Synthetic only | Written wider-distribution confirmation |
| RCADS-25 Youth and Caregiver | Complete governed implementation with restricted definitions outside Git | Confirmed for authorised private synthetic implementation | Not reviewed | Controlled synthetic activation only | Complete hosted final-candidate acceptance and clinical safeguarding review before use beyond private synthetic evaluation |
| SDQ | Metadata only | Not permitted for electronic use without youthinmind authorisation | Not reviewed | Unavailable | Obtain electronic-use permission before wording or scoring is implemented |
| WFIRS-P | Validated code-controlled definition and configured aggregates | Approved with limits | Not reviewed | Synthetic only | Confirm commercial incorporation and paediatric age suitability before clinical release |
| CGI-S and CGI-I | Validated as separate code-controlled definitions | Public domain | Not reviewed | Synthetic only | Confirm clinical applicability and the CGI-I reference-point default |
| Pittsburgh Side Effects Rating Scale | Metadata only; Threadline structured observations remain separate | Investigating | Not reviewed | Unavailable | Confirm reproduction rights and official scoring; do not create an invented composite |

Vanderbilt remains excluded from the target catalogue. Historical references remain provenance only.

## Measurement integrity

- Missing responses are never zero.
- Parent, teacher, child and clinician contributions remain distinct.
- Incompatible instruments, versions and scoring methods are not silently combined.
- Original responses remain traceable to the frozen definition and contributor context.
- Derived scores retain explicit calculation provenance.
- Historical measurements are not current treatment baselines without clinician confirmation.
- Reported change is not proof of treatment effect.
- No score generates diagnosis, prescribing, medication advice or automated clinician judgement.

## Versioned configuration

Instrument definitions, scoring methods, programme configuration, schedule templates, completeness checklists, outcome domains and report templates are separate versioned concepts. Each clinically meaningful configuration requires a stable identifier, source, effective date, rationale, review state, approving authority, permitted population and change history.

Collection occasions and future measurement plans pin their applicable definitions and configuration. Later changes do not rewrite historical responses, scores or reports. Suspension removes future availability without erasing history.

## Phase 5 correction and review use

An exact duplicate measurement may be corrected only through the patient-scoped correction RPC. The original records remain immutable. The correction identifies the excluded result, canonical result, reason, actor and timestamp. Corrected results are excluded from active calculations, trajectories and review source snapshots without erasing provenance.

Review preparation preserves instrument key, definition version, scoring key, scoring version, informant, observed date and source identity. Parent and teacher contributions remain distinct. Missing contributions remain missing. Historical measurements are not relabelled as current, and reported changes are not presented as treatment effects.

Validated definitions and scoring remain code-controlled. Administrators may select approved options and govern synthetic availability but cannot author questionnaire content or record clinical approval.

## Complementary outcomes

The standardised instrument library is complemented by Threadline strengths reflection, personalised goals, physical health observations, adherence, treatment events and everyday observations. These records retain source, date, units and context and are not represented as validated scales unless they are governed as such.

## Research and evaluation readiness

Any research-derived change enters through the research translation register. Synthetic evaluation metrics require an explicit definition, eligible population, denominator, exclusions, missingness handling, event dates and protocol version. No additional research data is collected merely because it may be useful.

The code-controlled technical evaluation helper implements this boundary for synthetic records. It reports eligible population, denominator, exclusions by reason and missingness separately, pins a protocol version, rejects duplicate source records and carries an explicit `efficacyClaim: false`. It does not define a clinical outcome or support an efficacy claim.

Research access and exports remain disabled. Clinical outcome claims require an approved evaluation design.

## Phase 5.1 research translation

Research Pack v1.1 supersedes Instrument Content Pack v1.0. The repository contains the checked v1.1 register, protocols, validation tools and confirmed Tier A definitions only. Permission-gated instrument content, restricted source files and the v1.0 history are excluded.

The universal engine now supports configured means, sums, threshold counts and direct values in addition to domain means. Not-applicable or not-assessed string values are preserved as original responses and excluded from numeric aggregates. WFIRS-P retains its full UBC notice. CGI-S and CGI-I remain explicit clinician ratings and are never inferred.

The candidate monitoring profile has versioned stages for initial evidence, pre-treatment baseline, medication initiation, titration, post-initiation physical checks, stable care, periodic review and annual review. Interim SWAN is the explicit temporary substitute for unavailable SNAP-5. This does not imply equivalence. Record-based stages do not fabricate questionnaire schedules.

Height, weight and BMI centiles use pinned official CDC datasets with source checksums and calculation parameters. They are descriptive only. BP centiles, heart-rate reference ranges and abnormal-parameter alerts remain excluded pending rights, clinical approval and an appropriate reference decision.

## Product Completion Programme Goal A update

The controlled engine already supports eligible child informants, explicit missingness and configured aggregate outputs. Goal A adds a synthetic technical test definition that verifies a total and a separate oppositional output only when a governed definition supplies those outputs. This test is not a product instrument and is not available to users.

RCADS-25 and SDQ remain metadata-only and unavailable. Pittsburgh remains metadata-only. Threadline structured tolerability version `1.0.0` is a separate code-controlled factual record with no validated score, norm or medication-causality interpretation.

The provisional growth configuration `cdc-child-growth-provisional` version `2026-11-27` pins CDC 2000 stature and weight LMS data and the December 2022 extended BMI method by checksum. The Worker and database preserve configuration, method, raw values and calculation provenance together. The implementation is technically verified for synthetic evaluation but not approved for Australian clinical use.

Blood-pressure centiles, heart-rate reference values, abnormal flags and clinical reference lines remain unavailable. Raw values and factual longitudinal charts remain separate from any future reference method.

## Goal B administration context

Every new invited session must record whether completion was independent or used practical help. Assisted completion records the helper role, help type and whether the respondent or helper entered the response. The server requires confirmation that approved wording was not changed. This metadata does not create a new instrument version or alter scoring, and the original respondent remains the informant.

Teacher identity and notice acceptance remain patient-scoped. Remote child collection remains disabled pending approved instrument eligibility, assent, sharing and specialist policy decisions. No Goal B change activates restricted instrument content or a new scoring methodology.

## Goal D2 final functional completion

The provisional paediatric ADHD profile is version 3 and contains seven clinical stages: pre-treatment baseline, medication initiation, dose adjustment and titration, treatment stabilisation, stable continuing care, treatment change or discontinuation, and periodic comprehensive review. Stages may combine questionnaire schedules, factual records and review tasks. Record-only stages do not create fake questionnaire sessions. Clinicians may configure an individual plan within the versioned profile boundary. The configuration is not clinically approved.

Sleep is one longitudinal domain. Routine monitoring uses factual latency, bedtime, wake time, response state, date, informant and baseline status. A clinician may activate a time-limited seven or fourteen night diary. Missing diary responses remain explicit and are never imputed. PROMIS Pediatric Sleep Disturbance, PROMIS Sleep-Related Impairment and CSHQ are metadata-only catalogue entries with no item wording, definition or scoring code. They remain unavailable pending authoritative definitions, permissions and clinical approval.

Check-in budgets are product targets rather than clinical thresholds. Parent check-ins target five minutes and ordinarily remain at or below ten minutes. Child check-ins target three minutes and ordinarily remain at or below five minutes. Instruments remain atomic. Optional measures may rotate, and any clinically justified exception must show its expected duration and reason. Save, resume and explicit missing-response behaviour remain unchanged.

Child participation uses instrument-specific age eligibility. Clinician-facilitated goals, strengths and bounded structured contributions retain distinct child identity and source. Assent, guardian authority and confidentiality scope are recorded. Remote child collection remains disabled pending safeguarding, legal, confidentiality and response-pathway approval.

CDC growth centiles remain server-controlled and provisional. Goal D2 originally added AAP simplified blood-pressure screening and RCH guide comparisons. Goal D2.1 supersedes the active heart-rate method with verified NHANES NHSR No. 41 brackets while retaining the RCH and Fleming sources as historical or comparator evidence only. The blood-pressure result is not a centile. Neither comparison is a diagnosis, alert or treatment recommendation. Every method retains source, version, applicability and limitation metadata.

## Goal D2.1 scientific reconciliation

The selected growth method is `cdc-lms-linear-interp-v1`. L, M and S are linearly interpolated between adjacent official CDC ages from 24 to under 240 months. The December 2022 extended BMI method is applied above the 95th centile. The official files match the pinned repository copies after line-ending normalisation. `CDC-G-04N` is an alternative-method comparison only.

Resting pulse comparison now uses independently verified NHSR No. 41 Tables 2 and 3 through `nhanes-rpr-2011-bracket-v1`. It uses completed-year age groups, recorded reference sex, lower-inclusive percentile brackets and no interpolation. The reference is a US population, uses grouped unsmoothed percentiles and excluded conditions or medicines known to affect pulse. Fleming 2011 remains a comparator only.

The AAP blood-pressure path has tested infrastructure for completed-year age rows, nearest configured height-centile columns and lower-inclusive bands. Restricted table values are not loaded. The existing simplified screening comparison remains the only active factual BP comparison and is not a centile or classification.

PROMIS sleep forms remain unavailable. Generic code supports only a future locally pinned, form-specific score table with complete responses. Incomplete responses are not scored or prorated, and external scoring transmission is disabled. This technical boundary is not instrument activation.

WFIRS-P keeps `not_applicable` separate from blank or not collected. Counts are reported separately. Neither state is recoded to zero, and no incomplete score is represented as clinically valid while the minimum-completion rule remains unresolved.

Longitudinal views may show a raw difference only for an exact compatible series. Monitor does not label reliable change, clinical significance or treatment effect for SWAN or WFIRS-P.

## MON-009 instrument readiness update

RCADS-25 Youth and Caregiver are technically supported by the universal measurement engine for restricted synthetic evaluation. The implementation preserves separate form, informant, raw-score and T-score identities; applies the official missing-response and proration rules; pins the grade-band and reference-group context; and records calculation provenance. It generates no diagnosis, threshold interpretation, treatment recommendation or automated safety disposition.

Authoritative item wording and norm tables remain outside Git. Generated definitions may be staged only as inactive records until permission scope, clinical ownership, safeguarding and product-owner activation are recorded. Remote youth submission remains disabled.

SNAP-5 remains unavailable for scoring. The existing six provisional definitions contain no authoritative scoring method. Direct integration may preserve versioned responses and provenance within the approved contract, but Monitor does not derive a SNAP-5 score and does not translate SWAN scores into SNAP-5. Historical SWAN measurements remain unchanged.

WFIRS-P and CGI-S/CGI-I behaviour is unchanged by MON-009.
