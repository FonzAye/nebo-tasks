# Task 8: Private container registry and repository security

Provisions a private AWS ECR repository (`nebo-p2-08-menu-api`) with immutable tags, scan-on-push, and least-privilege IAM/repository policies, alongside GitHub branch protection, Dependabot, CodeQL default setup, and secret push protection.

## Configuration

- `ecr.tf`, `variables.tf`, `outputs.tf`: private ECR repo (`IMMUTABLE`, `scan_on_push = true`), 50-image retention lifecycle rule (`tagStatus = "tagged"`, `tagPatternList = ["*"]`, keeping the last 50 tagged images while preserving untagged child manifests), and pull-only policy for `nebo-p2-04-ec2-role`. ECR push is granted to the Task 9 OIDC dev role ([oidc.tf](../implement-security-controls-for-ci-cd-pipelines/oidc.tf)); the old static-user push policy was removed.
- [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml) idempotently mirrors the GHCR digest to ECR via `docker buildx imagetools create` (failing on digest conflict); [p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml) deploys Prod from ECR.
- [dependabot.yml](../../.github/dependabot.yml) covers `pip`, `docker`, `terraform`, and `github-actions` weekly with vulnerability alerts and automated security fixes enabled; CodeQL default setup, secret scanning, push protection, and `main` branch protection (`test`, `sonar`, `CodeQL`, `trivy`, `build`, `enforce_admins: true`, 0 approvals for solo maintainer) protect the repository.
- Vulnerability response: ECR `scan_on_push` records baseline OS CVEs on `python:3.11-slim` (`13 HIGH, 6 MEDIUM, 1 LOW, 1 UNDEFINED` on child manifest `sha256:40b500df...` behind `1.4.0`); Critical-only pipeline gating is enforced in Task 9 via Trivy (accepted lab risk, owner `FonzAye`, 2026-12-06: base-image OS CVEs have no app-level fix and are tracked via Dependabot base-image updates).

## Outcome Artifacts checklist

- Repository security settings configuration: [evidence/codeql-dependabot.png](evidence/codeql-dependabot.png)
- RBAC role assignments: [evidence/rbac-roles.png](evidence/rbac-roles.png)
- Branch protection rules: [evidence/branch-protection.png](evidence/branch-protection.png)
- Screenshots of security scanning results: [evidence/codeql-dependabot.png](evidence/codeql-dependabot.png), [evidence/secret-push-protection.png](evidence/secret-push-protection.png)
- Dependency update PRs or evidence: [dependabot.yml](../../.github/dependabot.yml), [evidence/dependabot-evidence.png](evidence/dependabot-evidence.png)
- `.gitignore` file configured: [../../.gitignore](../../.gitignore)
- Container registry access policies: [ecr.tf](ecr.tf), [evidence/ecr-config.png](evidence/ecr-config.png), [evidence/rbac-roles.png](evidence/rbac-roles.png)
- Container image scan results: [evidence/ecr-scan-results.png](evidence/ecr-scan-results.png)
- Short README documenting security features enabled, vulnerability management process, and secure development practices: this file

Previous: [Task 7](../../ci-cd-engineering/integrate-third-party-services-with-continuous-integration-and-deployment-flows/) · Next: [Task 9](../implement-security-controls-for-ci-cd-pipelines/)
