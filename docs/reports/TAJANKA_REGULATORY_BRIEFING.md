# Threadline Monitor regulatory briefing for specialist review

Date: 26 November 2026

Status: preliminary independent engineering assessment, not legal or regulatory advice.

## Decision sought

Please advise the lowest defensible Australian pathway that remains consistent with Monitor's actual behaviour and intended use. Threadline is open to Class I ARTG inclusion where proportionate and commercially useful. It does not want to remove clinically useful functionality or describe an artificially narrow purpose merely to avoid regulation.

## Current product boundary

Monitor is a private synthetic demonstrator for planned, non-urgent longitudinal measurement-based care, initially for paediatric ADHD. It preserves source-linked measurements, separate informants, clinician-confirmed baselines, treatment and physical-health context, goals, structured clinical reviews and clinician-approved reports. It does not diagnose, prescribe, recommend treatment, infer causation, predict outcomes or replace clinician judgement.

Family users can complete parent measures and maintain independent family records. Clinician-directed schedules and factual reminders exist. Child questionnaire content is unavailable. RCADS-25 is metadata-only. No urgent-response or self-harm alert is implemented. No AI is enabled.

## Preliminary pathway position

| Pathway | Preliminary position | Main issue |
|---|---|---|
| Non-medical-device | Plausible for bounded administration, communication and general-reference functions | Difficult for the whole product because monitoring the state or progression of ADHD is an express purpose |
| Excluded software | Plausible for qualifying surveys, calculators, EHR, communication, workflow and non-clinical alert functions | Exclusions must be applied to actual functions and do not automatically cover the whole monitoring product |
| Exempt professional CDSS | Plausible for transparent, clinician-only schedule support if all amended criteria are met | Family-facing use and any patient-specific decision, interpretation or insufficiently transparent logic fall outside this route |
| Class I, Rule 4.6 | Plausible for non-urgent ADHD symptom and functioning trends that cannot indicate danger | Physical-health, tolerability and emotional-wellbeing parameters may be capable of indicating danger |
| Class IIa | Credible whole-product outcome for non-immediate-danger monitoring functions | Requires proportionate quality, conformity, evidence and post-market systems |
| Class IIb or higher | Not supported by current intended boundary | Could be triggered by immediate-danger monitoring, urgent self-harm alerts, direct diagnosis or higher-risk treatment decisions |

## Functions needing particular advice

1. Whether non-urgent ADHD symptom and functional trajectories can remain Rule 4.6 Class I when they are descriptive, source-transparent and never interpreted by the software.
2. Whether factual CDC reference-population centiles remain excluded calculator functionality, Class I monitoring information, or contribute to Class IIa because growth can indicate danger.
3. Whether raw blood pressure, heart rate, growth and tolerability records make the whole product Class IIa even without thresholds, alerts or interpretation.
4. Whether clinician-selected schedules and transparent guideline-derived reminders satisfy the amended CDSS exemption, and how proposed Threadline intervals should be separated.
5. Whether family-directed independent monitoring has a medical purpose when the software provides no patient-specific interpretation, and whether the patient-survey exclusion can apply to those functions.
6. Whether metadata-only emotional-wellbeing readiness has any current classification effect, and what boundary should apply before RCADS-25 or concerning-response workflows are activated.
7. Whether clinician-authored decisions and factual automated report preparation can remain EHR, communication or workflow functions when the report also presents longitudinal monitoring data.
8. What genuine product or module separation would be required if physical-health or future alert functions are higher class than the core measurement record.

## Commercial and compliance context

Official TGA fees from 1 July 2026 list A$651 application and A$121 annual charges for other Class I devices, and A$1,244 application and A$1,305 annual charges for Class IIa and IIb entries. These are government fees only. Threadline's planning ranges for specialist, quality, evidence, security, technical-file and operational work are intentionally separate and are not vendor quotes.

Threadline recognises that Class I still requires an Australian sponsor and legal manufacturer responsibilities, conformity declaration, essential-principles evidence, technical documentation, risk and change controls, complaints, vigilance and post-market obligations. Class IIa ordinarily adds third-party conformity-assessment evidence and materially greater quality and lifecycle effort.

## Supplied review material

- Full function table and pathway analysis: `docs/governance/PHASE_7_3_SUPPLEMENTARY_FUNCTIONAL_REGULATORY_ASSESSMENT.md`
- Intended purpose assessment: `docs/governance/INTENDED_PURPOSE_AND_REGULATORY_ASSESSMENT.md`
- Release and decision register: `docs/governance/PHASE_7_3_RELEASE_GATE_AND_DECISION_REGISTER.md`
- Regulatory source methodology: Luna analysis, SHA-256 `3F6887DD319FD14E8B323DE645C2886F55DA10D620AF3B55E041230B30F1BBD5`, retained outside Git

The final position should be reconciled against the product as demonstrated, not documentation alone.
