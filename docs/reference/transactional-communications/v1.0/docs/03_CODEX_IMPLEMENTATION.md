# 3. Implementation instructions for Codex

**Scope.** Restyle the existing transactional emails and SMS. Do not add templates, triggers, recipients or workflows. Do not send any email or SMS as part of this work. Stay on a branch and keep the standard gates.

## Steps

1. **Asset.** Copy `assets/threadline-email-logo.png` to `public/logo/threadline-email-logo.png`. `/logo/*` is already served before the private gate (`worker/index.ts`), so mail clients can load it.

2. **One shared layout.** Replace `brandedEmail()` in `worker/communications.ts` and `emailDocument()` in `src/domain/communications.ts` with one module, for example `src/domain/email-layout.ts`, imported by both. Port `reference/layout.reference.html` exactly. It has these parameters:
   - `content`: the interpolated `html_template` fragment
   - `preheader`: `template_snapshot.contentPolicy.preheader`, interpolated as text and HTML-escaped
   - `audience`: `contentPolicy.audience` (`family`, `clinician`, `teacher`, `child`, `account`), which selects the safety line and the footer reason
   - `optional`: `event.optional_message`, which adds the reminder settings sentence
   - `evaluation`: `true` unless `COMMUNICATION_MODE === "production"`, which shows the amber evaluation banner and removes the top radius from the Living Line
   - `assetOrigin`: `APPLICATION_ORIGIN` (default `https://monitor.threadline.com.au`), used for the logo URL

   Component markup and copy for the safety lines, footer and banner are in `reference/build.py` (`SAFETY`, `REASON`, `c_*` functions). Keep them as constants, not template variables.

3. **Dates.** Before interpolation, format `due_date` and `review_date` with `new Intl.DateTimeFormat("en-AU", { weekday: "long", day: "numeric", month: "long", timeZone: "Australia/Sydney" })`. For SMS, use `{ weekday: "short", day: "numeric", month: "short" }` (for example "Tue 15 Dec"). The SMS lengths in `registers/sms-copy-register.csv` hold for every format.

4. **Templates.** Review and apply `sql/DRAFT_goal_email_templates_v2.sql` as a new migration. It inserts version 2 of every existing email and SMS key, copying `display_name`, `purpose` and `mandatory` from version 1, and stores `preheader` and `audience` in `content_policy`. `queue_communication` already selects the highest active version. Keep version 1 for history.

5. **Allowlist (owner decision I-04).** Add `care_team_invitation` and `account_closure_requested` to `emailTemplates` in `worker/communications.ts`. Both are already queued by existing triggers.

6. **Supabase Auth.** In the hosted project:
   - Set custom SMTP to SMTP2GO using the same verified sender.
   - Set the Site URL to `https://monitor.threadline.com.au` and add it to the redirect allow-list.
   - Paste `auth/auth_confirm_signup.html` into the Confirm signup template and `auth/auth_reset_password.html` into the Reset password template, with the subjects in the register. They use `{{ .ConfirmationURL }}` and `{{ .SiteURL }}` only.
   - Keep Supabase's existing link expiry.

   To keep this in code, add `[auth.email.template.confirmation]` and `[auth.email.template.recovery]` with `content_path` entries in `supabase/config.toml`.

7. **Teacher link (owner decision I-02).** Make no change until the owner decides. The v2 teacher template expects `action_url` to be the scoped `/?invite=<token>` link when one is supplied.

## Tests to add

- For each v2 email template: render with sample values and assert that `validateDispatch` passes, that it has no prohibited terms, no `<script`, no external font or CSS URL and no `<img` other than the logo, that every `{{token}}` is resolved, and that the preheader is present.
- For each v2 SMS: the longest date substitution is at most 160 characters and uses GSM-7 characters only.
- Snapshot the layout for each audience, with and without the evaluation banner.
- Images off: the logo `alt` is "Threadline".

## Verification before any restricted test send

Rendering was checked in Chromium only (desktop 760 px and mobile 375 px, plus images off). Before the first restricted test, also check rendering in Gmail (web and Android), Outlook (Windows desktop and web), Apple Mail (macOS and iOS) and Samsung Email, using a rendering service or the single authorised test recipient. Then follow the restricted-test procedure in the E1A completion report.
