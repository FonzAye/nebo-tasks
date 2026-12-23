#!/usr/bin/env bash
set -euo pipefail

mode="${1:-}"
region="${AWS_REGION:-eu-central-1}"
prefix="nebo-p3-10"
tmpdir=""
trap '[[ -n "${tmpdir}" ]] && rm -rf "${tmpdir}"' EXIT

put_secret() {
  local name="$1"
  local file_path="$2"
  aws secretsmanager put-secret-value \
    --region "$region" \
    --secret-id "${prefix}-${name}" \
    --secret-string "file://${file_path}" \
    --query '{Name:Name,VersionId:VersionId}' \
    --output json
}

seed_or_rotate() {
  local db_pass api_key
  db_pass="$(openssl rand -base64 24)"
  api_key="$(openssl rand -hex 32)"
  tmpdir="$(mktemp -d)"
  chmod 700 "$tmpdir"

  printf '{"username":"app_user","password":"%s","host":"db.internal.example.com"}' "$db_pass" > "${tmpdir}/db-credentials"
  printf '%s' "$api_key" > "${tmpdir}/api-key"
  ssh-keygen -q -t ed25519 -N "" -C "nebo-p3-10-key" -f "${tmpdir}/id_ed25519"

  put_secret "db-credentials" "${tmpdir}/db-credentials"
  put_secret "api-key" "${tmpdir}/api-key"
  put_secret "ssh-key" "${tmpdir}/id_ed25519"

  rm -rf "$tmpdir"
  tmpdir=""
}

verify_metadata() {
  local s version_id len
  for s in db-credentials api-key ssh-key; do
    read -r version_id len < <(aws secretsmanager get-secret-value \
      --region "$region" \
      --secret-id "${prefix}-${s}" \
      --query '[VersionId, length(SecretString)]' \
      --output text)
    printf "secret=%s-%s version=%s length=%s value=[REDACTED]\n" "$prefix" "$s" "$version_id" "$len"
  done
}

case "$mode" in
  seed|rotate)
    seed_or_rotate
    ;;
  verify)
    verify_metadata
    ;;
  *)
    echo "usage: $0 {seed|rotate|verify}" >&2
    exit 1
    ;;
esac
