# Reference repository audit

## Audit method

Both private repositories were inspected through read-only GitHub API access at exact commits. No branch, file, issue, pull request, setting, secret, deployment, or database was changed. The source trees were complete in the recursive tree responses.

## SNAP-5 repository

Commit: `079e79c76f46754f20a1031b6401da73daa06a64`

### Confirmed stack

React 19, Vite 8, TypeScript 6, Tailwind 4, Supabase JS 2.119.2, Supabase CLI 3.2.0, Cloudflare Workers and Wrangler 4, and `pdf-lib`. The Worker serves SPA assets and API routes behind a private demo access gate. A Durable Object provides login attempt rate limiting.

### Reusable technical patterns

- Immutable instrument parent and child records after publication.
- SHA-256 verified instrument seed and transactional read-back comparison.
- Stable instrument key and version pinned to every rating session and response.
- Parent, teacher, and clinician paths with separate scoped access mechanics.
- Hashed or HMAC-derived link lookup values, expiry, revocation, and one-time use.
- Idempotency keys for session start and monotonic client sequence numbers for answer saves.
- Strict same-origin checks for writes and safe redirect handling.
- Server-only Supabase service access with RLS and narrow grants.
- Immutable submitted response sets and append-only report evidence.
- Synthetic private demo gate, no indexing, private cache headers, and security tests.

These are patterns to reimplement independently. Source copying remains permission-gated.

### Current instrument definition

The active seed is `swan.interim.json`, not SNAP-5.

| Field | Current value |
|---|---|
| Instrument | SWAN Rating Scale |
| Internal version | `phenx-px121502` |
| Status | `interim` |
| Respondents | Parent and teacher |
| Age options | 5 to 14 |
| Recall instruction | Past month |
| Items | 18, split into inattention and hyperactivity-impulsivity |
| Response values | Seven ordered values from 3 to -3 |
| Derived result | Domain mean to two decimals |
| Missingness | Submission requires every configured item |
| Rights | Demonstration use only in source notes; final permission pending |

The schema permits the instrument family key `snap5`, but no SNAP-5 seed or approved definition is present at the inspected commit. Monitor must not call SWAN, SNAP-IV, and SNAP-5 equivalent.

### Integration capability

The Worker provides internal web APIs for active instrument lookup, session start and resume, answer saves, submit, summary, PDF, teacher links, family links, clinician access, and clinician report retrieval. These are application-specific routes, not a supported external exchange contract.

There is no structured export endpoint, webhook contract, FHIR adapter, HealthLink adapter, or documented third-party API. A future Monitor adapter therefore needs an explicit SNAP-5 export contract or a synthetic fixture. Direct database access is not acceptable.

## Navigator repository

Commit: `692f4468edccf83340d978d9978218a675465763`

### Confirmed stack

Next.js 16.4, React 19.2, TypeScript 6 and 7 aliases, Tailwind 4, Supabase, pnpm workspaces, Turborepo, Vitest, Playwright, Storybook, and a private `@threadline/ui` package.

### Evidence structures

Navigator's internal `EvidenceModel` is the best available evidence pattern. Its item shape distinguishes:

- raw value from human display value;
- answered, nil, and not collected;
- source reporter from ingestion provenance;
- observed or recorded date from assembly date;
- manual entry, questionnaire import, teacher submission, observation, seed, and document extraction;
- original document, storage reference, type, note, and locator;
- draft, final, and superseded evidence;
- assessment version, guideline reference, component, and output routing;
- actual reporter, data-entry actor, and assistance.

A collection run stores an immutable question-set snapshot. Released assessments are versioned, hashed, signed, and rendered from a sealed package. This prevents later content configuration from silently changing historical output.

The assessment package is an internal TypeScript composition, not an external transport schema. External routes provide token-authorised web views, concise PDFs, and complete merged PDFs. No supported JSON evidence-package export route was found.

### Shared UI library

`packages/ui` is a pure React presentation package with no Next.js, Supabase, or Stripe dependency. It uses deep imports and publishes TypeScript source directly. Its token source is `packages/ui/src/theme.css` and it targets Tailwind 4.

High-value candidates for approved reuse are tokens, Button, Card, Input, Label, Select, Textarea, Tabs, StatusBadge, Modal, Progress, Page, Section, QuestionOption, and accessibility test patterns. Product-specific Navigator compositions should not be copied into Monitor.

`threadline-design-system/` is reference material, not the production package. The source documentation warns that historical component guides are not current authority. Monitor should use the production `packages/ui/src` package as the technical reference, subject to rights approval.

### HealthLink status

Navigator contains a pure HL7 builder for a provisional REF^I12 envelope around a sealed PDF. The code explicitly blocks production use until sender identity, recipient directory, required patient demographics, message profile, OBX encoding, and sandbox behaviour are confirmed. It is evidence of design exploration, not a verified integration.

