output "user_data" {
  description = "Rendered multipart cloud-init config. Contains the Tailscale auth key."
  value       = data.cloudinit_config.this.rendered
  sensitive   = true
}

output "user_data_base64" {
  description = "user_data, base64-encoded."
  value       = base64encode(data.cloudinit_config.this.rendered)
  sensitive   = true
}
