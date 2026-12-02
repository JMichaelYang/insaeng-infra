locals {
  config = merge(
    {
      data-dir      = "/data/k3s"
      node-name     = var.name
      flannel-iface = "tailscale0"
      tls-san       = [var.name, "${var.name}.${var.tailnet_domain}"]
    },
    length(var.disable) > 0 ? { disable = var.disable } : {},
  )

  content = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    version = var.k3s_version
    url     = "https://github.com/k3s-io/k3s/releases/download/${urlencode(var.k3s_version)}/k3s-arm64"
    sha256  = var.sha256
    config  = yamlencode(local.config)
  })
}
