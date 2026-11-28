#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<USAGE
usage: scripts/tf.sh <stack> <init|plan|apply|lock> [args]

  <stack>  a path under stacks/, e.g. foundation/oci or network
USAGE
  exit 2
}

[[ $# -ge 2 ]] || usage
stack=${1%/}
cmd=$2
shift 2

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

case "$stack" in
  "" | /* | *..*) echo "tf.sh: invalid stack: $stack" >&2; usage ;;
esac
if ! compgen -G "$root/stacks/$stack/*.tf" >/dev/null; then
  echo "tf.sh: unknown stack: $stack" >&2
  usage
fi

case "$cmd" in
  init | plan | apply | lock) ;;
  *) echo "tf.sh: unknown command: $cmd" >&2; usage ;;
esac

set -a
# shellcheck source=../common.env
source "$root/common.env"
set +a

if [[ "${GITHUB_ACTIONS:-}" == "true" ]]; then
  auth_args=(-backend-config=auth=ResourcePrincipal)
  export TF_VAR_oci_auth=ResourcePrincipal
else
  auth_args=(-backend-config=auth=SecurityToken -backend-config=config_file_profile=insaeng)
  export TF_VAR_oci_auth=SecurityToken TF_VAR_oci_profile=insaeng
fi

if [[ "${GITHUB_ACTIONS:-}" == "true" && -n "${TS_ROLE:-}" ]]; then
  case "$TS_ROLE" in
    plan) ts_prefix=TS_PLAN ;;
    apply) ts_prefix=TS_APPLY ;;
    *) echo "tf.sh: TS_ROLE must be plan or apply: $TS_ROLE" >&2; usage ;;
  esac
  ts_id_var=${ts_prefix}_CLIENT_ID
  ts_aud_var=${ts_prefix}_AUDIENCE
  for v in "$ts_id_var" "$ts_aud_var"; do
    if [[ -z "${!v:-}" ]]; then
      echo "tf.sh: $v is empty; pass it from the repo variable of the same name" >&2
      exit 1
    fi
  done
  if [[ -z "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" || -z "${ACTIONS_ID_TOKEN_REQUEST_TOKEN:-}" ]]; then
    echo "tf.sh: no GitHub OIDC token endpoint; give the job id-token: write" >&2
    exit 1
  fi
  unset TAILSCALE_API_KEY TAILSCALE_OAUTH_CLIENT_SECRET TAILSCALE_IDENTITY_TOKEN IDENTITY_TOKEN OAUTH_CLIENT_SECRET
  export TAILSCALE_OAUTH_CLIENT_ID=${!ts_id_var} TAILSCALE_AUDIENCE=${!ts_aud_var}
fi

case "$stack" in
  foundation/*) backend="$root/backend/foundation.hcl" ;;
  *) backend="$root/backend/ci.hcl" ;;
esac

tf=(terraform "-chdir=$root/stacks/$stack")

case "$cmd" in
  init) exec "${tf[@]}" init "-backend-config=$backend" "${auth_args[@]}" "$@" ;;
  plan | apply) exec "${tf[@]}" "$cmd" "$@" ;;
  lock) exec "${tf[@]}" providers lock -platform=linux_amd64 -platform=darwin_arm64 "$@" ;;
esac
