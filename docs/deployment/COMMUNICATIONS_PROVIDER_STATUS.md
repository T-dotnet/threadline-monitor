# Communications provider status

Last verified: 26 November 2026

## SMTP2GO account

| Item | Verified status |
|---|---|
| Account location | Australian account interface reports `Hosted in Australia` |
| Plan | Starter 10K, USD $15 per month, owner-approved and active |
| Email allowance | 10,000 emails per month, then USD $1.20 per additional thousand |
| Activity retention | 30 days on the selected plan configuration |
| Verified domains | `threadline.com.au` and `snap5.org`; Monitor will use only the Threadline domain |
| API | AU API endpoint available at `https://au-api.smtp2go.com/v3` |
| SMS entitlement | Available after Starter upgrade; account UI lists Australian SMS at USD $0.05 per message unit |
| Webhooks | Up to ten; the existing Navigator webhook remains active and unchanged |
| Monitor credentials | Dedicated key created 26 November 2026 with only `/email/send` and `/sms/send`; 25-email-per-day provider limit |
| Worker secret | `SMTP2GO_API_KEY` present in the independent `threadline-monitor-private` Worker; value is not stored in Git, Supabase or local files |
| Application limits | 25 email and 5 single-unit SMS dispatch attempts per Australia/Sydney calendar day, including failures and retries; the SMS ceiling is USD $0.25 daily at the currently displayed rate |
| Direct dispatch | Disabled unless a separate explicit Worker flag is enabled; that flag is absent from the deployed configuration |
| External delivery | Disabled in Monitor until restricted-recipient configuration and acceptance tests pass |

## Required Monitor configuration

1. Configure an independent Monitor webhook and secret after the deployed callback has been verified. Do not change the Navigator webhook.
2. Configure the Worker-side synthetic-recipient allowlist before restricted external testing.
3. Confirm the Australian SMS sender identity and registration process before any external SMS is enabled.
4. Complete one authorised synthetic email test and, separately, one authorised synthetic SMS test before changing provider status to verified.

## Processing and residency limits

The account and AU API target Australian SMTP2GO processing. This does not establish end-to-end Australian data residency. DNS, Cloudflare connection handling, recipient mail or mobile networks, delivery routing, support access, subprocessors, backups and recipient devices may involve other locations. Ordinary messages exclude patient names, diagnoses, medication, measurement scores, clinical findings and treatment details. Clinical content remains inside Monitor behind authentication.

Provider activity should contain recipient routing data, template content, timestamps, delivery outcomes and provider references. Monitor retains only the minimum operational metadata required for audit and controlled retry. No provider credential, full message body or unrestricted recipient list is stored in the application database.

## Authoritative provider references

- [SMTP2GO API authentication](https://developers.smtp2go.com/reference/authentication)
- [SMTP2GO AU API resources](https://developers.smtp2go.com/reference/general-api-resources)
- [Standard email API](https://developers.smtp2go.com/reference/send-standard-email)
- [SMS API](https://developers.smtp2go.com/reference/send-sms)
- [Australian data centre](https://support.smtp2go.com/hc/en-gb/articles/12972817232793-Australian-Data-Center)
- [Webhooks](https://support.smtp2go.com/hc/en-gb/articles/223087967-Webhooks)
- [SMS overview](https://support.smtp2go.com/hc/en-gb/articles/6352101968409-SMS-Messaging-Overview)
- [Australian sender ID register](https://www.acma.gov.au/sms-sender-id-register)
