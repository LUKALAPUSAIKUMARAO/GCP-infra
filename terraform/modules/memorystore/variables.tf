variable "project_id" {
  description = "GCP Project ID"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be a valid GCP project ID format."
  }
}

variable "region" {
  description = "GCP region for the Memorystore Redis instance"
  type        = string

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.region))
    error_message = "Region must be a valid GCP region."
  }
}

variable "instance_name" {
  description = "Name of the Redis instance"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{1,40}$", var.instance_name)) && !can(regex("^-|-$", var.instance_name))
    error_message = "Instance name must be 1-40 lowercase letters, numbers, and hyphens (not starting/ending with hyphen)."
  }
}

variable "display_name" {
  description = "Human-readable name for the Redis instance"
  type        = string
  default     = ""
}

variable "memory_size_gb" {
  description = "Memory size in GB. For BASIC: 1-50. For STANDARD: 1-300."
  type        = number

  validation {
    condition     = var.memory_size_gb >= 1 && var.memory_size_gb <= 300
    error_message = "Memory size must be between 1 and 300 GB."
  }
}

variable "tier" {
  description = "Redis tier (BASIC for single-node, STANDARD for HA with replication)"
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["BASIC", "STANDARD"], var.tier)
    error_message = "Tier must be BASIC or STANDARD."
  }
}

variable "location_id" {
  description = "Zone name for single-zone deployment (e.g., 'us-central1-a'). Leave empty for multi-zone."
  type        = string
  default     = ""
}

variable "redis_version" {
  description = "Redis version (e.g., '7.0', '6.x', '5.0')"
  type        = string
  default     = "7.0"

  validation {
    condition     = contains(["7.0", "6.x", "5.0"], var.redis_version)
    error_message = "Redis version must be 7.0, 6.x, or 5.0."
  }
}

variable "authorized_network" {
  description = "Authorized network name (VPC) for private connectivity"
  type        = string

  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]*[a-z0-9])?$", var.authorized_network)) && length(var.authorized_network) <= 63
    error_message = "Network name must be lowercase alphanumeric with hyphens."
  }
}

variable "reserved_ip_range" {
  description = "Reserved IP range in CIDR format (e.g., '10.1.0.0/28') for private service connection"
  type        = string

  validation {
    condition     = can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/[0-9]{1,2}$", var.reserved_ip_range))
    error_message = "Reserved IP range must be a valid IPv4 CIDR block."
  }
}

variable "auth_enabled" {
  description = "Enable AUTH for secure access"
  type        = bool
  default     = true
}

variable "auth_string" {
  description = "AUTH password (16-128 characters). Required if auth_enabled is true. Generate strong password."
  type        = string
  sensitive   = true
  default     = ""

  validation {
    condition = var.auth_enabled ? (length(var.auth_string) >= 16 && length(var.auth_string) <= 128) : true
    error_message = "AUTH string must be 16-128 characters when AUTH is enabled."
  }
}

variable "replica_count" {
  description = "Number of replica nodes for STANDARD tier (1-4). Only applies to STANDARD tier."
  type        = number
  default     = 1

  validation {
    condition     = var.replica_count >= 1 && var.replica_count <= 4
    error_message = "Replica count must be between 1 and 4."
  }
}

variable "connect_mode" {
  description = "Connection mode (PRIVATE_SERVICE_ACCESS or PUBLIC_SERVICE_ACCESS)"
  type        = string
  default     = "PRIVATE_SERVICE_ACCESS"

  validation {
    condition     = contains(["PRIVATE_SERVICE_ACCESS", "PUBLIC_SERVICE_ACCESS"], var.connect_mode)
    error_message = "Connect mode must be PRIVATE_SERVICE_ACCESS or PUBLIC_SERVICE_ACCESS."
  }
}

variable "maintenance_day" {
  description = "Day of week for maintenance window (MONDAY-SUNDAY)"
  type        = string
  default     = "SUNDAY"

  validation {
    condition     = contains(["SUNDAY", "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY"], var.maintenance_day)
    error_message = "Maintenance day must be a valid day of the week."
  }
}

variable "maintenance_hour" {
  description = "Hour of day for maintenance window (0-23 UTC)"
  type        = number
  default     = 2

  validation {
    condition     = var.maintenance_hour >= 0 && var.maintenance_hour <= 23
    error_message = "Maintenance hour must be between 0 and 23."
  }
}

variable "maintenance_duration" {
  description = "Duration of maintenance window in seconds"
  type        = number
  default     = 3600

  validation {
    condition     = var.maintenance_duration > 0 && var.maintenance_duration % 60 == 0
    error_message = "Maintenance duration must be positive and divisible by 60."
  }
}

variable "persistence_type" {
  description = "Persistence type (RDB for snapshot-based, NONE for no persistence). Only for STANDARD."
  type        = string
  default     = "RDB"

  validation {
    condition     = contains(["RDB", "NONE"], var.persistence_type)
    error_message = "Persistence type must be RDB or NONE."
  }
}

variable "rdb_snapshot_period" {
  description = "Snapshot period in hours (1, 6, 12) for RDB persistence. Only applies when persistence_type is RDB."
  type        = string
  default     = "6h"

  validation {
    condition     = contains(["1h", "6h", "12h"], var.rdb_snapshot_period)
    error_message = "Snapshot period must be 1h, 6h, or 12h."
  }
}

variable "backup_enabled" {
  description = "Enable automatic backups for disaster recovery (STANDARD tier only)"
  type        = bool
  default     = true
}

variable "transit_encryption_mode" {
  description = "Transit encryption mode (SERVER_AUTHENTICATION or DISABLED)"
  type        = string
  default     = "SERVER_AUTHENTICATION"

  validation {
    condition     = contains(["SERVER_AUTHENTICATION", "DISABLED"], var.transit_encryption_mode)
    error_message = "Transit encryption mode must be SERVER_AUTHENTICATION or DISABLED."
  }
}

variable "labels" {
  description = "Labels to apply to the Redis instance"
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

variable "prevent_destroy" {
  description = "Prevent accidental destruction of the Redis instance"
  type        = bool
  default     = true
}
