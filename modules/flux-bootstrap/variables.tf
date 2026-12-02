variable "operator_version" {
  description = "flux-operator release whose install.yaml is applied, such as v0.64.0."
  type        = string

  validation {
    condition     = can(regex("^v\\d+\\.\\d+\\.\\d+$", var.operator_version))
    error_message = "operator_version must look like v<major>.<minor>.<patch>."
  }
}

variable "operator_sha256" {
  description = "sha256 of the release's install.yaml, from its flux-operator_<version>_checksums.txt."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{64}$", var.operator_sha256))
    error_message = "operator_sha256 must be 64 lowercase hex characters."
  }
}

variable "distribution_version" {
  description = "Flux distribution semver expression for the FluxInstance, such as 2.x or 2.7.x."
  type        = string
  default     = "2.x"
  nullable    = false

  validation {
    condition     = can(regex("^\\d+\\.(x|\\d+\\.(x|\\d+))$", var.distribution_version))
    error_message = "distribution_version must look like <major>.x, <major>.<minor>.x or <major>.<minor>.<patch>."
  }
}

variable "sync" {
  description = "Git repository the FluxInstance syncs: an https URL, a branch name and a path within the repository."
  type = object({
    url  = string
    ref  = string
    path = string
  })
  nullable = false

  validation {
    condition     = can(regex("^https://[^\\s]+$", var.sync.url))
    error_message = "sync.url must be an https URL."
  }

  validation {
    condition     = can(regex("^[A-Za-z0-9._/-]+$", var.sync.ref)) && !startswith(var.sync.ref, "refs/")
    error_message = "sync.ref must be a branch name such as main, without a refs/heads/ prefix."
  }

  validation {
    condition     = can(regex("^[A-Za-z0-9._/-]+$", var.sync.path)) && !startswith(var.sync.path, "/")
    error_message = "sync.path must be a relative path within the repository, such as clusters/ash1."
  }
}
