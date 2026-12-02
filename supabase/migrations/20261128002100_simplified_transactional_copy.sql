-- Simplified Threadline transactional copy and configurable evaluation presentation.
-- Versions 1 and 2 remain immutable. The queue selects the highest active version.

begin;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Your Threadline account has been created$tl$,$tl$Your account has been created

Hello {{display_name}},

Thanks for registering with Threadline.

An administrator will review your access and email you with the outcome.

Approval gives access to this evaluation environment. It does not verify professional registration.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your account has been created</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Hello {{display_name}},</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Thanks for registering with Threadline.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">An administrator will review your access and email you with the outcome.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Approval gives access to this evaluation environment. It does not verify professional registration.</p>


<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":false,"preheader":"We will let you know when your access has been reviewed.","audience":"clinician","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='clinician_registration' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$We have received your access request$tl$,$tl$Access request received

We have received your request for access to Monitor.

An administrator will review it and email you with the outcome.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Access request received</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">We have received your request for access to Monitor.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">An administrator will review it and email you with the outcome.</p>


<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":false,"preheader":"An administrator will review your request.","audience":"clinician","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='clinician_access_request' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Your Threadline access is ready$tl$,$tl$Your access is ready

Hello {{display_name}},

Your access to Monitor has been approved.

Approval gives access to this evaluation environment. It does not verify professional registration.

Open Monitor: {{action_url}}

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your access is ready</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Hello {{display_name}},</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your access to Monitor has been approved.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Approval gives access to this evaluation environment. It does not verify professional registration.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Open Monitor</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>

<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"You can now sign in to Monitor.","audience":"clinician","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='clinician_account_approved' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$An update on your access request$tl$,$tl$Your access request

Hello {{display_name}},

Your request for access to Monitor was not approved.

If you think this is a mistake, please contact us at support@threadline.com.au.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your access request</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Hello {{display_name}},</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your request for access to Monitor was not approved.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">If you think this is a mistake, please contact us at <a href="mailto:support@threadline.com.au" style="color:#108560;">support@threadline.com.au</a>.</p>


<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":false,"preheader":"Please contact us if you think this is a mistake.","audience":"clinician","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='clinician_account_rejected' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Your Threadline access has been paused$tl$,$tl$Your access has been paused

Hello {{display_name}},

Your access to Monitor has been suspended, so you cannot sign in at the moment.

If you were not expecting this, please contact us at support@threadline.com.au.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your access has been paused</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Hello {{display_name}},</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your access to Monitor has been suspended, so you cannot sign in at the moment.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">If you were not expecting this, please contact us at <a href="mailto:support@threadline.com.au" style="color:#108560;">support@threadline.com.au</a>.</p>


<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":false,"preheader":"Please contact us if you need help.","audience":"clinician","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='clinician_account_suspended' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$You have been invited to a care team$tl$,$tl$You have been invited to a care team

A lead clinician has invited you to join a child's care team in Monitor.

Sign in with this email address to accept or decline.

Review invitation: {{action_url}}

This secure link is for this email address and will expire. Please do not forward it.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">You have been invited to a care team</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">A lead clinician has invited you to join a child's care team in Monitor.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Sign in with this email address to accept or decline.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Review invitation</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">This secure link is for this email address and will expire. Please do not forward it.</p>
<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"Sign in with this email address to review the invitation.","audience":"clinician","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='care_team_invitation' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$A report is ready in Monitor$tl$,$tl$A report is ready

An approved report is now available in Monitor.

For privacy, the report is not attached to this email.

View report: {{action_url}}

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">A report is ready</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">An approved report is now available in Monitor.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">For privacy, the report is not attached to this email.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">View report</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>

<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"Sign in to view the approved report.","audience":"clinician","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='clinical_report_available' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Welcome to Threadline$tl$,$tl$Welcome to Threadline

Hello {{display_name}},

Your account is ready.

Use Monitor to complete questionnaires, record day-to-day observations and view information shared by your care team.

Open Monitor: {{action_url}}

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Welcome to Threadline</h1>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Hello {{display_name}},</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your account is ready.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Use Monitor to complete questionnaires, record day-to-day observations and view information shared by your care team.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Open Monitor</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>

<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"Your account is ready.","audience":"family","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='family_registration' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Your care team has invited you to Threadline$tl$,$tl$You have been invited

Your child's care team has invited you to Threadline.

Accept the invitation to complete questionnaires and view information shared with you.

Accept invitation: {{action_url}}

This secure link is for this email address and will expire. This email does not include your child's name or health information.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">You have been invited</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your child's care team has invited you to Threadline.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Accept the invitation to complete questionnaires and view information shared with you.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Accept invitation</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">This secure link is for this email address and will expire. This email does not include your child's name or health information.</p>
<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"Accept your secure invitation.","audience":"family","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='family_invitation' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$A questionnaire is ready for you$tl$,$tl$A questionnaire is ready

Your care team has asked you to complete a questionnaire.

Please complete it by {{due_date}}. You can save your progress and return later.

