# Task 9: CI/CD pipeline security controls

Replaces static AWS CI keys with environment-separated GitHub OIDC roles (`nebo-p2-09-github-oidc-dev` and `nebo-p2-09-github-oidc-prod`), stores `RESEND_API_KEY` in AWS Secrets Manager for Dev/Prod notifications, and adds a blocking Trivy `CRITICAL` image scan to [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml).

## Security controls

- `oidc.tf`, `variables.tf`, `outputs.tf`: GitHub OIDC provider plus two separate IAM roles (resolving Dev/Prod instance IDs at apply time by `tag:Name` via `data "aws_instances"`, so Task 4 must be applied first and Task 9 re-applied if an instance is replaced):
  - `nebo-p2-09-github-oidc-dev` (`StringEquals` on `repo:FonzAye@50902884/nebo-tasks@1478063647:ref:refs/heads/main`): ECR push/pull on `nebo-p2-08-menu-api`, `ssm:SendCommand` scoped to the `nebo-p2-04-dev` instance ARN, and `secretsmanager:GetSecretValue` on `nebo-p2-09-resend-api-key`.
  - `nebo-p2-09-github-oidc-prod` (`StringEquals` on `repo:FonzAye@50902884/nebo-tasks@1478063647:environment:prod`): ECR pull-only, `ssm:SendCommand` scoped to the `nebo-p2-04-prod` instance ARN, and `secretsmanager:GetSecretValue`.
- Secret management: `oidc.tf` provisions only the `aws_secretsmanager_secret` container (`recovery_window_in_days = 0` for clean lab teardown); the secret value is set out-of-band via `aws secretsmanager put-secret-value` so plaintext never enters Terraform state. `notify_pr_fail` keeps GitHub secret `RESEND_API_KEY` so PRs never request an AWS token; rotating the key requires updating both GitHub Secrets and Secrets Manager.
- Static IAM user `nebo-p2-04-ci-deploy` is deleted from Task 4's `main.tf` and `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` are removed from GitHub Secrets.
- Trivy (`aquasecurity/trivy-action@v0.36.0`) fails the `trivy` job on unfixed-filtered `CRITICAL` CVEs (`exit-code: "1"`). Baseline scan of `python:3.8-slim` fails with 9 `CRITICAL` findings, while Task 4's `python:3.11-slim` image passes. Third-party actions are pinned to release or major tags and updated by Dependabot.

## Outcome Artifacts checklist

- Pipeline configuration showing secret management integration (no plaintext secrets): [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml), [p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml)
- Secret management service configuration: [oidc.tf](oidc.tf), [evidence/secrets-manager.png](evidence/secrets-manager.png)
- IAM/service account configuration showing minimal permissions: [oidc.tf](oidc.tf), [evidence/oidc-policy.png](evidence/oidc-policy.png), [evidence/no-static-keys.png](evidence/no-static-keys.png)
- RBAC configuration for pipeline access: [../provision-and-manage-container-images-in-a-private-registry/evidence/branch-protection.png](../provision-and-manage-container-images-in-a-private-registry/evidence/branch-protection.png), [evidence/oidc-policy.png](evidence/oidc-policy.png)
- Security scanning integration in pipeline: [evidence/trivy-config.png](evidence/trivy-config.png) (captured at Task 9 `463987d`)
- Scan results and remediation evidence: [evidence/trivy-fail-baseline.png](evidence/trivy-fail-baseline.png), [evidence/trivy-pass.png](evidence/trivy-pass.png)
- Artifact repository access controls: [../provision-and-manage-container-images-in-a-private-registry/ecr.tf](../provision-and-manage-container-images-in-a-private-registry/ecr.tf)
- Audit logs for pipeline executions: [evidence/cloudtrail-audit.png](evidence/cloudtrail-audit.png)
- Short README documenting security architecture, secret management approach, scanning strategy, and security best practices: this file

Previous: [Task 8](../provision-and-manage-container-images-in-a-private-registry/)
