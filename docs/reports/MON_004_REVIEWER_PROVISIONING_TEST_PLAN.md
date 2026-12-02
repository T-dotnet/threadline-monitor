# MON-004 reviewer provisioning test plan

## Boundary

Run only after isolated deployment approval. Use two dedicated synthetic reviewers, each with a clinician account and a paired family account. Do not invite external reviewers.

## Preconditions

- Target project is the isolated Sydney synthetic project.
- `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY` and `MONITOR_REVIEWER_CREDENTIAL_PATH` are supplied through the approved secure process.
- The credential file is outside Git and accessible only to the product owner and authorised operator.
- Shared reference records are synthetic and protected as read-only.
- No password is printed in terminal output or evidence.

## Tests

| ID | Test | Expected result |
|---|---|---|
| RP01 | Provision reviewer A clinician account | Approved synthetic clinician profile created; no professional-verification claim; audit present |
| RP02 | Provision reviewer A family account | Separate family profile created and securely recorded; no invitation sent |
| RP03 | Provision reviewer A workspace | Unique practice and writable Anika copy created |
| RP04 | Bind reviewer A family account | Active guardian relationship exists only to reviewer A writable Anika |
| RP05 | Provision reviewer B pair | Different practice, patient and account identifiers created |
| RP06 | Reviewer A clinician reads own Anika | Permitted |
| RP07 | Reviewer A clinician writes own Anika | Permitted and audited |
| RP08 | Reviewer A family reads own Anika | Permitted |
| RP09 | Reviewer A family writes a permitted family record | Permitted and attributed to the family account |
| RP10 | Reviewer A clinician writes a shared reference patient | Denied by the curated-record guard |
| RP11 | Reviewer A family reads a shared reference patient | Denied |
| RP12 | Reviewer A clinician reads reviewer B Anika | Denied |
| RP13 | Reviewer A family reads reviewer B Anika | Denied |
| RP14 | Practice membership alone is tested | It does not grant access to any patient |
| RP15 | Re-run provision for reviewer A | Idempotent; no duplicate active workspace or family relationship |
| RP16 | Reset reviewer A workspace | Prior relationships revoked; new practice copy active; old records retained for audit |
| RP17 | Reviewer A clinician opens old Anika after reset | Denied |
| RP18 | Reviewer A family opens old Anika after reset | Denied |
| RP19 | Reviewer A pair opens replacement Anika | Permitted for both accounts |
| RP20 | Reviewer B access after reviewer A reset | Unchanged |
| RP21 | Audit review | Approval, workspace provisioning, family binding and reset events are complete and synthetic-only |
| RP22 | Credential file review | Contains both paired accounts, excludes service keys and has restricted local permissions |
| RP23 | Distribution control | `distributionStatus` remains not distributed and no external communication exists |
| RP24 | Safe reset repeat | Second reset produces another isolated copy without deleting earlier records |

## Evidence

For each test record only masked account identifiers, patient identifiers, practice identifiers, result, timestamp, audit event identifier and evidence path. Never record passwords, tokens, service keys or secure questionnaire links.

## Stop conditions

Stop immediately for any cross-reviewer access, shared-record write, family access to shared references, password disclosure, missing audit event, automatic invitation, primary-project identifier or non-synthetic record.
