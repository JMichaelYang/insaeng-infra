output "volume_ids" {
  description = "OCIDs of the block volumes, keyed by volume name, read by the node instances."
  value       = { for k, v in oci_core_volume.data : k => v.id }
}

output "nodes" {
  description = "Tailnet hostname, instance OCID and current ephemeral public IPv4 address of each node, keyed by node name."
  value       = { for k, m in module.node : k => { hostname = m.hostname, id = m.id, public_ip = m.public_ip } }
}
