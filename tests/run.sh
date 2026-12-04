#!/usr/bin/env bash
# Runs every tests/test-*.sh and exits non-zero if any of them fails.

set -uo pipefail

dir="$(cd "$(dirname "$0")" && pwd)"
failed=()
count=0

for t in "$dir"/test-*.sh; do
  [[ -e $t ]] || continue
  count=$((count + 1))
  name="${t##*/}"
  echo "== $name"
  bash "$t" || failed+=("$name")
done

if ((${#failed[@]})); then
  echo "FAILED: ${failed[*]}"
  exit 1
fi
echo "$count test file(s) passed"
