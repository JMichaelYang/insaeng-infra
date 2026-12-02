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
      BOOT_VOLUME_GB      = var.boot_volume_gb
    }

    command = <<-EOT
      set -euo pipefail

      max_wait=900
      settle_wait=90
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

      headroom() {
        local out
        if ! out=$(oci "$${auth[@]}" --region "$REGION" limits resource-availability get \
          --service-name block-storage --limit-name total-storage-gb \
          --compartment-id "$COMPARTMENT_ID" --availability-domain "$AVAILABILITY_DOMAIN" \
          --query "data.available" --raw-output 2>"$err"); then
          cat "$err" >&2
          echo "Could not read block storage quota availability" >&2
          return 1
        fi
        if [[ ! "$out" =~ ^[0-9]+$ ]]; then
          echo "Could not parse block storage quota availability: $out" >&2
          return 1
        fi
        printf '%s\n' "$out"
      }

      settle() {
        echo "Could not check block storage quota; waiting $settle_wait seconds for OCI to release the old boot volume's quota instead" >&2
        sleep "$settle_wait"
        exit 0
      }

      deadline=$((SECONDS + max_wait))

      count=$(terminating)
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

      available=$(headroom) || settle
      while ((available < BOOT_VOLUME_GB)); do
        echo "Block storage quota available: $available GB, need $BOOT_VOLUME_GB GB; waiting"
        if ((SECONDS >= deadline)); then
          echo "Timed out after $max_wait seconds with $available GB of block storage quota available, short of the $BOOT_VOLUME_GB GB boot volume" >&2
          exit 1
        fi
        sleep 10
        available=$(headroom) || settle
      done
      echo "Block storage quota available: $available GB, need $BOOT_VOLUME_GB GB"
    EOT
  }
}
