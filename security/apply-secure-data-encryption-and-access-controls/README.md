# Task 11: Data encryption and access controls

Encrypts an S3 bucket and Secrets Manager secret with a customer-managed KMS key (`alias/nebo-p3-11-data`), enforces TLS-only and KMS-only S3 uploads via bucket policy, and separates least-privilege authorized access (`nebo-p3-11-app-reader`) from an unauthorized role (`nebo-p3-11-unauthorized`).

## Architecture

```text
  nebo-p3-11-app-reader (authorized)       nebo-p3-11-unauthorized (denied)
         | STS AssumeRole                         | STS AssumeRole
         v                                        v
  +--------------+                        +------------------+
  | KMS key      |                        | AccessDenied on  |
  | (auto-rotate)|<--- ViaService ----+   | S3 & Secret      |
  +--------------+                    |   +------------------+
    |            |                    |
    v            v                    |
  S3 bucket    Secrets Manager        |
  (SSE-KMS,    (nebo-p3-11-app-config)|
   versioned,  value set out-of-band  |
   TLS-only,                          |
   no public) ------------------------+
```

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p3-11
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
./scripts/test_access.sh
```

## Cleanup

```bash
terraform destroy -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- Infrastructure diagrams showing security architecture (encryption, network boundaries, access flows): [evidence/architecture.png](evidence/architecture.png)
- Screenshots of encryption configuration for storage services: [evidence/s3-encryption.png](evidence/s3-encryption.png)
- Screenshots of key vault configuration showing secrets and access policies: [evidence/kms-secret.png](evidence/kms-secret.png)
- RBAC role assignments showing least-privilege permissions: [evidence/iam-roles.png](evidence/iam-roles.png)
- Application code or configuration demonstrating key vault integration (using managed identity): [main.tf](main.tf), [scripts/test_access.sh](scripts/test_access.sh)
- Screenshots of successful secret retrieval by authorized application: [evidence/access-tests.png](evidence/access-tests.png)
- Screenshots of denied access attempts by unauthorized users/applications: [evidence/access-tests.png](evidence/access-tests.png)
- Network security rules restricting access to storage and key vault: [main.tf](main.tf), [evidence/s3-encryption.png](evidence/s3-encryption.png)
- Short README documenting: security architecture, encryption methods, and testing procedures: this file

## Notes

- **Encryption at rest:** S3 enforces SSE-KMS with bucket key enabled; Secrets Manager uses the same CMK (`enable_key_rotation = true`).
- **Encryption in transit:** Bucket policy explicitly denies requests where `aws:SecureTransport = false`.
- **Testing:** `scripts/test_access.sh` seeds the secret out-of-band, waits briefly for IAM propagation, tests positive reads/writes via `nebo-p3-11-app-reader`, verifies `AccessDenied` via `nebo-p3-11-unauthorized`, and confirms plain HTTP access to S3 is rejected.
