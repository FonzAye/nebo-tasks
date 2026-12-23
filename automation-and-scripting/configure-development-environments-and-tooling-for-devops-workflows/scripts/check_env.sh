#!/usr/bin/env bash
set -euo pipefail

for tool in git gh aws docker python3 packer terraform ansible kubectl shellcheck trivy; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf "%-12s ok   (%s)\n" "$tool" "$(command -v "$tool")"
  else
    printf "%-12s missing\n" "$tool"
  fi
done

bandit_bin="${HOME:-}/.local/bin/bandit"
if [[ -x "$bandit_bin" ]]; then
  printf "%-12s ok   (%s)\n" "bandit" "$bandit_bin"
elif command -v bandit >/dev/null 2>&1; then
  printf "%-12s ok   (%s)\n" "bandit" "$(command -v bandit)"
else
  printf "%-12s missing\n" "bandit"
fi
