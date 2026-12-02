# Proposed ADHD Monitoring Protocols

Threadline Monitor Research Pack v1.1 | 26 November 2026 | Machine-readable: `07_monitoring_protocol.json`

> **Research-informed candidate protocols, not approved clinical instructions.** Each row is tagged by where it comes from:
> - **Guideline**: an explicit AADPA 2022 recommendation (Australian, NHMRC-approved to July 2027).
> - **Pathway practice**: what the Dundee (2015) or ADMiRE (2024/2026) services do. Not an Australian requirement.
> - *Threadline candidate*: a proposed default for clinicians to customise. Requires approval.

## Key points

1. **AADPA sets the physical-health schedule.** Height every 6 months. Weight 3 and 6 months after starting, then 6-monthly. Heart rate and BP before and after each dose change and every 6 months. All plotted or compared against age-appropriate references (5.7.6, 5.7.7). **Not every measure is needed at every review**, which corrects the historical Alpha assumption.
2. **AADPA requires baseline symptoms and functioning before titration, and adverse effects recorded at each dose change (5.1.5).** It does not name instruments. SNAP-5, WFIRS-P and Pittsburgh are Threadline choices.
3. **AADPA requires review at least annually (5.9.1).** Beyond that, frequency is individualised (5.7.1). The 6-monthly continuing-care rhythm comes from Dundee, and matches AADPA's 6-monthly physical checks.
4. **Weekly symptom ratings during titration are pathway practice** (Dundee's 4-week schedule; ADMiRE's weekly increments), not an AADPA interval.
5. **Clinician actions stay with clinicians.** For example, AADPA 5.1.4 refers to referral when BP is above the 95th centile for age and height. Monitor shows the measurement and its centile (once approved) and records what the clinician did. It does not raise automated treatment prompts.
6. **Pathway thresholds are SNAP-IV based.** Dundee's 'optimal control' (mean item score ≤ 1) and 'meaningful response' (> 11-point drop on ADHD-RS-IV) were derived for ADHD-RS-IV/SNAP-IV. They do not carry over to SNAP-5 without validation (D-SNAP5-2).

## S1. Initial evidence baseline (family-led, before clinician connection / Navigator)

Describe difficulties and strengths before a clinician is involved. Not a clinical baseline.

| Measure | Instrument / method | Who | Frequency | Basis | Routine / conditional | References |
|---|---|---|---|---|---|---|
| Core ADHD symptoms | SNAP-5 (age-appropriate variant) (Variant per snap5 repo.) | parent; teacher (via secure link) | once | *Threadline candidate* | routine | DUNDEE-ASSESS, ADMIRE-T2 |
| Functional impairment | WFIRS-P (Candidate; age suitability for 5-10 (D-WFIRS-2).) | parent | once | *Threadline candidate* | routine | AADPA-5.1.5 |
| Anxiety/low mood | RCADS-25 Caregiver; RCADS-25 Youth (Conditional on concern or clinician request. T-scores only for US grade 3+ equivalent.) | caregiver; child (age per D-RCADS-6) | once | *Threadline candidate* | conditional | n/a |
| Goals and strengths | Threadline goals / strengths reflection (not validated scales) | family; child | once | *Threadline candidate* | routine | n/a |

## S2. Pre-treatment clinical baseline (clinician confirms)

Clinician-confirmed starting point before medication. Refresh S1 evidence if stale.

