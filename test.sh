#!/usr/bin/env bash
# Run tests + coverage for every module in the repo.
# Usage: ./test.sh [module-dir ...]

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT" || exit 1

# --- Flutter command detection (plain flutter, env override, or fvm) ---
if [[ -n "${FLUTTER:-}" ]]; then
  FLUTTER_CMD=("$FLUTTER")
elif command -v flutter >/dev/null 2>&1; then
  FLUTTER_CMD=(flutter)
elif command -v fvm >/dev/null 2>&1; then
  FLUTTER_CMD=(fvm flutter)
else
  echo "Error: flutter not found (set FLUTTER=/path/to/flutter or install fvm)" >&2
  exit 1
fi

has_genhtml=false
command -v genhtml >/dev/null 2>&1 && has_genhtml=true

usage() {
  cat <<EOF
Usage: $0 [module-dir ...]

Runs unit/widget tests with coverage for all modules (root app + packages/*).
With no arguments, runs every module. Pass module paths to run a subset, e.g.:
  ./test.sh packages/movie
EOF
}

normalize() {
  local p="$1"
  while [[ "$p" == ./* ]]; do p="${p#./}"; done
  while [[ "$p" == */ && "$p" != "/" ]]; do p="${p%/}"; done
  [[ -z "$p" ]] && p="."
  printf '%s' "$p"
}

