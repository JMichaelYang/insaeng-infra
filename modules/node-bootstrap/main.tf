data "cloudinit_config" "this" {
  gzip          = false
  base64_encode = false

  part {
    filename     = "base.yaml"
    content_type = "text/cloud-config"
    content = templatefile("${path.module}/cloud-init.yaml.tftpl", {
      name        = var.name
      ts_auth_key = var.ts_auth_key
      data_device = var.data_device
    })
  }

  dynamic "part" {
    for_each = var.extra_parts
    content {
      filename     = part.value.filename
      content_type = "text/cloud-config"
      merge_type   = "list(append)+dict(no_replace,recurse_dict,recurse_list)+str()"
      content      = part.value.content
    }
  }
}
