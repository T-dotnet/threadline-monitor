# Transactional Communications v3 Completion

Date: 28 November 2026

## Delivered

- Simplified all 20 application email templates and eight SMS templates using the approved Threadline voice.
- Added the product-owner approved account security wording.
- Removed the prominent evaluation banner and replaced it with a discreet footer statement.
- Made the evaluation footer removable through the existing evaluation mode. Production reference variants are retained for Supabase Auth.
- Limited emergency wording to five questionnaire-related templates where it is relevant to the existing safety policy.
- Updated Supabase confirmation and password recovery emails.
- Set the authentication sender display name to `Threadline` and retained `support@threadline.com.au`.
- Preserved prior template versions, consent controls, recipient verification, rate limits, scoped links, suppression rules and audit history.
- Added the controlled v1.1 internal copy reference and gallery while preserving the original v1.0 handover.

## Hosted verification

- Twenty version 3 email templates and eight version 3 SMS templates are present in the independent Monitor database.
- All eight SMS messages remain GSM-7 compatible and within one 160-character unit after substitution.
- The dedicated `monitor-auth` SMTP user authenticates through STARTTLS without exposing the credential.
- A hosted Supabase Auth confirmation email was received by the approved test recipient.
- The private gate, invalid-password rejection, authenticated gate session, synthetic-only health response and security headers passed at `monitor.threadline.com.au`.
- All six established synthetic evaluation accounts authenticated with expected role visibility.
- Worker version: `43030b55-3489-496d-b865-e54ff8bc1d1d`.

## Engineering verification

- 41 test files and 247 tests passed.
- TypeScript and production build passed with Vite 8.1.6.
- Repository security check passed.
- Dependency audit reports no high-severity vulnerabilities and three moderate advisories.
- The existing large fontkit bundle advisory remains unchanged.

## Remaining provider dependency

The SMS catalogue and application controls are deployed and verified. Genuine Australian SMS remains dependent on SMTP2GO enabling the approved shared sending-number pool under support ticket 421696. No dedicated number, auto-recharge or extra recurring charge was enabled.
