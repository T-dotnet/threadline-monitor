# Monitor FHIR R4 internal mapping

Version: 1.1

Date: 27 November 2026

Status: Executable internal mapping for isolated synthetic testing. This is not conformance to an Australian or vendor implementation guide and is not evidence of live interoperability.

## Mapping boundary

| Monitor concept | FHIR R4 representation | Boundary |
|---|---|---|
| Synthetic patient identity | Patient | Exact external identifier and namespace. No name-based matching. |
| Clinician identity | Practitioner | External identifier and display name only. Professional verification is separate. |
| Instrument definition | Questionnaire | Metadata and canonical identity. Restricted item wording is included only when separately authorised. |
| Original responses | QuestionnaireResponse | Item keys, raw values and explicit Monitor response-state extension. |
| Derived numerical measurement | Observation | Internal Monitor code only, factual value and source note. No invented LOINC or clinical interpretation. |
| Medication history | MedicationStatement | Clinician-recorded text only unless an authorised AMT mapping exists. |
| Clinician-recorded condition | Condition | Clinician text and recorded date. No invented SNOMED CT-AU code. |
| Monitoring plan | CarePlan | Recorded plan title and activities. No automated recommendation is created. |
| Approved clinical report | DiagnosticReport and DocumentReference | Clinician-authored conclusion and approved artifact metadata. |
| Calculation and assembly lineage | Provenance | Identifies the source Monitor resources and assembler. |
| Transfer authority | Consent | Records the applicable authority reference and permit or deny state. It is not a complete legal consent model. |

The executable mapper is `src/domain/fhir-r4.ts`. It validates internal references and rejects LOINC or SNOMED CT coding because no authoritative mapping has been approved. The bounded `parseMonitorFhirRoundTrip` test utility parses Monitor-generated synthetic bundles back into a normalised Monitor representation. Automated tests verify semantic preservation for Patient identifiers, Questionnaire identity and version, QuestionnaireResponse values and missing states, informant attribution, Observation values and source references, and Provenance targets.

This parser accepts only Monitor's synthetic collection profile. It is not exposed as an external import endpoint, does not accept arbitrary clinical data and does not establish FHIR conformance.

## Terminology policy

Monitor currently uses an internal code system for internal measurement identities. Medication and condition text remains uncoded unless a later governed mapping uses licensed, authoritative SNOMED CT-AU or Australian Medicines Terminology content. A plausible clinical code must never be guessed.

The Australian Digital Health Agency identifies SNOMED CT-AU and AMT as national clinical terminologies. Access, licensing, release version, value-set selection, target profile and clinical terminology review remain external gates.

## Standards basis

- HL7 FHIR R4 4.0.1 Questionnaire and QuestionnaireResponse.
- HL7 FHIR R4 Patient, Practitioner, Observation, MedicationStatement, Condition, CarePlan, DiagnosticReport, DocumentReference, Provenance and Consent resources.
- SMART App Launch 2.2 for the separate contextual launch foundation.

Base-resource validity does not establish conformance to a target implementation guide. A supported partner profile, capability statement, terminology service, test endpoint and conformance suite are required before a compatibility claim.
