# Foundations and Reference Pack v0.2 reconciliation

Date: 26 November 2026

Status: Phase 1 gate review required

## Outcome

The pack is additive and broadly consistent with the accepted Phase 0 findings. It strengthens the functional benchmark and exposes several Phase 1 acceptance gaps. It does not require changing the approved standalone architecture or the product's clinical boundary.

## Material conflicts and resolution

| Topic | Source position | Current resolution |
|---|---|---|
| Shared Thread architecture | Historical Monitor v0.5 describes Monitor as a view over an existing shared Thread record | Superseded by the owner's approved standalone Monitor infrastructure. Preserve continuity through versioned contracts and source identities, not shared tables or credentials |
| Phase 1 imports | Product decisions require working synthetic Evidence Package and measurement imports, while the earlier engineering plan placed the full import foundation in Phase 2 | Bring a narrow contract-safe import slice into Phase 1. It must include preview, explicit patient confirmation, checksum verification, exact subject match, idempotency, original snapshot retention, and audit |
| Instrument identity | Priya reference contains historical SNAP-IV; SNAP repository currently contains interim SWAN | Keep all identities and versions separate. Do not copy or relabel Priya responses. Use interim SWAN only under authorised reuse and keep scoring provisional |
| Design authority | A pinned Navigator theme was the Phase 0 source candidate | The live Threadline Style Guide is authoritative. Its current mid-green token is `#108560`; feature surfaces use asymmetric corners and elevation is restrained. Any copied Navigator token or component must be reconciled to the live guide and the audit in `THREADLINE_UI_AUDIT.md` |
| Functional scope | ADMiRE includes referral, diagnosis, prescribing, appointment, and medication management workflows | Monitor benchmarks ongoing MBC functions only. Referral triage, diagnosis, prescribing logic, treatment advice, billing, and appointment booking remain excluded |

## Material Phase 1 gaps

1. Authentication is not satisfied by a synthetic role picker. Phase 1 requires Supabase Auth sessions, lifecycle tests, and patient-scoped server enforcement.
2. Persistent data is not satisfied by browser storage. The accepted gate requires an independent Supabase project, migrations, RLS, and reload tests against the service boundary.
3. Consent and authority need explicit records. Guardian authority, clinician relationship, lead designation, revocation, purpose scope, and audit cannot be inferred from role alone.
4. Practice membership is an approved product capability but its Phase 1 timing is unresolved.
5. Evidence import must stage and confirm. A one-click direct import would conflict with the contract and patient-matching rules.
6. The Worker must expose the application API, not only static assets and health status. ADMiRE's API-first benchmark reinforces this requirement.
7. The concise patient overview needs a living-summary projection that can later include treatment history, symptoms, tolerability, physical health, goals, other services, missing evidence, and next action without overstating Phase 1 data.
8. Revoked and cross-patient access need executable RLS tests against Postgres. Structural SQL review alone is insufficient.
9. The current data-residency proposal needs Cloudflare processing and logging decisions. Sydney database hosting alone does not establish Australian data residency.
10. Digital exclusion, language access, mobile completion, accessibility, and non-digital fallback need explicit acceptance coverage, even where implementation is phased.
11. The Priya sample PDF includes historical SNAP-IV wording. Private-repository storage rights require confirmation before committing that original.

## ADMiRE 2026 benchmark coverage

| Benchmark function | Monitor treatment |
|---|---|
| Living case summary | Core concise patient overview, source-linked and role-scoped |
| Pre-review remote collection | Versioned requests and family or teacher collection in later collection phases |
| Longitudinal symptoms, side effects, physical health, and medication | Core future monitoring domains with separate series, exact versions, and treatment context |
| Automated questionnaire scoring | Only for authorised instrument definitions and deterministic scoring versions |
| Document reuse and automation | Source-linked review and report versions in later phases |
| Parent, patient, and teacher participation | Family shell now; child and scoped teacher flows remain phased |
| Referral, assessment, diagnosis, prescribing, and appointments | Intentionally excluded from Monitor scope |
| Alerts and guideline schedules | No clinical alerts or schedules until clinical ownership and Australian protocol review are complete |

The 2026 paper describes the platform's design and implementation, not a formal effectiveness evaluation. Monitor must not claim ADMiRE-equivalent outcomes or reproduce ADMiRE or Zendra software.

## Decisions required before Phase 1 resumes

1. Confirm whether optional practice membership is in Phase 1 or deferred.
2. Provide or approve the independent Supabase organisation and Sydney project, plus the Cloudflare account and required data-localisation configuration.
3. Confirm the synthetic demonstrator authentication policy, including whether clinician verification is simulated or implemented as an approval workflow.
4. Confirm whether the Priya sample PDF may be stored in the private repository despite the included historical SNAP-IV wording.

Other clinical protocol, licensing, privacy, safety, and regulatory questions remain release gates but do not block foundation engineering with synthetic data.
