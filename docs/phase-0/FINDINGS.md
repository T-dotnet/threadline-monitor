# Phase 0 findings

Date: 26 November 2026

## Outcome

A local, independent Monitor repository has been established. The two reference repositories were inspected at pinned commits without modification. The target architecture and implementation plan have been refined, and active governance registers now record provenance, decisions, gaps, and approval gates.

No application feature work, remote repository creation, cloud provisioning, production connection, or real patient data use occurred.

## Reference commits

| Repository | Commit inspected | Commit date | Role |
|---|---|---|---|
| `Threadline-Org/snap5` | `079e79c76f46754f20a1031b6401da73daa06a64` | 22 Nov 2026 | Technical patterns and current questionnaire implementation |
| `Threadline-Org/threadline-navigator` | `692f4468edccf83340d978d9978218a675465763` | 31 Oct 2026 | Evidence model, sharing patterns, UI primitives, and design tokens |

## Material findings

1. The current `snap5` repository does not contain an active SNAP-5 instrument definition. It contains an interim SWAN definition, version `phenx-px121502`.
2. The SWAN definition has 18 items, parent and teacher collection, a last-month instruction, ages 5 to 14, seven values from 3 to -3, and domain-mean output. It is explicitly demonstration-only and still requires permission confirmation.
3. `snap5` has useful security and integrity patterns: immutable published instruments, content hashes, version-pinned sessions, scoped token links, idempotent starts, client sequence conflict handling, strict origin checks, append-only submitted responses, RLS, and report generation.
4. `snap5` has no documented external structured exchange endpoint. Its JSON APIs serve its own web flows, summaries, and reports. PDF delivery is available. FHIR and HealthLink are absent.
5. Navigator has a strong internal evidence read model. It preserves raw value, collected state, reporter source, provenance method, dates, document lineage, assessment version, supersession, assistance, and guideline traceability.
6. Navigator freezes the question set used by a collection run and seals released assessment packages. This is directly relevant to Monitor's longitudinal integrity model.
7. Navigator does not expose its canonical assessment package as a supported external JSON contract. Current outward sharing is primarily sealed PDF and a merged evidence PDF.
8. Navigator's `@threadline/ui` is a backend-free React component package with Tailwind 4 tokens and deep imports. It is technically adaptable to Vite, but source reuse requires explicit permission and provenance because the private repository has no repository-level licence file.
9. Navigator includes a provisional HealthLink REF^I12 builder, but its own comments block production use pending sender identity, receiver directory, patient demographic, profile, and sandbox decisions. Monitor must not treat it as validated integration infrastructure.
10. A standalone React, Vite, TypeScript, Tailwind, Cloudflare Worker, and Supabase architecture remains suitable. It should be implemented in Monitor's own repository and environments with no cross-database dependency.

## Recommended Phase 1 entry gate

Proceed only after the owner confirms the decisions in `BLOCKERS_AND_DECISIONS.md`, especially repository provisioning, hosting region, UI reuse permission, and the clinical status of the core instrument. Phase 1 should then deliver one narrow identity and access slice with synthetic fixtures and negative authorisation tests before any broad UI work.

