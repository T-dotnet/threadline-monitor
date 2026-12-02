# EV6 reviewer access arrangements

Status: prepared, not distributed

## Current synthetic evaluation accounts

- Two clinician accounts with distinct caseloads.
- Three family accounts, each scoped to one named synthetic child.
- One application administrator account retained for controlled administration and support.
- Private demonstration gate credentials remain separate from application credentials.

No credential is stored in Git, reports, screenshots or this evidence package. Product-owner access details are retained in the approved local secret store under `C:\Users\olive\.codex\secrets\` with distribution status recorded as not distributed.

## Recommended reviewer issue process

1. Create one individual application account per reviewer. Do not share application passwords.
2. Send the private-gate passphrase and the account activation channel separately.
3. Require acceptance of the current evaluation terms after first sign-in.
4. Assign the minimum role and patient scope needed for that review.
5. Use dedicated synthetic evaluation records for writable tasks. Curated and frozen showcase records remain read-only for testing purposes.
6. Revoke the reviewer account and patient invitations when the review window closes.

## Reset and isolation

The Goal E presentation loader is deterministic and non-destructive. It does not reset arbitrary reviewer writes. For multi-reviewer distribution, allocate separate dedicated evaluation records or schedule reviewers sequentially. Do not use a broad destructive reset against the hosted project. Any reset tool must be limited to records carrying the dedicated evaluation namespace and must preserve immutable approved artifacts and audit history.

## Controls retained

- Private password gate and no-index headers.
- Genuine Supabase authentication and RLS.
- Patient-specific care and guardian relationships.
- Synthetic data only.
- Restricted-recipient external communications, consent and daily limits.
- No credential distribution until the product owner approves the reviewer list and issue channel.

## Verified account mapping

| Account | Synthetic patient scope |
| --- | --- |
| Dr Lin | Anika, ESTUARY, Eli, Kai, Mateo, Noah, Priya, WREN and Zoe |
| Dr Rossi | Ruby |
| Sam | Priya |
| Grace | Noah |
| Meera | Anika |

The mapping was reverified after the teacher acceptance fixture was closed. Credentials remain outside Git and are deliberately absent from this package.
