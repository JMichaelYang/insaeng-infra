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
  extra_parts = concat(
    [for k, m in module.k3s : m.part if k == each.key],
    [for k, m in module.flux_bootstrap : m.part if k == each.key],
  )
}

module "k3s" {
  source   = "../../modules/k3s"
  for_each = { for k, n in var.nodes : k => n if n.k3s }

  name           = each.key
  tailnet_domain = var.tailnet_domain
  k3s_version    = local.k3s_version
  sha256         = local.k3s_sha256
  disable        = var.nodes[each.key].k3s_disable
}

module "flux_bootstrap" {
  source   = "../../modules/flux-bootstrap"
  for_each = { for k, n in var.nodes : k => n if n.k3s && n.flux != null }

  operator_version = local.flux_operator_version
  operator_sha256  = local.flux_operator_sha256
  sync             = each.value.flux
}
