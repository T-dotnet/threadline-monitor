# Navigator security, PDF bundling and reviewer access proposal

Date: 29 November 2026

Status: assessment and preparation complete; no Navigator upgrade or protected-file change made

## Outcome

Navigator currently resolves Next.js `16.4.1`. The package version is within the affected range for all seven advisories fixed in `16.4.5`. A source and configuration review found that none of the seven published exploit conditions is currently reachable in Navigator. This lowers immediate exposure in the private synthetic preview, but it does not remove the need to patch the known-vulnerable framework version.

The recommended correction is intentionally narrow:

1. update Navigator from Next.js `16.4.1` to `16.4.5`;
2. add the monorepo root as the Next.js output-file tracing root so Vercel can package the already-traced Chromium Brotli assets;
3. make no application, data, clinical, authentication or integration changes;
4. validate the change first in the existing isolated Vercel and Sydney Supabase environments.

`apps/navigator/next.config.ts` is a protected build-configuration surface. `CONTRIBUTORS.md` requires explicit Jesse approval before it is edited or committed. This proposal is therefore ready for Jesse, but no proposed change has been applied.

## Current evidence

| Item | Confirmed state |
| --- | --- |
| Navigator branch | `feat/monitor-evidence-export` |
| Navigator commit | `2c4f6eb1c33814be48836dac9cc0884c04de74bd` |
| Navigator remote branch | matches the local commit |
| Next.js | exact dependency `16.4.1` in `apps/navigator/package.json` |
| Hosted preview | `https://threadline-navigator-integration.vercel.app` |
| Vercel deployment | `dpl_HxEaTf48bYvfFDELTBim4QnEbjfF`, target `production`, region `syd1` |
| Vercel access | HTTP 307 without the protected bypass; HTTP 200 with the securely stored bypass |
| Cache Components | not enabled in `apps/navigator/next.config.ts` |
| Cache APIs | no `use cache` directives and no `unstable_cache` calls in Navigator source |
| Runtime | no Edge route runtime declarations; PDF and integration routes explicitly use Node.js |
| Next.js Proxy | defaults to Node.js in Next 16, confirmed in the installed framework documentation |
| Image Optimization | one `next/image` call site, limited to five fixed local JPEG paths |
| PDF traces | each of the four PDF route trace manifests contains all four `@sparticuz/chromium/bin` Brotli assets |
| Hosted cold PDF | failed because the Vercel function omitted the traced `bin` directory from the packaged monorepo dependency |
| Application worktrees | Navigator and Monitor were clean before this documentation preparation |

## Seven-advisory applicability assessment

The official Next.js release assigns High severity to GHSA-mfr8-8qww-v76h and Medium severity to the other six issues. The local production dependency audit identifies Navigator's `16.4.1` dependency as being in the affected range for every advisory.

| Advisory | Published trigger | Navigator evidence | Actual applicability |
| --- | --- | --- | --- |
| GHSA-mfr8-8qww-v76h | Cache Components, a public `use cache` function, `unstable_cache`, and a root parameter used for tenant separation | Cache Components is disabled. There are no `use cache` directives or `unstable_cache` calls. | Package affected, exploit path not present. |
| GHSA-vc7v-qv4w-wrv8 | Cache Components with nested public `use cache` functions that read root parameters | Cache Components is disabled and no `use cache` function exists. | Package affected, exploit path not present. |
| GHSA-rhh4-g77r-r9qj | Security-significant binary arguments passed to a shared `use cache` function | No `use cache` function exists. | Package affected, exploit path not present. |
| GHSA-vvgp-ww4w-46vf | Self-hosted `next start`, Cache Components enabled, and a qualifying fallback-shell route shape | Navigator is deployed as Vercel serverless functions, not self-hosted with `next start`. Cache Components is disabled. | Package affected, deployment and feature prerequisites absent. |
| GHSA-pc58-hwjq-p385 | A self-hosted application returns an attacker-controlled fetched `Response` unchanged behind a qualifying HTTP/1.1 reverse proxy | Navigator is Vercel-hosted. Source inspection found no `return fetch(...)` forwarding path. | Package affected, deployment and code prerequisites absent. |
| GHSA-f3mh-rxg3-f5g2 | An App Router Edge Route Handler or Pages Edge API sets a cookie with `NextResponse.cookies.set()` | Navigator has cookie setters in Node.js Proxy and a default Node.js Route Handler. It has no Edge Route Handlers. | Package affected, affected runtime absent. |
| GHSA-7qx7-33qx-rqx2 | An attacker-controlled image from a permitted source is processed by a native backend capable of decoding SVG | Navigator's only `next/image` surface receives one of five code-defined local `.jpg` paths. There are no remote image patterns, domains or `dangerouslyAllowSVG` setting. | Package affected, attacker-controlled image source absent. |

