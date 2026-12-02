# Data residency and processing locations

Status: private synthetic demonstrator. Configuration reverified 28 November 2026.

## Proposed primary region

The independent Monitor Supabase project is provisioned in Sydney `ap-southeast-2` on the MICRO plan. Supabase CLI 2.75 reverified project `qpgapsftokybjthwlmrb` as `threadline-monitor`, region `Oceania (Sydney)`, on 28 November 2026. Postgres, Auth, and the independent Storage service are project-scoped. No service-role key or database password is committed.

Australian database hosting does not establish end-to-end Australian data residency. The complete processing chain must be assessed before real data is permitted.

## Processing inventory

| Component | Proposed location or behaviour | Residency consideration |
|---|---|---|
| Supabase Postgres | Sydney `ap-southeast-2` | Primary records and audit data use the selected region, subject to Supabase service terms, backups, support, and subprocessors |
| Supabase Auth | Independent Sydney project | Identity metadata, email delivery, abuse prevention, and provider flows still require separate location verification |
| Supabase Storage | Independent Sydney project | No application object is stored in Phase 1; bucket policy, backup, and support-location review remain required before use |
| Cloudflare Worker | Global edge by default | Requests may execute outside Australia unless an appropriate regional service and contract are configured |
| Cloudflare static assets | Global edge | Application code is non-clinical, but request metadata and logs still require review |
| GitHub | Global service | Source code only; no patient data, fixtures containing real people, or production secrets |
| User browser | User location | Local cache, downloads, screenshots, and device controls are part of the data boundary |
| Email or messaging | Disabled in Phase 1 | Future providers and recipient systems introduce additional processing locations |
| AI services | Disabled in Phase 1 | No patient data may be sent to an external model without a separately approved assessment |

## Phase 1 controls

- Synthetic data only.
- Observability disabled in Worker configuration.
- No analytics, session replay, external error payloads, email, HealthLink, or AI provider.
- No PII in URLs or application logs.
- No secrets, service-role keys, database passwords, or user passwords committed to Git.
- Environment-specific data-flow and subprocessor review required before hosted real-data use.

## Private demonstration logging

Worker observability, invocation logs and traces are disabled in `wrangler.jsonc`. Responses use `private, no-store`, and the application does not place patient identifiers in URLs. Cloudflare may still process connection metadata, security events and account-level analytics under the Threadline account configuration and service terms. Those controls and any Data Localization Suite entitlements must be confirmed in the Cloudflare dashboard before any proposal to use real data.

Supabase platform, authentication, database and API logs may contain synthetic account identifiers, IP addresses and request metadata. Log retention, support access, backup location and subprocessor handling still require a contractual review before real data. Sydney database placement alone is not an end-to-end Australian residency guarantee.

Supabase's October 2026 residency FAQ states that the primary database, Auth, Storage origin and backups use the selected region, while customer account data, global support access, usage metadata and global CDN behaviour can involve other locations. Cloudflare's regional processing and metadata controls are separate paid Data Localization Suite features and are not enabled or authorised for Monitor. The current Worker therefore remains global-edge processing.

Production decisions must record whether Australian-only edge processing is legally or contractually required, the available entitlement and cost, and any acceptable alternative. No additional paid service was introduced in Phase 7.3.

Primary current references:

- [Supabase available regions](https://supabase.com/docs/guides/platform/regions)
- [Supabase Data Residency and Transfers FAQ](https://supabase.com/legal/privacy-resources/data-residency-and-transfers-faq)
- [Cloudflare Data Localization Suite](https://developers.cloudflare.com/data-localization/)
- [Cloudflare Workers regional processing](https://developers.cloudflare.com/data-localization/how-to/workers/)

## Phase 5.3 communications processing

SMTP2GO is configured through its Australian account and AU API endpoint. The selected Starter plan displays Australian hosting and 30-day activity retention. Email and SMS delivery still crosses provider, DNS, mail, carrier and recipient systems whose processing locations are not controlled solely by the Australian account selection.

Monitor excludes clinical content from ordinary notifications and stores only the minimum event, recipient mask, template version, safe payload, provider reference, attempt and outcome metadata. SMTP2GO credentials exist only as independent Cloudflare Worker secrets. Synthetic and restricted test modes remain the only supported environments, and production delivery is disabled.