Start questionnaire: {{action_url}}

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">A questionnaire is ready</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your care team has asked you to complete a questionnaire.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Please complete it by {{due_date}}. You can save your progress and return later.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Start questionnaire</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>

<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"Please complete it by {{due_date}}.","audience":"family","design_system":"threadline-email-v1","safety_message":true,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='measurement_request' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Reminder: your questionnaire is due {{due_date}}$tl$,$tl$Your questionnaire is due soon

A quick reminder that your questionnaire is due on {{due_date}}.

If you have already started, you can continue where you left off.

Open questionnaire: {{action_url}}

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your questionnaire is due soon</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">A quick reminder that your questionnaire is due on {{due_date}}.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">If you have already started, you can continue where you left off.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Open questionnaire</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>

<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"Your questionnaire is still waiting for you.","audience":"family","design_system":"threadline-email-v1","safety_message":true,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='measurement_reminder_upcoming' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Your questionnaire is still waiting$tl$,$tl$Your questionnaire is still waiting

Your questionnaire has passed its due date, but you can still complete it.

If it is no longer needed, please let your care team know.

Open questionnaire: {{action_url}}

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your questionnaire is still waiting</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your questionnaire has passed its due date, but you can still complete it.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">If it is no longer needed, please let your care team know.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Open questionnaire</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>

<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"You can still complete it.","audience":"family","design_system":"threadline-email-v1","safety_message":true,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='measurement_reminder_overdue' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Your child's review is on {{review_date}}$tl$,$tl$Your child's review is coming up

Your child's review is scheduled for {{review_date}}.

Anything to complete before the appointment is waiting in Monitor.

Open Monitor: {{action_url}}

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your child's review is coming up</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your child's review is scheduled for {{review_date}}.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Anything to complete before the appointment is waiting in Monitor.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Open Monitor</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>

<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"Check Monitor for anything to complete beforehand.","audience":"family","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='clinical_review_reminder' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Your review summary is ready$tl$,$tl$Your review summary is ready

Your clinician has shared a review summary with you.

For privacy, the summary is not attached to this email.

Read summary: {{action_url}}

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your review summary is ready</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your clinician has shared a review summary with you.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">For privacy, the summary is not attached to this email.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Read summary</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>

<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"Your clinician has shared a review summary.","audience":"family","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='family_summary_available' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$A short questionnaire about a student$tl$,$tl$Your observations are requested

A student's family or care team has asked you to complete a short questionnaire.

Please complete it by {{due_date}}. You do not need a Threadline account.

Open questionnaire: {{action_url}}

This one-time link is for this questionnaire and will expire. Please do not forward it or reply with student information.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your observations are requested</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">A student's family or care team has asked you to complete a short questionnaire.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Please complete it by {{due_date}}. You do not need a Threadline account.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Open questionnaire</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">This one-time link is for this questionnaire and will expire. Please do not forward it or reply with student information.</p>
<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"Use the secure link to share your observations.","audience":"teacher","design_system":"threadline-email-v1","safety_message":true,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='teacher_questionnaire_invitation' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$We would like to hear from you$tl$,$tl$We would like to hear from you

Your care team would like to know how things are going for you. There are no right or wrong answers.

Use the secure link your care team gave you. A parent or another adult can help if you would like.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">We would like to hear from you</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your care team would like to know how things are going for you. There are no right or wrong answers.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Use the secure link your care team gave you. A parent or another adult can help if you would like.</p>


<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":false,"preheader":"A few questions about how things are going.","audience":"child","design_system":"threadline-email-v1","safety_message":true,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='child_participation_invitation' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Reset your Threadline password$tl$,$tl$Reset your password

We received a request to reset your Threadline password.

Choose a new password: {{action_url}}

This secure link can be used once and will expire. If you did not request this, you can ignore this email.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Reset your password</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">We received a request to reset your Threadline password.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Choose a new password</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">This secure link can be used once and will expire. If you did not request this, you can ignore this email.</p>
<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"Use the secure link to choose a new password.","audience":"account","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='password_recovery' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Confirm your email address$tl$,$tl$Confirm your email address

Please confirm your email address to finish setting up your Threadline account.

Confirm email: {{action_url}}

This secure link can be used once and will expire. If you did not create an account, you can ignore this email.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Confirm your email address</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Please confirm your email address to finish setting up your Threadline account.</p>
<table role="presentation" cellspacing="0" cellpadding="0" border="0" style="margin:22px 0 8px;"><tr><td align="center" bgcolor="#108560" style="border-radius:12px;background:#108560;"><a href="{{action_url}}" target="_blank" style="display:inline-block;padding:14px 26px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;font-weight:600;line-height:20px;color:#ffffff;text-decoration:none;border-radius:12px;">Confirm email</a></td></tr></table><p style="margin:0 0 18px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:13px;line-height:1.5;color:#52635d;">If the button does not work, copy this link into your browser:<br><a href="{{action_url}}" style="color:#108560;word-break:break-all;">{{action_url}}</a></p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:14px;line-height:1.55;color:#52635d;">This secure link can be used once and will expire. If you did not create an account, you can ignore this email.</p>
<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":true,"preheader":"One quick step to finish setting up your account.","audience":"account","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='email_verification' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$Your account has been updated$tl$,$tl$Your account has been updated

