# Expert reviewer provisioning runbook

## Boundary

This process is for the private, synthetic expert evaluation environment only. Administrative approval permits demonstrator access. It does not verify professional registration or approve clinical use. Do not run it until the product owner approves the reviewer list.

Each approved reviewer receives:

- one individual clinician account;
- one paired family account for the same isolated writable patient;
- one individual practice membership;
- one writable synthetic patient named `Anika - practice copy`;
- read-only access to the shared curated presentation patients;
- no access to another reviewer's writable patient.

The paired family account uses a generated evaluation alias and separate password. It has access only to that reviewer's writable Anika copy. It is not granted access to the shared curated reference patients.

The database blocks writes to curated reference patients through both the standard patient writer guard and table-level mutation triggers. Practice membership does not grant patient access.

## Secure configuration

Set `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` from the existing secure credential store. Set `MONITOR_REVIEWER_CREDENTIAL_PATH` to a local file outside Git. Never place a service key or reviewer password in a command, terminal transcript, report or repository file.

## Provision

Run:

```text
node scripts/manage-expert-reviewers.mjs provision reviewer@example.com "Reviewer name"
```

The command creates the account only when absent, stores a generated password in the approved local credential file, records demonstrator approval, provisions the isolated practice and patient, and reports identifiers without printing a password. Repeating the command reconciles and returns the same active workspace. It does not duplicate the account, practice, patient, membership, care relationship or family relationship. Existing reviewer records remain unchanged. Concurrent repetitions are serialised for that reviewer.

## Reset

Run:

```text
node scripts/manage-expert-reviewers.mjs reset reviewer@example.com "Reason for reset"
```

Reset revokes the old practice and patient relationships, retains the old immutable synthetic records for audit, makes them inaccessible to the reviewer, and provisions a clean workspace. It does not rotate the account password.

## Verification

Before distributing access, verify all of the following with the reviewer's own session:

1. Curated patients are visible.
2. A write to a curated patient returns `curated expert evaluation records are read-only`.
3. The reviewer can add a permitted synthetic record to their own Anika copy.
4. A different reviewer cannot select the first reviewer's writable patient.
5. Reset removes access to the prior writable patient and supplies a new patient identifier.
6. Audit records exist for account approval, provisioning and reset.
7. The paired family account can open its own Anika copy and cannot open shared reference records or another reviewer's copy.
8. Repeating provisioning returns the same workspace, practice and patient identifiers and retains existing reviewer records.
9. Two concurrent provisioning calls both return successfully and resolve to one active workspace.

No external reviewer invitation is sent by this process. Account distribution remains a separate product-owner-controlled step.
