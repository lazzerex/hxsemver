#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
else
  TARGETS=(eval js python jvm cs cpp hl lua php neko)
fi

PASSED=()
FAILED=()
SKIPPED=()

has_runtime() {
  case "$1" in
    eval) return 0 ;;
    js) command -v node >/dev/null 2>&1 ;;
    python) command -v python3 >/dev/null 2>&1 ;;
    jvm) command -v java >/dev/null 2>&1 ;;
    cs) command -v mono >/dev/null 2>&1 ;;
    cpp) command -v g++ >/dev/null 2>&1 || command -v clang++ >/dev/null 2>&1 ;;
    hl) command -v hl >/dev/null 2>&1 ;;
    lua) command -v lua >/dev/null 2>&1 ;;
    php) command -v php >/dev/null 2>&1 ;;
    neko) command -v neko >/dev/null 2>&1 ;;
    *) return 1 ;;
  esac
}

for t in "${TARGETS[@]}"; do
  if ! has_runtime "$t"; then
    echo "Skipping target (runtime missing): $t"
    SKIPPED+=("$t")
    continue
  fi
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
echo "  Passed:  ${PASSED[*]:-none}"
echo "  Skipped: ${SKIPPED[*]:-none}"
echo "  Failed:  ${FAILED[*]:-none}"

if [ "${#FAILED[@]}" -gt 0 ]; then
  exit 1
fi
