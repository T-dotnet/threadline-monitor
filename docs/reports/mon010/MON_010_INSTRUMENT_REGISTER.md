# MON-010 instrument register

Date: 1 December 2026

A catalogue entry does not imply clinical approval, commercial release or permission outside its recorded boundary.

| Instrument family | Demonstrator implementation | Demonstrator verification | Current limitation | Next action |
|---|---|---|---|---|
| SNAP-5 | Source-product questionnaire journeys and direct response, consent, provenance, correction and withdrawal transfer are implemented | Existing genuine connected acceptance retained | Authoritative scoring, direct Monitor rendering permission and longitudinal methodology remain unresolved | Obtain the exact methodology and permissions from Jim Swanson and Dave Coghill; keep Monitor scoring fail closed |
| SWAN | Existing interim Parent and Teacher implementation retained | Existing application and database regression passed | Separate from SNAP-5 and not interchangeable | Preserve historical identity, version, responses and scoring provenance |
| RCADS-25 Youth and Caregiver | Complete end-to-end private synthetic implementation | Local application, database, scoring, RLS and disposable end-to-end acceptance passed | Hosted and human clinical acceptance remain open | Integrate into the isolated final candidate and execute authenticated hosted acceptance |
| SDQ | Metadata-only governed catalogue entry | Catalogue governance retained | Electronic-use permission and approved scoring are unavailable | Do not activate unless rights and clinical purpose are resolved |
| WFIRS-P | Existing code-controlled Parent definition and configured aggregates retained | Existing regression suite passed | Broader commercial incorporation and age suitability remain governed | Retain current synthetic boundary and seek expert review |
| CGI-S and CGI-I | Existing distinct clinician measures retained | Existing regression suite passed | Clinical applicability and CGI-I reference point require owner review | Evaluate working examples with clinical experts |
| Pittsburgh Side Effects Rating Scale | Metadata-only catalogue entry; structured Monitor tolerability observations remain separate | Catalogue governance and factual observation paths retained | Reproduction rights and official scoring are unresolved | Continue factual structured observations or select an authorised validated measure |

## Integrity rules

- Missing responses are never treated as zero.
- Youth, Caregiver, Parent, Teacher and Clinician contributions remain distinct.
- Instrument identities, versions and scoring methods are not silently combined.
- Original responses remain traceable to the frozen definition and contributor context.
- Derived scores retain explicit calculation provenance.
- No score creates a diagnosis, treatment recommendation or claim of treatment effect.

