# Expert demonstrator freeze record

Freeze date: 27 November 2026  
Status: accepted and frozen  
Phase 7.6: complete as a documentation-only expert-review package

## Accepted release identifiers

- Application commit: `48a69a62ebebb052967ec58f8bfffa90e8f7208d`
- Release tag: `expert-demonstrator-freeze-2026-11-27`, pointing to the accepted application commit
- Cloudflare Worker version: `958433b6-b226-4d52-9948-0e574a3c2c39`
- Private URL: `https://threadline-monitor-private.oliver-136.workers.dev`
- Independent acceptance archive SHA-256: `B4E02A2AB6497E2D45CA7784F2044F0FC64DCCAB9903C1B74A250A042A2827A7`

The acceptance archive is retained outside Git. It records all ten targeted acceptance checks as passed, dual 349 of 349 database assertion runs, 90 targeted functional cases, 14 approved-artifact cases and 5 baseline cases.

## Final read-only deployed verification

The verification completed on 27 November 2026 without changing live showcase records.

| Check | Observed evidence | Result |
|---|---|---|
| Priya longitudinal history | Seven current results: three parent SWAN, three teacher SWAN and one clinician CGI-S across the recorded July, September and November dates | Passed |
| Priya physical history | Three active records with weights 32.4 kg, 32.1 kg and 31.48 kg | Passed |
| Physical QA corrections | Four 90 kg records retained as `entered_in_error`, each with correction reason and timestamp | Passed |
| Measurement QA corrections | Six duplicate corrections and seven test-artifact corrections retained with provenance | Passed |
| Separate QA dataset | Synthetic `QA Regression` patient exists | Passed |
| Clinician report approval | Report `663432f8-ff9b-4dda-8de2-5dc883983530`, version 1, approved and not revoked | Passed |
| Family summary approval and sharing | Report `af0f1324-880c-4a21-8689-bcd18542b787`, version 1, approved, shared and not revoked | Passed |
| Family access boundary | Family account retrieves only the shared family artifact and is denied the clinician artifact | Passed |
| Clinician PDF integrity | Recorded, freshly downloaded and committed SHA-256 all equal `df8056e53a1c0480189e45590b9cf4f7c4de819f3d9da3ba2244e99e1c32b86c` | Passed |
| Family PDF integrity | Recorded, freshly downloaded and committed SHA-256 all equal `e4ad9e63092c5a72dda19220b614304c78ee1c9116d8d1c61b6288b04402072f` | Passed |
| Private gate | Unauthenticated request returned `401`; response included `Cache-Control: private, no-store` and `X-Robots-Tag: noindex, nofollow` | Passed |
| Communications controls | Environment remains `synthetic`; production delivery remains disabled; application limits remain 30 total, 25 email and 5 SMS daily | Passed |
| Instrument restrictions | Four active definitions remain `synthetic_only`; unresolved catalogue families remain unavailable or restricted by their existing licensing and clinical gates | Passed |
| Deployment identity | Current Worker deployment is version `958433b6-b226-4d52-9948-0e574a3c2c39` | Passed |

Machine-readable evidence is retained in `output/phase75g/live-verification.json` using schema `threadline.monitor.phase75g-live-verification.v2`.

The four physical corrections were applied by the controlled Phase 7.5G migration, so `corrected_by` is null. Their status, reason and timestamp are present, and the authorising migration and Git history provide the change provenance. No application correction is required for the accepted synthetic demonstrator.

## Freeze controls

The accepted release remains behind the existing private gate with synthetic data only. Instrument licensing and clinical-release restrictions remain in force. Production communications remain disabled.

The following six legacy Priya clinical-writer scripts are prohibited against the frozen deployed environment:

1. `scripts/test-live-auth.mjs`
2. `scripts/test-live-phase3.mjs`
3. `scripts/test-live-phase4.mjs`
4. `scripts/test-live-phase5.mjs`
5. `scripts/test-live-phase51.mjs`
6. `scripts/test-live-phase52.mjs`

This list does not permit other write-capable live scripts. Every live harness with a write path to Priya or another curated showcase patient is prohibited. Future behavioral and boundary-condition testing must use a clean isolated synthetic environment or a dedicated QA patient.

No further application change, database change, deployment or broad audit is authorised by this freeze. A material problem must be reported for product-owner authorisation before remediation. Governance-only freeze records do not change the accepted application commit or deployed Worker version.

## Accepted benchmark counts

| Status | Count |
|---|---:|
| Verified | 140 |
| Partial | 47 |
| Not started | 27 |
| Excluded | 33 |
| Decision required | 12 |
| Deferred | 9 |
| Blocked | 1 |

All 269 rows remain present.

## Approved review scope

The demonstrator is approved only for appropriately governed private clinical and academic expert review.

It is not approved for real-world clinical use or commercial release. Public access remains prohibited. Phase 7.6 produced the accepted Expert Review Guide v1.2 distribution package without changing the frozen application or Worker. Phase 8 remains unauthorised.

## Phase 7.6 distribution record

- Package: `Threadline_Monitor_Expert_Review_Guide_v1.2_Distribution_Package.zip`
- Version: `1.2`
- Package SHA-256: `0B4307D0D1E13B60E41B5872FBA0999A393DDD78CB83DE2F2721E57E826DD4E5`
- Relationship: documentation and evidence package for the frozen application commit and Worker version recorded above
- Storage: retained outside Git in product-owner controlled distribution storage

The original release tag remains unchanged. The Phase 7.6 documentation-only closeout does not create a new application release, move the freeze tag or authorise a Worker deployment.

Product owner update on 27 November 2026: the frozen demonstrator remains an unchanged historical engineering milestone while development resumes on separate branches. Expert Review Guide v1.2 is now an internal reference draft and its former distribution designation is superseded. No expert engagement or distribution is authorised.

## Remaining limitations

- The canonical custom domain remains unavailable until the required Cloudflare zone authority is resolved. The accepted private Workers URL remains operational.
- Formal Sonar analysis remains unprovisioned. The existing repository quality gate remains the implemented control.
- Clinical, legal, privacy, safety, accessibility, instrument licensing and commercial release gates remain open.
- The isolated backup restoration exercise and named operational ownership remain outstanding.
