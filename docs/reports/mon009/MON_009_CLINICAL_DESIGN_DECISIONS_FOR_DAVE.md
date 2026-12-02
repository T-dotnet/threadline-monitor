# Clinical Design Decisions Paper for Dave

Status: Draft for clinical decision

Date: 1 December 2026

Scope: private synthetic expert evaluation only

## Purpose

This paper separates current implemented behaviour from clinical choices that need an accountable clinical owner. It does not approve an instrument, interpretation, threshold, monitoring schedule or alert.

## Decision summary

| Topic | Current implementation | Options | Recommended position for expert evaluation | Decision needed |
|---|---|---|---|---|
| Youth ADHD self-report | The engine supports a distinct child informant. SNAP-5 adolescent self-report exists only as an 18-item provisional definition with no authoritative scoring method. Remote youth participation is disabled. | Activate a governed self-report; use clinician-facilitated contribution only; or defer. | Retain clinician-facilitated youth participation and do not score SNAP-5 self-report until the authoritative definition and scoring method are supplied. | Confirm the intended age range, clinical purpose and safeguarding response. |
| Overall ADHD score versus domain scores | SWAN reports governed domain means. No SWAN total is generated. SNAP-5 scoring is unresolved. | Domain scores only; authoritative total plus domains; or a custom total. | Preserve domain scores. Add an overall score only when the authoritative instrument methodology expressly defines it. Do not create a custom aggregate. | Confirm whether the future SNAP-5 release defines an overall score and how it is interpreted. |
| Oppositional symptoms | The generic engine can technically calculate a separately configured output, but no approved product instrument or scoring definition is active. | Add an authorised subscale; collect factual observations; or defer. | Do not invent an oppositional score. Continue factual observation and revisit when an authoritative, permitted measure is selected. | Select the instrument and intended clinical use. |
| Sleep measurement | Monitor stores factual sleep observations and supports a time-limited 7-day or 14-day diary. PROMIS and CSHQ are catalogue references only. | Continue diary; add a licensed scale; or combine both. | Retain the simple factual diary for evaluation. Select a validated measure only after clinical fit, burden, licensing and scoring review. | Decide whether a scale is necessary and which clinical question it answers. |
| Tolerability and side effects | Monitor records structured factual symptoms, dates, source and context without a composite score or medication-causality claim. The Pittsburgh family is metadata only. | Keep factual recording; implement an authorised scale; or use both. | Keep structured factual recording for evaluation. Add a scale only if its rights, baseline method, scoring and action pathway are approved. | Decide the required scope and accountable response to concerning entries. |
| Youth participation, assent and safeguarding | Child identity, guardian authority, assent states and informant identity are distinct. RCADS-25 Youth is limited to clinician-facilitated use in this implementation. Anonymous remote youth submission is rejected. | Facilitated only; remote with guardian authority and youth assent; or no youth collection. | Use facilitated participation during evaluation. Design a separate remote pathway only after consent, confidentiality, escalation and sharing rules are approved. | Approve the participation and safeguarding protocol. |
| Blood pressure centiles | Raw values and longitudinal charts exist. Monitor does not calculate paediatric BP centiles. | Add a rights-cleared centile method; retain raw values; or use a clinical system reference. | Retain raw values and contextual measurement details. Do not claim centiles until the reference dataset, method, age and height inputs and clinical response are approved. | Select the authoritative method and action boundary. |
| Abnormal physical parameter flags | No automated abnormal clinical flags are generated. Data-quality checks and factual trends are separate. | Add threshold flags; add clinician-configured reference context; or retain neutral display. | Retain neutral presentation for evaluation. Any clinical flag requires clinical safety, regulatory and human-factors review. | Define thresholds, exceptions, responsibility and escalation. |
| Clinical reference lines | Measurement charts do not add clinical cut-offs unless the governed instrument supplies a standardised score. | Instrument-specific governed lines; generic reference lines; or none. | Use only instrument-specific, versioned reference information approved with the methodology. Do not add generic lines. | Approve each reference and its presentation wording. |
| Medication information resources | Monitor can link to evidence resources but does not author prescribing advice. | Healthdirect summary; TGA Consumer Medicine Information; locally written resources; or a combination. | Link to Healthdirect and the current product-specific TGA Consumer Medicine Information with source and review dates. Avoid Monitor-authored prescribing advice. | Confirm the resource policy, review owner and link maintenance cycle. |

## Evidence basis

The [Australian ADHD Clinical Practice Guideline](https://adhdguideline.aadpa.com.au/wp-content/uploads/2024/06/Australian-Clinical-Practice-Guideline-For-ADHD-June-2024.pdf) supports structured monitoring of symptoms, function, adverse effects, growth, cardiovascular measures, sleep and co-occurring concerns. It does not make Monitor's specific implementation clinically approved.

[NICE NG87 recommendations](https://www.nice.org.uk/guidance/ng87/chapter/Recommendations) provide a useful monitoring benchmark for height, weight, heart rate, blood pressure, sleep and adverse effects. Australian clinical ownership is still required before adopting any threshold or schedule.

UCLA's [RCADS scoring resources](https://rcads.ucla.edu/Scoring) define raw and T-score methods for Youth and Caregiver forms. Monitor's implementation deliberately avoids automated interpretation and safety disposition.

The [NHMRC National Statement 2025](https://www.nhmrc.gov.au/sites/default/files/documents/attachments/publications/National-Statement-on-Ethical-Conduct-Human-Research-25.pdf) provides relevant principles for involving children and young people in research, including developing capacity, assent and withdrawal. It is an evaluation ethics reference, not a substitute for clinical consent law or a safeguarding protocol.

The Royal Children's Hospital guide on [engaging with and assessing adolescent patients](https://www.rch.org.au/clinicalguide/guideline_index/engaging_with_and_assessing_the_adolescent_patient/) is a practical reference for developmentally appropriate participation and confidentiality.

For medication information, [Healthdirect ADHD medicine information](https://www.healthdirect.gov.au/medicines/adhd-medicine) and the TGA's [Consumer Medicine Information framework](https://www.tga.gov.au/products/regulations-all-products/about-australian-register-therapeutic-goods-artg/consumer-medicine-information-cmi) provide preferable external sources to ungoverned product-authored advice.

## Recommended decision order

1. Appoint the clinical safety owner for the evaluation.
2. Approve the youth participation and safeguarding boundary.
3. Confirm RCADS-25 use, interpretation boundaries and response process.
4. Decide whether youth ADHD self-report and oppositional measurement are required before evaluation.
5. Approve a physical monitoring reference method before any centile, threshold or alert is added.
6. Confirm the sleep, tolerability and medication-resource policy.

Until these decisions are recorded, current neutral presentation and clinician judgement remain the safe boundary.
