#!/usr/bin/env bash
# Run independent regression suites to completion, reporting every exit status.
# Each individual suite retains its own fail-fast checks.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$root"

all=(
  test-compare-matrix
  check-baseline-smoke
  check-option-gates
  check-generated
  check-housekeeping-review
  check-core-housekeeping
  check-review-presentation
  check-choice-marks
  check-presentation-switches
  check-block-visibility
  check-response-switches
  check-remaining-switches
  check-structural-roles
  check-numbering-style
  check-styling-hooks
  check-pdf-styling-core
  check-foldable
  check-localization
  check-default-files
  check-course-css-bake
  check-html-review
  check-online-footnotes
  check-grouped-validator
  check-hallmos
  check-sageplot
  check-youtube-api
  check-mathjax-rgb
  run-smoke
  run-option-matrix
)
# Only baseline-compatible suites run by default. Pending acceptance suites
# remain individually selectable and must be enabled with their owning PR.
baseline=(test-compare-matrix check-baseline-smoke check-generated check-option-gates check-pdf-styling-core check-numbering-style check-hallmos check-core-housekeeping check-housekeeping-review check-default-files check-mathjax-rgb check-response-switches check-localization check-grouped-validator check-youtube-api check-online-footnotes check-foldable)
if [ "$#" -eq 0 ]; then set -- "${baseline[@]}"; fi
if [ "$1" = "--all-candidate" ]; then shift; [ "$#" -eq 0 ] || exit 2; set -- "${all[@]}"; fi
echo "Selected suites: $*"
echo "Unselected candidate suites are NOT RUN; consult README.md for applicability."
# Validate all requested names before starting any expensive compilation.
for suite in "$@"; do
  case " ${all[*]} " in
    *" $suite "*) ;;
    *) echo "Unknown regression suite: $suite" >&2; exit 2 ;;
  esac
done

out="$(mktemp -d -t ximera-regression-batch.XXXXXXXX)"
echo "Batch outputs: $out"
git rev-parse HEAD | tee "$out/commit.txt"
printf 'suite\tstatus\texit_code\tlog\n' > "$out/manifest.tsv"
passed=0
failed=0
for suite in "$@"; do
  echo
  echo "========================================"
  echo "Running $suite"
  echo "========================================"
  log="$out/$suite.log"
  case "$suite" in
    test-compare-matrix)
      cmd=(python3 tests/regression/test-compare-matrix.py) ;;
    run-option-matrix)
      cmd=(env -u XM_MATRIX_CASES XM_MATRIX_KEEP_GOING=1 bash tests/regression/run-option-matrix.sh "$out/matrix") ;;
    *)
      cmd=(bash "tests/regression/$suite.sh") ;;
  esac
  if "${cmd[@]}" 2>&1 | tee "$log"; then
    printf '%s\tPASS\t0\t%s\n' "$suite" "$log" >> "$out/manifest.tsv"
    passed=$((passed+1))
  else
    rc=$?
    printf '%s\tFAIL\t%s\t%s\n' "$suite" "$rc" "$log" >> "$out/manifest.tsv"
    failed=$((failed+1))
    echo "FAILED: $suite (exit $rc); continuing with other suites."
  fi
done
echo
echo "========================================"
echo "REGRESSION BATCH SUMMARY"
echo "========================================"
cat "$out/manifest.tsv"
echo "$passed passed; $failed failed"
echo "Batch outputs: $out"
if [ "$failed" -ne 0 ]; then exit 1; fi
