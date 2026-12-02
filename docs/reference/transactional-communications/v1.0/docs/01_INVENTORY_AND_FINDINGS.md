# 1. Transactional email inventory and findings

Source: `Threadline-Org/threadline-monitor`, branch `goal-d3-the-thread` at `3fddb3e` (inspected read-only on 28 November 2026). Templates are seeded in migrations `20261126001400_phase53_communications.sql` and `20261126002300_phase71_account_lifecycle.sql`. Dispatch runs through `worker/communications.ts` to the SMTP2GO Australian API.

## 1.1 How the system works today

1. A database trigger or RPC calls `private.queue_communication(template_key, channel, …, safe_payload, …)`.
2. The highest active template version is snapshotted into `communication_events.template_snapshot` as `subject`, `body`, `html` and `contentPolicy`, together with the `safe_payload` variables.
3. In `restricted_test` mode only, the worker claims events, interpolates `{{variable}}` tokens (HTML-escaped), wraps the HTML fragment in `brandedEmail()` and sends it to SMTP2GO. Recipients are limited to the allowlist, and text and subject are rejected if they contain prohibited clinical terms.
4. Supabase Auth sends its own signup confirmation and password reset emails (`signUp`, `resend`, `resetPasswordForEmail` in `src/app/use-demo.tsx`).

**Variables supplied anywhere today:** `display_name`, `action_url`, `due_date`, `review_date`. The payload blocks `patient_name`, `diagnosis`, `medication`, `measurement_score`, `clinical_findings` and `treatment`.

## 1.2 Email inventory (20 application templates, 2 Supabase Auth templates)

| Template key | Trigger | Recipient | Variables supplied | Call to action |
|---|---|---|---|---|
| clinician_registration | profiles insert, role clinician | Clinician | display_name, action_url | None (access pending) |
| clinician_access_request | `submit_clinician_access_request` | Clinician | none | None |
| clinician_account_approved | profiles.status to approved | Clinician | display_name, action_url | Open Monitor |
| clinician_account_rejected | profiles.status to rejected | Clinician | display_name, action_url | Support contact |
| clinician_account_suspended | profiles.status to suspended | Clinician | display_name, action_url | Support contact |
| family_registration | profiles insert, role family | Parent or carer | display_name, action_url | Open Monitor |
| family_invitation | `create_patient_invitation`, guardian | Invited parent | action_url `/?patient-invitation=<id>` | Accept invitation |
| care_team_invitation | `create_patient_invitation`, clinician | Invited clinician | action_url `/?patient-invitation=<id>` | Review invitation |
| measurement_request | measurement request issued, parent | Parent | due_date, action_url | Start questionnaire |
| teacher_questionnaire_invitation | measurement request issued, teacher | Teacher | due_date, action_url | Open questionnaire |
| child_participation_invitation | measurement request issued, child | Child | due_date, action_url | None (link given by care team) |
| measurement_reminder_upcoming | `schedule_due_communications` | Parent | due_date, action_url | Open questionnaire |
| measurement_reminder_overdue | `schedule_due_communications` | Parent | due_date, action_url | Open questionnaire |
| clinical_review_reminder | `schedule_due_communications` | Parent | review_date, action_url | Open Monitor |
| family_summary_available | `share_family_review_report` with notify | Parent | action_url | Read summary |
| clinical_report_available | `queue_report_availability_notification`, clinician report | Approving clinician | action_url | View in Monitor |
| account_security_notice | `revoke_patient_relationship`; `resolve_account_closure_request` | Account holder | none | None (sign in directly) |
| account_closure_requested | `request_account_closure` | Account holder | none | Support contact |
| password_recovery | No call site. Supabase Auth sends recovery | Account holder | (Supabase) | Choose a new password |
| email_verification | No call site. Supabase Auth sends confirmation | New account holder | (Supabase) | Confirm email |
| auth: confirmation | `supabase.auth.signUp`, `resend` | New account holder | `{{ .ConfirmationURL }}`, `{{ .SiteURL }}` | Confirm email |
| auth: recovery | `supabase.auth.resetPasswordForEmail` | Account holder | `{{ .ConfirmationURL }}`, `{{ .SiteURL }}` | Choose a new password |

