# Goal D2.1 exact outstanding owner actions

Date: 27 November 2026

## Custom domain

The existing Worker is `threadline-monitor-private` in Cloudflare account `1367e2037a7acf5f4335cdba64187c2d`. Its declared custom domain is `monitor.threadline.com.au`. The current deployment identity can publish the Worker but cannot administer the authoritative `threadline.com.au` zone.

An authorised zone administrator must:

1. Confirm which Cloudflare account owns `threadline.com.au` and record its zone ID.
2. Either grant the deployment identity least-privilege Workers Scripts, Workers Routes and DNS edit access for that zone, or attach the existing Worker to the hostname in the owning account.
3. Confirm that no existing `monitor` record, custom hostname or Worker route will be overwritten.
4. Add `monitor.threadline.com.au` as a Custom Domain for `threadline-monitor-private` and let Cloudflare create the managed proxied DNS record and certificate.
5. If subzone delegation is preferred, first create a `monitor.threadline.com.au` zone in the intended account, then add the exact Cloudflare-assigned nameservers as NS records at the current authoritative provider. Those nameserver values do not exist until Cloudflare provisions the zone and must not be guessed.
6. Do not change the apex, parent nameservers, MX records, SNAP-5 routes, Navigator routes or unrelated DNS.
7. After attachment, add the exact HTTPS origin and callback URLs to the independent Monitor Supabase authentication allowlist, then verify TLS, HSTS, gate denial, authentication redirects, `robots.txt` and `X-Robots-Tag`.

No static CNAME value is specified because the approved Workers Custom Domain flow creates and owns the necessary proxied record. Inventing a target value outside that flow could produce an unverified hostname or certificate failure.

## Controlled email and SMS evidence

Before any external test, the product owner must:

1. Nominate one synthetic test email inbox and one synthetic Australian mobile number, confirm control of both destinations, and authorise one named non-clinical template per channel.
2. Add only those destinations to the Worker secret `COMMUNICATION_ALLOWLIST` as a comma-separated allowlist. Do not store the full allowlist in Supabase or Git.
3. Confirm the verified Monitor email sender in `SMTP2GO_EMAIL_FROM`.
4. Register or confirm the Australian SMS sender identity under the ACMA SMS Sender ID Register and configure the approved value in `SMTP2GO_SMS_SENDER`.
5. Configure an independent Monitor webhook and secret without changing the Navigator webhook.
6. Temporarily set `COMMUNICATION_MODE` to `restricted_test`, perform one authorised message per channel, confirm receipt and provider acknowledgement, then immediately restore `COMMUNICATION_MODE` to `synthetic`.
7. Retain the application limits of 25 email and 5 single-unit SMS attempts per Australia/Sydney day. Failures and retries count toward the limit. No further recurring charge is authorised.

No external communication was sent during Goal D2.1.

## Clinical and scientific ownership

- Appoint a formal clinical safety owner.
- Obtain Australian clinical endorsement for CDC and NHANES use before real-world activation.
- Resolve the physical-parameter flag policy, including regulatory and safety review, before changing requirement 06.11.
- Resolve outcome-effectiveness claims before changing requirement 10.15.
- Confirm AAP table permission and the height-pairing and nearest-column rules.
- Complete instrument-specific permissions and clinical approvals listed in the scoring matrix.
