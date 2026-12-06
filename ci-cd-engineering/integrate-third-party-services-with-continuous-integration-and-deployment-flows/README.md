# Task 7: Third-party integrations (SonarCloud + GHCR)

Integrates SonarCloud static analysis and Quality Gate enforcement into [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml) alongside GHCR image publishing.

## Configuration and gate behavior

- [sonar-project.properties](../../sonar-project.properties) scopes analysis to `apps/menu-api/app` and `apps/menu-api/tests`, reading `coverage.xml` produced by `coverage` in the `test` job.
- The `sonar` job runs `SonarSource/sonarqube-scan-action@v8.5.1` with `args: -Dsonar.qualitygate.wait=true` on PRs and `main` pushes; `build` depends on `[test, sonar]`, `trivy` scans the built image tarball before `publish` pushes to GHCR/ECR, and `deploy_dev` depends on `publish`, so a failed Quality Gate blocks image builds and a failed scan blocks publishing and deployment.
- Sonar Way checks New Code (>= 80% coverage, 0 new vulnerabilities/bugs, <= 3% duplication) and posts failing conditions in PR decoration and scan logs. Passing runs publish `ghcr.io/fonzaye/menu-api` tagged `sha-<short>`, `latest`, and semver (`X.Y.Z` via `imagetools` on release).
- If coverage fails on new code, add unit tests in `apps/menu-api/tests/`; if analysis conflicts with SonarCloud UI, verify Automatic Analysis is disabled. Authentication uses `SONAR_TOKEN` in Actions and Dependabot Secrets.

## Outcome Artifacts checklist

- CI/CD configuration showing third-party service integrations: [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml), [evidence/sonar-config.png](evidence/sonar-config.png) (captured at Task 7)
- Screenshots of SonarQube/SonarCloud analysis results in PR: [evidence/sonar-gate-pass.png](evidence/sonar-gate-pass.png)
- Screenshots of quality gate pass/fail scenarios: [evidence/sonar-gate-fail.png](evidence/sonar-gate-fail.png), [evidence/sonar-gate-pass.png](evidence/sonar-gate-pass.png), [evidence/sonar-dashboard.png](evidence/sonar-dashboard.png)
- Docker registry or artifact repository showing published artifacts with versions: [evidence/ghcr-published.png](evidence/ghcr-published.png)
- Pipeline execution logs showing third-party service calls: [evidence/sonar-logs.png](evidence/sonar-logs.png)
- Screenshots of PR status checks including third-party services: [evidence/sonar-gate-pass.png](evidence/sonar-gate-pass.png)
- Configuration files for third-party services (`sonar-project.properties`): [sonar-project.properties](../../sonar-project.properties)
- Short README documenting integrated services, purpose, interpreting results, and troubleshooting: this file

Previous: [Task 6](../integrate-feedback-loop-into-continuous-integration-and-deployment/) · Next: [Task 8](../../security/provision-and-manage-container-images-in-a-private-registry/)
