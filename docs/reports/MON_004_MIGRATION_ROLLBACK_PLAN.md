# MON-004 migration rollback plan

## Principle

The three MON-004 migrations are additive. Operational rollback means containment and correction, not destructive removal of recorded history.

## Migration 00100: measurement plan confirmation

Capability: `public.confirm_measurement_plan(uuid,text,jsonb,date,text)`.

Operational rollback:

1. Set `VITE_THREAD_CHAPTERS=false` in the isolated application build.
2. Revoke execute from `authenticated` through a new forward migration.
3. Preserve all plans, versions, items and `measurement_plan_confirmed` audit events already created.
4. Do not delete a confirmed plan to simulate reversal. Use the existing governed plan lifecycle if a plan requires clinical correction.
5. Restore execution only through a reviewed forward migration after the defect is corrected.

Disposable rehearsal only: the function may be dropped after privilege revocation because the rehearsal database contains no retained record of care.

## Migration 00200: message read receipts

Capabilities: `public.care_message_read_receipts` and `public.mark_care_communication_read(uuid)`.

Operational rollback:

1. Disable the R2.2 family and clinician surfaces through the feature flag.
2. Revoke execute on `mark_care_communication_read` from `authenticated` through a forward migration.
3. Retain the receipt rows and `care_communication_read_state_advanced` audit records.
4. Keep direct table writes revoked. Retaining authenticated select is acceptable only while existing patient-scoped RLS remains verified.
5. Correct forward. Do not reinterpret a receipt as acknowledgement, completed action or clinical review.

Disposable rehearsal only: the function and table may be dropped after testing confirms the pre-existing communication tables remain intact.

## Migration 00300: goal lifecycle

Capabilities: `public.personalised_goal_status_events` and `public.transition_personalised_goal_status(uuid,text,text)`.

Operational rollback:

1. Revoke execute on the transition function through a forward migration.
2. Preserve every status event, its immutable trigger, its patient and goal references, and every `personalised_goal_status_changed` audit record.
3. Do not drop the event table, remove the immutable trigger, update prior events, delete prior events or back-write the derived state into `personalised_goals.status`.
4. The current status remains the latest event by sequence, falling back to the original goal status only where no event exists.
5. If the R2.2 interface is disabled during containment, record that the legacy interface may display the original base status. Use an authorised read-only query over the latest event for operational reconciliation. Do not alter history to make the legacy interface agree.
6. Correct forward and re-enable transitions only after privilege, concurrency and audit tests pass.

Disposable rehearsal only: the function and table may be dropped after the rehearsal verifies that `personalised_goals` and `goal_progress` are preserved. This destructive rehearsal is not an operational production procedure.

## Safe execution order

1. Freeze isolated writes and capture the incident timestamp.
2. Set the feature flag false and deploy only the previously verified flag-off build.
3. Confirm the application is still private and synthetic-only.
4. Apply a forward containment migration that revokes the affected RPCs. Do not edit an already-applied migration file.
5. Verify the counts and checksums of plans, receipts, goal events and audit events before and after containment.
6. Run read-only role and RLS checks.
7. Develop and verify a forward correction on a restored disposable copy.
8. Apply the correction to the isolated environment.
9. Restore execute privileges only where the correction requires them.
10. Rerun the 81-row plan and explicitly approve feature re-enablement.

## Backup and restoration

Before migration, retain an encrypted logical database export, storage manifest, migration list, configuration manifest without secret values, and artifact checksums. Verify restoration into a disposable database. If full environment restoration is required, restore to a separate isolated project and validate it before changing traffic. Do not overwrite the only affected environment in place.

## Existing rehearsal evidence

`scripts/test-mon004-rollback.mjs` is a destructive disposable-database rehearsal. It passed three assertions showing that MON-004 functions and tables can be removed while the original goals and progress schema remains. It does not authorise destructive rollback after hosted writes and does not prove preservation of hosted status events because the rehearsal intentionally drops that disposable table.
