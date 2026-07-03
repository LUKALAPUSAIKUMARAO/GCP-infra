variable "project_id" {
  description = "GCP Project ID"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be a valid GCP project ID format."
  }
}

variable "region" {
  description = "GCP region for resources"
  type        = string
  default     = "us-central1"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.region))
    error_message = "Region must be a valid GCP region."
  }
}

# VPC Configuration
variable "network_name" {
  description = "Name of the VPC network"
  type        = string

  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]{0,61}[a-z0-9])?$", var.network_name)) && length(var.network_name) <= 63
    error_message = "Network name must be lowercase alphanumeric with hyphens, max 63 characters."
  }
}

variable "network_description" {
  description = "Description of the VPC network"
  type        = string
  default     = "Custom VPC network for Cloud Run and microservices"
}

variable "routing_mode" {
  description = "Network routing mode (REGIONAL or GLOBAL)"
  type        = string
  default     = "REGIONAL"

  validation {
    condition     = contains(["REGIONAL", "GLOBAL"], var.routing_mode)
    error_message = "Routing mode must be REGIONAL or GLOBAL."
  }
}

variable "delete_default_routes" {
  description = "Delete default internet gateway route"
  type        = bool
  default     = true
}

# Subnet Configuration
variable "subnet_name" {
  description = "Name of the subnet"
  type        = string

  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]{0,61}[a-z0-9])?$", var.subnet_name)) && length(var.subnet_name) <= 63
    error_message = "Subnet name must be lowercase alphanumeric with hyphens, max 63 characters."
  }
}

variable "subnet_description" {
  description = "Description of the subnet"
  type        = string
  default     = "Private subnet with Google Private Access"
}

variable "subnet_cidr" {
  description = "CIDR block for the subnet"
  type        = string

  validation {
    condition     = can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/[0-9]{1,2}$", var.subnet_cidr))
    error_message = "Subnet CIDR must be a valid IPv4 CIDR block (e.g., 10.0.0.0/24)."
  }
}

# Flow Logs Configuration
variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs for the subnet"
  type        = bool
  default     = false
}

variable "flow_log_aggregation_interval" {
  description = "Aggregation interval for flow logs (INTERVAL_5_SEC or INTERVAL_30_SEC)"
  type        = string
  default     = "INTERVAL_5_SEC"

  validation {
    condition     = contains(["INTERVAL_5_SEC", "INTERVAL_30_SEC"], var.flow_log_aggregation_interval)
    error_message = "Aggregation interval must be INTERVAL_5_SEC or INTERVAL_30_SEC."
  }
}

variable "flow_log_sampling_rate" {
  description = "Sampling rate for flow logs (0.0 to 1.0)"
  type        = number
  default     = 0.5

  validation {
    condition     = var.flow_log_sampling_rate >= 0 && var.flow_log_sampling_rate <= 1
    error_message = "Flow log sampling rate must be between 0.0 and 1.0."
  }
}

variable "flow_log_metadata" {
  description = "Metadata option for flow logs (INCLUDE_ALL_METADATA or EXCLUDE_ALL_METADATA)"
  type        = string
  default     = "INCLUDE_ALL_METADATA"

  validation {
    condition     = contains(["INCLUDE_ALL_METADATA", "EXCLUDE_ALL_METADATA"], var.flow_log_metadata)
    error_message = "Metadata must be INCLUDE_ALL_METADATA or EXCLUDE_ALL_METADATA."
  }
}

# Firewall Configuration
variable "allow_ssh" {
  description = "Enable SSH access to resources"
  type        = bool
  default     = false
}

variable "ssh_source_ranges" {
  description = "CIDR ranges allowed for SSH access"
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for cidr in var.ssh_source_ranges :
      can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/[0-9]{1,2}$", cidr))
    ])
    error_message = "SSH source ranges must be valid CIDR blocks."
  }
}

variable "allow_health_checks" {
  description = "Allow health check traffic from Google Cloud"
  type        = bool
  default     = true
}

variable "enable_deny_all_egress" {
  description = "Enable deny-all egress rule (requires explicit allow rules)"
  type        = bool
  default     = false
}

# Labels
variable "labels" {
  description = "Labels to apply to all resources"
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