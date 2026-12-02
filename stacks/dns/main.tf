locals {
  nodes = data.terraform_remote_state.nodes.outputs.nodes
}

resource "porkbun_dns_record" "apps_wildcard" {
  domain    = var.domain
  subdomain = "*.${var.subdomain}"
  type      = "A"
  content   = local.nodes[var.ingress_node].public_ip
  ttl       = var.ttl

  lifecycle {
    precondition {
      condition     = contains(keys(local.nodes), var.ingress_node)
      error_message = "ingress_node ${jsonencode(var.ingress_node)} is not in the nodes stack's nodes output ${jsonencode(keys(local.nodes))}."
    }

    precondition {
      condition     = can(regex("^(\\d{1,3}\\.){3}\\d{1,3}$", local.nodes[var.ingress_node].public_ip))
      error_message = "The nodes stack has no IPv4 public_ip for ${jsonencode(var.ingress_node)}."
    }
  }
}
