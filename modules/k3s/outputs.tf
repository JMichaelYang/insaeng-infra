output "part" {
  description = "cloud-init part that installs and starts the k3s server."
  value = {
    filename = "k3s.yaml"
    content  = local.content
  }
}
