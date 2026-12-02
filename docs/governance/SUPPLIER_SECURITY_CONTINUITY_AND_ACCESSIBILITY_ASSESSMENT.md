# Supplier, security, continuity and accessibility assessment

Date: 26 November 2026

Status: independent assessment of the private synthetic demonstrator. No certification or conformance claim is made.

## Supplier risk register

| Supplier or dependency | Purpose and data | Current control | Open production gate |
|---|---|---|---|
| Supabase | Sydney Postgres, Auth, Storage metadata, backups and service logs | Independent project, RLS, narrow RPCs, secrets excluded from Git | DPA and subprocessor review, support access, retention, backup scope, SLA, exit and restore evidence |
| Cloudflare | Worker, TLS, private gate, DNS and request metadata | Independent Worker, private gate, no-store, noindex, observability disabled | Zone authority, regional-processing decision, account access review, DPA, log and security-event handling |
| SMTP2GO | Restricted email and SMS adapter and routing metadata | Independent narrow credential, safe payload, allowlist, quotas, production disabled | Contract, subprocessor and retention review, sender registration, verified recipients and authorised tests |
| GitHub | Source, CI and release history | No patient data or production secret, dependency and secret checks | Organisation access review, branch protection, MFA, recovery and audit retention |
| Cloudflare and Supabase transitive infrastructure | Hosting, edge, CDN, support and backups | Documented limitation and synthetic-only restriction | Full subprocessor map and cross-border assessment |
| Browser and downloaded files | Local session, reports and exports | HTTPS, no-store, no patient identity in browser title | Supported-device baseline, download guidance, session policy and endpoint security expectations |
| Instrument and evidence licensors | Definitions, scoring, norms and citations | Metadata-only entries and separate release statuses | Rights, versions, attribution, commercial use, clinical approval and termination response |
| Future integration partners | SNAP-5, Navigator, HealthLink and other messaging | Versioned synthetic contracts and standalone operation | Agreement, supported interface, security, UAT, compliance and live approval |

No supplier is approved here for real patient data. The product owner must appoint a supplier-risk owner and approve minimum contract and assurance evidence.

## Security and access assessment

Demonstrated controls include relationship-based RLS, practice-neutral access, least-privilege administrator behaviour, append-only audit foundations, PKCE authentication, account lifecycle states, a separate outer gate, defensive headers, private caching, no indexing, code-controlled templates, idempotency and production delivery disablement.

Production gaps include:

- formal threat model and independent penetration test;
- MFA and privileged-access policy;
- periodic access recertification and supplier account inventory;
- incident, vulnerability and patch service levels;
- central alerting with safe metadata and named responders;
- tested secret rotation and break-glass process;
- secure software bill-of-materials and release attestation decision;
- security review of report downloads and local devices;
- account recovery abuse and separated-family threat scenarios;
- formal production logging and retention design.

The ACSC Essential Eight is a useful organisational baseline but does not map directly to every control in a managed cloud web application. A production security programme should select a risk-appropriate framework and document applicability rather than claim an unperformed maturity level.

## Data residency

The Supabase primary database, Auth and Storage origin are in Sydney `ap-southeast-2`. Supabase states that the selected region locates core data and backups, while account data, support, usage metadata and CDN processing may occur elsewhere. Cloudflare Workers run globally by default. Its Data Localization Suite can constrain some processing and metadata, but is an Enterprise paid add-on and is not authorised or enabled here.

Therefore, Australian database hosting does not establish Australian end-to-end residency. The current safe position is synthetic data only. No new paid residency feature is proposed without owner approval.

## Backup, recovery and continuity

Supabase documents daily backups for paid projects, but database backups do not restore deleted Storage objects and daily recovery may lose up to one day without separately priced point-in-time recovery. Monitor has not performed an isolated restoration exercise and has no approved recovery point or recovery time objective.

Before production:

1. approve RPO and RTO based on clinical and operational consequences;
2. confirm project plan, backup retention and Storage backup approach;
3. export or restore into an isolated non-production project without altering the demonstrator;
4. verify schema, checksums, RLS, Auth dependencies, audit continuity and representative records;
5. test service and communication suppression during recovery;
6. document rollback, data reconciliation and owner sign-off;
7. conduct a continuity and privacy incident tabletop with named owners.

No restore was performed in Phase 7.3 because no isolated paid project or destructive production operation was authorised.

## Accessibility and digital inclusion

The design uses semantic controls, visible labels, restrained navigation, responsive layouts, textual status, accessible report alternatives and keyboard-compatible native elements. Automated component tests and responsive journeys provide useful evidence, but they do not prove WCAG conformance.

The production target should be WCAG 2.2 Level AA, subject to independent review. Required evidence includes keyboard-only completion, focus order and visibility, screen-reader testing, error identification, name-role-value, 200 and 400 percent zoom, reflow, contrast, non-colour cues, touch target size, authentication accessibility, mobile forms, cognitive load, plain language and representative users. PDFs require a separate PDF/UA decision and verification.

Digital exclusion also requires assisted-completion rules, proxy attribution, low-bandwidth behaviour, printable alternatives, language and literacy planning and a support route. These are not resolved by responsive CSS.

## Primary sources

- [Supabase available regions](https://supabase.com/docs/guides/platform/regions), updated 22 November 2026.
- [Supabase Data Residency and Transfers FAQ](https://supabase.com/legal/privacy-resources/data-residency-and-transfers-faq), 6 October 2026.
- [Supabase database backups](https://supabase.com/docs/guides/platform/backups), updated 12 November 2026.
- [Cloudflare Data Localization Suite](https://developers.cloudflare.com/data-localization/), updated 5 May 2026.
- [Cloudflare regional Workers processing](https://developers.cloudflare.com/data-localization/how-to/workers/), updated 23 July 2026.
- [ACSC Essential Eight maturity model](https://www.cyber.gov.au/publication/essential-eight-maturity-model).
- [W3C Web Content Accessibility Guidelines 2.2](https://www.w3.org/TR/WCAG22/), Recommendation 12 December 2024.
