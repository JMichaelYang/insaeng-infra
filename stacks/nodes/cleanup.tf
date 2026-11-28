resource "terraform_data" "device_cleanup" {
  for_each = var.nodes

  input = {
    hostname = module.node[each.key].hostname
    tag      = "tag:server"
  }

  triggers_replace = [each.value.generation, module.node[each.key].id]

  provisioner "local-exec" {
    when        = destroy
    interpreter = ["bash", "-c"]
    environment = {
      NODE_HOSTNAME = self.input.hostname
      NODE_TAG      = self.input.tag
    }
    command = <<-EOT
      set -euo pipefail
      api=$${TAILSCALE_BASE_URL:-https://api.tailscale.com}
      api=$${api%/}
      if [[ -n "$${TAILSCALE_API_KEY:-}" ]]; then
        token=$TAILSCALE_API_KEY
      else
        for v in ACTIONS_ID_TOKEN_REQUEST_URL ACTIONS_ID_TOKEN_REQUEST_TOKEN TAILSCALE_OAUTH_CLIENT_ID TAILSCALE_AUDIENCE; do
          if [[ -z "$${!v:-}" ]]; then
            echo "device cleanup: $v is empty; set TAILSCALE_API_KEY, or run under scripts/tf.sh with TS_ROLE and id-token: write" >&2
            exit 1
          fi
        done
        jwt=$(curl -fsS --get -H @<(printf 'Authorization: bearer %s\n' "$ACTIONS_ID_TOKEN_REQUEST_TOKEN") --data-urlencode "audience=$TAILSCALE_AUDIENCE" "$ACTIONS_ID_TOKEN_REQUEST_URL" | jq -er '.value') || {
          echo "device cleanup: requesting the GitHub OIDC token failed" >&2
          exit 1
        }
        token=$(printf '%s' "$jwt" | curl -fsS --data-urlencode "client_id=$TAILSCALE_OAUTH_CLIENT_ID" --data-urlencode "jwt@-" "$api/api/v2/oauth/token-exchange" | jq -er '.access_token') || {
          echo "device cleanup: the Tailscale token exchange failed" >&2
          exit 1
        }
        unset jwt
      fi
      ts() {
        curl -fsS -H @<(printf 'Authorization: Bearer %s\n' "$token") "$@"
      }
      ids=$(ts "$api/api/v2/tailnet/-/devices" | jq -r --arg h "$NODE_HOSTNAME" --arg t "$NODE_TAG" '
        if (.devices | type) != "array" then error("no devices array in the response") else . end
        | .devices[]
        | select(.hostname == $h and any((.tags // [])[]; . == $t))
        | .nodeId
      ') || {
        echo "device cleanup: listing tailnet devices failed" >&2
        exit 1
      }
      if [[ -z "$ids" ]]; then
        echo "device cleanup: no $NODE_TAG device named $NODE_HOSTNAME; nothing to delete"
        exit 0
      fi
      while read -r id; do
        if [[ ! "$id" =~ ^[A-Za-z0-9]+$ ]]; then
          echo "device cleanup: unexpected device id for $NODE_HOSTNAME" >&2
          exit 1
        fi
        ts -X DELETE "$api/api/v2/device/$id" >/dev/null || {
          echo "device cleanup: deleting $NODE_HOSTNAME ($id) failed" >&2
          exit 1
        }
        echo "device cleanup: deleted $NODE_HOSTNAME ($id)"
      done <<<"$ids"
    EOT
  }
}
