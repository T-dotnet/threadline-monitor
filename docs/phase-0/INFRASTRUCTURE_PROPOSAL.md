# Independent infrastructure proposal

Status: Proposed for owner review. Nothing in this file has been provisioned.

## Repository

- Private GitHub repository: `Threadline-Org/threadline-monitor`.
- Default branch protected after initial push.
- Pull request review and passing checks required.
- No submodule, package dependency, shared secret, or deployment dependency on SNAP-5 or Navigator.
- Approved reference code is ported into Monitor with path-level provenance, not linked live to another product repository.

## Application shape

Use one small repository and one package until scale proves a workspace is necessary:

```text
src/                 React application and independently maintained UI
worker/              Cloudflare Worker routes and server services
contracts/           Versioned runtime schemas and transport types
supabase/            Migrations, RLS policies, seeds, and SQL tests
test/                Unit and contract tests
e2e/                 Browser and accessibility tests
docs/                Product, architecture, governance, and evidence
infra/               Environment templates with no account identifiers
```

## Environments

| Environment | Data | Access | Delivery |
|---|---|---|---|
| Local | Deterministic synthetic fixtures | Developer machine | Simulated outbox |
| Test | Automated synthetic fixtures | CI only | Simulated outbox |
| Demo | Labelled synthetic fixtures | Private allowlist | Simulated outbox |
| Production | Not authorised | Not provisioned | Disabled |

Use a separate Supabase project, Cloudflare Worker, storage namespace, secrets set, and domain for every hosted environment. Do not copy reference project IDs, account IDs, credentials, or databases.

## Proposed services

- Cloudflare Worker for same-origin API, access enforcement, rate limiting, and SPA delivery.
- Supabase Postgres, Auth, and Storage in an approved Australian region if available and contractually suitable.
- CI on GitHub Actions with pinned actions and locked package versions.
- No external AI provider in the first vertical slice. Deterministic factual summaries first.
- Simulated notification and clinical-message outboxes by default.

## Security baseline

- Server-authorised service methods plus RLS defence in depth.
- Patient-scoped foreign keys and explicit grants.
- Hash all invitation and download tokens at rest.
- Purpose, patient, respondent, expiry, use count, and revocation on each scoped grant.
- No PII in URLs, logs, analytics, error monitoring, or external AI requests.
- Append-only audit events for view, change, import, approval, sharing, and revocation.
- Dependency, secret, SQL privilege, cross-tenant, and backup-restore checks before any release.

## Provisioning gates

Remote repository creation, paid plans, DNS, email providers, hosted Supabase, hosted Cloudflare, analytics, error monitoring, and production access all require explicit owner approval.

