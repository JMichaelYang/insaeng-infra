#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: scripts/plan-stacks.sh <report.md> <stack>..." >&2
  exit 2
}

[[ $# -ge 2 ]] || usage
report=$1
shift
stacks=("$@")

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
marker=${PLAN_MARKER:-<!-- insaeng-plan -->}
budget=${PLAN_OUTPUT_BUDGET:-56000}
tail_bytes=2000

work=$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/plan-stacks.XXXXXX")

declare -A status
failed=0

for stack in "${stacks[@]}"; do
  log="$work/${stack//\//_}.log"
  echo "::group::init $stack"
  set +e
  "$root/scripts/tf.sh" "$stack" init -input=false -no-color 2>&1 | tee "$log.init"
  rc=${PIPESTATUS[0]}
  set -e
  echo "::endgroup::"
  if [[ $rc -ne 0 ]]; then
    echo "::error::terraform init failed for $stack (exit $rc)"
    cp "$log.init" "$log"
    status[$stack]=error
    failed=1
    continue
  fi

  echo "::group::plan $stack"
  set +e
  "$root/scripts/tf.sh" "$stack" plan -lock=false -input=false -no-color -detailed-exitcode 2>&1 | tee "$log"
  rc=${PIPESTATUS[0]}
  set -e
  echo "::endgroup::"
  case $rc in
    0) status[$stack]=none ;;
    2) status[$stack]=changes ;;
    *)
      echo "::error::terraform plan failed for $stack (exit $rc)"
      status[$stack]=error
      failed=1
      ;;
  esac
done

declare -A size
for stack in "${stacks[@]}"; do
  size[$stack]=$(wc -c < "$work/${stack//\//_}.log" | tr -d ' ')
done

declare -A allow
remaining=$budget
left=${#stacks[@]}
while read -r _ stack; do
  share=$((remaining / left))
  if (( size[$stack] <= share )); then
    allow[$stack]=${size[$stack]}
  else
    allow[$stack]=$share
  fi
  remaining=$((remaining - allow[$stack]))
  left=$((left - 1))
done < <(for s in "${stacks[@]}"; do echo "${size[$s]} $s"; done | sort -n)

fence_for() {
  local longest
  longest=$(grep -o '`\+' "$1" | awk '{ if (length > m) m = length } END { print m + 0 }')
  local n=$((longest >= 3 ? longest + 1 : 3))
  printf '%*s' "$n" '' | tr ' ' '`'
}

clip() {
  local file=$1 keep=$2 total=$3
  if (( total <= keep )); then
    cat "$file"
    return
  fi
  local head_bytes=$((keep - tail_bytes))
  (( head_bytes > 0 )) || head_bytes=0
  head -c "$head_bytes" "$file" | iconv -f UTF-8 -t UTF-8 -c
  printf '\n\n... %d bytes truncated ...\n\n' "$((total - head_bytes - tail_bytes))"
  tail -c "$tail_bytes" "$file" | iconv -f UTF-8 -t UTF-8 -c
}

label() {
  case ${status[$1]} in
    none) echo "No changes" ;;
    changes) echo "Changes" ;;
    *) echo "Error" ;;
  esac
}

run_url="${GITHUB_SERVER_URL:-https://github.com}/${GITHUB_REPOSITORY:-}/actions/runs/${GITHUB_RUN_ID:-}"
commit=${PLAN_COMMIT:-${GITHUB_SHA:-}}

{
  echo "$marker"
  echo "## Terraform plan"
  echo
  echo "Commit \`${commit:0:12}\` · [workflow run]($run_url)"
  echo
  echo "| Stack | Result |"
  echo "| --- | --- |"
  for stack in "${stacks[@]}"; do
    echo "| \`$stack\` | $(label "$stack") |"
  done

  for stack in "${stacks[@]}"; do
    log="$work/${stack//\//_}.log"
    fence=$(fence_for "$log")
    echo
    echo "### \`$stack\`: $(label "$stack")"
    echo
    if (( allow[$stack] < size[$stack] )); then
      echo "Output truncated to fit the comment: showing $((allow[$stack])) of ${size[$stack]} bytes. The full output is in the workflow run log."
      echo
    fi
    echo "<details><summary>Output</summary>"
    echo
    echo "${fence}text"
    clip "$log" "${allow[$stack]}" "${size[$stack]}"
    if [[ -s "$log" && -n "$(tail -c 1 "$log")" ]]; then
      echo
    fi
    echo "$fence"
    echo
    echo "</details>"
  done
} > "$report"

rm -rf "$work"

if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  changed=false
  for stack in "${stacks[@]}"; do
    if [[ ${status[$stack]} == changes ]]; then
      changed=true
    fi
  done
  echo "changed=$changed" >> "$GITHUB_OUTPUT"
fi

exit "$failed"
