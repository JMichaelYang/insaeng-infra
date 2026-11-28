resource "oci_core_volume" "data" {
  for_each = var.volumes

  display_name        = each.key
  compartment_id      = var.compartment_id
  availability_domain = data.oci_identity_availability_domains.this.availability_domains[each.value.ad - 1].name
  size_in_gbs         = each.value.size_gb
  vpus_per_gb         = 10
  freeform_tags       = local.freeform_tags

  lifecycle {
    prevent_destroy = true
  }
}
