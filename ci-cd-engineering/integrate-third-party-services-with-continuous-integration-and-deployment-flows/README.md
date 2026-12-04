# Task 7: Third-party integrations (SonarCloud + GHCR)

Integrates SonarCloud static analysis and Quality Gate enforcement into [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml) alongside GHCR image publishing.

## Configuration and gate behavior

- [sonar-project.properties](../../sonar-project.properties) scopes analysis to `apps/menu-api/app` and `apps/menu-api/tests`, reading `coverage.xml` produced by `coverage` in the `test` job.
- The `sonar` job runs `SonarSource/sonarcloud-github-action@v4` with `-Dsonar.qualitygate.wait=true` on PRs and `main` pushes; `build` depends on `[test, sonar]`, so a failed Quality Gate blocks image builds.
- Authentication uses `SONAR_TOKEN` in GitHub Actions Secrets, with SonarCloud Automatic Analysis disabled.
- Troubleshooting: if coverage drops on new code (< 80% on Sonar Way), add unit tests in `apps/menu-api/tests/`; if analysis conflicts with SonarCloud UI, verify Automatic Analysis is off.

## Outcome Artifacts checklist

- CI/CD configuration showing third-party service integrations: [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml), [evidence/sonar-config.png](evidence/sonar-config.png)
- Screenshots of SonarQube/SonarCloud analysis results in PR: [evidence/sonar-gate-pass.png](evidence/sonar-gate-pass.png)
- Screenshots of quality gate pass/fail scenarios: [evidence/sonar-gate-fail.png](evidence/sonar-gate-fail.png), [evidence/sonar-gate-pass.png](evidence/sonar-gate-pass.png), [evidence/sonar-dashboard.png](evidence/sonar-dashboard.png)
- Docker registry or artifact repository showing published artifacts with versions: [evidence/ghcr-published.png](evidence/ghcr-published.png)
- Pipeline execution logs showing third-party service calls: [evidence/sonar-logs.png](evidence/sonar-logs.png)
- Screenshots of PR status checks including third-party services: [evidence/sonar-gate-pass.png](evidence/sonar-gate-pass.png)
- Configuration files for third-party services (`sonar-project.properties`): [sonar-project.properties](../../sonar-project.properties)
- Short README documenting integrated services, purpose, interpreting results, and troubleshooting: this file

Previous: [Task 6](../integrate-feedback-loop-into-continuous-integration-and-deployment/) · Next: [Task 8](../../security/provision-and-manage-container-images-in-a-private-registry/)
