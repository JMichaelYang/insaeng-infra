#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: scripts/pr-comment.sh <pr-number> <marker> <body.md>" >&2
  exit 2
}

[[ $# -eq 3 ]] || usage
pr=$1
marker=$2
body=$3

[[ "$pr" =~ ^[0-9]+$ ]] || { echo "pr-comment.sh: invalid PR number: $pr" >&2; usage; }
[[ -n "$marker" ]] || { echo "pr-comment.sh: empty marker" >&2; usage; }
[[ -f "$body" ]] || { echo "pr-comment.sh: no such file: $body" >&2; usage; }
grep -qF -- "$marker" "$body" || { echo "pr-comment.sh: $body does not contain the marker" >&2; exit 1; }

repo=${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is not set}
author=${COMMENT_AUTHOR:-github-actions[bot]}

ids=$(gh api --paginate "repos/$repo/issues/$pr/comments?per_page=100" \
  | jq -r --arg author "$author" --arg marker "$marker" \
    '.[] | select(.user.login == $author and (.body | contains($marker))) | .id')
id=${ids%%$'\n'*}

payload=$(jq -n --rawfile body "$body" '{body: $body}')

if [[ -n "$id" ]]; then
  url=$(gh api -X PATCH "repos/$repo/issues/comments/$id" --input - --jq .html_url <<<"$payload")
  echo "Updated $url"
else
  url=$(gh api -X POST "repos/$repo/issues/$pr/comments" --input - --jq .html_url <<<"$payload")
  echo "Created $url"
fi
