# Final Monitor feature closure and expert evaluation experience

Date: 28 November 2026

Starting commit: `6c8bf99b7ef6857c576fbccb79f6d3ddd5d23650`

Application: `https://monitor.threadline.com.au`
Deployed Worker: `70f3c792-162e-4201-ab9d-0352292a6265`

## Outcome

The independently achievable Monitor work for the private synthetic expert-evaluation boundary is complete. The hosted application now contains the approved presentation records, a resumable Noah review, five immutable application-generated reports, authenticated clinician and family experiences, and fresh hosted evidence.

The custom domain is operational and benchmark requirement 10.18 moves from Blocked to Verified. The canonical register now records 197 Verified, 34 Partial, 1 Not started, 2 Decision required, 2 Deferred and 33 Excluded. The remaining 39 non-verified, non-excluded requirements are clinical, licensing, partner, specialist-assurance or explicit product-decision gates. They are not unimplemented routine engineering work.

## Implemented functionality

- Fixed Connected Products patient scoping and locked the panel to the current workspace child.
- Removed empty change sections and duplicate overdue wording.
- Normalised clinical measure labels and medication units.
- Improved multi-series and blood-pressure chart label spacing.
- Made retained physical-health correction provenance visible while excluding invalid records from active calculations.
- Loaded Priya, Noah, Anika, Eli, Zoe, Kai, Ruby, Mateo, WREN and ESTUARY into a dedicated synthetic presentation namespace without deleting existing records.
- Prepared five synthetic evaluation accounts with least-privilege patient scopes.
- Generated and approved five report artifacts through the normal report workflow.
- Shared Priya's family summary only to the individually authorised family account, with notification disabled during setup.
- Prepared a resumable Noah review workspace.

## Professional reports

| File | Report ID | Version | SHA-256 |
| --- | --- | ---: | --- |
| `01_Clinical_Review_Report_Noah.pdf` | `62fd0eb7-c05c-4e93-8eac-2a3bfcb6a3fe` | 1 | `8ea8a0fbe05c67cf1ad001164fcda5ea67b9a9d9b4c359dcef31c7454068b3a3` |
| `02_Family_Review_Summary_Priya.pdf` | `e8e3f8e3-2d09-41c7-a7ff-8bc15df882cd` | 1 | `85b648298ec3a11cd7ec9655ab242a075dfb91917d3b46203f500a73541f8881` |
| `03_GP_Progress_Report_Noah.pdf` | `e89365fa-d6be-4b96-a57d-966b1cc609b6` | 2 | `9e1a8a4fa5ae75ba85de5213ae8f2a4ad33bddb7f9e8282b0c32d68c8ce7aa1e` |
| `04_Discharge_Summary_Ruby.pdf` | `0e1ecf9d-3270-4a05-9d09-419ae04ac8ea` | 2 | `9325c8a0fad77596c6acd8d5d83e9171ef0e13f407ff7b9cdb83243c7123eeaa` |
| `05_School_Progress_Summary_Zoe.pdf` | `6cffad6e-21f7-4b95-aaf9-4d1950ee7a56` | 2 | `b9012b3af9f470355f3dcb8d881425b143def685bb10252fcb4f498b5b758e0f` |

All five hosted artifacts were retrieved through the approved-artifact boundary and matched the packaged PDF bytes and recorded checksums.

## Verification

| Check | Result |
| --- | --- |
| Application tests | 42 files, 255 tests passed |
| TypeScript | Passed |
| Production build | Passed |
| Repository quality gate | Passed for 1,100 tracked files |
| Security source and secret-pattern scan | Passed for 93 source files, tracked secret patterns and governed tables |
| Production dependency audit | No known vulnerabilities |
| Phase 0 integrity | Passed |
| Hosted presentation authentication | 5 accounts passed |
| Hosted patient and role isolation | Passed |
| Hosted screenshot checks | 17 captured checks passed, including a dedicated teacher journey, with no overflow, unnamed controls or console errors |
| Local automated browser and accessibility set | 11 cases passed, no serious axe findings |
| Approved report artifact byte comparison | 5 of 5 passed |
| Database migration application | Hosted migrations 022 through 025 applied successfully; migration 025 removed one redundant synthetic presentation action created during final capture preparation |

The official pgTAP 1.3.3 release was obtained from its authoritative GitHub release archive and verified with SHA-256 `7be61cbe05fe8116ad71f98bb72a7b7116029bc1e2191a709a657092983c75d9`. The cumulative PostgreSQL 17.12 run applied 75 migrations, passed 15 structural checks and completed 26 pgTAP suites with 665 assertions and no failure.

The coverage command executed all 250 tests successfully, but Vitest returned an empty coverage map on the current Node 24 Windows runtime. No percentage claim is made from that run. This is a quality-tooling limitation, not a test failure.

## SNAP-5 regression

A controlled rotation created two direction-specific, time-bounded HMAC credentials while preserving all unrelated secrets. The genuine hosted SNAP-5 to Monitor regression then passed 32 of 32 checks. It covered consent, invitation preview, identity mismatch rejection, family and clinician initiation, concurrency, replay and signature rejection, informant preservation, duplicate prevention, retry recovery, correction and withdrawal propagation, reconnect behaviour, authority suspension, scope denial and incompatible baseline refusal. Only hashed synthetic patient and connection references are retained in the evidence artifact.

The Monitor Worker version after rotation is `70f3c792-162e-4201-ab9d-0352292a6265`. The SNAP-5 Worker version is `0c97aa5a-e034-4f83-9b63-af73cc2c1742`. Rollback versions are recorded in the final completion report and the credentials expire on 5 December 2026.

## Navigator integration qualification

The Phase 1 family-authorised Navigator evidence transfer passed six of six genuine isolated acceptance groups using actual Navigator and Monitor application code with independent Sydney-hosted Supabase projects. The transfer preserved 148 structured items, one historical instrument definition and a 1,067,191-byte original PDF with byte-identical SHA-256 `d360661b475b49d720681aca237380d9c6995a6f3174ac98e43ccc26f23d9ad5`. Parent, teacher, child and document sources remained distinct. Revocation, concurrent authorisations, replay and duplicate prevention, share-link non-authority, confidentiality filtering and cross-patient package binding passed.

The isolated Monitor integration Worker is `841798b5-daa1-4608-920d-14c81f08660e`. The primary Monitor application remains disconnected from Navigator pending Jesse's review and separate product-owner deployment approval.

## Remaining limitations and decisions

- SMTP2GO Australian SMS routing remains a provider dependency under ticket 421696. Email is operational. SMS must not be described as successfully routed until the restricted-recipient acceptance test passes.
- Patient-specific abnormal physical-parameter thresholds remain unapproved. Clinical safety and regulatory advice is required before activation.
- Clinical outcome claims remain pending specialist evaluation.
- A qualified clinical safety owner must be appointed before any real-patient or commercial release.
- Instrument licensing and clinical release gates remain in force.
- Priya's curated teacher invitation remains unchanged. A separate dedicated QA invitation passed hosted automatic save, cross-session resume and submission, and supplied the requested teacher screenshot.
- Formal whole-product accessibility, penetration testing, supplier assurance and production regulatory approval remain external assurance activities.

No application merge into `main` was performed. The original demonstrator freeze tag remains unchanged. Navigator changes are isolated on a draft branch and modify only newly introduced integration files. No external communication was sent during this closure work.
