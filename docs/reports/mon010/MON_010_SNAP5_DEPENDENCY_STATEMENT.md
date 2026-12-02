# MON-010 SNAP-5 dependency statement

Date: 1 December 2026

## Implemented capability

The existing direct SNAP-5 to Monitor connection, consent, subject matching, versioned response transfer, provenance, correction, withdrawal and clinical confirmation paths are preserved. Monitor can retain response-only SNAP-5 evidence without treating it as SWAN and without deriving an unsupported score.

The current SNAP-5 repository contains six provisional form definitions: child parent, child teacher, adolescent parent, adolescent teacher, adolescent self and adult self. These forms provide working source-product questionnaire experiences. Monitor does not copy their wording because the current export permission boundary does not authorise item wording transfer.

## Exact unresolved inputs

Monitor requires the following from Jim Swanson and Dave Coghill before it can provide authoritative scored SNAP-5 measurement plans and longitudinal scores:

- the authoritative form identity and version for each age group and informant;
- the scoring domains, item membership and any total score;
- missing-response and incomplete-form rules;
- score range, direction and any reference distribution;
- any threshold or interpretation text and its permitted intended use;
- evaluation-use, direct-rendering and downstream-storage permission;
- version-transition rules for longitudinal presentation; and
- confirmation of which data may be shared with family members and clinicians.

## Fail-closed rule

No custom score, threshold, equivalence mapping or inferred methodology may be added. Synthetic expert fixtures may demonstrate response transfer and provenance only. SWAN history remains separate and unchanged.

