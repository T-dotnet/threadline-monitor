# Phase 5.3 completion report

Date: 26 November 2026

Status: implemented, migrated, deployed and verified in the private synthetic demonstrator. Production communication delivery remains deliberately locked. Phase 6 has not commenced.

## Outcome

Phase 5.3 adds a persistent, versioned communications foundation for Monitor without adding new clinical navigation or expanding the product into marketing automation. It also completes the authorised Phase 5.2 report workflow refinements and establishes automated engineering quality gates.

The live private demonstrator remains available at:

`https://threadline-monitor-private.oliver-136.workers.dev`

The intended custom domain remains `monitor.threadline.com.au`. Cloudflare cannot yet infer the zone for that route, so the workers.dev address remains the verified access point.

Release identifiers:

- Phase 5.3 implementation commit: `801bcffed0a79aa5ac5de2be9cb33fab2e887662`
- Phase 5.3 completion and channel-limit hardening commit: `9dcf8c8b8c02061bf9185f95511836e07dd9aeed`
- Dispatch-attempt quota hardening commit: `846b471e92f643e1a29989e550245fcd238a6816`
- Cloudflare Worker version: `51de9032-4a72-46c5-8189-1163ba619585`

## Implemented communications functionality

- Versioned catalogue of 18 transactional email templates and 8 concise SMS templates.
- Branded accessible HTML email previews with plain-text alternatives.
- Persistent notification preferences, channel availability, reminder controls, consent timestamps, suspension controls and time-zone data.
- Event-triggered and scheduled queueing for account events, invitations, measurement requests, upcoming and overdue reminders, clinical review reminders and report availability.
- Repeat-safe idempotency, controlled retries, delivery attempts, failure records and workflow cancellation.
- Automatic suppression of reminders when a request is completed, cancelled or expired.
- Minimal operational history that masks recipients and does not store unrestricted clinical message content.
- Restricted test allowlist, separate daily email and SMS limits, synthetic delivery mode and an immutable production delivery lock.
- Administrative template previews, provider status, environment controls and delivery history.
- SMTP2GO AU email and SMS transport interfaces in the Cloudflare Worker. Provider credentials are never exposed to the browser or stored in the application database.
- Sensitive-term rejection for ordinary outbound content and a one-unit SMS limit.

No marketing, promotional campaigns or unrestricted questionnaire authoring were introduced.

## Email and SMS examples

Representative email subject:

`A measurement is ready in Threadline Monitor`

Representative email body:

`A new measurement request is available. Sign in to Threadline Monitor to review and complete it. Threadline Monitor is not an emergency or continuously monitored service.`

Representative SMS:

`Threadline Monitor: a measurement is ready. Open your secure link to continue. This service is not monitored for emergencies.`

Ordinary messages exclude patient names, diagnoses, medication details, scores, findings and treatment information.

## Phase 5.2 refinements

- Integrated clinician review completion and approval can approve both report artifacts together.
- The family summary can be deferred while the clinical report is approved.
- Approval and sharing remain separate actions with separate audit records.
- Family access now requires explicit sharing and does not arise automatically from approval.
- Clinical PDFs include total page counts, draft watermarks and amendment banners.
- Family PDFs exclude evidence bibliography and internal record identifiers.
- Searchable text, logical draw order, accessible contrast and chart descriptions are retained.
- Formal PDF/UA certification remains a production-readiness assessment, not a current claim.
- Raw blood pressure and heart-rate trajectories are retained without unsupported interpretation.

## SMTP2GO status

| Item | Verified status |
|---|---|
| Account | Existing Threadline account, hosted in Australia |
| Plan | Starter 10K, USD $15 per month, owner-approved and active |
| Email allowance | 10,000 per month, then USD $1.20 per additional thousand |
| Activity retention | 30 days |
| Verified sender domains | `threadline.com.au` and `snap5.org`; Monitor will use only `threadline.com.au` |
| AU API | Available at `https://au-api.smtp2go.com/v3` |
| SMS | Available; Australian price displayed as USD $0.05 per message unit |
| Webhooks | Up to 10; existing Navigator webhook retained and unchanged |
| Monitor API key | Dedicated key created with only email and SMS send permissions and a 25-email-per-day rate limit |
| Worker secret | `SMTP2GO_API_KEY` verified present; value is not stored in Git, Supabase or local files |
| Application email limit | 25 email dispatch attempts per Australia/Sydney calendar day, including failures and retries |
| Application SMS limit | 5 single-unit SMS dispatch attempts per Australia/Sydney calendar day, including failures and retries; no more than USD $0.25 daily at the currently displayed rate |
| Direct-send endpoint | Disabled unless a separate explicit Worker flag is enabled; that flag is absent from the deployed configuration |
| Monitor webhook | Deferred until the independent callback endpoint is implemented |
| External delivery | Disabled |

Australian SMTP2GO hosting and AU API targeting do not establish end-to-end Australian data residency. Cloudflare connection handling, DNS, recipient services, mobile networks, provider subprocessors, backups, support access and recipient devices can involve other locations.

Before any external test, Monitor still requires confirmation of Australian SMS sender identification, a separate callback endpoint and webhook secret, a Worker-side synthetic recipient allowlist and explicit authorisation for each synthetic test recipient.

## Verification results

### Automated application checks

