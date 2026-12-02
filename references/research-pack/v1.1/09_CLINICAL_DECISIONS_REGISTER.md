# Clinical Decisions Register

Threadline Monitor Research Pack v1.1 | 26 November 2026 | Machine-readable: `09_clinical_decisions.csv`

> This register lists decisions; it does not make them. "Candidate" or "interim" entries are research suggestions or conservative engineering defaults, not clinical approval. Cyra is the psychometric reviewer (Upwork contractor). She is not the clinical owner and cannot give final approval.

## Reviewer routing

- **Dominic Dwyer** (proposed clinical reviewer): safety, escalation, child participation, physical-health references, CGI use.
- **Prof David Coghill** (proposed clinical reviewer): ADHD pathway, SNAP-5 and SWAN interpretation, protocol cadence, longitudinal interpretation.
- **Cyra (psychometric reviewer, Upwork contractor)**: scoring rules, missing data, rounding, reliable change, instrument eligibility.
- **Oliver Roydhouse**: clinical owner appointment, licensing, product scope.
- **Regulatory advisor (Tajanka)**: whether flags, centiles or change labels affect regulatory status.

**Count:** 39 decisions; Clinical: 25, Psychometric: 9, Legal/licensing: 2, Product: 1, Regulatory: 2.

| ID | Area | Decision | Current default / options | Evidence | Reviewer | Type | Blocks | Status |
|---|---|---|---|---|---|---|---|---|
| D-OWNER-1 | Governance | Appoint the formal clinical owner for Monitor (approves instruments, protocols, reports, safety) | Unassigned (context pack) | Clinical foundations v0.1; README section 7 | Oliver Roydhouse | Clinical | All clinical release | Open |
| D-FLAG-1 | Safety | Clinical flags and escalation: who receives safeguarding items, response times, after-hours behaviour | SG-01 policy drafted (V8 workbook); approval pending (Dom and Tara) | V8 Safeguarding Policy SG-01 | Dominic Dwyer; Tara (per SG-01) | Clinical | RCADS item 18; any free-text risk | Open |
| D-RCADS-2 | Safety | RCADS-25 item 18 ("I think about death" / "My child thinks about death"): does any non-"never" response route to SG-01? | UCLA scores it in Total Anxiety only; no UCLA safety rule. Candidate: route "often"/"always" (or any non-never) to SG-01 human review, with supportive message and no diagnostic wording | UCLA Manual Scoring; SG-01 | Dominic Dwyer; Prof David Coghill | Clinical | RCADS deployment | Open |
| D-RCADS-3 | Scoring | T-score eligibility: ages outside US grade 3-12 band; sex values other than male/female | Interim: raw score only outside band or for other sex values | UCLA tables; age-6 rule | Cyra (psychometric reviewer, Upwork contractor); Prof David Coghill | Psychometric | RCADS T-scores | Interim |
| D-RCADS-4 | Interpretation | Show US-normed T-scores to Australian clinicians and families, or raw scores only? | Options: clinician-only T-scores with caveat / raw only / both | No Australian RCADS-25 norms located | Prof David Coghill; Cyra (psychometric reviewer, Upwork contractor) | Clinical | RCADS reports | Open |
| D-RCADS-5 | Scoring | Total Anxiety and Depression missing-item rule for RCADS-25 | Interim: compute only with all 25 items | No UCLA rule for 25-item version | Cyra (psychometric reviewer, Upwork contractor) | Psychometric | Total A+D | Interim; ask UCLA |
| D-RCADS-6 | Participation | Minimum age for RCADS-25 youth self-report in Monitor | Cyra V8 draft notes a below-8 gap; UCLA norms start at grade 3 | V8 Psychometric Review; UCLA tables | Cyra (psychometric reviewer, Upwork contractor); Dominic Dwyer | Psychometric | Youth form | Open |
| D-SCORE-1 | Scoring | Rounding after proration (RCADS, SDQ) | Interim: round half up | UCLA examples; SDQ "rounded up" | Cyra (psychometric reviewer, Upwork contractor) | Psychometric | Prorated scores | Interim |
| D-SWAN-1 | Scoring | SWAN missing-data profile: PhenX (drop omitted, validity flag) vs Threadline demo (all required) | Demo: all required; production: PhenX recommended | 03_SWAN investigation; PX121502; SWAN source note | Cyra (psychometric reviewer, Upwork contractor); Oliver Roydhouse | Psychometric | SWAN | Open |
| D-SWAN-2 | Scoring | Implement the SNAP-aligned SWAN variant (negatives set to 0)? | Not implemented | PhenX page; Lakes 2012 | Prof David Coghill | Psychometric | None | Open |
| D-SWAN-3 | Interpretation | Derive a SWAN reliable change index from published reliability? | Not derived | Lakes 2012 r=.66-.76; Burton cites ICC .84-.90 | Cyra (psychometric reviewer, Upwork contractor) | Psychometric | Change labels | Open |
| D-SWAN-4 | Verification | Reconcile snap5.org and Monitor SWAN code against spec (checklist section 7) | Pending Codex export | 03_SWAN investigation | Oliver Roydhouse; Codex | Product | SWAN in production | Open |
| D-SNAP5-1 | Instrument | Which SNAP-5 variants Monitor uses at each stage (child/adolescent; parent/teacher/self) | Defer to snap5 repo | Threadline SNAP-5 variants | Prof David Coghill; Melissa Mulraney | Clinical | SNAP-5 schedules | Open |
| D-SNAP5-2 | Interpretation | Any response or "optimal control" threshold for SNAP-5 | None; Dundee SNAP-IV/ADHD-RS thresholds (mean item <=1; >11-point change) not transferable without validation | Coghill & Seth 2015 | Prof David Coghill; Jim Swanson | Clinical | Change labels | Open |
| D-WFIRS-1 | Interpretation | Display owner impairment rule (2 items at 2, 1 at 3, or mean >1.5), MID (0.25 mean; ~13 total) and remission (<0.65)? | Not displayed | WFIRS instructions; Weiss 2018; Setyawan | Prof David Coghill; Cyra (psychometric reviewer, Upwork contractor) | Clinical | WFIRS interpretation | Open |
| D-WFIRS-2 | Suitability | Is the full WFIRS-P (incl. police, illegal drugs, smoking, sexually inappropriate behaviour items) appropriate for ages 5-10? Wording cannot be modified | Validation 6-17 | Gajria 2015; licence no-modification | Dominic Dwyer; Prof David Coghill | Clinical | WFIRS for young children | Open |
| D-CGI-1 | Instrument | Display 1976 CGI wording verbatim ("mentally ill", "his condition", "admission to the project")? | Verbatim (brief forbids modification) | Guy 1976 | Dominic Dwyer | Clinical | CGI | Open |
| D-CGI-2 | Instrument | CGI-I reference point in Monitor (treatment start; reset on agent switch?) | Original treatment start | Guy 1976 "since admission to the project" | Dominic Dwyer; Prof David Coghill | Clinical | CGI-I | Open |
| D-PSERS-1 | Scoring | Storage codes and charting for Pittsburgh severity labels | Item-level labels only | No official scoring | Cyra (psychometric reviewer, Upwork contractor) | Psychometric | Side-effect charts | Open |
| D-TOL-1 | Tolerability | Treatment tolerability summary: any composite score, or item-level display plus clinician judgement? | Item-level only; no composite | AADPA 5.1.5, 5.7.3; Dundee "other symptoms" approach | Dominic Dwyer; Cyra (psychometric reviewer, Upwork contractor) | Clinical | Tolerability summary | Open |
| D-PSERS-2 | Protocol | Require a pre-treatment Pittsburgh baseline before first dose? | Candidate: yes (ADMiRE Table 2 practice) | ADMiRE 2024 T2; AADPA 5.1.5 | Dominic Dwyer | Clinical | Medication initiation | Open |
| D-CHILD-1 | Participation | Child and youth participation: assent, self-report ages, who sees child responses, assistance recording | V8 consent policies drafted (CP-CHILD) | V8 workbook; benchmark simplicity contract | Dominic Dwyer; Prof David Coghill | Clinical | Child self-report | Open |
| D-PROT-1 | Protocol | Maximum age of family-led baseline evidence before it must be refreshed for a clinical baseline | No default proposed (no source) | AADPA 5.1.5 requires a baseline; no interval | Dominic Dwyer; Prof David Coghill | Clinical | S2 baseline | Open |
| D-PROT-2 | Protocol | Default pre-review measure bundle and cadence (clinician-customisable) | See 07 protocol candidates | AADPA 5.7; Dundee; ADMiRE | Prof David Coghill; Dominic Dwyer | Clinical | Scheduling defaults | Open |
| D-PROT-3 | Protocol | Teacher rating cadence during titration, school holidays and term changes | Teacher when school weeks | Dundee SKAMP practice | Prof David Coghill | Clinical | Teacher requests | Open |
| D-PROT-4 | Protocol | Measurement frequency defaults: weekly during titration vs per dose change | Per dose change (AADPA) with weekly option (pathway practice) | AADPA 5.1.5; Dundee; ADMiRE | Prof David Coghill | Clinical | Titration schedules | Open |
| D-LONG-1 | Interpretation | Whether Monitor labels any change as improved/worse/reliable, and by which method per instrument | Factual change only | 06 suitability matrix | Prof David Coghill; Cyra (psychometric reviewer, Upwork contractor) | Psychometric | Change labels | Open |
| D-PHYS-1 | Physical | Growth reference: CDC 2000 (+2022 extended BMI) vs WHO 2007 option | Candidate: CDC 2000 default | RCH/NHMRC 2013; 08 spec | Dominic Dwyer; Prof David Coghill | Clinical | Centiles | Open |
| D-PHYS-2 | Physical | Display centiles at all in Alpha, or raw values only | Gated (register 06.07-06.10) | Benchmark register | Dominic Dwyer | Clinical | Centile display | Open |
| D-PHYS-3 | Physical | BP reference: AAP 2017 tables (permission needed) | Raw BP until permission + approval | AADPA 5.1.2, 5.1.4; Flynn 2017 | Dominic Dwyer; Oliver Roydhouse | Clinical | BP centiles | Open |
| D-PHYS-4 | Physical | Heart-rate reference band (Fleming 2011 or none) | Raw HR + own baseline | Fleming 2011; AU ED study | Dominic Dwyer | Clinical | HR display | Open |
| D-PHYS-5 | Physical | Sex input handling for sex-specific references | Raw values only if not male/female | CDC/WHO references are binary | Dominic Dwyer; Cyra (psychometric reviewer, Upwork contractor) | Clinical | Centiles | Open |
| D-PHYS-6 | Physical | Height-weight pairing window for BMI | Same occasion | 08 spec | Dominic Dwyer | Clinical | BMI | Open |
| D-PHYS-7 | Physical | Growth velocity method (none vs reference) | Show height-z trajectory; no velocity centile | AADPA 5.7.6 (no threshold) | Dominic Dwyer; Prof David Coghill | Clinical | Growth | Open |
| D-FLAG-2 | Physical | Any "outside range" visual cue for physical measures (row 06.11) | None | Benchmark 06.11; AADPA 5.1.4 is clinician action | Dominic Dwyer; regulatory advisor (Tajanka) | Regulatory | Flags | Open |
| D-REG-1 | Regulatory | Do centiles, change labels or safety routing change Monitor regulatory classification? | Not assessed | TGA excluded-goods determination context | Regulatory advisor (Tajanka) | Regulatory | Flags, centiles | Open |
| D-SDQ-1 | Instrument | Keep SDQ in scope (pursue licence) or replace? | Metadata-only pending youthinmind | sdqinfo.org terms | Oliver Roydhouse; Prof David Coghill | Legal/licensing | SDQ | Open |
| D-SDQ-3 | Interpretation | If licensed: display UK bands or Australian norms? | Withheld | Scoring guide Table 3; Mellor 2005 | Prof David Coghill; Cyra (psychometric reviewer, Upwork contractor) | Clinical | SDQ | Deferred |
| D-LIC-1 | Licensing | Send enquiries 1-7 (youthinmind, UCLA, Swanson, FIU, CADDRA, AAP, WHO) | Drafts ready | 10_DRAFT_LICENSING_ENQUIRIES.md | Oliver Roydhouse | Legal/licensing | Commercial release | Open |
