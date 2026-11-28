locals {
  freeform_tags = {
    project    = "insaeng"
    stack      = "nodes"
    managed-by = "terraform"
  }
}

data "oci_identity_availability_domains" "this" {
  compartment_id = var.compartment_id
}
