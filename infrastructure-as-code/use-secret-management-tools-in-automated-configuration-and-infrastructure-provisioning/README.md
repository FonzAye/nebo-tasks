# Task 10: Secret management in IaC

Manages three secret types in AWS Secrets Manager (`nebo-p3-10-db-credentials`, `nebo-p3-10-api-key`, `nebo-p3-10-ssh-key`) encrypted with a dedicated KMS key (`alias/nebo-p3-10-secrets`), with a least-privilege IAM reader role (`nebo-p3-10-secrets-reader`). Secret values are populated and rotated out-of-band via AWS CLI so plaintext never enters Git or Terraform state.

## Files

- `main.tf`, `variables.tf`, `outputs.tf`: KMS key and alias, three Secrets Manager secret containers (`recovery_window_in_days = 0` for clean lab teardown), an optional `data "aws_secretsmanager_secret_version"` gated by `read_secret_values = false`, and least-privilege reader IAM role/policy scoped to those three ARNs. No `aws_secretsmanager_secret_policy` resource policy is added in this minimal lab stack.
- `scripts/seed_and_rotate.sh`: out-of-band script that generates values into a `0700` temp directory, uploads them via `file://` with `aws secretsmanager put-secret-value` (not on argv), removes the temp dir, and verifies retrieval metadata without printing secret values.

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p3-10
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
./scripts/seed_and_rotate.sh seed
./scripts/seed_and_rotate.sh verify
./scripts/seed_and_rotate.sh rotate
./scripts/seed_and_rotate.sh verify
```

## Cleanup

```bash
terraform destroy -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- IaC code showing secret retrieval from secret management tool: [main.tf](main.tf), [variables.tf](variables.tf), [outputs.tf](outputs.tf)
- Screenshots of secrets stored in secret management system (values redacted): [evidence/secrets-manager.png](evidence/secrets-manager.png)
- Configuration showing RBAC/IAM policies for secret access: [main.tf](main.tf), [evidence/iam-policy.png](evidence/iam-policy.png)
- Execution logs demonstrating successful secret retrieval (secrets not exposed): [evidence/retrieval-and-rotation.png](evidence/retrieval-and-rotation.png)
- Documentation of encryption approach and key management: [evidence/kms-key.png](evidence/kms-key.png) (and this file)
- Git repository showing no plaintext secrets (verified with git log search): [evidence/git-secret-scan.png](evidence/git-secret-scan.png)
- Access control configuration limiting secret permissions: [main.tf](main.tf), [evidence/iam-policy.png](evidence/iam-policy.png)
- Short README documenting: secret types managed, how to add new secrets, access control model, and rotation procedures: this file

## Notes

- **Secret types:** `db-credentials` (JSON username/password/host), `api-key` (random hex token), `ssh-key` (Ed25519 private key generated in a temp dir and shredded after upload).
- **Encryption and KMS:** All three secrets use `alias/nebo-p3-10-secrets` with automatic annual key rotation enabled (`enable_key_rotation = true`).
- **Adding a new secret:** Add the name to `secret_names` in `variables.tf`, apply Terraform, update the list in `scripts/seed_and_rotate.sh` (or call `aws secretsmanager put-secret-value --secret-string file://<path>`).
- **Terraform retrieval:** `var.read_secret_values` defaults to `false` so plaintext does not enter Terraform state. Passing `-var read_secret_values=true` reads secret values via the data source and writes them to state, so only do that with encrypted remote state.
- **Rotation:** Run `./scripts/seed_and_rotate.sh rotate` (or a Secrets Manager rotation Lambda outside a lab). Terraform ignores secret values, so rotation requires no IaC edits.
- **Access control and audit:** Only `nebo-p3-10-secrets-reader` holds `secretsmanager:GetSecretValue` and `kms:Decrypt` (conditioned on `kms:ViaService = secretsmanager.eu-central-1.amazonaws.com`) scoped to these three secret ARNs. No custom CloudTrail trail is provisioned in this task; Secrets Manager management events appear in Event History, while data-event logging requires enabling a trail explicitly.
