# Phase 7.2 end-to-end journey verification

Date: 26 November 2026

Each journey below uses persistent Supabase services and patient-scoped RLS. Browser tests confirm presentation and interaction. Service tests confirm stored state, audit evidence and negative access paths. All identities and patient records are synthetic.

| # | Journey | Persistent verification |
|---:|---|---|
| 1 | New clinician registration and approval | Verified: registration metadata, pending state, administrator decision and restricted pre-approval access |
| 2 | Independent family registration and monitoring | Verified: family-created Anika record uses family-independent mode and is hidden from unrelated clinicians |
| 3 | Clinician-created patient and family invitation | Verified: email-bound patient invitation accepted by the family account |
| 4 | Multiple authorised care team members | Verified: patient-scoped clinician relationship and revocation model, without practice-wide access |
| 5 | Synthetic SNAP ecosystem measurement import | Verified: Measurement Exchange 1.0 imports interim SWAN with source and scoring provenance, without calling it SNAP-5 |
| 6 | Synthetic Navigator Evidence Package import | Verified: Evidence Package 1.0 preview, exact match, immutable source snapshot, normalised items and audit |
| 7 | Baseline establishment | Verified: historical evidence remains distinct until clinician-confirmed baseline creation |
| 8 | Measurement planning and scheduling | Verified: versioned plan, occasions, due dates, cancellation and reminder records |
| 9 | Parent measurement completion | Verified: persistent responses, explicit missing states, automatic save, resume and submission |
| 10 | Account-free teacher participation | Verified: scoped collection token, informed entry, resume, submit and post-submit lock |
| 11 | Child-perspective collection | Verified at workflow level: scope, assent, assistance and sharing metadata; content activation remains clinically gated |
| 12 | Medication and intervention recording | Verified: immutable source records with append-only correction mechanisms |
| 13 | Physical health recording and growth charts | Verified: factual measurements plus pinned descriptive CDC height, weight and BMI methods |
| 14 | Treatment tolerability monitoring | Verified: factual Threadline-authored observations, no causal attribution or unapproved instrument score |
| 15 | Personalised goal tracking | Verified: goals and progress remain distinct from standardised scores |
| 16 | Everyday family observations | Verified: dated family observations preserve source and visibility |
| 17 | Longitudinal measurement exploration | Verified: compatible series and informants remain separate with response drill-down |
| 18 | Clinical review preparation | Verified: frozen source snapshot, missing information and configurable sections |
| 19 | Clinical review completion | Verified: resumable sections, findings, decisions and audit |
| 20 | Care plan updates | Verified: immutable approved versions and amendment lineage |
| 21 | Professional report generation | Verified: source-linked clinical and family PDFs generated from actual snapshots |
| 22 | Clinician approval and family-sharing boundaries | Verified: audience approval is separate from explicit family sharing |
| 23 | Synthetic HealthLink transmission | Verified: approved PDF in REF^I12-shaped message, simulated transport clearly labelled |
| 24 | Positive and negative acknowledgement handling | Verified: AA, AE, AR, missing acknowledgement, retries, deduplication and audit |
| 25 | Evidence Library exploration | Verified: searchable reviewed references, mappings, provenance, limitations and export |
| 26 | Contextual scientific explanations | Verified: concise progressive disclosure with reviewed reference links |
| 27 | Account and notification preference management | Verified: profile, notification channels, suspension, revocation, closure request and suppression rules |

The child-perspective row is verified as an account-free collection capability, not as permission to deploy invented content. Any actual child instrument or clinical protocol remains gated by approved content, consent, assent and safeguarding.

The final live regression executes the phase-specific service suites for authentication, Phase 3, Phase 4, Phase 5, Phase 5.1, Phase 5.2, Phase 5.3, Phase 6, Phase 7.1 and Phase 7.2. Detailed outputs and deployment identifiers are recorded in the completion report.
