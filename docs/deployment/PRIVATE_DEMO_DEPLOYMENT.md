# Private demonstrator deployment

Canonical origin: `https://monitor.threadline.com.au`

## Provisioned independent resources

- Cloudflare Worker name: `threadline-monitor-private`
- Cloudflare Pages gateway: `threadline-monitor-gateway`
- Custom domain: `monitor.threadline.com.au`
- Durable Object namespace: Monitor-only rate limiter
- Supabase project: `threadline-monitor`, Sydney `ap-southeast-2`, MICRO plan
- Database, Auth, Storage, secrets, publishable key and service credentials: Monitor-only
- Worker secrets: `DEMO_PASSWORD` and `DEMO_SESSION_SECRET`
- Worker configuration variables: `DEMO_ACCESS_ENABLED=true`, `DEMO_ACCESS_VERSION`, `DEMO_SESSION_HOURS`

The Cloudflare identity and account configured in `wrangler.jsonc` were confirmed with authenticated Wrangler access on 26 November 2026. No SNAP-5 or Navigator resource was modified.

The Worker is live behind the private gate at `https://threadline-monitor-private.oliver-136.workers.dev`. The zero-cost Pages gateway is live at `https://threadline-monitor-gateway.pages.dev` and calls the Worker through an internal Cloudflare service binding. The gateway does not contain application logic, secrets or direct Supabase access.

## Request path

1. Externally managed DNS resolves `monitor.threadline.com.au` to `threadline-monitor-gateway.pages.dev`.
2. Cloudflare Pages terminates HTTPS and passes the original request to the existing Worker through the `MONITOR_WORKER` service binding.
3. The Worker requires the private demonstration password, validates a short-lived signed form token, rate limits attempts, and issues a signed, HTTP-only, Secure, SameSite=Lax cookie for the public request hostname.
4. The React application requires an independent Supabase Auth session.
5. Postgres RLS requires an active account state and an explicit patient relationship.

The demonstration cookie is not an application identity. Practice membership is not a patient grant.

## External DNS activation

The parent zone remains with its existing DNS provider. Cloudflare Pages supports an externally managed custom subdomain through a CNAME record, so no zone transfer, nameserver change or existing record change is required.

Cloudflare accepted `monitor.threadline.com.au` as a custom domain for the Pages project on 28 November 2026. Its certificate and hostname validation remain pending until the owner adds this single record at the existing DNS provider:

| Type | Name | Target | TTL |
| --- | --- | --- | --- |
| CNAME | `monitor` | `threadline-monitor-gateway.pages.dev` | `300` seconds or provider default |

The record must be added only after confirming that no record already exists at the `monitor` label. Do not change the parent zone nameservers or any other Threadline record.

## Authentication redirects

Configure Supabase Auth Site URL as `https://monitor.threadline.com.au` and allow only:

- `https://monitor.threadline.com.au/`
- local development origin `http://127.0.0.1:5173/` outside the private deployment environment

Email confirmation links and PKCE redirects return to the canonical HTTPS origin. No wildcard production redirect is required.

## Search and cache controls

- `robots.txt` disallows every crawler.
- Every response includes `X-Robots-Tag: noindex, nofollow`.
- Private responses use `Cache-Control: private, no-store`.
- `workers.dev` is enabled only as the temporary private demonstration origin until the canonical custom domain is attached.
- The Pages hostname is protected by the same Worker gate and does not bypass application authentication or RLS.
- Worker observability, invocation logs and traces are disabled.

## Verified live controls

On 26 November 2026 the deployed gate returned `200` for the private page, `401` for an invalid password, `200` after valid gate authentication, and `200` from the authenticated health endpoint with `dataMode` equal to `synthetic-only`. Required cache, content-security, HSTS, frame, MIME, and robot headers were present. A real Chrome form submission was also verified.

On 28 November 2026 the Pages gateway returned the Worker private-access page for browser navigation, `401` for an unauthenticated API request, `robots.txt` with `Disallow: /`, and the Worker `Cache-Control`, content-security, HSTS, frame, MIME and robot headers. Cloudflare API metadata confirmed that the production binding `MONITOR_WORKER` targets `threadline-monitor-private`. Full verification on the canonical hostname must be repeated after the external CNAME activates.

## Secrets

Generate the session secret from at least 32 cryptographically random bytes and store it only with `wrangler secret put`. Never commit gate credentials, Supabase service-role keys or database passwords. The Supabase publishable browser key is environment-specific and is not a patient authorisation secret.
