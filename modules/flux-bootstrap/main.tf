locals {
  instance = {
    apiVersion = "fluxcd.controlplane.io/v1"
    kind       = "FluxInstance"
    metadata = {
      name      = "flux"
      namespace = "flux-system"
    }
    spec = {
      distribution = {
        version  = var.distribution_version
        registry = "ghcr.io/fluxcd"
      }
      components = [
        "source-controller",
        "kustomize-controller",
        "helm-controller",
        "notification-controller",
      ]
      cluster = {
        type = "kubernetes"
      }
      sync = {
        kind = "GitRepository"
        url  = var.sync.url
        ref  = "refs/heads/${var.sync.ref}"
        path = var.sync.path
      }
    }
  }

  content = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    version  = var.operator_version
    url      = "https://github.com/controlplaneio-fluxcd/flux-operator/releases/download/${urlencode(var.operator_version)}/install.yaml"
    sha256   = var.operator_sha256
    instance = yamlencode(local.instance)
  })
}
