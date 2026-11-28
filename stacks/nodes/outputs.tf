output "volume_ids" {
  description = "OCIDs of the block volumes, keyed by volume name, read by the node instances."
  value       = { for k, v in oci_core_volume.data : k => v.id }
}
