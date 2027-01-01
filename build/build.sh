#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
else
  TARGETS=(eval js python jvm cs cpp hl lua php neko)
fi

FAILED=()
for t in "${TARGETS[@]}"; do
  echo "=== Building target: $t ==="
  if ! npx haxe "build/test-${t}.hxml" --no-output; then
    FAILED+=("$t")
  fi
done

if [ "${#FAILED[@]}" -gt 0 ]; then
  echo "Build failed for targets: ${FAILED[*]}" >&2
  exit 1
fi
