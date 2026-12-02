# User onboarding and support

Status: private synthetic demonstrator, 26 November 2026

## Entry paths

The outer Cloudflare demonstration gate is separate from Monitor authentication. Behind it, users can sign in, request clinician access, create a family account, verify an email address, request password recovery and contact the named support channel shown on the entry screen.

Clinicians provide personal, contact, practice and professional registration details. Submission creates a pending access request. An administrator can approve, reject or suspend the account. Administrative approval grants demonstrator access only. It does not verify identity, qualifications or professional registration.

Families can register, create more than one synthetic child record, monitor independently, or accept a patient-specific invitation. An invitation grants only the stated relationship to the stated patient. Practice membership never grants patient access.

## First-use walkthrough

1. Verify the account email and complete profile details.
2. Clinicians wait for administrative approval. Families can create an independent synthetic child or accept an invitation.
3. Open Home for the next action, then open the patient record only when needed.
4. Use Measures for requests, responses, provenance and longitudinal views.
5. Use Care for treatment context, physical health, tolerability, goals and observations.
6. Use Settings for profile, notification preferences, practice context and account closure requests.

All records in the demonstrator must be synthetic. The application is not clinically approved and is not suitable for patient care.

## Lifecycle and support boundaries

- Email verification and password recovery use the independent Monitor authentication environment.
- Invitations expire and can be cancelled. Accepted relationships can be revoked.
- Closure is a reviewable request because immediate deletion could damage shared record provenance. Completion suspends access and revokes active relationships while retaining required audit evidence.
- Policy storage accepts only approved, effective, hashed versions. Placeholder policy text cannot be accepted.
- Notification events use the versioned Phase 5.3 catalogue. Delivery remains synthetic unless an exact allowlisted test recipient is separately authorised.

Before any live test delivery, the owner must approve each recipient address or phone number, confirm that it is synthetic-test appropriate, approve the message purpose, confirm the channel, and confirm that no patient-identifiable content will be sent.

## Production ownership still required

Name a support owner, support hours, response targets, escalation contact, privacy contact and safety contact before public launch. Final terms, privacy, consent, assent, complaints and retention wording remain Phase 7.4 work and must not be inferred from this guide.
