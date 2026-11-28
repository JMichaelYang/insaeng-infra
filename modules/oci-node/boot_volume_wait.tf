resource "terraform_data" "boot_volume_wait" {
  input = {
    compartment_id      = var.compartment_id
    availability_domain = data.oci_core_volume.data.availability_domain
    region              = split(".", var.volume_id)[3]
  }

  lifecycle {
    replace_triggered_by = [terraform_data.generation]
  }

  provisioner "local-exec" {
    quiet       = true
    interpreter = ["bash", "-c"]

    environment = {
      COMPARTMENT_ID      = self.input.compartment_id
      AVAILABILITY_DOMAIN = self.input.availability_domain
      REGION              = self.input.region
    }

    command = <<-EOT
      set -euo pipefail

      max_wait=600
      if [[ -n "$${OCI_RESOURCE_PRINCIPAL_VERSION:-}" ]]; then
        auth=(--auth resource_principal)
      else
        auth=(--profile insaeng --auth security_token)
      fi

      err=$(mktemp)
      trap 'rm -f "$err"' EXIT

      terminating() {
        local out
        if ! out=$(oci "$${auth[@]}" --region "$REGION" bv boot-volume list \
          --compartment-id "$COMPARTMENT_ID" --availability-domain "$AVAILABILITY_DOMAIN" --all \
          --query "length(data[?\"lifecycle-state\"=='TERMINATING'] || '')" --raw-output 2>"$err"); then
          cat "$err" >&2
          echo "Could not list boot volumes" >&2
          return 1
        fi
        out=$${out:-0}
        if [[ ! "$out" =~ ^[0-9]+$ ]]; then
          echo "Could not count TERMINATING boot volumes" >&2
          return 1
        fi
        printf '%s\n' "$out"
      }

      count=$(terminating)
      if ((count == 0)); then
        echo "TERMINATING boot volumes: 0"
        exit 0
      fi

      deadline=$((SECONDS + max_wait))
      while ((count > 0)); do
        echo "TERMINATING boot volumes: $count; waiting"
        if ((SECONDS >= deadline)); then
          echo "Timed out after $max_wait seconds with $count boot volumes still TERMINATING" >&2
          exit 1
        fi
        sleep 10
        count=$(terminating)
      done
      echo "TERMINATING boot volumes: 0"
    EOT
  }
}