A change has been made to your Threadline account.

To review this change, sign in directly at monitor.threadline.com.au.

If you don't recognise this change, please contact us at support@threadline.com.au.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Your account has been updated</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">A change has been made to your Threadline account.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">To review this change, sign in directly at monitor.threadline.com.au.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">If you don't recognise this change, please contact us at <a href="mailto:support@threadline.com.au" style="color:#108560;">support@threadline.com.au</a>.</p>


<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":false,"preheader":"Review this change by signing in directly.","audience":"account","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='account_security_notice' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'email',3,display_name,purpose,$tl$We have received your account closure request$tl$,$tl$Account closure requested

We have received a request to close your Threadline account.

Your access stays the same while we review it. We will email you with the outcome.

If you did not make this request, please contact us at support@threadline.com.au.

The Threadline team
$tl$,$tl$<h1 style="margin:16px 0 16px;font-family:Fraunces, Georgia, 'Times New Roman', serif;font-weight:400;font-size:26px;line-height:1.25;color:#0b4636;">Account closure requested</h1>

<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">We have received a request to close your Threadline account.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">Your access stays the same while we review it. We will email you with the outcome.</p>
<p style="margin:0 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">If you did not make this request, please contact us at <a href="mailto:support@threadline.com.au" style="color:#108560;">support@threadline.com.au</a>.</p>


<p style="margin:22px 0 14px;font-family:Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;font-size:16px;line-height:1.6;color:#1f2937;">The Threadline team</p>$tl$,mandatory,$tl${"clinical_content":false,"single_action":false,"preheader":"Your access stays the same while we review the request.","audience":"account","design_system":"threadline-email-v1","safety_message":false,"editorial_style":"threadline-v3"}$tl$::jsonb
from public.communication_templates where template_key='account_closure_requested' and channel='email' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',3,display_name,purpose,'',$tl$Threadline: Your care team has invited you. Check your email for the secure link. Do not reply with health information.$tl$,'',mandatory,'{"clinical_content":false,"max_units":1,"editorial_style":"threadline-v3"}'::jsonb
from public.communication_templates where template_key='family_invitation' and channel='sms' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',3,display_name,purpose,'',$tl$Threadline: A student questionnaire is ready. Use the secure link sent to you. Do not reply with student information.$tl$,'',mandatory,'{"clinical_content":false,"max_units":1,"editorial_style":"threadline-v3"}'::jsonb
from public.communication_templates where template_key='teacher_questionnaire_invitation' and channel='sms' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',3,display_name,purpose,'',$tl$Threadline: A questionnaire is ready, due {{due_date}}. Sign in at monitor.threadline.com.au to begin. Do not reply.$tl$,'',mandatory,'{"clinical_content":false,"max_units":1,"editorial_style":"threadline-v3"}'::jsonb
from public.communication_templates where template_key='measurement_request' and channel='sms' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',3,display_name,purpose,'',$tl$Threadline reminder: Your questionnaire is due {{due_date}}. Sign in at monitor.threadline.com.au to continue.$tl$,'',mandatory,'{"clinical_content":false,"max_units":1,"editorial_style":"threadline-v3"}'::jsonb
from public.communication_templates where template_key='measurement_reminder_upcoming' and channel='sms' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',3,display_name,purpose,'',$tl$Threadline reminder: Your questionnaire is still waiting. Sign in at monitor.threadline.com.au or contact your care team.$tl$,'',mandatory,'{"clinical_content":false,"max_units":1,"editorial_style":"threadline-v3"}'::jsonb
from public.communication_templates where template_key='measurement_reminder_overdue' and channel='sms' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',3,display_name,purpose,'',$tl$Threadline: Your child's review is on {{review_date}}. Check monitor.threadline.com.au for anything to complete beforehand.$tl$,'',mandatory,'{"clinical_content":false,"max_units":1,"editorial_style":"threadline-v3"}'::jsonb
from public.communication_templates where template_key='clinical_review_reminder' and channel='sms' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',3,display_name,purpose,'',$tl$Threadline: Your clinician has shared a review summary. Sign in at monitor.threadline.com.au to read it.$tl$,'',mandatory,'{"clinical_content":false,"max_units":1,"editorial_style":"threadline-v3"}'::jsonb
from public.communication_templates where template_key='family_summary_available' and channel='sms' and version=2
on conflict (template_key,channel,version) do nothing;

insert into public.communication_templates(template_key,channel,version,display_name,purpose,subject_template,body_template,html_template,mandatory,content_policy)
select template_key,'sms',3,display_name,purpose,'',$tl$Threadline: Your account has been updated. Sign in directly at monitor.threadline.com.au. Contact support if it was not you.$tl$,'',mandatory,'{"clinical_content":false,"max_units":1,"editorial_style":"threadline-v3"}'::jsonb
from public.communication_templates where template_key='account_security_notice' and channel='sms' and version=2
on conflict (template_key,channel,version) do nothing;

commit;