discover_modules() {
  printf '%s\n' "."
  local d
  for d in packages/*/; do
    [[ -d "$d" ]] || continue
    [[ -f "${d}pubspec.yaml" ]] && printf '%s\n' "${d%/}"
  done
}

module_abs() {
  if [[ "$1" == "." ]]; then printf '%s' "$ROOT"; else printf '%s/%s' "$ROOT" "$1"; fi
}

module_cov_rel() {
  # Root app artifacts live under coverage/app so they do not collide with
  # the combined coverage/lcov.info + coverage/html at repo root.
  if [[ "$1" == "." ]]; then printf 'coverage/app'; else printf 'coverage'; fi
}

cleanup_and_init() {
  rm -rf "$ROOT/coverage"
  mkdir -p "$ROOT/coverage"
  results_file="$ROOT/coverage/.results.tsv"
  : > "$results_file"
}

overall_failure=false

run_module() {
  local mod="$1"
  local abs cov_rel out label
  abs="$(module_abs "$mod")"
  cov_rel="$(module_cov_rel "$mod")"
  out="$abs/$cov_rel"
  label="$mod"
  [[ "$mod" == "." ]] && label="(root app)"

  rm -rf "$out"
  mkdir -p "$out"

  if [[ ! -f "$abs/pubspec.yaml" ]]; then
    echo "SKIP $label: no pubspec.yaml"
    return 0
  fi

  local test_file=""
  if [[ -d "$abs/test" ]]; then
    test_file="$(find "$abs/test" -type f -name '*_test.dart' 2>/dev/null | head -n 1)"
  fi
  if [[ -z "$test_file" ]]; then
    echo "SKIP $label: no tests found"
    printf 'Module: %s\nResult: NO TESTS\n' "$label" > "$out/summary.txt"
    printf '%s\tNO_TESTS\t0\t0\t0\tn/a\n' "$label" >> "$results_file"
    return 0
  fi

  echo "============================================================"
  echo "Running tests in $label ($mod)"
  echo "============================================================"

  local status=0
  (
    cd "$abs" || exit 1
    "${FLUTTER_CMD[@]}" pub get || exit 1
    "${FLUTTER_CMD[@]}" test \
      --coverage \
      --coverage-path "$cov_rel/lcov.info" \
      --reporter expanded \
      --file-reporter "json:$cov_rel/test-results.json"
  ) 2>&1 | tee "$out/test.log"
  status=${PIPESTATUS[0]}

  local passed=0 failed=0 skipped=0
  if [[ -f "$out/test-results.json" ]]; then
    read -r passed failed skipped < <(awk '
      /"type":"testDone"/ {
        if ($0 ~ /"hidden":true/) next
        if ($0 ~ /"skipped":true/) { skipped++; next }
        if ($0 ~ /"result":"success"/) passed++; else failed++
      }
      END { printf "%d %d %d\n", passed+0, failed+0, skipped+0 }
    ' "$out/test-results.json")
  fi

  local cov="n/a"
  if [[ -f "$out/lcov.info" ]]; then
    cov="$(awk -F: '
      $1 == "LF" { lf += $2 }
      $1 == "LH" { lh += $2 }
      END {
        if (lf > 0) printf "%.1f%% (%d/%d lines)", (lh * 100) / lf, lh, lf;
        else printf "n/a";
      }' "$out/lcov.info")"
  fi

  local result="PASS"
  if [[ $status -ne 0 || $failed -gt 0 ]]; then
    result="FAIL"
    overall_failure=true
  fi

  if [[ -f "$out/lcov.info" && "$has_genhtml" == true ]]; then
    ( cd "$abs" && genhtml "$cov_rel/lcov.info" -o "$cov_rel/html" --quiet ) || true
  fi

  {
    printf 'Module: %s\n' "$label"
    printf 'Result: %s (exit %d)\n' "$result" "$status"
    printf 'Tests: %d passed, %d failed, %d skipped\n' "$passed" "$failed" "$skipped"
    printf 'Coverage: %s\n' "$cov"
    printf 'Artifacts: lcov.info, html/index.html, test-results.json, test.log\n'
  } > "$out/summary.txt"

  printf '%s\t%s\t%d\t%d\t%d\t%s\n' \
    "$label" "$result" "$passed" "$failed" "$skipped" "$cov" >> "$results_file"
}

combine_coverage() {
  local combined="$ROOT/coverage/lcov.info"
  : > "$combined"
  local mod abs cov_rel src rel
  for mod in "${selected[@]}"; do
    abs="$(module_abs "$mod")"
    cov_rel="$(module_cov_rel "$mod")"
    src="$abs/$cov_rel/lcov.info"
    [[ -f "$src" ]] || continue
    if [[ "$mod" == "." ]]; then
      rel=""
    else
      rel="${mod#./}/"
    fi
    # Normalize SF paths to repo-relative paths.
    sed -E "s|^SF:(\./)?lib/|SF:${rel}lib/|" "$src" >> "$combined"
  done

  if [[ -s "$combined" && "$has_genhtml" == true ]]; then
    rm -rf "$ROOT/coverage/html"
    ( cd "$ROOT" && genhtml coverage/lcov.info -o coverage/html --quiet ) || true
  fi
}

print_summary() {
  echo
  echo "==================== TEST SUMMARY ===================="
  printf '%-22s %-8s %-6s %-6s %-6s %s\n' \
    "MODULE" "RESULT" "PASS" "FAIL" "SKIP" "COVERAGE"
  local label result pass fail skip cov
  while IFS=$'\t' read -r label result pass fail skip cov; do
    printf '%-22s %-8s %-6s %-6s %-6s %s\n' \
      "$label" "$result" "$pass" "$fail" "$skip" "$cov"
  done < "$results_file"
  awk -F'\t' '
    $2 != "NO_TESTS" { p += $3; f += $4; s += $5 }
    END { printf "TOTAL: %d passed, %d failed, %d skipped\n", p+0, f+0, s+0 }
  ' "$results_file"
  if [[ -s "$ROOT/coverage/lcov.info" ]]; then
    echo "Combined coverage lcov: coverage/lcov.info"
    [[ "$has_genhtml" == true ]] && echo "Combined coverage HTML: coverage/html/index.html"
  fi
  echo "Overall summary file:   coverage/summary.txt"
  echo "Per-module summaries:   packages/*/coverage/summary.txt and coverage/app/summary.txt"
  echo "======================================================"
}

# --- entrypoint ---
if [[ $# -gt 0 ]]; then
  selected=()
  for arg in "$@"; do
    case "$arg" in
      -h|--help) usage; exit 0 ;;
    esac
    mod="$(normalize "$arg")"
    if [[ "$mod" != "." && ! -f "$mod/pubspec.yaml" ]]; then
      echo "Error: not a module directory (no pubspec.yaml): $arg" >&2
      usage >&2
      exit 1
    fi
    selected+=("$mod")
  done
else
  selected=()
  while IFS= read -r mod; do
    selected+=("$mod")
  done < <(discover_modules)
fi

cleanup_and_init

for mod in "${selected[@]}"; do
  run_module "$mod"
done

combine_coverage

summary="$(print_summary)"
printf '%s\n' "$summary"
printf '%s\n' "$summary" > "$ROOT/coverage/summary.txt"

if [[ "${OPEN_REPORT:-0}" == "1" && -f "$ROOT/coverage/html/index.html" ]]; then
  if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$ROOT/coverage/html/index.html" >/dev/null 2>&1 &
  elif command -v open >/dev/null 2>&1; then
    open "$ROOT/coverage/html/index.html" >/dev/null 2>&1 &
  fi
fi

if [[ "$overall_failure" == true ]]; then
  exit 1
fi
