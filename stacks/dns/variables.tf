variable "region" {
  description = "OCI region that holds the Terraform state bucket."
  type        = string
}

variable "state_namespace" {
  description = "Object Storage namespace that holds the Terraform state buckets."
  type        = string
}

variable "oci_auth" {
  description = "OCI auth method for reading remote state, SecurityToken locally or ResourcePrincipal in GitHub Actions."
  type        = string
  default     = "SecurityToken"

  validation {
    condition     = contains(["SecurityToken", "ResourcePrincipal"], var.oci_auth)
    error_message = "oci_auth must be SecurityToken or ResourcePrincipal."
  }
}

variable "oci_profile" {
  description = "OCI CLI config profile used when oci_auth is SecurityToken."
  type        = string
  default     = "insaeng"
}

variable "domain" {
  description = "Porkbun domain that holds the wildcard record."
  type        = string
  default     = "jaewonyang.com"
}

variable "subdomain" {
  description = "Subdomain whose wildcard points at the ingress node, so *.<subdomain>.<domain> resolves to it."
  type        = string
  default     = "apps"

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.subdomain)) && var.subdomain != "www"
    error_message = "subdomain must be a single DNS label other than www, got ${jsonencode(var.subdomain)}."
  }
}

variable "ingress_node" {
  description = "Name of the node in the nodes stack's nodes output whose public IP the wildcard points at."
  type        = string
  default     = "ash1"
}

variable "ttl" {
  description = "TTL of the wildcard record in seconds."
  type        = number
  default     = 600

  validation {
    condition     = var.ttl >= 600 && floor(var.ttl) == var.ttl
    error_message = "ttl must be a whole number of at least 600, Porkbun's minimum, got ${var.ttl}."
  }
}
