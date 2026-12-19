variable "app_name" {
  description = "Name of the EKS cluster and prefix for its AWS resources."
  type        = string
  default     = "ping"
}

variable "kubernetes_version" {
  description = "Kubernetes minor version for the control plane and workers."
  type        = string
  default     = "1.36"
}

variable "api_access_cidrs" {
  description = "Public IPv4 ranges allowed to reach the Kubernetes API."
  type        = set(string)

  validation {
    condition     = length(var.api_access_cidrs) > 0 && alltrue([for cidr in var.api_access_cidrs : can(cidrnetmask(cidr)) && !endswith(cidr, "/0")])
    error_message = "Provide at least one restricted IPv4 CIDR."
  }
}

variable "workers" {
  description = "Worker instance types, root disk size in GiB and node counts."
  type = object({
    instance_types = optional(list(string), ["t3.medium"])
    disk_size      = optional(number)
    desired_size   = optional(number, 2)
    min_size       = optional(number, 2)
    max_size       = optional(number, 2)
  })
  default = {}

  validation {
    condition     = var.workers.min_size <= var.workers.desired_size && var.workers.desired_size <= var.workers.max_size
    error_message = "The desired worker count must be between min_size and max_size."
  }
}