Supabase Auth templates the application does not use (magic link, invite, email change, reauthentication) are outside this inventory. Leave them at their defaults and keep them unreachable.

**SMS inventory (8):** family_invitation, teacher_questionnaire_invitation, measurement_request, measurement_reminder_upcoming, measurement_reminder_overdue, clinical_review_reminder, family_summary_available, account_security_notice. Reminder SMS are queued only where the recipient has SMS available and enabled.

## 1.3 Findings that affect implementation

No finding below adds a workflow. Each one is either a defect in the existing system or a decision Codex needs from the owner.

| ID | Finding | Effect | Recommended handling |
|---|---|---|---|
| F-01 | The worker wrapper uses `threadline-logo.svg`. The app-side preview uses a relative `/logo/…` path | SVG images do not render in Gmail or Outlook. Relative paths never render in email | Use the new PNG email logo at an absolute origin URL |
| F-02 | `public/logo/threadline-logo.png` is a 900 × 210 canvas with the logo in the top-left 357 × 59 pixels, at 1x | The logo renders tiny and soft | Add `assets/threadline-email-logo.png` (1092 × 177, 3x, cropped) as `public/logo/threadline-email-logo.png` |
| F-03 | `care_team_invitation` and `account_closure_requested` are queued by triggers but are missing from the worker's `emailTemplates` allowlist | Dispatch fails with `template_not_allowed` | Add both keys to the allowlist (existing templates, not new workflows) |
| F-04 | The seeded teacher invitation text contains "diagnosis" and "score" | The worker rejects it with `sensitive_content_rejected` | Fixed in version 2 copy. All v2 copy passes the worker check |
| F-05 | The teacher and child email triggers have no recipient address (teachers have no account) and send `action_url = "/"`. The scoped token link (`/?invite=<token>`) is created separately by `create_collection_invitation` and is stored hashed | The teacher email cannot reach the teacher or carry the scoped link as built | **Owner decision.** Either queue the teacher email when the clinician creates the scoped invitation (with the one-time link and the address the clinician enters), or keep the current model where the clinician shares the link. The v2 template works with either |
| F-06 | `due_date` and `review_date` reach templates as ISO dates (`2026-12-15`) | Reads poorly. The app's own preview shows "15 December 2026" | Format in the worker before interpolation: `Intl.DateTimeFormat('en-AU', {weekday:'long', day:'numeric', month:'long', timeZone:'Australia/Sydney'})` gives "Tuesday 15 December" |
| F-07 | The app-side `emailDocument()` and the worker's `brandedEmail()` are separate copies of the wrapper | The preview and the sent email drift apart | One shared layout module used by both |
| F-08 | There is no field for preview text | Gmail and Apple Mail show the logo alt text and the first line instead | Store `preheader` in `content_policy` (already copied into `template_snapshot.contentPolicy`). No schema change |
| F-09 | `supabase/config.toml` `site_url` is local. Hosted Auth settings are managed in the dashboard | Auth links could point to the wrong origin | Set Site URL to `https://monitor.threadline.com.au` and the redirect allow-list in the hosted project. Set custom SMTP to SMTP2GO so Auth emails come from the same verified sender |
| F-10 | `clinical_report_available` is addressed to the approving clinician (`auth.uid()`) | The clinician receives a notice about their own action | Keep as designed. The copy is neutral about who approved |

## 1.4 Confirmations needed from the owner

| ID | Item |
|---|---|
| I-01 | The safety line wording ("If anyone is in immediate danger, call 000") mirrors the Embedded Science draft S-01, which is pending clinical governance (CEQ-37). Confirm before real recipients |
| I-02 | The teacher email delivery model (F-05) |
| I-03 | Date display format (F-06) |
| I-04 | Allowlist additions (F-03) |
| I-05 | `support@threadline.com.au` is a monitored mailbox and the address to show |
| I-06 | Legal entity line "Threadline Health Pty Ltd, Melbourne, Australia". Add an ABN if required |