### Assessment conclusion

No advisory is currently assessed as exploitable through Navigator's implemented configuration. The framework remains known-vulnerable at the dependency level. Upgrade to `16.4.5` before expanding access beyond the tightly controlled preview. Do not enable Cache Components, add Edge cookie routes, add remote user-controlled image sources or introduce fetched-response forwarding without a fresh security review.

Authoritative references:

- Next.js November 2026 security release: <https://nextjs.org/blog/november-2026-security-release>
- Next.js output file tracing guidance: <https://nextjs.org/docs/app/api-reference/config/next-config-js/output>
- Vercel deployment protection: <https://vercel.com/docs/deployment-protection>
- Vercel Shareable Links: <https://vercel.com/docs/deployment-protection/methods-to-bypass-deployment-protection/sharable-links>

## Narrow security upgrade for Jesse

### Files to change

| File | Exact intended change |
| --- | --- |
| `apps/navigator/package.json` | change `"next": "16.4.1"` to `"next": "16.4.5"`; make no other dependency change |
| `pnpm-lock.yaml` | regenerate only the lock entries required by the Next.js patch update |
| `apps/navigator/next.config.ts` | add the monorepo `outputFileTracingRoot` described below |

No codemod is expected for this patch release. Any automated change outside these three files should stop the preparation and be reviewed rather than accepted automatically.

### Proposed `next.config.ts` change

Add the Node path import:

```ts
import path from "node:path";
import type { NextConfig } from "next";
```

Add one property to the existing `nextConfig` object:

```ts
const nextConfig: NextConfig = {
  outputFileTracingRoot: path.join(__dirname, "../.."),
  experimental: { useTypeScriptCli: false },
  outputFileTracingIncludes: {
    "/api/assessment/*/pdf": chromiumBin,
    "/api/children/*/report/pdf": chromiumBin,
    "/report/*/download": chromiumBin,
    "/report/*/complete-package/download": chromiumBin,
  },
};
```

Keep the existing `chromiumBin` route scoping and asset globs unchanged. Local Next.js trace manifests already contain `al2023.tar.br`, `chromium.br`, `fonts.tar.br` and `swiftshader.tar.br` for each PDF route. The missing configuration is the monorepo tracing boundary used when Vercel packages paths outside `apps/navigator`.

Do not switch to `@sparticuz/chromium-min`, host a runtime Chromium archive, change the renderer or add another service in the first correction. Those options introduce a new network dependency and are not required unless the minimal trace-root correction fails its hosted cold-start test.

If the minimal correction still omits the assets, the next narrowly scoped fallback for Jesse to consider is adding `serverExternalPackages: ["@sparticuz/chromium"]` in the same protected config, then repeating the entire cold-start gate. That fallback is not part of the initial recommended change.

## Required regression gate

Jesse's approved branch should pass all of the following before it can replace the accepted isolated preview:

