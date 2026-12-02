# Updated Instrument Register

Threadline Monitor Research Pack v1.1 | 26 November 2026 | Machine-readable: `01_instrument_register.csv`

The seven agreed families: SNAP-5, SWAN, RCADS-25 (Youth and Caregiver), SDQ, WFIRS-P, CGI-S/CGI-I, and the Pittsburgh Side Effects Rating Scale. Vanderbilt is excluded.

| Instrument | Rights tier | Content | Scoring | Candidate Monitor role | Main pending item |
|---|---|---|---|---|---|
| SNAP-5 | External (draft licence v0.3) | snap5 repo, 7 variants | snap5 repo | Core ADHD symptom measure | Signed licence; SNAP-5 thresholds |
| SWAN | A | Complete (PhenX 121502) | Ready: PhenX average per item; two missing-data profiles | Interim / legacy symptom scale | Code reconciliation; commercial OK from Dr Swanson |
| RCADS-25 Youth | B | Complete (UCLA FHIR) | Ready, with labelled interim configs | Conditional anxiety/low-mood measure | Request 810 scope; item 18 safety |
| RCADS-25 Caregiver | B | Complete (UCLA FHIR) | Ready, with labelled interim configs | Conditional | As above |
| SDQ (4 parent forms) | **C** | **Metadata only**: wording withheld in v1.1 | Blocked (unlicensed) | Broad screen, only if licensed | youthinmind licence |
| WFIRS-P | A | Complete (Oct 2011) | Ready | Functional impairment and outcome | Younger-child suitability; threshold display |
| CGI-S | A | Complete | Ready | Clinician global severity | Wording display |
| CGI-I | A | Complete | Ready | Clinician global improvement | Reference point |
| Pittsburgh | **C** | Complete but held (do not render) | Blocked: no official scoring | Tolerability, item level | FIU terms; storage codes |

**Changes since v1.0:**
- RCADS copyright holders corrected to Chorpita **and Spence**.
- SDQ moved from "demo only" to metadata-only, because sdqinfo.org prohibits creating electronic versions without authorisation.
- Content is now tiered by reproduction rights.
- No instrument wording has changed (checked by script).

**Tier meanings:** A = reproduction rights confirmed by published terms. B = licensed with scope limits. C = restricted or unresolved. See `02_LICENSING_REGISTER.md`.
