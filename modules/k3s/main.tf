locals {
  content = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    version = var.k3s_version
    url     = "https://github.com/k3s-io/k3s/releases/download/${urlencode(var.k3s_version)}/k3s-arm64"
    sha256  = var.sha256
  })
}