| Measure | Instrument / method | Who | Frequency | Basis | Routine / conditional | References |
|---|---|---|---|---|---|---|
| ADHD symptoms | SNAP-5 (Guideline requires baseline symptoms; instrument choice and staleness window are Threadline decisions (D-PROT-1).) | parent; teacher | once (refresh if S1 older than the approved window) | **Guideline** | routine | AADPA-5.1.5, ADMIRE-T2, DUNDEE-TITRATION |
| Level of functioning | WFIRS-P (Guideline requires baseline functioning; WFIRS-P is the candidate instrument.) | parent | once | **Guideline** | routine | AADPA-5.1.5 |
| Pre-treatment "side effects" (baseline somatic/mood symptoms) | Pittsburgh Side-Effects Rating Scale (item level) (Lets later reports separate new symptoms from pre-existing ones. Rights pending.) | parent; teacher | once before first dose | Pathway practice | routine | ADMIRE-T2, DUNDEE-TITRATION |
| Clinician global severity | CGI-S | clinician | once | Pathway practice | routine | DUNDEE-TITRATION |
| Height and weight (with centiles) | Measured; CDC 2000 percentiles (D-PHYS-1) | clinician/authorised contributor | once | **Guideline** | routine | AADPA-5.1.2, ADMIRE-T2 |
| Heart rate and blood pressure (with BP centile for age, sex and height) | Measured; appropriately sized cuff | clinician | once | **Guideline** | routine | AADPA-5.1.2, ADMIRE-T2 |
| Cardiac history screen | Clinician checklist (not a Monitor algorithm) (Monitor records completion only; it does not assess risk.) | clinician | once | **Guideline** | routine | AADPA-5.1.3 |

## S3. Medication initiation (first dose)

Anchor date for the medication timeline and the AADPA 3- and 6-month weight checks.

| Measure | Instrument / method | Who | Frequency | Basis | Routine / conditional | References |
|---|---|---|---|---|---|---|
| Medication start (agent, formulation, dose, date) | Medication record (record only) (Start date drives reminders for weight at 3 and 6 months.) | clinician | event | *Threadline candidate* | routine | AADPA-5.7.6 |

## S4. Titration and optimisation

Titrate against symptoms, functioning and adverse effects until optimal dose (AADPA 5.1.6).

| Measure | Instrument / method | Who | Frequency | Basis | Routine / conditional | References |
|---|---|---|---|---|---|---|
| Adverse effects | Pittsburgh (item level) plus free text (Guideline: AEs recorded at each dose change.) | parent; teacher | at each dose change | **Guideline** | routine | AADPA-5.1.5, AADPA-5.7.3 |
| ADHD symptoms | SNAP-5 (Weekly cadence is pathway practice, not an AADPA interval.) | parent; teacher (school weeks) | at each dose change (weekly in Dundee/ADMiRE practice) | Pathway practice | routine | AADPA-5.7.3, DUNDEE-TITRATION, ADMIRE-TITR |
| Heart rate and blood pressure | Measured | clinician / local health service | before and after each dose change | **Guideline** | routine | AADPA-5.7.7, DUNDEE-TITRATION |
| Weight | Measured | clinician | each titration visit (Dundee practice); guideline minimum 3 and 6 months after start | Pathway practice | conditional | DUNDEE-TITRATION, AADPA-5.7.6 |
| Clinician global improvement and severity | CGI-I (vs treatment start), CGI-S | clinician | each titration review | Pathway practice | routine | DUNDEE-TITRATION |
| Adherence | Structured adherence observation (not a validated scale) (AADPA 5.8 covers adherence support.) | parent; child; clinician | each titration review | *Threadline candidate* | routine | AADPA-5.7.5 |
| Functioning | WFIRS-P (One-month recall makes weekly WFIRS-P inappropriate.) | parent | end of titration | *Threadline candidate* | routine | AADPA-5.1.6 |

## S5. Stable continuing care

Individualised chronic-disease-model monitoring (AADPA 5.7.1).

