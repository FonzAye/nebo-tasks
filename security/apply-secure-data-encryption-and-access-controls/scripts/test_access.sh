#!/usr/bin/env bash
set -euo pipefail

region="${AWS_REGION:-eu-central-1}"
account_id="$(aws sts get-caller-identity --query Account --output text)"
bucket="nebo-p3-11-secure-data-${account_id}"
secret_id="nebo-p3-11-app-config"
reader_role="arn:aws:iam::${account_id}:role/nebo-p3-11-app-reader"
denied_role="arn:aws:iam::${account_id}:role/nebo-p3-11-unauthorized"

# Seed secret value out-of-band so plaintext never touches Git or Terraform state.
api_token="$(openssl rand -hex 24)"
aws secretsmanager put-secret-value \
  --region "$region" \
  --secret-id "$secret_id" \
  --secret-string "{\"api_token\":\"${api_token}\"}" \
  --query '{Name:Name,VersionId:VersionId}' \
  --output json

assume_role() {
  local role_arn="$1"
  local session="$2"
  aws sts assume-role \
    --role-arn "$role_arn" \
    --role-session-name "$session" \
    --query 'Credentials.[AccessKeyId,SecretAccessKey,SessionToken]' \
    --output text
}

echo "=== positive test: nebo-p3-11-app-reader ==="
read -r ak sk st < <(assume_role "$reader_role" "p3-11-reader")
AWS_ACCESS_KEY_ID="$ak" AWS_SECRET_ACCESS_KEY="$sk" AWS_SESSION_TOKEN="$st" \
  aws secretsmanager get-secret-value --region "$region" --secret-id "$secret_id" \
  --query '{Name:Name,VersionId:VersionId,Length:length(SecretString)}' --output json

printf "encrypted payload %s\n" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" | \
  AWS_ACCESS_KEY_ID="$ak" AWS_SECRET_ACCESS_KEY="$sk" AWS_SESSION_TOKEN="$st" \
  aws s3 cp - "s3://${bucket}/data/sample.txt" --region "$region"

AWS_ACCESS_KEY_ID="$ak" AWS_SECRET_ACCESS_KEY="$sk" AWS_SESSION_TOKEN="$st" \
  aws s3api head-object --bucket "$bucket" --key "data/sample.txt" --region "$region" \
  --query '{ServerSideEncryption:ServerSideEncryption,SSEKMSKeyId:SSEKMSKeyId}' --output json

echo "=== negative test: nebo-p3-11-unauthorized ==="
read -r ak2 sk2 st2 < <(assume_role "$denied_role" "p3-11-denied")
set +e
AWS_ACCESS_KEY_ID="$ak2" AWS_SECRET_ACCESS_KEY="$sk2" AWS_SESSION_TOKEN="$st2" \
  aws secretsmanager get-secret-value --region "$region" --secret-id "$secret_id" 2>&1 | head -n 3
AWS_ACCESS_KEY_ID="$ak2" AWS_SECRET_ACCESS_KEY="$sk2" AWS_SESSION_TOKEN="$st2" \
  aws s3api get-object --bucket "$bucket" --key "data/sample.txt" /dev/null --region "$region" 2>&1 | head -n 3
echo "=== negative test: plain HTTP (aws:SecureTransport=false) ==="
curl -sS -o /dev/null -w "http_status=%{http_code}\n" "http://${bucket}.s3.${region}.amazonaws.com/data/sample.txt"
set -e
