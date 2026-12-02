locals {
  freeform_tags = {
    project    = "insaeng"
    stack      = "nodes"
    managed-by = "terraform"
  }
  k3s_version = "v1.37.2+k3s1"
  k3s_sha256  = "a779ccf1e5e2e33a62f5a29c2f1c0bbf99431e100579d4c10f0aa0742a6aa84b"
}

data "oci_identity_availability_domains" "this" {
  compartment_id = var.compartment_id
}
