# Task 12: Data archiving and backup strategies

Configures automated backups for two AWS resource types (an S3 bucket and an EBS volume) with AWS Backup, enforces S3 lifecycle tiering to archive classes, monitors backup failures with EventBridge and SNS, and verifies restore integrity with SHA-256 checksums.

## RPO / RTO targets

- **RPO:** 24 hours (daily `cron(0 2 * * ? *)` backup schedule; continuous S3 versioning for accidental overwrites).
- **RTO:** under 15 minutes for S3 object restores from versioning or Glacier Instant Retrieval (`GLACIER_IR`); hours for `DEEP_ARCHIVE` objects (after day 180); under 30 minutes for EBS volume restores from AWS Backup recovery points.

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p3-12
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
./scripts/test_backup_restore.sh
```

## Cleanup

`force_destroy = true` on `nebo-p3-12-vault` and the S3 bucket lets Terraform remove recovery points and objects during teardown:

```bash
terraform destroy -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- Backup plan/policy configuration showing schedule and retention: [main.tf](main.tf), [evidence/backup-plan.png](evidence/backup-plan.png)
- Lifecycle policy configuration for archive transitions: [main.tf](main.tf), [evidence/s3-lifecycle.png](evidence/s3-lifecycle.png)
- Screenshots of successful backup creation: [evidence/backup-jobs.png](evidence/backup-jobs.png)
- Screenshots showing data in archive storage tier: [evidence/archive-tier.png](evidence/archive-tier.png)
- Terminal output or screenshots of successful restore operation: [evidence/restore-verify.png](evidence/restore-verify.png)
- Backup monitoring dashboard or alerts configuration: [main.tf](main.tf), [evidence/backup-monitoring.png](evidence/backup-monitoring.png)
- Test results showing recovered data integrity: [evidence/restore-verify.png](evidence/restore-verify.png)
- Documentation of RPO/RTO targets and how they're met: this file
- Short README documenting: backup strategy, retention policies, recovery procedures, and testing results: this file

## Recovery procedure and lab scope

1. Locate the latest `COMPLETED` recovery point in `nebo-p3-12-vault` (`aws backup list-recovery-points-by-backup-vault --backup-vault-name nebo-p3-12-vault`).
2. Start a restore job (`aws backup start-restore-job`) to a new S3 prefix or new EBS volume (never overwrite live data in place).
3. Compare SHA-256 checksums between source and restored data before switching traffic or deleting the recovery copy.

Note: `scripts/test_backup_restore.sh` verifies S3 `GLACIER_IR` object integrity via download and SHA-256 comparison (it does not invoke `aws backup start-restore-job` on the EBS or S3 recovery point). The EventBridge rule targets the SNS topic `nebo-p3-12-backup-alerts`, which has no subscriber attached in this minimal lab stack. AWS Backup recovery points expire after 30 days; current S3 archive objects remain tiered without expiration.
