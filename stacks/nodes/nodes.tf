module "node" {
  source   = "../../modules/oci-node"
  for_each = var.nodes

  name = each.key
  size = {
    ocpus     = each.value.ocpus
    memory_gb = each.value.memory_gb
  }
  boot_volume_gb      = each.value.boot_gb
  ts_auth_key         = tailscale_tailnet_key.node[each.key].key
  ts_auth_key_invalid = tailscale_tailnet_key.node[each.key].invalid
  compartment_id      = var.compartment_id
  subnet_id           = data.terraform_remote_state.network.outputs.subnet_id
  volume_id           = oci_core_volume.data[each.value.volume].id
  generation          = each.value.generation
  freeform_tags       = local.freeform_tags
}
