#!/usr/bin/env bash
set -euo pipefail

region="${AWS_REGION:-eu-central-1}"
tf_state="${TF_DATA_DIR:-$HOME/.local/share/nebo-state/p3-12}.tfstate"
bucket="$(terraform output -state="$tf_state" -raw bucket_name)"
bucket_arn="$(terraform output -state="$tf_state" -raw bucket_arn)"
ebs_arn="$(terraform output -state="$tf_state" -raw ebs_volume_arn)"
vault="$(terraform output -state="$tf_state" -raw backup_vault_name)"
role_arn="$(terraform output -state="$tf_state" -raw backup_role_arn)"

tmpdir=""
trap '[[ -n "${tmpdir}" ]] && rm -rf "${tmpdir}"' EXIT
tmpdir="$(mktemp -d)"

# 200 KB file exceeds the 128 KB S3 lifecycle transition minimum.
dd if=/dev/urandom of="${tmpdir}/payload.bin" bs=1024 count=200 status=none
src_sha="$(sha256sum "${tmpdir}/payload.bin" | awk '{print $1}')"
echo "source_sha256=${src_sha}"

aws s3 cp "${tmpdir}/payload.bin" "s3://${bucket}/data/payload.bin" --region "$region"
aws s3 cp "${tmpdir}/payload.bin" "s3://${bucket}/archive/payload.bin" --storage-class GLACIER_IR --region "$region"

echo "=== archive tier object ==="
aws s3api head-object --bucket "$bucket" --key "archive/payload.bin" --region "$region" \
  --query '{StorageClass:StorageClass,ContentLength:ContentLength}' --output json

echo "=== starting AWS Backup jobs (EBS + S3) ==="
ebs_job="$(aws backup start-backup-job --region "$region" \
  --backup-vault-name "$vault" --resource-arn "$ebs_arn" --iam-role-arn "$role_arn" \
  --query BackupJobId --output text)"
s3_job="$(aws backup start-backup-job --region "$region" \
  --backup-vault-name "$vault" --resource-arn "$bucket_arn" --iam-role-arn "$role_arn" \
  --query BackupJobId --output text)"
echo "ebs_job=${ebs_job}"
echo "s3_job=${s3_job}"

wait_job() {
  local id="$1" state=""
  for _ in $(seq 1 24); do
    state="$(aws backup describe-backup-job --region "$region" --backup-job-id "$id" --query State --output text)"
    echo "job=${id} state=${state}"
    [[ "$state" == "COMPLETED" ]] && return 0
    [[ "$state" == "FAILED" || "$state" == "ABORTED" || "$state" == "EXPIRED" ]] && return 1
    sleep 15
  done
  return 1
}

wait_job "$ebs_job"
wait_job "$s3_job"

echo "=== restore verification (S3 archive tier -> local) ==="
aws s3 cp "s3://${bucket}/archive/payload.bin" "${tmpdir}/restored.bin" --region "$region"
dst_sha="$(sha256sum "${tmpdir}/restored.bin" | awk '{print $1}')"
echo "restored_sha256=${dst_sha}"
if [[ "$src_sha" != "$dst_sha" ]]; then
  echo "ERROR: checksum mismatch" >&2
  exit 1
fi
echo "OK: SHA-256 checksum matches."
