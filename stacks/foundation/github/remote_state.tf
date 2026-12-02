variable "tenancy_ocid" {
  description = "OCID of the tenancy that CI authenticates against."
  type        = string
}

variable "region" {
  description = "OCI region of the tenancy and the state buckets."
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

variable "porkbun_api_key" {
  description = "Porkbun API key that CI uses to manage DNS records, supplied from the password manager."
  type        = string
  sensitive   = true
  nullable    = false
}

variable "porkbun_secret_api_key" {
  description = "Porkbun secret API key paired with porkbun_api_key, supplied from the password manager."
  type        = string
  sensitive   = true
  nullable    = false
}

data "terraform_remote_state" "foundation_oci" {
  backend = "oci"

  config = {
    bucket              = "insaeng-tfstate-foundation"
    namespace           = var.state_namespace
    region              = var.region
    key                 = "foundation/oci/terraform.tfstate"
    auth                = var.oci_auth
    config_file_profile = var.oci_auth == "SecurityToken" ? var.oci_profile : null
  }
}

data "terraform_remote_state" "foundation_tailscale" {
  backend = "oci"

  config = {
    bucket              = "insaeng-tfstate-foundation"
    namespace           = var.state_namespace
    region              = var.region
    key                 = "foundation/tailscale/terraform.tfstate"
    auth                = var.oci_auth
    config_file_profile = var.oci_auth == "SecurityToken" ? var.oci_profile : null
  }
}
