# Goal D3B deployment manifest

Date: 28 November 2026

## Targets

| Component | Independent target | Final state |
| --- | --- | --- |
| Monitor Worker | `threadline-monitor-private` | Private synthetic, integration enabled |
| Monitor URL | `https://threadline-monitor-private.oliver-136.workers.dev` | Gate enforced |
| Monitor Supabase | `qpgapsftokybjthwlmrb`, Sydney | Migrations aligned through `20261128001000` |
| SNAP-5 Worker | `snap5-m2-browser` | Private synthetic, integration enabled |
| SNAP-5 URL | `https://snap5-m2-browser.oliver-136.workers.dev` | Gate enforced |
| SNAP-5 Supabase | `ifhghwmasvwpuvipastf`, Sydney | Migrations aligned through `20261128000500` |

## Active Worker versions

- Monitor: `4f1caedc-3211-41b6-95a2-ae9691bf6276`.
- SNAP-5: `dd99e13f-df97-44dd-8295-fa4c0ed95886`.

The final versions are secret-rotation versions of the reviewed application code. Monitor code deployment `b64cd8ba-a4fe-4a9b-9a78-9011a4e25c25` introduced the opaque-key and authority-suspension fixes. Subsequent versions changed encrypted credential bindings only.

## Configuration

- Two independent 256-bit HMAC secrets are configured, one for each direction.
- Credential IDs are distinct by direction.
- The Monitor inbound credential is represented in the audited integration partner and credential registry.
- The registered synthetic credential has a seven-day validity window. The database now denies not-yet-valid, expired or revoked credentials as well as unknown credential IDs.
- SNAP-5 inbound scopes: `connection.establish`, `sync.read`, `sync.ack`, `connection.revoke`.
- No `sync.content` scope is configured.
- Monitor scheduled sync remains `*/15 * * * *`.
- Monitor document mode remains `synthetic_only`.
- Monitor scan adapter remains `synthetic-eicar-v1`.
- Production communications remain synthetic and locked.
- Observability, invocation logs and traces remain disabled for both private demonstrators.
- Secret values are not stored in Git or this manifest.

## Backup and recovery

- Monitor physical backup confirmed complete at `2026-11-26T22:01:34.083Z` with WAL-G enabled.
- SNAP-5 physical backup confirmed complete at `2026-11-26T21:03:56.640Z` with WAL-G enabled.
- Point-in-time recovery is not enabled on either project.
- Migrations are additive. Rollback is configuration-first: disable integration, rotate partner credentials, preserve immutable audit and provenance history, then use a reviewed compensating migration if required.
- Historical Monitor demonstrator freeze references remain unchanged.

## Private-gate verification

| Probe | Expected | Actual |
| --- | ---: | ---: |
| Monitor root without session | 401 | 401 |
| Monitor protected API without session | 401 | 401 |
| Monitor robots | 200 | 200 |
| SNAP-5 root without session | 401 | 401 |
| SNAP-5 protected API without session | 401 | 401 |

## Known deployment limitation

The workers.dev deployment succeeded. The pre-existing custom-domain trigger still cannot be updated because Cloudflare cannot infer the `threadline.com.au` zone for `monitor.threadline.com.au`, error 10082. This does not affect the private workers.dev demonstrator and did not block Goal D3B.

## Cost

Existing Cloudflare and Supabase resources were reused. No additional recurring cost was incurred.
