resource "terraform_data" "key_generation" {
  for_each = var.nodes

  input = each.value.generation
}

resource "tailscale_tailnet_key" "node" {
  for_each = var.nodes

  description         = "${each.key} generation ${each.value.generation}"
  reusable            = false
  preauthorized       = true
  ephemeral           = false
  expiry              = 3600
  tags                = ["tag:server"]
  recreate_if_invalid = "never"

  lifecycle {
    replace_triggered_by = [terraform_data.key_generation[each.key]]
  }
}
