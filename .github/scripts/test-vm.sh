#!/usr/bin/env bash
# CI driver for Blood 0.0.26 compact output. Never run an unverified selection.
set -euo pipefail
export LC_ALL=C
shopt -s globstar

fail() {
  echo "VM gate: $*" >&2
  exit 1
}

# Discover every unit source in the workspace, including new subdirectories.
# Never ask Blood to select a host namespace.
sources=()
for file in {app,bundle,pack}/**/*.blood; do
  [[ $file == */tests/integration/* ]] || sources+=("$file")
done

# Derive the inventory from declarations, not from what the compiler selected.
# A new declaration format must be reviewed instead of silently dropping tests.
inventory=$(awk '
  FNR == 1 { ns = "" }
  /^namespace / { ns = $2 }
  /^[[:space:]]*test[[:space:]]/ {
    if (ns !~ /^sin_audios[.][a-z0-9_]+$/ || ns == "sin_audios.integration" || $0 !~ /^test "[^"]+" \{$/) {
      print "Unexpected test declaration: " FILENAME ":" FNR > "/dev/stderr"
      exit 1
    }
    split($0, fields, "\"")
    print ns "." fields[2]
  }
' "${sources[@]}" | sort)
[[ -n "$inventory" ]] || fail "No unit tests found"
namespaces=$(cut -d. -f1,2 <<< "$inventory" | sort -u)

check_selection() {
  local ns=$1 expected=$2 count=$3 listing actual
  listing=$(blood.exe --frozen test "$ns" -k "$ns." --list 2>&1) || fail "$listing"
  listing=${listing//$'\r'/}
  local summary="ok listed=$count picked=$count executed=0 passed=0 failed=0 skipped=0 refused=0"
  [[ ${listing##*$'\n'} == "$summary" ]] || fail "$listing"
  [[ ${listing%%$'\n'*} == 'query-v2 test scope=reaching' ]] || fail "$listing"
  # Since 0.0.26, --list reports the plan without preparing an engine.
  actual=$(sed -E '1d; $d; s/ \(depth 0, Direct\)$//' <<< "$listing" | sort)
  [[ "$actual" == "$expected" ]] || fail "Unexpected selection for $ns: $listing"
}

total=0
incomplete=0
run_namespace() {
  local ns=$1 expected=$2 count=$3 output rc=0 line name summary passed
  local -a refused=()
  local diagnostic='host effects require native execution'
  output=$(blood.exe --frozen test "$ns" -k "$ns." --engine vm 2>&1) || rc=$?
  output=${output//$'\r'/}
  printf '%s: %s\n' "$ns" "$output"
  if (( rc == 0 )); then
    [[ "$output" == "ok listed=0 picked=$count executed=$count passed=$count failed=0 skipped=0 refused=0" ]] ||
      fail "Unexpected VM result for $ns"
  elif (( rc == 2 )); then
    summary=${output##*$'\n'}
    while IFS= read -r line; do
      case "$line" in
        'query-v2 test scope=reaching' | "$ns."*' (depth 0, Direct) unprepared') ;;
        "refused $ns."*": $diagnostic")
          name=${line#refused }
          name=${name%": $diagnostic"}
          grep -Fxq -- "$name" <<< "$expected" || fail "Unselected refusal: $name"
          refused+=("$name")
          ;;
        *) fail "Unexpected VM diagnostic: $line" ;;
      esac
    done <<< "${output%$'\n'*}"
    (( ${#refused[@]} > 0 )) || fail "Missing VM refusal for $ns"
    [[ $(printf '%s\n' "${refused[@]}" | sort -u | wc -l) -eq ${#refused[@]} ]] ||
      fail "Duplicate refusal for $ns"
    passed=$((count - ${#refused[@]}))
    [[ "$summary" == "listed=0 picked=$count executed=$passed passed=$passed failed=0 skipped=0 refused=${#refused[@]}" ]] ||
      fail "Unreconciled VM result for $ns"
    printf -- '- `%s`: %s\n' "$ns" "$diagnostic" >> "$GITHUB_STEP_SUMMARY"
    printf '  - `%s`\n' "${refused[@]}" >> "$GITHUB_STEP_SUMMARY"
  else
    fail "Unexpected VM exit $rc for $ns"
  fi
  total=$((total + count))
  incomplete=$((incomplete + ${#refused[@]}))
}

echo '## Blood VM unit tests' >> "$GITHUB_STEP_SUMMARY"
while IFS= read -r ns; do
  expected=$(awk -v prefix="$ns." 'index($0, prefix) == 1' <<< "$inventory")
  count=$(awk 'END { print NR }' <<< "$expected")
  check_selection "$ns" "$expected" "$count" </dev/null
  run_namespace "$ns" "$expected" "$count" </dev/null
done <<< "$namespaces"

echo "$total selected, $((total - incomplete)) passed, 0 failed, 0 skipped, $incomplete refused." |
  tee -a "$GITHUB_STEP_SUMMARY"
if (( incomplete > 0 )); then
  echo "::warning::Incomplete VM coverage: $incomplete refused tests, not counted as passes."
fi
