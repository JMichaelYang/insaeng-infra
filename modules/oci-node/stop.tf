resource "terraform_data" "stop" {
  input = {
    instance_id = oci_core_instance.this.id
    region      = oci_core_instance.this.region
  }

  triggers_replace = oci_core_instance.this.id

  depends_on = [oci_core_volume_attachment.data]

  provisioner "local-exec" {
    when        = destroy
    quiet       = true
    interpreter = ["bash", "-c"]

    environment = {
      INSTANCE_ID = self.input.instance_id
      REGION      = self.input.region
    }

    command = <<-EOT
      set -euo pipefail

      max_wait=1500
      if [[ -n "$${OCI_RESOURCE_PRINCIPAL_VERSION:-}" ]]; then
        auth=(--auth resource_principal)
      else
        auth=(--profile insaeng --auth security_token)
      fi

      err=$(mktemp)
      trap 'rm -f "$err"' EXIT

      oci_cli() {
        oci "$${auth[@]}" --region "$REGION" "$@"
      }

      lifecycle_state() {
        local out
        if out=$(oci_cli compute instance get --instance-id "$INSTANCE_ID" --query 'data."lifecycle-state"' --raw-output 2>"$err"); then
          printf '%s\n' "$out"
        elif grep -q '"status": 404' "$err" && grep -q '"code": "NotAuthorizedOrNotFound"' "$err"; then
          echo GONE
        else
          cat "$err" >&2
          echo "Could not read the state of $INSTANCE_ID" >&2
          return 1
        fi
      }

      state=$(lifecycle_state)
      case "$state" in
        STOPPED | TERMINATING | TERMINATED | GONE)
          echo "$INSTANCE_ID is $state; nothing to stop"
          exit 0
          ;;
        STOPPING)
          echo "$INSTANCE_ID is already STOPPING; waiting for STOPPED"
          ;;
        *)
          echo "Soft-stopping $INSTANCE_ID from $state"
          oci_cli compute instance action --action SOFTSTOP --instance-id "$INSTANCE_ID" \
            --wait-for-state STOPPED --max-wait-seconds "$max_wait" --wait-interval-seconds 10 >/dev/null
          echo "$INSTANCE_ID is STOPPED"
          exit 0
          ;;
      esac

      deadline=$((SECONDS + max_wait))
      while [[ "$state" == STOPPING ]]; do
        if ((SECONDS >= deadline)); then
          echo "$INSTANCE_ID did not reach STOPPED within $max_wait seconds" >&2
          exit 1
        fi
        sleep 10
        state=$(lifecycle_state)
      done

      case "$state" in
        STOPPED | TERMINATING | TERMINATED | GONE)
          echo "$INSTANCE_ID is $state"
          ;;
        *)
          echo "$INSTANCE_ID left STOPPING for $state instead of STOPPED" >&2
          exit 1
          ;;
      esac
    EOT
  }
}
