module "network" {
  source = "../../modules/oci-network"

  compartment_id = var.compartment_id
  name           = "insaeng"
  cidr_block     = "10.0.0.0/16"

  ingress_tcp_ports = [80, 443]

  freeform_tags = {
    project    = "insaeng"
    stack      = "network"
    managed-by = "terraform"
  }
}
