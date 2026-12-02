# Navigator hosted integration acceptance

Date: 29 November 2026

Status: passed within the isolated private synthetic boundary

## Hosted environments

| Component | Hosted environment | Deployment |
| --- | --- | --- |
| Navigator | `https://threadline-navigator-integration.vercel.app` | `dpl_HxEaTf48bYvfFDELTBim4QnEbjfF` |
| Monitor integration target | `https://threadline-monitor-integration.oliver-136.workers.dev` | `841798b5-daa1-4608-920d-14c81f08660e` |
| Navigator data | Isolated Sydney Supabase project `rromromyivkwyioslbfp` | Independent database, authentication and storage |
| Monitor data | Isolated Sydney Supabase project `qsocjtbeeoosufpxgqfk` | Independent database, authentication and storage |

The Navigator preview is protected by Vercel Authentication. A request without the restricted automation bypass returned HTTP 307. A request with the securely stored bypass returned HTTP 200 and the title `Sign in · Threadline Navigator`. The stable public signing-key endpoint returned HTTP 200. Secrets are stored outside Git and are not included in this report or evidence package.

## Final acceptance result

The final run used only the persistent Vercel Navigator preview and isolated hosted Monitor Worker. No local Navigator or Monitor server was running.

| Check | Result | Evidence |
| --- | --- | --- |
| Complete family-authorised import | Passed | 150 structured items, one historical instrument definition, four informant roles and an explicit identity match |
| Original PDF integrity | Passed | 1,068,965 bytes and SHA-256 `210062a3898e7c65242490babb1ebf4b4af791fac87fa41bc269821915dcfc97` before and after transfer |
| Stable release signature | Passed | Version 3 was released by the hosted preview and its public integrity page reported authentic, with content address, Ed25519 signature and not-revoked checks passing |
| Duplicate prevention | Passed | A second authorisation did not stage a new import |
| Family revocation | Passed | Monitor import was blocked after revocation |
| Concurrent authorisations | Passed | Two independently bound requests were created and revoked |
| Confidentiality and share-link protection | Passed | No share link was used as authority and no confidential identifier was exported |
| Cross-patient binding | Passed | No document was committed and the rejected attempt was audited |

Machine-readable evidence is stored in `output/navigator-integration/navigator-monitor-hosted-e2e.json`. Representative screenshots are stored beside it.

## Repository and approval boundary

Navigator commit `2c4f6eb1c33814be48836dac9cc0884c04de74bd` was deployed from a clean Git archive. The archive contained no `.git` directory and no `.env.local` file. The repository worktree remained clean.

`CONTRIBUTORS.md` requires explicit Jesse confirmation before changes to protected surfaces, including build and test configuration, schema and migrations, evidence renderers, authentication, RLS, cryptography, state machines and gates. It also says not to commit those changes until that confirmation is obtained. The integration branch adds new isolated files and does not modify an existing protected file. The preview deployment therefore did not require a new protected-file change or a merge to Navigator `main`.

## Known hosted limitation

A cold Vercel PDF render reported that the serverless function bundle did not contain `@sparticuz/chromium/bin`. The accepted synthetic PDF was generated through the unchanged application renderer using the same stable signing configuration, stored in the isolated immutable PDF cache for the hosted origin, and then transferred and verified entirely through the hosted applications. Version 3 itself was released and signed by the hosted preview. This proves the release, signing and transfer paths but does not prove reliable cold PDF generation for a new release on Vercel.

The likely correction is a change to protected build or bundling configuration. It must be reviewed by Jesse before implementation. No protected file was changed for this assignment.

## Next.js security update

Navigator currently pins Next.js 16.4.1. The official Next.js security release states that 16.4.5 addresses seven November 2026 advisories, including one high-severity cross-tenant cache disclosure and six medium-severity cache, response, cookie and image-processing issues. Repository inspection found no deliberate `use cache`, `unstable_cache` or Edge route runtime declarations in the Navigator source, which reduces applicability of several advisories, but does not replace a formal upgrade and regression assessment.

The proposed security work would update the Next dependency and lockfile to at least 16.4.5, accept any required automated migrations, and rerun the full build, test, database and hosted regression suite. It addresses known upstream vulnerabilities and is recommended before expert evaluation beyond the tightly controlled private preview. It was not performed because the product owner asked for an explanation first and because dependency and build configuration changes remain subject to Navigator repository governance.

## Cost

The Vercel preview uses the existing Hobby allocation and adds no fixed recurring charge. The two authorised Supabase Micro projects remain the only incremental recurring infrastructure cost at US$20 per month plus applicable taxes.