| Measure | Instrument / method | Who | Frequency | Basis | Routine / conditional | References |
|---|---|---|---|---|---|---|
| Height | Measured; percentile | clinician | every 6 months | **Guideline** | routine | AADPA-5.7.6 |
| Weight | Measured; percentile; BMI | clinician | 3 and 6 months after start, then every 6 months (more often if concerns) | **Guideline** | routine | AADPA-5.7.6 |
| Heart rate and blood pressure | Measured; BP percentile | clinician | every 6 months | **Guideline** | routine | AADPA-5.7.7 |
| ADHD symptoms | SNAP-5 | parent; teacher | before each review (Dundee: typically 6-monthly) | Pathway practice | routine | AADPA-5.7.3, DUNDEE-CONT, ADMIRE-2026 |
| Adverse effects | Pittsburgh (item level) | parent | before each review | **Guideline** | routine | AADPA-5.7.3, AADPA-5.7.5 |
| Functioning | WFIRS-P | parent | before each review | *Threadline candidate* | routine | AADPA-5.7.4 |
| Mood/anxiety | RCADS-25 Y/CG | child; caregiver | conditional (concern, or baseline elevation) | *Threadline candidate* | conditional | AADPA-5.7.5 |
| Clinician global | CGI-S, CGI-I | clinician | each review | Pathway practice | routine | DUNDEE-CONT |
| Sleep, tics, seizures, sexual function, diversion risk | Structured clinician checklist items (completeness reminders only) | clinician | each review | **Guideline** | routine | AADPA-5.7.5 |

## S6. Medication change (dose, formulation or agent)

Re-enter titration monitoring for the change.

| Measure | Instrument / method | Who | Frequency | Basis | Routine / conditional | References |
|---|---|---|---|---|---|---|
| Heart rate and blood pressure | Measured | clinician | before and after the change | **Guideline** | routine | AADPA-5.7.7 |
| Adverse effects | Pittsburgh | parent; teacher | after the change | **Guideline** | routine | AADPA-5.1.5 |
| ADHD symptoms | SNAP-5 | parent; teacher | after the change | Pathway practice | routine | DUNDEE-TITRATION |
| CGI-I | CGI-I (Reference point remains original treatment start unless D-CGI-2 decides otherwise.) | clinician | after the change | Pathway practice | routine | DUNDEE-TITRATION |

## S7. Periodic clinical review (clinician-scheduled)

Frequency per severity and individual factors (AADPA 5.7.1, 5.7.4).

| Measure | Instrument / method | Who | Frequency | Basis | Routine / conditional | References |
|---|---|---|---|---|---|---|
| Pre-review measure bundle | Clinician-selected subset of S5 (Default bundle is a Threadline candidate; clinician customises.) | per measure | before each scheduled review | *Threadline candidate* | routine | AADPA-5.7.1, ADMIRE-2026 |

## S8. Annual review

Comprehensive annual medication review (AADPA 5.9.1).

| Measure | Instrument / method | Who | Frequency | Basis | Routine / conditional | References |
|---|---|---|---|---|---|---|
| Benefits, adverse effects, optimisation, education/participation, missed doses, physical and mental health effects, support needs, preferences | Structured annual review (S5 bundle plus child and family preferences) | clinician; family; child | at least once a year | **Guideline** | routine | AADPA-5.9.1 |
| Trial off-medication or dose reduction consideration | Clinician decision recorded (AADPA 5.9.3 (CCR) covers trial periods; Monitor records only.) | clinician | annual or as indicated | **Guideline** | conditional | AADPA-5.9.1 |

## Reference key

