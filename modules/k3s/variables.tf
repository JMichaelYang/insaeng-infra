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
