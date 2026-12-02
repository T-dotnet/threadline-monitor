# Goal D3 S-00 repository inspection

Date: 27 November 2026

## Verified repository heads

| Product | Repository head inspected | Branch used | Change boundary |
|---|---|---|---|
| Monitor | `d426b666e23abd9ce53978750cf3d150ca5d7e67` | `goal-d3-the-thread` | Authorised implementation |
| SNAP-5 | `079e79c76f46754f20a1031b6401da73daa06a64` | `goal-d3-the-thread` | Authorised implementation after S-00 |
| Navigator | `692f4468edccf83340d978d9978218a675465763` | Read-only detached inspection | No changes before Jesse's review |

The historical Monitor demonstrator freeze remains `48a69a62ebebb052967ec58f8bfffa90e8f7208d`. No frozen deployment or curated record was modified.

## SNAP-5 findings

### Architecture and deployment

SNAP-5 is a React 19, TypeScript and Vite application with a Cloudflare Worker and an independent Supabase project. The Worker runs before static assets. Its private preview gate, rate limiter, no-index controls and disabled public Worker URLs are retained. The repository contains parent questionnaire, teacher contribution, clinician referral, report generation and transactional email paths.

The inspected configuration names the Worker `snap5-preview`. No production deployment was changed during inspection or local implementation.

### Authentication and authority

- Families use a 256-bit parent session token held in a secure, HTTP-only, same-site cookie. The database stores a domain-separated HMAC digest, not the raw token.
- Teacher and parent-return links are separately purpose-scoped.
- Clinicians use Supabase Auth proof verification with an allowlist and an owned clinician record.
- A completed parent session supplies the current family authority boundary for a synthetic screening record.
- Existing clinician access does not establish family authority for cross-product sharing.

### Subject identity

`rating_sessions` is the current child-scoped screening record. It contains a first name and age, not a stable cross-product patient identifier. Goal D3 therefore introduces a random source-scoped `source_subject_ref`. The source primary key, name and age are never used as that reference. Receiver selection remains explicit.

### Instrument definition and scoring

The active private demonstration configuration is interim SWAN, version `phenx-px121502`, loaded from the governed Supabase instrument tables. It has 18 items, two domains, seven response values and domain-mean scoring. The repository visibly labels it as temporary SWAN content and not SNAP-5.

No authoritative SNAP-5 definition was found. Goal D3 preserves the instrument key `swan`, its definition hash, its version and the original numeric responses. It does not substitute SWAN for SNAP-5 or export item wording.

### Completion and release semantics

- A rater response begins as `in_progress`.
- A response becomes eligible only when it is atomically submitted with every required response present.
- Submitted responses are immutable.
- `rating_sessions.parent_completed_at` and `teacher_completed_at` record completion after the applicable submitted response exists.
- Reports are generated only from completed records and the pinned instrument version.
- Drafts and incomplete responses are not released.

For Goal D3, each submitted parent or teacher response becomes one independently attributed source item. The source outbox trigger runs on the submitted transition. Existing completed responses are enqueued when a connection is established.

### Existing integration capability

At the inspected head, SNAP-5 had no Measurement Exchange producer, Evidence Package producer, persistent product connection, signed partner feed or outbox. Existing clinician sharing is application-specific and not a cross-product integration interface.

### Available infrastructure

- Cloudflare Worker for authenticated partner routes.
- Independent Supabase database for invitations, grants, durable outbox, nonces, activity and export permissions.
- Existing private demonstration gate.
- Existing synthetic instrument and report fixtures.
- No additional queue, database project or paid service is required for the proposed pull model.

## SNAP-5 implementation locations

| Requirement | Implementation location |
|---|---|
| S-01 producers | `private.thread_item_snapshot` in migration `20261127000100_goal_d3_thread_source.sql` |
| S-02 invitations, connections and grants | Same migration; family API in `worker/thread-api.ts` |
| S-03 outbox and partner routes | Same migration; `worker/thread-api.ts`; `worker/index.ts` |
| S-04 export permission register | `thread_export_permissions` in the migration |
| S-05 Connected Products | `src/components/ConnectedProducts.tsx` and `src/routes/ParentSummary.tsx` |
| S-06 three-product harness participation | Versioned partner routes and focused contract tests; actual three-product acceptance remains pending |
| S-07 onward authorisation | Navigator grant fields in `create_thread_invitation`; clinician-created family-approval flow remains pending |
| S-08 status, manifest and Thread copy | Partner status and manifest RPCs, family UI and activity history |

## Navigator findings

Navigator is a Next.js 16 and React 19 application with Supabase, protected server actions, a shared UI package, released evidence structures, sealed report architecture and paid-access boundaries. The inspected head has no Goal D3 connection schema, SNAP-5 prior-screening receiver, Evidence Package 1.1 producer or partner routes.

The proposed J-01 through J-08 work touches protected schema, clinical-safety renderers, authentication, sealed-export integrity, gates, build configuration and content mirroring. Repository instructions require Jesse's review. No Navigator file was modified.

## Material deviations from the handover assumptions

1. SNAP-5 uses parent session tokens rather than family accounts. Connection approval is therefore bound to a current completed parent session and its secure cookie.
2. The available instrument is interim SWAN. Producers emit `swan`, never `snap-5`.
3. SNAP-5 does not persist report bytes. Original-report export remains denied in the source permission record, while the receiver document architecture is implemented for future authorised synthetic documents.
4. Navigator implementation cannot proceed before Jesse's review, so genuine three-product acceptance is not yet possible.
5. No local PostgreSQL or Docker runtime is installed on the host. Migration execution must occur in an isolated approved database or a backed-up synthetic hosted environment before deployment.

## S-00 conclusion

S-00 is complete. Actual repository architecture, authority, release semantics and implementation locations were established before changing SNAP-5. The current branches preserve separate histories and independent infrastructure.