- **AADPA-5.1.2**: AADPA 2022 rec 5.1.2 (CPP): before medication, height and weight measured and recorded against the normal range for age and sex; baseline heart rate and blood pressure, appropriately sized cuff, compared with centile for age and height.
- **AADPA-5.1.3**: AADPA 2022 rec 5.1.3 (CCR): cardiology opinion before stimulants if listed cardiac history/symptoms or hypertension.
- **AADPA-5.1.4**: AADPA 2022 rec 5.1.4 (CCR): refer if BP consistently above age-based normal values, or for children and adolescents above the 95th centile for age and height.
- **AADPA-5.1.5**: AADPA 2022 rec 5.1.5 (CPP): before titration, baseline ADHD symptoms and level of functioning recorded; during titration adverse effects monitored and recorded at each dose change; regular review during titration.
- **AADPA-5.1.6**: AADPA 2022 rec 5.1.6 (CPP): titrate against symptoms, functioning and adverse effects until optimal dose.
- **AADPA-5.1.7**: AADPA 2022 rec 5.1.7 (CCR): slower titration and more frequent monitoring if other neurodevelopmental, mental health or physical health conditions.
- **AADPA-5.7.1**: AADPA 2022 rec 5.7.1 (CPP): regular and frequent follow-up until optimised and stabilised; then individualised monitoring on a chronic disease model.
- **AADPA-5.7.2**: AADPA 2022 rec 5.7.2 (CPP): people taking medication encouraged to monitor and record adverse effects.
- **AADPA-5.7.3**: AADPA 2022 rec 5.7.3 (CPP): standard symptom and adverse effect rating scales used for clinical assessment and throughout treatment.
- **AADPA-5.7.4**: AADPA 2022 rec 5.7.4 (CPP): regular review and follow-up according to severity, with or without medication.
- **AADPA-5.7.5**: AADPA 2022 rec 5.7.5 (CPP): monitor height and weight, cardiovascular function, tics, sexual function, seizures, sleep quality, worsening symptoms, mood, anxiety, diversion risk, other side effects.
- **AADPA-5.7.6**: AADPA 2022 rec 5.7.6 (CCR): children and adolescents: height every 6 months; weight 3 and 6 months after starting treatment and 6-monthly thereafter, or more often if concerns; plot height and weight on a growth chart.
- **AADPA-5.7.7**: AADPA 2022 rec 5.7.7 (CCR): heart rate and blood pressure compared with normal range for age before and after each dose change and every 6 months.
- **AADPA-5.9.1**: AADPA 2022 rec 5.9.1 (CPP): medication reviewed at least once a year (preferences, benefits through the day, adverse effects, optimisation, education/participation, missed doses, mental/physical health effects, support needs).
- **DUNDEE-ASSESS**: Coghill & Seth 2015: head circumference, height, weight, blood pressure and pulse recorded at assessment (and routinely thereafter).
- **DUNDEE-TITRATION**: Coghill & Seth 2015: 4-week structured titration; at baseline and each titration appointment: ADHD-RS-IV or SNAP-IV (clinician-rated interview), SKAMP (teacher), CGI-S and CGI-I, C-GAS, structured "other symptoms", weight, BP and pulse.
- **DUNDEE-CONT**: Coghill & Seth 2015: continuing care clinic about 3 months after titration; for medicated patients typical review interval 6 months; annual reviews for non-pharmacological care and for patients not actively treated.
- **DUNDEE-RESPONSE**: Coghill & Seth 2015: mean post-treatment item score <=1 indicates optimal control; total decrease >11 on ADHD-RS-IV suggests clinically meaningful response (SNAP-IV assumed similar).
- **ADMIRE-T2**: McGrath 2024 Table 2: pre-medication work-up includes baseline ADHD rating scale (parent, teacher +/- young person), baseline side-effect rating scale, heart rate and BP with centiles, height and weight plotted on centile chart.
- **ADMIRE-FU**: McGrath 2024: follow-up uses SNAP-IV-26 for core symptoms and side-effect scales regularly; weight, height, BP and heart rate per NICE 2018; weight, height and BP centiles calculated and reviewed.
- **ADMIRE-TITR**: McGrath 2024: methylphenidate increased weekly (5-10 mg steps); atomoxetine and guanfacine weekly increments.
- **ADMIRE-2026**: McGrath 2026: remote completion of symptom and side-effect measures before review; physical measures converted to age-adjusted centiles and displayed longitudinally.

## Outstanding clinical decisions for this protocol

D-PROT-1 (staleness window for family-led baseline evidence), D-PROT-2 (default pre-review bundle), D-PROT-3 (teacher cadence during titration and holidays), D-PROT-4 (child self-report participation), D-SNAP5-2 (SNAP-5 response thresholds), D-CGI-2 (CGI-I reference point). See `09_CLINICAL_DECISIONS_REGISTER.md`.
