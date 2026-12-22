#!/usr/bin/env bash
set -euo pipefail

region="${AWS_REGION:-eu-central-1}"
table="nebo-p5-17-deployments"
ttl_ts="$(( $(date +%s) + 86400 ))"

echo "=== put-item ==="
aws dynamodb put-item --region "$region" --table-name "$table" \
  --item "{\"service\":{\"S\":\"menu-api\"},\"deploy_id\":{\"S\":\"2026-12-22T14:00Z\"},\"env\":{\"S\":\"prod\"},\"version\":{\"S\":\"1.5.6\"},\"expires_at\":{\"N\":\"${ttl_ts}\"}}"
aws dynamodb put-item --region "$region" --table-name "$table" \
  --item "{\"service\":{\"S\":\"edge-proxy\"},\"deploy_id\":{\"S\":\"2026-12-22T14:05Z\"},\"env\":{\"S\":\"prod\"},\"version\":{\"S\":\"2.1.0\"},\"expires_at\":{\"N\":\"${ttl_ts}\"}}"
aws dynamodb put-item --region "$region" --table-name "$table" \
  --item "{\"service\":{\"S\":\"menu-api\"},\"deploy_id\":{\"S\":\"2026-12-22T14:10Z\"},\"env\":{\"S\":\"dev\"},\"version\":{\"S\":\"1.6.0\"},\"expires_at\":{\"N\":\"${ttl_ts}\"}}"

echo "=== get-item ==="
aws dynamodb get-item --region "$region" --table-name "$table" \
  --key '{"service":{"S":"menu-api"},"deploy_id":{"S":"2026-12-22T14:00Z"}}' \
  --output json

echo "=== query by partition key (service=menu-api) ==="
aws dynamodb query --region "$region" --table-name "$table" \
  --key-condition-expression "service = :s" \
  --expression-attribute-values '{":s":{"S":"menu-api"}}' \
  --query 'Items[].{Service:service.S,DeployId:deploy_id.S,Env:env.S,Version:version.S}' \
  --output table

echo "=== query GSI (env-index, env=prod) ==="
aws dynamodb query --region "$region" --table-name "$table" \
  --index-name env-index \
  --key-condition-expression "env = :e" \
  --expression-attribute-values '{":e":{"S":"prod"}}' \
  --query 'Items[].{Service:service.S,Env:env.S,Version:version.S}' \
  --output table

echo "=== update-item ==="
aws dynamodb update-item --region "$region" --table-name "$table" \
  --key '{"service":{"S":"menu-api"},"deploy_id":{"S":"2026-12-22T14:10Z"}}' \
  --update-expression "SET version = :v" \
  --expression-attribute-values '{":v":{"S":"1.6.1"}}' \
  --return-values UPDATED_NEW --output json

echo "=== delete-item ==="
aws dynamodb delete-item --region "$region" --table-name "$table" \
  --key '{"service":{"S":"menu-api"},"deploy_id":{"S":"2026-12-22T14:10Z"}}'
echo "OK: CRUD + GSI queries completed."
