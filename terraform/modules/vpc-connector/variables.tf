variable "project_id" {
  description = "GCP Project ID"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be a valid GCP project ID format."
  }
}

variable "region" {
  description = "GCP region for the VPC Access Connector"
  type        = string
  default     = "us-central1"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.region))
    error_message = "Region must be a valid GCP region."
  }
}

variable "connector_name" {
  description = "Name of the VPC Access Connector"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.connector_name)) && length(var.connector_name) <= 63
    error_message = "Connector name must be lowercase alphanumeric with hyphens, max 63 characters."
  }
}

variable "subnet_name" {
  description = "Name of the subnet in the VPC (e.g., 'myapp-subnet')"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.subnet_name)) && length(var.subnet_name) <= 63
    error_message = "Subnet name must be lowercase alphanumeric with hyphens, max 63 characters."
  }
}

variable "machine_type" {
  description = "Machine type for the connector (e2-micro or f1-micro)"
  type        = string
  default     = "e2-micro"

  validation {
    condition     = contains(["e2-micro", "f1-micro"], var.machine_type)
    error_message = "Machine type must be e2-micro or f1-micro."
  }
}

variable "min_throughput" {
  description = "Minimum throughput in Mbps"
  type        = number
  default     = 200

  validation {
    condition     = var.min_throughput >= 200 && var.min_throughput <= 1000
    error_message = "Min throughput must be between 200 and 1000 Mbps."
  }
}

variable "max_throughput" {
  description = "Maximum throughput in Mbps"
  type        = number
  default     = 300

  validation {
    condition     = var.max_throughput >= 200 && var.max_throughput <= 1000
    error_message = "Max throughput must be between 200 and 1000 Mbps."
  }
}

variable "min_instances" {
  description = "Minimum number of instances (2 for HA, 3+ for production)"
  type        = number
  default     = 2

  validation {
    condition     = var.min_instances >= 2 && var.min_instances <= 10
    error_message = "Min instances must be between 2 and 10."
  }
}

variable "max_instances" {
  description = "Maximum number of instances"
  type        = number
  default     = 10

  validation {
    condition     = var.max_instances >= 2 && var.max_instances <= 10
    error_message = "Max instances must be between 2 and 10."
  }
}

variable "ip_cidr_range" {
  description = "Optional CIDR range for the connector (auto-generated if not specified)"
  type        = string
  default     = null

  validation {
    condition = var.ip_cidr_range == null || can(regex(
      "^([0-9]{1,3}\\.){3}[0-9]{1,3}/[0-9]{1,2}$",
      var.ip_cidr_range
    ))
    error_message = "IP CIDR range must be a valid IPv4 CIDR block."
  }
}

variable "labels" {
  description = "Labels to apply to the connector"
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k, v in var.labels :
      can(regex("^[a-z0-9-_]*$", k)) && length(k) <= 63 && length(v) <= 63
    ])
    error_message = "Labels must be lowercase alphanumeric with hyphens/underscores, max 63 chars each."
  }
}