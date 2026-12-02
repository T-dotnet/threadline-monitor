# MON-004 Ken independent QA assignment

## Purpose

Independently assess the isolated MON-004 candidate. This is product acceptance and defect finding, not feature development. MON-004 is not accepted until this QA, independent UX evaluation and product-owner acceptance are complete.

## Environment

- Application: `https://threadline-monitor-integration.oliver-136.workers.dev`
- Worker: `threadline-monitor-integration`
- Database: isolated Sydney synthetic project `qsocjtbeeoosufpxgqfk`
- Feature flag: MON-004 Thread Chapters enabled
- Communications: synthetic only
- Data: dedicated synthetic QA fixtures only

Use the private demonstration gate and the account credentials supplied through the approved secure channel. Passwords must not be copied into reports, screenshots, tickets or GitHub.

## Accounts and expected fixtures

| Account identifier | Role | Expected data |
|---|---|---|
| `qa.mon004.zero@threadline.com.au` | Approved clinician | Zero accessible patients |
| `qa.mon004.one@threadline.com.au` | Approved clinician | One writable patient, QA One Client |
| `qa.mon004.fifty@threadline.com.au` | Approved clinician | Exactly fifty patients, QA Fifty 01 to QA Fifty 50 |
| `qa.mon004.dynamic@threadline.com.au` | Approved clinician | QA Review Seven, QA Review Eight and QA Review Unknown |
| `qa.mon004.pending@threadline.com.au` | Pending clinician | Approval-pending view and no patient features |
| `qa.mon004.admin@threadline.com.au` | Administrator | Governed administrator sections and no implicit patient access |
| reviewer A and paired family account | Reviewer clinician and family | One isolated writable Anika practice copy and shared read-only references |
| reviewer B and paired family account | Reviewer clinician and family | A different isolated writable Anika practice copy and shared read-only references |

## Required independent tests

1. Confirm the private gate blocks unauthorised entry and the synthetic-data notice remains visible.
2. Confirm zero, one and fifty-client results exactly match the table above.
3. Confirm the pending clinician cannot open patient functionality.
4. Confirm the administrator can use administration functions but receives no patient access merely through the role.
5. On QA One Client, record a dedicated observation, interrupt connectivity during save, confirm the failure is explicit and the value is retained, then retry and confirm one persisted record.
6. Confirm the seven-section and eight-section reviews render the configured number of sections.
7. Confirm QA Review Unknown renders the controlled additional section and does not crash or omit the configuration.
8. Rerun reviewer provisioning for an existing reviewer, then repeat two calls concurrently. Confirm one account, one active workspace, one practice, one writable patient, one relationship set and retained existing records.
9. Confirm reviewer A cannot read or change reviewer B's writable practice copy, and the reverse.
10. Confirm both paired family accounts can access only their own writable Anika copy.
11. Confirm shared curated reference patients remain read-only for reviewers.
12. Confirm reset revokes access without deleting the reviewer account, practice, writable patient, audit history or previously entered records.
13. Exercise clinician and family keyboard navigation, 320 px reflow and 200 percent zoom. Record observed defects without treating automated checks as screen-reader evidence.
14. If genuine assistive technology and an experienced tester are available, test with the named technology and version. Otherwise mark screen-reader testing Not tested.

## Expected outcomes

- No account, practice, patient or relationship duplication on a provisioning rerun.
- No loss or replacement of existing reviewer records.
- No cross-reviewer patient access.
- No real communication or external invitation.
- No writes to curated presentation patients.
- No clinical interpretation, scoring or governed notice changes.
- Clear failure and recovery feedback for interrupted saves.
- The feature flag can restore the pre-MON-004 clinician and family interfaces without dropping additive database records.

## Protected functionality

Do not change or weaken validated instrument wording, scoring, physical monitoring rules, clinical notices, approved report artifacts, sharing rules, RLS, audit history, synthetic-data restrictions, private access controls, Navigator integration configuration or the primary Monitor deployment.

Do not use Priya, shared curated reference records or other presentation patients for write tests. Do not send real email or SMS. Do not invite an external reviewer.

## Evidence format

For every test, record Passed, Partial, Failed or Not tested. Include account identifier, fixture, timestamp, browser or assistive technology version, steps, expected result, actual result and a screenshot or log reference. Human usability and screen-reader evidence must identify the actual participant or tester role and technology. Do not record passwords or tokens.

## Stop conditions

Stop the affected test immediately for a privacy, clinical-safety, permission, environment-isolation or data-integrity concern. Preserve the evidence and report the defect. Continue independent unaffected tests where safe.
