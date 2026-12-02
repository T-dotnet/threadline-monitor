-- Version 2 presentation and copy for the controlled transactional template catalogue.
-- Existing version 1 records remain immutable. queue_communication selects the highest active version.

begin;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Your Threadline Monitor account has been created','Your account has been created

Hello {{display_name}},

Thanks for registering with Threadline Monitor.

Before you can see any patient information, an administrator needs to approve your access. We''ll email you as soon as that happens. There''s nothing more you need to do for now.

Access approval confirms access to Monitor only. It is not a check of professional registration.

Threadline Monitor is not an emergency or continuously monitored service.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your account has been created</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Hello {{display_name}},</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Thanks for registering with Threadline Monitor.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Before you can see any patient information, an administrator needs to approve your access. We''ll email you as soon as that happens. There''s nothing more you need to do for now.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">Access approval confirms access to Monitor only. It is not a check of professional registration.</p>',mandatory,'{"clinical_content": false, "single_action": false, "preheader": "Your access will be ready after approval. We''ll email you when it is.", "audience": "clinician", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='clinician_registration' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'We''ve received your Monitor access request','Access request received

We''ve received your request for access to Threadline Monitor.

An administrator will review it and we''ll email you with the outcome.

Threadline Monitor is not an emergency or continuously monitored service.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Access request received</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">We''ve received your request for access to Threadline Monitor.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">An administrator will review it and we''ll email you with the outcome.</p>',mandatory,'{"clinical_content": false, "single_action": false, "preheader": "An administrator will review it and let you know.", "audience": "clinician", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='clinician_access_request' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Your Threadline Monitor access is ready','Your access is ready

Hello {{display_name}},

Your Threadline Monitor access has been approved. You can now sign in and see the children whose care teams you belong to.

Open Monitor: {{action_url}}

Access approval confirms access to Monitor only. It is not a check of professional registration.

Threadline Monitor is not an emergency or continuously monitored service.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your access is ready</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Hello {{display_name}},</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your Threadline Monitor access has been approved. You can now sign in and see the children whose care teams you belong to.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Open Monitor</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">Access approval confirms access to Monitor only. It is not a check of professional registration.</p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "You can now sign in and see the children in your care.", "audience": "clinician", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='clinician_account_approved' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'An update on your Monitor access request','Your access request

Hello {{display_name}},

Your request for access to Threadline Monitor wasn''t approved.

If you think this is a mistake, or your circumstances have changed, please contact us and we''ll look at it again.

Contact us at support@threadline.com.au.

Threadline Monitor is not an emergency or continuously monitored service.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your access request</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Hello {{display_name}},</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your request for access to Threadline Monitor wasn''t approved.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">If you think this is a mistake, or your circumstances have changed, please contact us and we''ll look at it again.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:15px;line-height:1.6;color:#1f2937;">Contact us at <a href="mailto:support@threadline.com.au" style="color:#108560;">support@threadline.com.au</a>.</p>',mandatory,'{"clinical_content": false, "single_action": false, "preheader": "Your request wasn''t approved. Contact us if you think this is a mistake.", "audience": "clinician", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='clinician_account_rejected' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Your Threadline Monitor access has been paused','Your access has been paused

Hello {{display_name}},

Your access to Threadline Monitor has been suspended, so you can''t sign in at the moment.

Please contact us if you weren''t expecting this or would like help.

Contact us at support@threadline.com.au.

Threadline Monitor is not an emergency or continuously monitored service.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your access has been paused</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Hello {{display_name}},</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your access to Threadline Monitor has been suspended, so you can''t sign in at the moment.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Please contact us if you weren''t expecting this or would like help.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:15px;line-height:1.6;color:#1f2937;">Contact us at <a href="mailto:support@threadline.com.au" style="color:#108560;">support@threadline.com.au</a>.</p>',mandatory,'{"clinical_content": false, "single_action": false, "preheader": "You can''t sign in at the moment. Contact us for help.", "audience": "clinician", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='clinician_account_suspended' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'You''ve been invited to join a care team','You''ve been invited to a care team

A lead clinician has invited you to join a child''s care team in Threadline Monitor.

Sign in with this email address to see who invited you and to accept or decline. You''ll only see the child''s record once you accept.

Review invitation: {{action_url}}

Secure link. This invitation is for this email address only and expires. If it has expired, ask the lead clinician to send a new one.

Threadline Monitor is not an emergency or continuously monitored service.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">You''ve been invited to a care team</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">A lead clinician has invited you to join a child''s care team in Threadline Monitor.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Sign in with this email address to see who invited you and to accept or decline. You''ll only see the child''s record once you accept.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Review invitation</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="margin:6px 0 18px;"><tr><td style="padding:12px 16px;background:#e6f4ed;border-radius:10px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.5;color:#0b4636;"><strong style="color:#0b4636;">Secure link.</strong> This invitation is for this email address only and expires. If it has expired, ask the lead clinician to send a new one.</td></tr></table>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "Sign in with this email address to review the invitation.", "audience": "clinician", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='care_team_invitation' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'An approved report is ready in Monitor','A report is ready

An approved report is now available in Threadline Monitor.

View in Monitor: {{action_url}}

For privacy, reports are never attached to email. Sign in to view, download or share it.

Threadline Monitor is not an emergency or continuously monitored service.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">A report is ready</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">An approved report is now available in Threadline Monitor.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">View in Monitor</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">For privacy, reports are never attached to email. Sign in to view, download or share it.</p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "Sign in to view it. Reports are never sent by email.", "audience": "clinician", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='clinical_report_available' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Welcome to Threadline Monitor','Welcome to Threadline

Hello {{display_name}},

Your Threadline Monitor account is ready.

Monitor keeps your child''s story in one place: the questionnaires you complete, the things you notice day to day and, if you choose, what you share with your child''s care team.

Open Monitor: {{action_url}}

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000. For other worries, contact your care team or GP.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Welcome to Threadline</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Hello {{display_name}},</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your Threadline Monitor account is ready.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Monitor keeps your child''s story in one place: the questionnaires you complete, the things you notice day to day and, if you choose, what you share with your child''s care team.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Open Monitor</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "Your account is ready. Your child''s story starts here.", "audience": "family", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='family_registration' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Your child''s care team has invited you to Threadline Monitor','You''ve been invited

Your child''s care team has invited you to Threadline Monitor.

Monitor is where you''ll complete questionnaires, note what you notice day to day and see summaries your clinician shares with you.

Accept invitation: {{action_url}}

Secure link. This invitation is for this email address only and expires. If it has expired, ask your care team to send a new one.

For privacy, this email doesn''t include your child''s name or any health information.

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000. For other worries, contact your care team or GP.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">You''ve been invited</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your child''s care team has invited you to Threadline Monitor.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Monitor is where you''ll complete questionnaires, note what you notice day to day and see summaries your clinician shares with you.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Accept invitation</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="margin:6px 0 18px;"><tr><td style="padding:12px 16px;background:#e6f4ed;border-radius:10px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.5;color:#0b4636;"><strong style="color:#0b4636;">Secure link.</strong> This invitation is for this email address only and expires. If it has expired, ask your care team to send a new one.</td></tr></table>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">For privacy, this email doesn''t include your child''s name or any health information.</p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "Accept the invitation to see requests and share updates securely.", "audience": "family", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='family_invitation' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'A questionnaire is ready for you','A questionnaire is ready

Your child''s care team has asked you to complete a questionnaire in Threadline Monitor.

Please complete it by {{due_date}}. Monitor shows how long it usually takes before you start, and you can save and come back to it.

Start questionnaire: {{action_url}}

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000. For other worries, contact your care team or GP.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">A questionnaire is ready</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your child''s care team has asked you to complete a questionnaire in Threadline Monitor.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Please complete it by <strong>{{due_date}}</strong>. Monitor shows how long it usually takes before you start, and you can save and come back to it.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Start questionnaire</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "Please complete it by {{due_date}}. It usually takes a few minutes.", "audience": "family", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='measurement_request' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Reminder: your questionnaire is due {{due_date}}','Your questionnaire is due soon

Just a reminder that your questionnaire in Threadline Monitor is due on {{due_date}}.

If you''ve already started, you''ll pick up where you left off.

Open questionnaire: {{action_url}}

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000. For other worries, contact your care team or GP.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your questionnaire is due soon</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Just a reminder that your questionnaire in Threadline Monitor is due on <strong>{{due_date}}</strong>.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">If you''ve already started, you''ll pick up where you left off.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Open questionnaire</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "A quick reminder. It''s still waiting for you in Monitor.", "audience": "family", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='measurement_reminder_upcoming' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Your questionnaire is still waiting','Your questionnaire is still waiting

Your questionnaire in Threadline Monitor has passed its due date. You can still complete it, and your care team will be glad to have it.

If it''s no longer needed, let your care team know.

Open questionnaire: {{action_url}}

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000. For other worries, contact your care team or GP.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your questionnaire is still waiting</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your questionnaire in Threadline Monitor has passed its due date. You can still complete it, and your care team will be glad to have it.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">If it''s no longer needed, let your care team know.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Open questionnaire</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "You can still complete it, or let your care team know if it''s no longer needed.", "audience": "family", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='measurement_reminder_overdue' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Your child''s review is coming up on {{review_date}}','A review is coming up

Your child''s next review is scheduled for {{review_date}}.

If there''s anything to complete beforehand, you''ll find it in Monitor. It''s also a good time to add anything you''ve noticed recently.

Open Monitor: {{action_url}}

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000. For other worries, contact your care team or GP.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">A review is coming up</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your child''s next review is scheduled for <strong>{{review_date}}</strong>.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">If there''s anything to complete beforehand, you''ll find it in Monitor. It''s also a good time to add anything you''ve noticed recently.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Open Monitor</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "Anything to do before the appointment is waiting in Monitor.", "audience": "family", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='clinical_review_reminder' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Your review summary is ready','Your review summary is ready

Your clinician has shared a summary of your child''s recent review with you.

Read summary: {{action_url}}

For privacy, the summary isn''t attached to this email. Sign in to read it.

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000. For other worries, contact your care team or GP.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your review summary is ready</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your clinician has shared a summary of your child''s recent review with you.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Read summary</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">For privacy, the summary isn''t attached to this email. Sign in to read it.</p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "Your clinician has shared a summary of your child''s recent review.", "audience": "family", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='family_summary_available' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'A short questionnaire about a student','Could you complete a short questionnaire?

A student''s family and care team would value your view of how things are going in class.

The questionnaire is secure and doesn''t need an account. You''ll see how long it usually takes before you start. If you can, please complete it by {{due_date}}.

Open questionnaire: {{action_url}}

Secure link. This link is for this questionnaire only, can be used once and expires. If it has expired, contact the student''s family or care team for a new one.

Your answers go only to the student''s care team. Please don''t forward this email.

Threadline Monitor isn''t monitored continuously. If a student is in immediate danger, call 000 and follow your school''s procedures.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Could you complete a short questionnaire?</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">A student''s family and care team would value your view of how things are going in class.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The questionnaire is secure and doesn''t need an account. You''ll see how long it usually takes before you start. If you can, please complete it by <strong>{{due_date}}</strong>.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Open questionnaire</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="margin:6px 0 18px;"><tr><td style="padding:12px 16px;background:#e6f4ed;border-radius:10px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.5;color:#0b4636;"><strong style="color:#0b4636;">Secure link.</strong> This link is for this questionnaire only, can be used once and expires. If it has expired, contact the student''s family or care team for a new one.</td></tr></table>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">Your answers go only to the student''s care team. Please don''t forward this email.</p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "A secure link, no account needed. It usually takes a few minutes.", "audience": "teacher", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='teacher_questionnaire_invitation' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Something for you to fill in','We''d like to hear from you

Your care team would like to know how things are going for you. There are no right or wrong answers.

Use the secure link your care team gave you. A parent or another adult can help if you''d like.

If you''re in danger right now, call 000. If something is worrying you, tell an adult you trust.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">We''d like to hear from you</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your care team would like to know how things are going for you. There are no right or wrong answers.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Use the secure link your care team gave you. A parent or another adult can help if you''d like.</p>',mandatory,'{"clinical_content": false, "single_action": false, "preheader": "A few questions about how things are going for you.", "audience": "child", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='child_participation_invitation' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Reset your Threadline password','Reset your password

We received a request to reset the password for your Threadline Monitor account.

Choose a new password: {{action_url}}

Secure link. This link can be used once and expires shortly. Never share it.

If you didn''t ask for this, you can ignore this email. Your password won''t change.

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Reset your password</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">We received a request to reset the password for your Threadline Monitor account.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Choose a new password</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="margin:6px 0 18px;"><tr><td style="padding:12px 16px;background:#e6f4ed;border-radius:10px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.5;color:#0b4636;"><strong style="color:#0b4636;">Secure link.</strong> This link can be used once and expires shortly. Never share it.</td></tr></table>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">If you didn''t ask for this, you can ignore this email. Your password won''t change.</p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "Use the secure link to choose a new password. It expires soon.", "audience": "account", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='password_recovery' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'Confirm your email address','Confirm your email address

Please confirm this is your email address to finish setting up your Threadline Monitor account.

Confirm email: {{action_url}}

Secure link. This link can be used once and expires. Never share it.

If you didn''t create an account, you can ignore this email.

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Confirm your email address</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Please confirm this is your email address to finish setting up your Threadline Monitor account.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><!--[if mso]><i style="mso-font-width:150%;mso-text-raise:22pt" hidden>&#8195;</i><![endif]--><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;mso-padding-alt:0;">Confirm email</a><!--[if mso]><i style="mso-font-width:150%" hidden>&#8195;&#8203;</i><![endif]--></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button doesn''t work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="margin:6px 0 18px;"><tr><td style="padding:12px 16px;background:#e6f4ed;border-radius:10px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.5;color:#0b4636;"><strong style="color:#0b4636;">Secure link.</strong> This link can be used once and expires. Never share it.</td></tr></table>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">If you didn''t create an account, you can ignore this email.</p>',mandatory,'{"clinical_content": false, "single_action": true, "preheader": "One quick step to finish setting up your Threadline account.", "audience": "account", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='email_verification' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'A change to your Threadline account','A change to your account

A change was recently made to your Threadline Monitor account or to who you can see in it.

To check it, sign in directly at monitor.threadline.com.au rather than following a link. If you don''t recognise the change, contact us straight away.

Contact us at support@threadline.com.au.

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">A change to your account</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">A change was recently made to your Threadline Monitor account or to who you can see in it.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">To check it, sign in directly at <strong>monitor.threadline.com.au</strong> rather than following a link. If you don''t recognise the change, contact us straight away.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:15px;line-height:1.6;color:#1f2937;">Contact us at <a href="mailto:support@threadline.com.au" style="color:#108560;">support@threadline.com.au</a>.</p>',mandatory,'{"clinical_content": false, "single_action": false, "preheader": "Sign in directly to check it. Contact us if you don''t recognise it.", "audience": "account", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='account_security_notice' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',2,display_name,purpose,'We''ve received your request to close your account','Account closure requested

We''ve received a request to close your Threadline Monitor account.

Your access stays the same while the request is reviewed, and we''ll email you with the outcome.

If you didn''t make this request, contact us straight away.

Contact us at support@threadline.com.au.

Threadline Monitor isn''t monitored continuously. If anyone is in immediate danger, call 000.

Threadline Monitor
Need help? support@threadline.com.au
','<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, ''Times New Roman'', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Account closure requested</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">We''ve received a request to close your Threadline Monitor account.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your access stays the same while the request is reviewed, and we''ll email you with the outcome.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">If you didn''t make this request, contact us straight away.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, ''Segoe UI'', Helvetica, Arial, sans-serif;font-size:15px;line-height:1.6;color:#1f2937;">Contact us at <a href="mailto:support@threadline.com.au" style="color:#108560;">support@threadline.com.au</a>.</p>',mandatory,'{"clinical_content": false, "single_action": false, "preheader": "Nothing changes until it''s reviewed. We''ll let you know the outcome.", "audience": "account", "design_system": "threadline-email-v1"}'::jsonb
from public.communication_templates where template_key='account_closure_requested' and channel='email' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',2,display_name,purpose,'','Threadline: Your child''s care team has invited you to Monitor. Check your email for the secure link. Please don''t reply to this message.','',mandatory,'{"clinical_content":false,"max_units":1}'::jsonb
from public.communication_templates where template_key='family_invitation' and channel='sms' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',2,display_name,purpose,'','Threadline: A short questionnaire about a student is waiting. Please use the secure link from the family or school. Don''t reply here.','',mandatory,'{"clinical_content":false,"max_units":1}'::jsonb
from public.communication_templates where template_key='teacher_questionnaire_invitation' and channel='sms' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',2,display_name,purpose,'','Threadline: A questionnaire is ready for you, due {{due_date}}. Sign in at monitor.threadline.com.au to start. Please don''t reply.','',mandatory,'{"clinical_content":false,"max_units":1}'::jsonb
from public.communication_templates where template_key='measurement_request' and channel='sms' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',2,display_name,purpose,'','Threadline reminder: Your questionnaire is due {{due_date}}. Sign in at monitor.threadline.com.au to continue. Please don''t reply.','',mandatory,'{"clinical_content":false,"max_units":1}'::jsonb
from public.communication_templates where template_key='measurement_reminder_upcoming' and channel='sms' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',2,display_name,purpose,'','Threadline reminder: Your questionnaire is still waiting. Sign in at monitor.threadline.com.au, or tell your care team if it''s not needed.','',mandatory,'{"clinical_content":false,"max_units":1}'::jsonb
from public.communication_templates where template_key='measurement_reminder_overdue' and channel='sms' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',2,display_name,purpose,'','Threadline: Your child''s review is on {{review_date}}. Anything to do beforehand is in Monitor at monitor.threadline.com.au. Please don''t reply.','',mandatory,'{"clinical_content":false,"max_units":1}'::jsonb
from public.communication_templates where template_key='clinical_review_reminder' and channel='sms' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',2,display_name,purpose,'','Threadline: Your clinician has shared a review summary with you. Sign in at monitor.threadline.com.au to read it. Please don''t reply.','',mandatory,'{"clinical_content":false,"max_units":1}'::jsonb
from public.communication_templates where template_key='family_summary_available' and channel='sms' and version=1
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',2,display_name,purpose,'','Threadline: A change was made to your account. Sign in directly at monitor.threadline.com.au to check it, or contact support if it wasn''t you.','',mandatory,'{"clinical_content":false,"max_units":1}'::jsonb
from public.communication_templates where template_key='account_security_notice' and channel='sms' and version=1
on conflict (template_key,channel,version) do nothing;

commit;
