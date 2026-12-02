# Phase 7.5 release gate and decision register

Date: 26 November 2026

## Stage readiness

| Stage | Position | Remaining gate |
|---|---|---|
| Internal synthetic verification | Ready | Maintain private gate, synthetic accounts, CI and locked delivery |
| Private clinical and academic expert review | Conditionally ready | Reviewers must accept demonstrator restrictions; instrument content remains limited to authorised SWAN material; no patient-care claim |
| Independent usability evaluation | Conditionally ready | Use the frozen evaluation guide, obtain appropriate evaluation consent and keep findings separate from automated verification |
| Approved research | Not ready | Protocol, ethics, sponsor or institutional approvals, research consent, data management, statistical plan and accountable owners |
| Limited clinical pilot | Not ready | Clinical safety owner, regulatory and legal determination, approved policies, licensing, DPIA, penetration test, accessibility evidence, recovery exercise, support model and real-data hosting approval |
| Commercial release | Not ready | All pilot gates plus contracts, supplier assurance, live integration compliance, service levels, incident coverage, commercial licensing and release authority |

## Prioritised decisions

1. Appoint clinical safety, privacy, evidence, support, incident and supplier owners before any real-data or patient-care use.
2. Obtain specialist determination of the intended purpose and regulatory pathway, including Rule 4.6 and the amended CDSS exemption.
3. Resolve instrument display, scoring and external-review permissions family by family.
4. Approve legal policy text, consent and authority model, retention, safeguarding and account-closure rules.
5. Decide whether requirement 14.06 is an exact navigation count or a maximum navigation budget.
6. Approve the Sonar source-processing service and repository connection, or retain it as an explicit pre-pilot gate.
7. Approve proposed RPO and RTO, then authorise a paid isolated restore exercise when proportionate.
8. Resolve Cloudflare zone authority for `monitor.threadline.com.au` without transferring or changing unrelated Threadline services.
9. Approve independent accessibility, security and usability evaluation scope.
10. Re-engage HealthLink only at Phase 9.2 and approve every external communication recipient separately.

## Custom-domain owner procedure

The Worker already declares `monitor.threadline.com.au` as a custom-domain route. The active Cloudflare login can deploy the Worker but does not have authority for the parent `threadline.com.au` zone.

An authorised parent-zone administrator should:

1. Verify that `threadline.com.au` is in the intended Cloudflare account and record the zone ID without moving nameservers.
2. Grant the deployment identity least-privilege access to Workers Routes, Workers Scripts and DNS edit for this zone, or have the administrator attach the existing `threadline-monitor-private` Worker directly.
3. Confirm no existing `monitor` DNS record or Worker route would be overwritten.
4. Add the custom domain through Workers and Pages, Custom Domains, using the existing Worker. Let Cloudflare create the required DNS record and certificate.
5. Verify HTTPS, HSTS, private-gate 401 behaviour, authenticated redirect, Supabase allowed redirect URL, `robots.txt` and `X-Robots-Tag`.
6. Do not change the apex, nameservers, mail records, SNAP-5 routes or Navigator routes.

## Delivery controls

SMTP2GO remains in synthetic mode at the Worker. Production delivery is false, recipients must be allowlisted in restricted-test mode, content is screened, and application-level daily email and SMS limits supplement provider limits. No external message was authorised in Phase 7.5. Live HealthLink remains deferred to Phase 9.2.

## Phase 7.5D release position

Phase 7.5D closes the independently achievable engineering findings identified by the supplied assurance packs within the private synthetic demonstrator boundary. It does not change the stage positions above.

The following matters remain reserved for specialist or owner judgement:

1. final intended purpose and Australian regulatory pathway;
2. instrument-family licensing, reproduction, scoring and clinical-release approval;
3. clinical safety, evidence, privacy, incident, support, accessibility and supplier owner appointments;
4. child authority, consent, retention, record custody and account-closure rules;
5. penetration testing, independent accessibility assessment and human usability evaluation;
6. approved RPO and RTO followed by an authorised isolated restore exercise;
7. production data-residency and supplier assurance decisions;
8. historical approved reports without exact stored artifacts, which require approved amendments rather than silent regeneration;
9. live integration, external communication and public-release authority.

No Phase 7.6 work is authorised by this position.
