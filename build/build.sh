#!/usr/bin/env bash
set -euo pipefail

TARGETS=(eval js python jvm cs cpp hl lua php neko)
for t in "${TARGETS[@]}"; do
  echo "=== Building target: $t ==="
  npx haxe "build/test-${t}.hxml" --no-output || true
done
