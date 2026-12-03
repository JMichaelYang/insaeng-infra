variable "region" {
  description = "OCI region the provider talks to."
  type        = string
}

variable "compartment_id" {
  description = "OCID of the insaeng compartment that holds the nodes and volumes."
  type        = string
}

variable "state_namespace" {
  description = "Object Storage namespace that holds the Terraform state buckets."
  type        = string
}

variable "oci_auth" {
  description = "OCI provider auth method, SecurityToken locally or ResourcePrincipal in GitHub Actions."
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

variable "volumes" {
  description = "Block volumes keyed by name, each with a size in GB and a 1-based availability domain index."
  type = map(object({
    size_gb = number
    ad      = number
  }))
  default = {
    "ash1-data" = {
      size_gb = 150
      ad      = 1
    }
  }

  validation {
    condition     = alltrue([for v in values(var.volumes) : v.ad >= 1 && v.ad <= 3 && floor(v.ad) == v.ad])
    error_message = "Every volume's ad must be a whole number from 1 to 3, got ${jsonencode({ for k, v in var.volumes : k => v.ad })}."
  }

  validation {
    condition     = alltrue([for v in values(var.volumes) : v.size_gb >= 50])
    error_message = "Every volume's size_gb must be at least 50, OCI's minimum block volume size, got ${jsonencode({ for k, v in var.volumes : k => v.size_gb })}."
  }

  validation {
    condition     = sum(concat([0], [for n in values(var.nodes) : n.boot_gb])) + sum(concat([0], [for v in values(var.volumes) : v.size_gb])) <= 200
    error_message = "Total storage is ${sum(concat([0], [for n in values(var.nodes) : n.boot_gb])) + sum(concat([0], [for v in values(var.volumes) : v.size_gb]))} GB (${sum(concat([0], [for n in values(var.nodes) : n.boot_gb]))} GB of boot volumes across ${length(var.nodes)} nodes + ${sum(concat([0], [for v in values(var.volumes) : v.size_gb]))} GB of volumes), over the 200 GB free-tier cap."
  }

  validation {
    condition     = alltrue([for n in values(var.nodes) : contains(keys(var.volumes), n.volume)])
    error_message = "Every node's volume must be a key of volumes ${jsonencode(keys(var.volumes))}, but these nodes name a missing one: ${jsonencode({ for k, n in var.nodes : k => n.volume if !contains(keys(var.volumes), n.volume) })}."
  }
}

variable "nodes" {
  description = "A1 nodes keyed by name, each with its OCPUs, memory in GB, boot volume size in GB, the key of its data volume, a generation counter and whether it runs k3s."
  type = map(object({
    ocpus       = number
    memory_gb   = number
    boot_gb     = number
    volume      = string
    generation  = number
    k3s         = optional(bool, false)
    k3s_disable = optional(list(string), [])
    flux = optional(object({
      url  = string
      ref  = optional(string, "main")
      path = string
    }))
  }))
  default = {
    ash1 = {
      ocpus       = 4
      memory_gb   = 24
      boot_gb     = 50
      volume      = "ash1-data"
      generation  = 10
      k3s         = true
      k3s_disable = ["traefik"]
      flux = {
        url  = "https://github.com/JMichaelYang/insaeng-platform"
        path = "clusters/ash1"
      }
    }
  }

  validation {
    condition     = sum(concat([0], [for n in values(var.nodes) : n.ocpus])) <= 4
    error_message = "Total ocpus across nodes is ${sum(concat([0], [for n in values(var.nodes) : n.ocpus]))}, over the 4 OCPU free-tier cap."
  }

  validation {
    condition     = sum(concat([0], [for n in values(var.nodes) : n.memory_gb])) <= 24
    error_message = "Total memory_gb across nodes is ${sum(concat([0], [for n in values(var.nodes) : n.memory_gb]))}, over the 24 GB free-tier cap."
  }

  validation {
    condition     = alltrue([for n in values(var.nodes) : n.boot_gb >= 50 && floor(n.boot_gb) == n.boot_gb])
    error_message = "Every node's boot_gb must be a whole number of at least 50, OCI's minimum boot volume size, got ${jsonencode({ for k, n in var.nodes : k => n.boot_gb })}."
  }

  validation {
    condition     = alltrue([for n in values(var.nodes) : n.flux == null || n.k3s])
    error_message = "A node that sets flux must also set k3s = true, but these nodes do not: ${jsonencode([for k, n in var.nodes : k if n.flux != null && !n.k3s])}."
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
