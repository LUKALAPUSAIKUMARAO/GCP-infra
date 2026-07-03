variable "project_id" {
  description = "GCP Project ID"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be a valid GCP project ID format."
  }
}

variable "secrets" {
  description = <<-EOT
    Map of secrets to create. Each secret defines:
    - name: Secret identifier (lowercase alphanumeric and hyphens)
    - automatic_replication: Use automatic replication (default: true)
    - user_managed_replicas: Locations for user-managed replication (if automatic_replication=false)
    - labels: Secret-specific labels
    - service_account_roles: Service accounts that can access this secret (in format: serviceAccount:SA_EMAIL)
    - custom_iam_roles: Additional custom IAM roles with specific members
    - rotation_enabled: Enable automatic rotation schedule
    - rotation_period: Rotation interval (e.g., "2592000s" for 30 days)
    - next_rotation_time: When next rotation occurs (RFC 3339 format)
    - ttl: Time-to-live in seconds (auto-expire secret)
    - prevent_destroy: Prevent accidental destruction
    
    NOTE: Secret values are NOT stored in Terraform. Use 'gcloud secrets versions add' or
    GitHub Actions to inject actual values after secret resource is created.
  EOT
  type = map(object({
    name                      = string
    automatic_replication     = optional(bool, true)
    user_managed_replicas     = optional(list(object({
      location = string
    })), [])
    labels                    = optional(map(string), {})
    service_account_roles     = optional(list(string), [])
    custom_iam_roles = optional(list(object({
      role    = string
      members = list(string)
    })), [])
    rotation_enabled          = optional(bool, false)
    rotation_period           = optional(string, "")
    next_rotation_time        = optional(string, "")
    ttl                       = optional(number, null)
    prevent_destroy           = optional(bool, true)
  }))

  validation {
    condition = alltrue([
      for secret_key, secret in var.secrets :
      can(regex("^[a-z0-9-]{1,255}$", secret.name)) && !can(regex("^-|-$", secret.name))
    ])
    error_message = "Secret names must be 1-255 lowercase alphanumeric characters and hyphens (not starting/ending with hyphen)."
  }

  validation {
    condition = alltrue([
      for secret_key, secret in var.secrets :
      !secret.automatic_replication ? length(secret.user_managed_replicas) > 0 : true
    ])
    error_message = "Must specify user_managed_replicas when automatic_replication is false."
  }

  validation {
    condition = alltrue([
      for secret_key, secret in var.secrets :
      !secret.rotation_enabled ? true : (
        secret.rotation_period != "" && can(regex("^[0-9]+s$", secret.rotation_period))
      )
    ])
    error_message = "rotation_period must be specified in seconds format (e.g., '2592000s') when rotation_enabled is true."
  }

  validation {
    condition = alltrue([
      for secret_key, secret in var.secrets :
      secret.ttl == null ? true : (secret.ttl > 0 && secret.ttl <= 3153600000)
    ])
    error_message = "TTL must be between 1 second and 100 years (3153600000 seconds)."
  }
}

variable "labels" {
  description = "Global labels to apply to all secrets"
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