1. Clean install with the frozen lockfile.
2. Navigator lint, TypeScript, content consistency, unit and production build checks.
3. Focused integration, authorisation, evidence filtering, sealed-package and clinician-report tests.
4. The full Navigator test set, with any existing unrelated failures compared explicitly to the recorded baseline rather than silently accepted.
5. A production dependency audit proving that Navigator no longer resolves an affected Next.js version. Other workspace applications must be reported separately and must not be mistaken for a Navigator failure.
6. Local trace inspection confirming four Chromium Brotli assets in every PDF route manifest.
7. A clean isolated Vercel deployment from the approved commit with no pre-populated PDF for a newly released synthetic assessment.
8. The first cold PDF request for that new release returns HTTP 200, `application/pdf`, valid PDF bytes and no missing-bin error in Vercel logs.
9. A second request returns the same approved artifact and checksum.
10. Public seal verification, original-document access and complete-package download continue to work.
11. The six-group hosted Navigator-to-Monitor acceptance suite passes against the two isolated Sydney projects.
12. A request without Vercel access still receives the deployment-protection redirect.

The current accepted cached PDF is not sufficient evidence for item 8. A new synthetic release is required so the first request must exercise cold serverless generation.

## Rollback

1. Keep deployment `dpl_HxEaTf48bYvfFDELTBim4QnEbjfF` available until the new isolated deployment is accepted.
2. If build, test or cold generation fails, do not promote the candidate alias.
3. Revert only the dependency, lockfile and tracing-root commit, restoring Next.js `16.4.1` and the prior config.
4. Redeploy commit `2c4f6eb1c33814be48836dac9cc0884c04de74bd`, or reassign the Vercel alias to the accepted deployment.
5. Do not alter either isolated database. The proposal needs no schema, data or secret change.
6. Re-run the Vercel 307 protection check and the hosted sign-in check after rollback.

## Expert reviewer access

Expert reviewers do not need membership of the Threadline Vercel team.

Use one Vercel Shareable Link for the accepted preview deployment. Shareable Links are available on all plans, and the Hobby plan permits one active link per account. The link bypasses only Vercel's outer deployment-protection challenge. It does not bypass Navigator's Supabase authentication, role checks, family authority, patient access controls or the Monitor transfer authorisation.

Operational controls:

1. Keep Vercel Authentication enabled.
2. Create the link from the accepted deployment's Share dialog by selecting `Anyone with the link`.
3. Distribute the generated link only through the controlled reviewer invitation process. Do not publish it in Git, reports or public materials.
4. Give each reviewer a separate synthetic Navigator account with the minimum role and patient access required for the review.
5. Keep real data prohibited and retain the isolated Sydney database.
6. Revoke the Shareable Link by restoring `Only people with access` when the review window closes or if the link is disclosed.
7. Retain the automation bypass only for automated acceptance. Do not give that secret to reviewers.

An individually granted external Vercel access request is an alternative for one reviewer, but Hobby permits only one external user at a time. It is therefore unsuitable for Dave and a multi-person review team. Password Protection would add cost and is not required for this isolated expert review.

## Permitted isolated preparation completed

- inspected the actual dependency, config, routes, cookie setters, image sources and runtime declarations;
- ran a read-only production dependency audit and filtered the seven Navigator Next.js findings;
- verified the local Chromium trace manifests;
- verified current Vercel deployment identity, target, region and aliases;
- reverified HTTP 307 without bypass and HTTP 200 with the securely stored bypass without exposing the secret;
- prepared the exact change, regression and rollback specification;
- left Navigator source, protected components, Vercel configuration, Supabase projects and primary Monitor connectivity unchanged.

## Jesse decision

Approval is requested for one bounded Navigator security and packaging branch that changes only:

1. `apps/navigator/package.json`;
2. `pnpm-lock.yaml`;
3. protected `apps/navigator/next.config.ts`.

The branch would be tested and deployed only to the isolated preview. It would not merge to Navigator `main`, alter Jesse's existing Vercel project or connect primary Monitor without later approvals.

## Friction, improvements and evaluation cases

The observed packaging failure is an observability and monorepo-bundling gap: local trace manifests contain the correct assets, but the hosted package excludes paths above the Next.js project root. The proposed trace-root setting makes that boundary explicit. The deterministic regression case is a new synthetic release whose first hosted PDF request must succeed before any cache exists.

Open questions are limited to Jesse's approval of the protected config change and whether he prefers the Navigator-only Next.js patch or a separately governed workspace-wide Next.js alignment. This proposal recommends the Navigator-only patch because it is the smallest change needed for the accepted preview.
