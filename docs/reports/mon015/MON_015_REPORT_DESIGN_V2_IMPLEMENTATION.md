# MON-015 approved report design v2.0 implementation

Status: implemented and verified in the isolated synthetic environment. Product-owner acceptance and final freeze remain pending.

- Application: `https://threadline-monitor-integration.oliver-136.workers.dev`
- Deployed source: `7ae8fdc34c71592a5c0f610883be9f41d28f39fd`
- Worker version: `d3b341b7-fb60-45f1-bae5-0d9f03983ffb`
- Database: isolated Sydney project `qsocjtbeeoosufpxgqfk`
- Communications: synthetic-only
- Incremental cost: none

## Delivered

The five approved report types now use distinct content-selection and rendering paths:

1. Clinical Review Report for the full clinician record.
2. Family Review Summary with plain-language, family-authorised content only.
3. GP Progress Letter with practice letterhead, addressee, concise treatment, monitoring, physical-health and plan sections.
4. Transfer of Care Summary, with Discharge Summary selected when the recorded transfer purpose is discharge.
5. School Progress Summary with purpose-specific family authority and an educational-audience allowlist.

All reports retain the existing draft, edit, clinician approval, versioning, amendment, immutable artifact, checksum, provenance and audit workflow. Optional fields are omitted when absent. Required purpose-specific fields prevent approval when incomplete. Orange placeholder content cannot enter the production renderer.

## Privacy and authorisation

The school report has both application and database enforcement:

- a current purpose-specific family authority is required for the nominated school;
- the report fails closed if that authority is absent, expired, revoked or mismatched;
- medication, tolerability, physical health, sleep, family information, clinical details, child responses and full questionnaire responses are excluded by the content selector;
- only teacher-attributed school learning and school behaviour series are eligible;
- social functioning is excluded by default and requires explicit authority;
- goals and strengths require an explicit school-sharing flag;
- clinician approval remains mandatory before release.

## Visual implementation

- Funnel Sans is embedded for report body and utility text.
- Fraunces remains the display heading typeface.
- The official Threadline logo, approved emerald colour, audience labels, A4 pagination, running headers, footers and discreet evaluation notice are retained.
- Final page counts are six clinical, one family, one GP, two transfer and one school page. The clinical report exceeds the five-page reference target because it retains the complete governed synthetic treatment, tolerability, sleep and physical-health record without truncation.

## Application-produced reference artifacts

| Report | Synthetic record | Pages | SHA-256 |
|---|---:|---:|---|
| Clinical Review Report | Noah | 6 | `543cae444004a69a1a984e24c351ea87f1916525d08a9d4d83abfefafb09abf1` |
| Family Review Summary | Priya | 1 | `1d77d76c4b9a720ed86c2d7e6d7486d086bd64963575474f11d378391d5851fa` |
| GP Progress Letter | Noah | 1 | `9095f74f8362c7d4ff63d53b610e0f1b8b2363a6b6dd6d6595d38efecfde2274` |
| Transfer of Care Summary | Kai | 2 | `9a4990f06e31d13e43e8c927695c86b83bad7e527be3bc9c05698dd2f80db518` |
| School Progress Summary | Zoe | 1 | `96961b05fd707d106f355d8aaece8705df7ea7f49f463c7f1b1f209af71a75f2` |

The retrieval verification confirmed that every local file is byte-identical to its persisted approved artifact.

## Verification

- 49 test files and 285 automated tests passed.
- 12 targeted report tests passed across rendering, conditional content, required fields, consent, prohibited school content and governance SQL.
- TypeScript passed.
- Production build passed.
- Security check passed for 106 source files, tracked-secret patterns and the existing Goal D table controls.
- Phase 0 validation passed.
- The isolated Supabase project reports all repository migrations up to date.
- All 11 generated PDF pages were rendered to PNG and visually inspected.
- Existing approved artifacts remain immutable. The v2.0 examples are new approved records.

The formal cumulative pgTAP suite was not rerun because the approved pgTAP 1.3.3 source path was unavailable to the current execution environment. No substitute dependency was introduced. Migration-specific static tests, the remote migration consistency check, live positive approval and exact artifact retrieval were completed.

## Design deviations

1. The production implementation keeps the existing in-browser `pdf-lib` architecture. This preserves deterministic client-side rendering and the established approval and immutable artifact workflow without adding infrastructure or cost.
2. The clinical report is six pages instead of the five-page reference target because clinically relevant synthetic history is not truncated.
3. Kai is used for the transfer reference rather than the mockup's Ruby because Kai is the current persistent transfer reference case in the isolated Monitor dataset.
4. Zoe has no eligible authorised longitudinal school-functioning series in the approved snapshot. The report states that fact instead of fabricating a trajectory.
5. The GP letter uses Funnel Sans for body text rather than Frank Ruhl Libre. This follows the product owner's explicit Funnel Sans approval and keeps one embedded report body family across the application.

## Outstanding clinical review

The report system does not invent interpretation. The following synthetic example text should still be reviewed before any wider evaluation release:

- GP summary and follow-up plan wording;
- transfer reason, care summary and receiving-clinician handover wording;
- school supports, clinician note and requests to school;
- medication examples already listed in the MON-015 clinical example review sheet.

No report is represented as clinically approved for real-patient care. The environment remains private, synthetic-only and unavailable for commercial release.

