variable "k3s_version" {
  description = "k3s release to install, such as v1.37.2+k3s1."
  type        = string

  validation {
    condition     = can(regex("^v\\d+\\.\\d+\\.\\d+\\+k3s\\d+$", var.k3s_version))
    error_message = "k3s_version must look like v<major>.<minor>.<patch>+k3s<n>."
  }
}

variable "sha256" {
  description = "sha256 of the release's k3s-arm64 binary, from its sha256sum-arm64.txt."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{64}$", var.sha256))
    error_message = "sha256 must be 64 lowercase hex characters."
  }
}

variable "name" {
  description = "Node name, which is also its tailnet hostname."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", var.name))
    error_message = "name must be a DNS label: lowercase letters, digits and hyphens, at most 63 characters."
  }
}

variable "tailnet_domain" {
  description = "The tailnet's MagicDNS domain, such as example.ts.net."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+\\.ts\\.net$", var.tailnet_domain))
    error_message = "tailnet_domain must look like <tailnet>.ts.net."
  }
}

variable "disable" {
  description = "k3s built-in components to disable; empty keeps k3s defaults such as traefik."
  type        = list(string)
  default     = []
  nullable    = false
}
