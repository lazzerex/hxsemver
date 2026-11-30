#!/usr/bin/env bash
set -euo pipefail

TARGETS=(eval js python jvm cs cpp hl lua php neko)
PASSED=()
FAILED=()
SKIPPED=()

for t in "${TARGETS[@]}"; do
  echo "=========================================="
  echo "Testing target: $t"
  echo "=========================================="
  if npx haxe "build/test-${t}.hxml"; then
    PASSED+=("$t")
  else
    FAILED+=("$t")
  fi
done

echo ""
echo "Summary:"
echo "  Passed: ${PASSED[*]:-none}"
echo "  Failed/Missing Toolchain: ${FAILED[*]:-none}"
