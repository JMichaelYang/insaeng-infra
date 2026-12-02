output "part" {
  description = "cloud-init part that installs the Flux Operator and a FluxInstance once the k3s API is ready."
  value = {
    filename = "flux-bootstrap.yaml"
    content  = local.content
  }
}
