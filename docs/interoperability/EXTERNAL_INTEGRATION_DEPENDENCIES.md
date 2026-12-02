# External integration dependency register

Date: 27 November 2026
Status: Active dependency record; no live external integration is authorised

| Integration direction | Current capability | Missing dependency | Gate before live work |
|---|---|---|---|
| Evidence Package import | Monitor receiver, executable producer reference and signed local HTTP contract tests cover Evidence Package 1.0 with legacy 0.1 receiver compatibility | Supported external producer conformance and operational consent model | Supported producer contract, privacy and security review, owner approval |
| SNAP-5 and snap5.org | Monitor Measurement Exchange 1.0 receiver, executable producer reference and signed local HTTP tests use interim SWAN with explicit identity | Authoritative SNAP-5 definition, rights, supported producer and live interface | Product and consortium agreement as applicable, security review and owner approval |
| Navigator | Monitor Evidence Package 1.0 receiver and reference producer are executable. Navigator commit `692f4468edccf83340d978d9978218a675465763` has evidence and seal foundations but no supported Evidence Package producer | Separately authorised Navigator adapter and operational authorisation | Navigator contract owner, minimum-necessary data agreement, conformance tests and owner approval |
| HealthLink I1 Inform | Complete internal synthetic Secure Messaging workflow: synthetic directory, approved PDF, REF^I12-shaped message, encoded payload, validation, simulated acknowledgements, retries, amended-report lineage, delivery states and audit | Live HealthLink connectivity, supported format and identifiers, sandbox, security, commercial terms and compliance testing | Partner agreement, privacy and clinical workflow review, owner and spend approval |
| HealthLink I2 Contribute | Executable provider-independent Structured Review Return 1.0, signed local transfer tests, validation, duplicate and correction handling, plus persistent import foundation | Supported SmartForms interface, structured return and dual-filing capability confirmation | Validated SmartForms capability, conflict rules, sandbox and explicit submission contract |
| SMART on FHIR I3 Interact | Executable FHIR R4 internal mapping plus SMART 2.2 discovery, S256 PKCE, state, scopes, patient context and revocation tests | Vendor registration, coverage, target profiles, scopes, launch context and write capability | Supported target profiles, conformance testing, partner terms and owner approval |
| Canonical Monitor domain | Private Worker deployed on workers.dev | Cloudflare cannot infer the DNS zone for monitor.threadline.com.au | DNS zone access or delegation; separate from product development |

All integrations must preserve standalone operation, patient-scoped authority, least privilege, provenance, idempotency, audit and safe failure. No shared databases or credentials are permitted.
