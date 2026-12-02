# Instrument provenance and licensing audit

Status: Phase 7.4 working assessment, 26 November 2026

## Purpose

This audit reconciles the Instrument Licensing Pack v1.0 with the implemented Instrument Library and repository content. It does not grant rights, make a legal conclusion, or activate any instrument.

## Repository content audit

The application source, public assets, migrations and automated tests were searched for NovoPsych names, derived item wording, proprietary scoring, norms, cut-offs, report language and copied presentation material. No NovoPsych-derived application content was found. References to NovoPsych are confined to restricted research comparisons and governance notes which state that those materials are not implementation sources. No removal was required at this review.

The repository contains SWAN item wording and scoring configuration attributed to the PhenX source used for the private synthetic demonstrator. It does not contain SNAP-5, RCADS-25, SDQ, Pittsburgh, or Vanderbilt item wording. Metadata-only catalogue records do not include controlled questionnaires or scoring logic.

## Family audit

| Instrument family | Implemented state | Provenance and permission position | Release boundary | Required next action |
| --- | --- | --- | --- | --- |
| SWAN | Functional for synthetic demonstration | Definition is attributed to PhenX PX121502. Private synthetic demonstration use is recorded. Commercial digital use and final attribution remain unresolved. | Private synthetic demonstration only | Obtain written rights or a documented legal basis, confirm exact version and attribution, then complete independent scoring verification. |
| SNAP-5 | Metadata and strategic direction only | Intended core instrument. Authoritative signed definition and implementation permission are unavailable. It is not equivalent to SWAN or SNAP-IV. | Not implemented and not selectable | Obtain the authoritative definition, version, scoring method, consortium permissions and release approval. |
| RCADS-25 | Metadata only | UCLA request 810 is recorded. Commercial longitudinal use, display, scoring, translations and reporting scope remain unresolved. | Unavailable | Obtain written scope confirmation and authoritative digital definitions before implementation. |
| SDQ | Metadata only | Electronic implementation is not permitted without the applicable permission. | Unavailable | Obtain digital implementation, scoring and reporting permission before any questionnaire content enters the repository. |
| WFIRS-P | Restricted demonstration implementation | Published sources suggest permissive use, but commercial digital implementation and a rights-holder conflict remain unresolved. | Private synthetic demonstration only | Resolve the rights-holder position and confirm permitted digital and commercial scope. |
| CGI | Restricted demonstration implementation | General CGI concepts are treated as public-domain clinical constructs, but this does not approve any copied proprietary implementation. | Private synthetic demonstration only pending clinical review | Confirm the implemented wording, provenance, intended purpose and clinical release approval. |
| Pittsburgh functional impairment candidate | Metadata only | No permission or approved definition is recorded. | Unavailable | Confirm the exact instrument identity, rights holder and intended use before further work. |
| Threadline tolerability check | Restricted demonstration implementation | Threadline-authored candidate content requires documented authorship provenance, clinical review and release approval. | Private synthetic demonstration only | Record authorship chain, complete clinical validation planning and obtain release approval. |

Vanderbilt remains excluded from the target library.

## Controls verified

- Technical implementation, licensing, clinical approval and activation statuses remain separate.
- Metadata-only entries do not expose questionnaire wording or scoring methods.
- Instrument versions and scoring methodologies are code-controlled and cannot be freely authored in the administration interface.
- Activation requires governed administrative action and is audited.
- Original responses, definition identifiers, scoring versions and derived-score provenance remain separate.
- No instrument is described as clinically approved for patient care.

## Release gate

No instrument may move beyond private synthetic evaluation until provenance, reproduction, digital implementation, scoring, reporting, translation, commercial-use and modification permissions are resolved for the exact version. Clinical approval and licensing approval are independent gates. A licence does not establish clinical validity, and clinical interest does not establish reproduction rights.

## Evidence

- Instrument Licensing Pack v1.0, restricted owner-supplied source, SHA-256 `5E7E84AD6EEDF165C58A88BEC57CF8B7CF0DADF2AB85F67DB9C3F67003AA013C`.
- Repository source and migration scan performed 26 November 2026.
- [Measurement Register](../measurement/MEASUREMENT_REGISTER.md)
- [IP Provenance Register](IP_PROVENANCE.md)