| Check | Result |
|---|---|
| TypeScript | Passed |
| Production build | Passed |
| Unit and component tests | 59 of 59 passed across 14 files |
| Coverage baseline | Passed |
| Statements | 29.49% |
| Branches | 23.60% |
| Functions | 23.47% |
| Lines | 36.84% |
| Production dependency audit | No known vulnerabilities found |
| Repository quality gate | Passed |

The build retains one advisory for the lazily loaded `fontkit` report-generation chunk at approximately 711 kB. It is excluded from the default application path and does not justify additional architecture at this stage.

### Live Phase 5.3 acceptance

The live acceptance script passed against the independent Monitor Supabase project and verified:

- Priya remains a synthetic patient.
- 18 email and 8 SMS templates persist in the database.
- Preferences persist and remain isolated by role and subject.
- Duplicate notification scheduling is prevented.
- Cancelled and completed workflows suppress subsequent reminders.
- Integrated report approval succeeds.
- Approval does not share either artifact automatically.
- Family sharing is an explicit audited action.
- Synthetic delivery mode is active and production is locked.
- Application limits are 25 email and 5 one-unit SMS dispatch attempts per Australia/Sydney calendar day. Failed attempts and retries consume quota.
- Provider credentials are recorded as configured, while delivery verification remains pending.
- Delivery attempts persist.
- Family access to administration records is denied.
- Clinicians cannot claim the administrative delivery queue.
- Administrators do not gain patient report access merely through administration status.
- Required audit actions are recorded.

No external email or SMS was sent during acceptance testing.

### Live browser verification

The deployed administrator experience was verified on 26 November 2026. The Communications section displayed:

- synthetic delivery active;
- email and SMS credentials recorded as configured but not delivery-verified;
- production delivery locked;
- the approved synthetic recipient allowlist;
- separate 25-email and 5-SMS daily limits;
- versioned template previews;
- masked delivery history with simulated and cancelled outcomes.

The email preview retained the official Threadline logo, a concise subject, accessible HTML and a plain-text alternative. The SMS preview contained 102 characters and remained one message unit. The refreshed screenshots replace the earlier Phase 5.3 captures and show the live configured provider state and per-channel application limits.

The captured live screenshots are retained at:

- `docs/reports/screenshots/phase53/communications-administration-desktop.png`
- `docs/reports/screenshots/phase53/communications-limits-desktop.png`
- `docs/reports/screenshots/phase53/email-template-preview-desktop.png`
- `docs/reports/screenshots/phase53/sms-template-preview-desktop.png`

The private gate, application authentication and administrator permissions remained active. The public root and application API rejected unauthenticated requests. `robots.txt` disallows indexing, and the deployment retains HSTS, CSP, no-store, no-referrer, frame-denial, MIME-sniffing and search-engine exclusion headers.

## Engineering quality gates and Sonar clarification

- GitHub Actions now runs install, quality validation, production dependency audit, coverage, TypeScript build and database tests where the required database environment is available.
- Coverage thresholds are explicit and set above the measured baseline so regressions fail the workflow.
- Secret-pattern, provenance, migration, source-size and benchmark-integrity checks are included in the repository quality gate.
- `sonar-project.properties` defines an independent Monitor project configuration.
- Sonar analysis is conditional on independent `SONAR_TOKEN` and `SONAR_HOST_URL` repository secrets.
- The reported passing quality gate is the existing repository validation suite only. It is not a formal SonarQube or SonarCloud result.
- No Sonar service, project, remote analysis or enforced Sonar quality gate was created in this phase.

Genuine findings were addressed. In particular, Zod was upgraded from 4.4.3 to 4.6.6 after the production dependency audit identified a high-severity advisory.

## Benchmark and planning integrity

All 269 canonical benchmark rows remain present.

| Status | Count |
|---|---:|
| Verified | 95 |
| Partial | 60 |
| Not started | 59 |
| Excluded | 33 |
| Deferred | 9 |
| Decision required | 12 |
| Blocked | 1 |

The permanent product, UX, architecture, security, data-residency, implementation, decision, reference and IP provenance records have been reviewed and remain consistent. This hardening adds no third-party code or visual asset requiring a new IP provenance entry. The approved report handover is preserved unchanged in restricted repository reference storage with its checksum and field mapping.

## Strategic alignment

- Radical simplicity: communications are contextual and administrative, with no new top-level clinical navigation.
- SNAP-5 ecosystem: the infrastructure remains instrument-independent and does not alter SNAP-5 identity, data or services.
- Research-led innovation: all clinical and communication behavior is versioned, traceable and governed.
- Seamless interoperability: event, status and provenance structures are provider-independent and ready for controlled integration, while standalone operation is preserved.

## Remaining dependencies and decisions

1. Confirm the Australian SMS sender identity and registration approach before external SMS activation.
2. Authorise named synthetic test recipients separately before any real email or SMS test.
3. Implement and verify an independent Monitor delivery-status callback before creating the Monitor webhook.
4. Provide or approve independent Sonar infrastructure and repository secrets if remote Sonar enforcement is required.
5. Resolve Cloudflare zone access for `monitor.threadline.com.au` before enabling the canonical custom domain.
6. Retain production communication delivery as locked until an explicit release decision.

Phase 6 remains unauthorised and has not commenced.
