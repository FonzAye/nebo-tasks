# Task 9: CI/CD pipeline security controls

Replaces static AWS CI keys with GitHub OIDC (`nebo-p2-09-github-oidc`), stores `RESEND_API_KEY` in AWS Secrets Manager for Dev/Prod notifications, and adds a blocking Trivy `CRITICAL` image scan to [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml).

## Security controls

- `oidc.tf`, `variables.tf`, `outputs.tf`: GitHub OIDC provider and `nebo-p2-09-github-oidc` role whose trust policy is scoped to `repo:FonzAye/nebo-tasks:ref:refs/heads/main`, `refs/tags/v*`, and `environment:prod`. Role permissions are scoped to `nebo-p2-08-menu-api` ECR, `ssm:SendCommand` on `i-0c92dd6c6b4ef831c`/`i-049010ea4dcb93a6d` (`AWS-RunShellScript`), and `secretsmanager:GetSecretValue` on `nebo-p2-09-resend-api-key`.
- Static IAM user `nebo-p2-04-ci-deploy` is deleted from Task 4's `main.tf` and `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` are removed from GitHub Secrets (`notify_pr_fail` keeps GitHub secret `RESEND_API_KEY` so PRs never request an AWS token).
- Trivy (`aquasecurity/trivy-action@v0.36.0`) fails the `trivy` job on unfixed-filtered `CRITICAL` CVEs (`exit-code: "1"`). Baseline scan of the fork's original `ubuntu:18.04` Dockerfile fails with `CRITICAL` findings, while Task 4's `python:3.11-slim` image passes.

## Outcome Artifacts checklist

- Pipeline configuration showing secret management integration (no plaintext secrets): [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml), [p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml)
- Secret management service configuration: [oidc.tf](oidc.tf), [evidence/secrets-manager.png](evidence/secrets-manager.png)
- IAM/service account configuration showing minimal permissions: [oidc.tf](oidc.tf), [evidence/oidc-policy.png](evidence/oidc-policy.png), [evidence/no-static-keys.png](evidence/no-static-keys.png)
- RBAC configuration for pipeline access: [../provision-and-manage-container-images-in-a-private-registry/evidence/rbac-roles.png](../provision-and-manage-container-images-in-a-private-registry/evidence/rbac-roles.png)
- Security scanning integration in pipeline: [evidence/trivy-config.png](evidence/trivy-config.png)
- Scan results and remediation evidence: [evidence/trivy-fail-baseline.png](evidence/trivy-fail-baseline.png), [evidence/trivy-pass.png](evidence/trivy-pass.png)
- Artifact repository access controls: [../provision-and-manage-container-images-in-a-private-registry/ecr.tf](../provision-and-manage-container-images-in-a-private-registry/ecr.tf)
- Audit logs for pipeline executions: [evidence/cloudtrail-audit.png](evidence/cloudtrail-audit.png)
- Short README documenting security architecture, secret management approach, scanning strategy, and security best practices: this file

Previous: [Task 8](../provision-and-manage-container-images-in-a-private-registry/)
