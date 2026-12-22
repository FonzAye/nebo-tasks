#!/usr/bin/env bash
set -euo pipefail

target="${1:-}"
if [[ -z "$target" || "$target" == *"/"* || "$target" == ".." ]]; then
  echo "invalid target directory name" >&2
  exit 1
fi

rm -rf -- "/tmp/${target}"
printf "done %s\n" "$target"
