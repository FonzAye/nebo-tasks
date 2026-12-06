# Task 4: CI/CD flows from scratch

GitHub Actions CI/CD pipeline for [apps/menu-api](../../apps/menu-api/) deploying to Dev and Prod EC2 instances (`nebo-p2-04-dev`, `nebo-p2-04-prod`) over AWS SSM.

## Workflows and infra

- CI workflow: [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml) (`test` on PR/push, `build` to GHCR on `main`, `deploy_dev` by digest via SSM)
- Prod promotion: [p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml) (`workflow_dispatch` with `version` input, gated by `environment: prod` approval)
- Infra: `main.tf`, `variables.tf`, `outputs.tf`, `user_data.sh` (non-default VPC `10.24.0.0/16`, `t3.micro` instances, SSM role, shared across Tasks 4-9). Running the full current `p2-04-ci.yml` workflow also requires the Task 8 ECR repository and Task 9 OIDC roles/notification secrets. For lab simplicity both instances sit in one public subnet with port `8000` open to `0.0.0.0/0`; production would keep them in private subnets across two AZs behind an ALB.

## Run and verify

```bash
export AWS_PROFILE=<your-aws-profile> AWS_REGION=eu-central-1
export TF_DATA_DIR="$HOME/.local/share/nebo-state/p2-04"
mkdir -p "$TF_DATA_DIR"
terraform init && terraform validate
terraform apply -state="$HOME/.local/share/nebo-state/p2-04/terraform.tfstate"
# Promote a pushed sha-<short> tag to prod:
gh workflow run p2-04-deploy-prod.yml -f version=sha-<short>
# Cleanup at Phase 2 end:
terraform destroy -state="$HOME/.local/share/nebo-state/p2-04/terraform.tfstate"
```

## Outcome Artifacts checklist

- Pipeline configuration files (`.github/workflows/*.yml`): [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml), [p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml), [evidence/pipeline-config.png](evidence/pipeline-config.png) (captured at Task 4 `a64b561`)
- Screenshots of successful pipeline executions for both environments: [evidence/ci-main-run.png](evidence/ci-main-run.png), [evidence/prod-deploy-run.png](evidence/prod-deploy-run.png)
- Screenshots showing automatic trigger on code commit: [evidence/ci-main-run.png](evidence/ci-main-run.png)
- Screenshots showing PR validation pipeline: [evidence/pr-validation.png](evidence/pr-validation.png)
- Pipeline execution logs demonstrating stages: [evidence/pipeline-logs.png](evidence/pipeline-logs.png)
- Screenshots of deployed application in Dev and Prod environments: [evidence/dev-app.png](evidence/dev-app.png), [evidence/prod-app.png](evidence/prod-app.png), [evidence/ssm-docker-inspect.png](evidence/ssm-docker-inspect.png)
- Git repository with complete CI/CD configuration: [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml), [p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml), [evidence/ghcr-tags.png](evidence/ghcr-tags.png), [evidence/prod-approval.png](evidence/prod-approval.png)
- Architecture diagram showing pipeline flow and environments: [architecture.dot](architecture.dot), [evidence/architecture.png](evidence/architecture.png)
- Short README documenting pipeline stages, environment strategy, how to trigger deployments, and approval processes: this file

Next: [Task 5](../configure-versioning-of-artifacts-during-continuous-integration-flow/)
