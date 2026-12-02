# Sonar provisioning recommendation

Date: 26 November 2026

## Current state

The repository already contains `sonar-project.properties`, LCOV generation and a conditional GitHub Actions scan. No remote SonarQube or SonarCloud analysis result and no enforced Sonar quality gate have been verified. The passing quality gate is therefore the repository gate only: secret-pattern checks, Vitest with coverage thresholds, TypeScript build and production dependency audit.

## Recommendation

Prefer an existing Threadline private SonarQube service if one is already operated and approved. Create a dedicated `Threadline-Org_threadline-monitor` project, use a repository-scoped analysis token, import `coverage/lcov.info`, analyse pull requests and `main`, and require the Sonar quality gate before merge or deployment.

If no approved existing service exists, obtain owner approval before using SonarCloud or provisioning a new service. That decision must cover recurring cost, source-code processing location, retention, access roles, data-processing terms and repository connection permissions.

Initial enforcement should use new-code quality as the ratchet while retaining the existing whole-repository coverage thresholds. Do not suppress valid findings or weaken thresholds to obtain a passing result. Suggested new-code conditions are no blocker or critical reliability issues, no high-severity security issues, reviewed security hotspots, duplication below the approved limit and meaningful coverage of changed safety-critical logic.

No new service, external source processing or recurring cost has been introduced in Phase 6.
