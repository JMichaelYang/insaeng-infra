terraform {
  required_version = "= 1.17.2"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 9.0"
    }
    tailscale = {
      source  = "tailscale/tailscale"
      version = "~> 0.30"
    }
  }
}
