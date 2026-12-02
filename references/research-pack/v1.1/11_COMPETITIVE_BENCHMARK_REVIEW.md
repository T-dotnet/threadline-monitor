# Competitive Benchmark Review: Measurement Capabilities

Threadline Monitor Research Pack v1.1 | 26 November 2026

**Inputs:**
- Benchmark v2.0 (39 pages) and its source key
- FEATURE_REGISTER.csv (269 rows): Strategic Development Mandate v2.1 supersedes v2.0 scope where they differ
- McGrath 2024 (ADMiRE pathway) and McGrath 2026 (ADMiRE platform)

Zendra supplier claims (e.g. physical monitoring completion "38% to 100%", G-Cloud document p29) are **supplier-reported case results, not controlled evidence** (benchmark scope document). They are not used as targets.

## 1. Where Monitor stands against the measurement benchmark

| Capability | ADMiRE / Zendra (evidence) | Register rows | v1.1 research input | Parity path with simplicity |
|---|---|---|---|---|
| **Measurement completeness** | Living case summary; guideline-based monitoring schedules (2026 Table 3, items 2, 5) | 04.10, 08.01, 12.03, 14.02 | `07_monitoring_protocol.json` gives a machine-readable schedule, tagged guideline / pathway / candidate | One **"due for this review"** list per patient, generated from the protocol JSON and the medication start date. It shows what is due, done or missing. Factual reminders only (benchmark boundary: "Clinical prompts are factual completeness reminders") |
| **Medication review preparation** | Remote completion of symptom and side-effect measures before review; auto-scored, displayed with longitudinal graphs (2026) | 04.06, 08.01, 08.05, 08.06, 12.05 | Scoring specs v1.1; instrument tiers | The **auto-populated review draft** (12.05) is the single surface: latest scores by informant, side-effect items changed since last review, vitals due (AADPA 5.7.6/5.7.7), adherence and goals. No separate "pre-review" screen |
| **Physical health monitoring** | Height, weight, BP, HR converted to age-adjusted centiles, shown longitudinally and "flagged where abnormal" (2026) | 06.01-06.05 (core), 06.07-06.11 (Review/Decision), 07.07, 07.08, 14.02 | `08_PHYSICAL_HEALTH_REFERENCE_SPEC.md` | **Match on capture and schedule now** (raw values; AADPA intervals anchored to medication start). Move to **centiles only after D-PHYS-1 to D-PHYS-3** (CDC reference; AAP permission). **Do not match "flagged where abnormal"** until clinical and regulatory decisions (D-FLAG-2, D-REG-1). Deliberate restraint, not a gap |
| **Longitudinal visualisation** | Figure 2: stacked symptoms, physical-health centiles and side effects, with medication and dose on hover (2026) | 07.07-07.09, 07.04 (reference lines: Decision), 07.18 | SWAN/RCADS/WFIRS scoring scales and directions | Same three-panel idea, plus Threadline's differentiators: **one series per informant**, source attribution, and instrument-version breaks (14.11). No reference lines or bands until D-LONG-1 |
| **Clinician efficiency** | "61% less follow-up review time" (supplier claim) | 14.05 (no duplicate entry), 14.06 (default screen restraint), 12.05 | Protocol JSON reduces manual scheduling | Measure Monitor's own baselines (review-prep time, completion rates by informant). Don't adopt supplier numbers |
| **Personalised outcomes** | Not established in ADMiRE sources | 07.14 (goals), 07.15 (strengths) | Goals are "not validated scales" (instrument policy) | **Threadline advantage.** Keep goal types simple (baseline, current, target; no fabricated percent-progress, per the measurement register) |

## 2. Instrument coverage compared

| Domain | ADMiRE (2024/2026) | Monitor v1.1 |
|---|---|---|
| Core symptoms | SNAP-IV-26 | SNAP-5 (SWAN interim) |
| Function | WFIRS-P (pre-assessment, ADMiRE Table 1) | WFIRS-P (Tier A) |
| Side effects | "side effect rating scale" (unnamed) | Pittsburgh (Tier C pending terms) |
| Mood/anxiety | No dedicated anxiety/mood scale named in the Table 1 pre-assessment list reviewed (Conners, SRS, SCQ, CSHQ, WFIRS, QoL) | RCADS-25 (Tier B) |
| Clinician global | Not stated | CGI-S/I (Tier A) |
| Physical | Centiles plus flags | Raw values now; centiles gated |

## 3. What not to add (with reasons)

- **Cardiac screening workflow, prescribing, letters, referral triage, documentation automation:** these are register domain 11 exclusions and the benchmark product boundary. Monitor records completion of the clinician's cardiac screen (S2) but does not assess risk.
- **Automated abnormal flags:** regulatory and clinical gating.
- **Supplier performance claims as targets:** not evidence.

## 4. Highest-value next steps for parity

1. Load `07_monitoring_protocol.json` as default schedule templates (clinician-editable). This closes the completeness gap with one list, not new screens.
2. Put physical-health reminders on AADPA intervals from the medication start date. Raw capture is enough for parity in the synthetic demo.
3. Build the three-panel longitudinal view with informant separation.
4. Make the review draft (12.05) the only pre-review surface.
5. Apply for AAP BP-table permission early (enquiry 6). It is on the critical path to BP centile parity.
