output "vcn_id" {
  description = "OCID of the insaeng VCN."
  value       = module.network.vcn_id
}

output "subnet_id" {
  description = "OCID of the public regional subnet, read by the nodes stack."
  value       = module.network.subnet_id
}
