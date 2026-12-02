# Sonar setup and enforcement

Date: 26 November 2026

## Repository readiness

The repository provides:

- project key `Threadline-Org_threadline-monitor` and organisation `threadline-org`;
- TypeScript source and test scope;
- LCOV import from `coverage/lcov.info`;
- no production-code coverage exclusions other than the Vite entry point and static synthetic fixture data;
- a conditional GitHub Actions scan after tests and before build completion.

No formal Sonar analysis has been observed and no Sonar quality gate is currently enforced. The repository quality workflow is not represented as Sonar.

## Owner actions

1. Decide whether Threadline permits private source processing by an existing SonarQube service or SonarCloud and approve its processing location, retention, access roles and terms.
2. Create the independent project with key `Threadline-Org_threadline-monitor` inside the authorised Threadline organisation.
3. Add repository-scoped GitHub secrets `SONAR_TOKEN` and `SONAR_HOST_URL`. Use `https://sonarcloud.io` only if SonarCloud is explicitly approved.
4. Run the existing workflow on a branch and inspect reliability, security, hotspots, maintainability, duplication and LCOV ingestion.
5. Review every security hotspot and do not suppress a genuine finding merely to pass.
6. Set a new-code quality gate first: no blocker or critical reliability issue, no high-severity security issue, all security hotspots reviewed, duplication within the approved limit and meaningful changed-code coverage.
7. Make the Sonar check required in branch protection only after one clean baseline run confirms the correct project and paths.

No service was provisioned because external source processing and any recurring cost require owner approval.
