# Task 8: Private container registry and repository security

Provisions a private AWS ECR repository (`nebo-p2-08-menu-api`) with immutable tags, scan-on-push, and least-privilege IAM/repository policies, alongside GitHub branch protection, Dependabot, CodeQL default setup, and secret push protection.

## Configuration

- `ecr.tf`, `variables.tf`, `outputs.tf`: private ECR repo (`IMMUTABLE`, `scan_on_push = true`), 7-day untagged / 10-image lifecycle policy, pull-only policy for `nebo-p2-04-ec2-role`, and push policy for CI.
- [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml) mirrors the built GHCR digest into ECR via `docker buildx imagetools create` so GHCR and ECR share identical digests; [p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml) deploys Prod from ECR.
- [dependabot.yml](../../.github/dependabot.yml) schedules weekly pip and GitHub Actions updates; CodeQL default setup, secret scanning, push protection, and `main` branch protection (`test`, `sonar`, CodeQL, `enforce_admins: true`, 0 approvals for solo maintainer) protect the repository.
- Vulnerability response: scan-on-push and Dependabot findings are triaged in PRs; Critical/High findings block promotion until patched or mitigated.

## Outcome Artifacts checklist

- Repository security settings configuration: [evidence/codeql-dependabot.png](evidence/codeql-dependabot.png)
- RBAC role assignments: [evidence/rbac-roles.png](evidence/rbac-roles.png)
- Branch protection rules: [evidence/branch-protection.png](evidence/branch-protection.png)
- Screenshots of security scanning results: [evidence/codeql-dependabot.png](evidence/codeql-dependabot.png), [evidence/secret-push-protection.png](evidence/secret-push-protection.png)
- Dependency update PRs or evidence: [dependabot.yml](../../.github/dependabot.yml), [evidence/ecr-config.png](evidence/ecr-config.png)
- `.gitignore` file configured: [../../.gitignore](../../.gitignore)
- Container registry access policies: [ecr.tf](ecr.tf), [evidence/rbac-roles.png](evidence/rbac-roles.png)
- Container image scan results: [evidence/ecr-scan-results.png](evidence/ecr-scan-results.png)
- Short README documenting security features enabled, vulnerability management process, and secure development practices: this file

Previous: [Task 7](../../ci-cd-engineering/integrate-third-party-services-with-continuous-integration-and-deployment-flows/) · Next: [Task 9](../implement-security-controls-for-ci-cd-pipelines/)
