variable "project_id" {
  description = "GCP Project ID"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be a valid GCP project ID format."
  }
}

variable "region" {
  description = "GCP region for Cloud Run services"
  type        = string

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.region))
    error_message = "Region must be a valid GCP region."
  }
}

variable "cloud_run_service_account_email" {
  description = "Service account email for Cloud Run runtime (from IAM module)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+@[a-z0-9-]+\\.iam\\.gserviceaccount\\.com$", var.cloud_run_service_account_email))
    error_message = "Must be a valid service account email."
  }
}

variable "vpc_connector_name" {
  description = "Name of the VPC Access Connector for private Redis access"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.vpc_connector_name)) && length(var.vpc_connector_name) <= 63
    error_message = "VPC Connector name must be lowercase alphanumeric with hyphens."
  }
}

# Backend Service Configuration

variable "backend_service_name" {
  description = "Name of the backend Cloud Run service"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.backend_service_name)) && length(var.backend_service_name) <= 63
    error_message = "Service name must be lowercase alphanumeric with hyphens."
  }
}

variable "backend_image" {
  description = "Container image for backend (from Artifact Registry)"
  type        = string

  validation {
    condition     = can(regex("^[a-z]+-docker\\.pkg\\.dev/.+$", var.backend_image)) || can(regex("^gcr\\.io/.+$", var.backend_image))
    error_message = "Image must be from Artifact Registry or Container Registry."
  }
}

variable "backend_cpu" {
  description = "CPU allocation per instance (0.25, 0.5, 1, 2, 4)"
  type        = string
  default     = "1"

  validation {
    condition     = contains(["0.25", "0.5", "1", "2", "4"], var.backend_cpu)
    error_message = "CPU must be 0.25, 0.5, 1, 2, or 4."
  }
}

variable "backend_memory" {
  description = "Memory allocation per instance (128Mi, 256Mi, 512Mi, 1Gi, 2Gi, 4Gi, 8Gi, 16Gi)"
  type        = string
  default     = "512Mi"

  validation {
    condition = contains([
      "128Mi", "256Mi", "512Mi", "1Gi", "2Gi", "4Gi", "8Gi", "16Gi"
    ], var.backend_memory)
    error_message = "Memory must be a valid Cloud Run memory specification."
  }
}

variable "backend_port" {
  description = "Port the backend container listens on"
  type        = number
  default     = 8080

  validation {
    condition     = var.backend_port > 0 && var.backend_port <= 65535
    error_message = "Port must be between 1 and 65535."
  }
}

variable "backend_environment_variables" {
  description = "Non-sensitive environment variables for backend"
  type        = map(string)
  default     = {}
}

variable "backend_secret_environment_variables" {
  description = "Secret environment variables from Secret Manager (map of ENV_VAR -> {secret, version})"
  type = map(object({
    secret  = string
    version = string
  }))
  default = {}
}

variable "backend_concurrency" {
  description = "Maximum concurrent requests per instance (1-1000)"
  type        = number
  default     = 80

  validation {
    condition     = var.backend_concurrency >= 1 && var.backend_concurrency <= 1000
    error_message = "Concurrency must be between 1 and 1000."
  }
}

variable "backend_min_instances" {
  description = "Minimum number of instances"
  type        = number
  default     = 0

  validation {
    condition     = var.backend_min_instances >= 0 && var.backend_min_instances <= 100
    error_message = "Min instances must be between 0 and 100."
  }
}

variable "backend_max_instances" {
  description = "Maximum number of instances"
  type        = number
  default     = 100

  validation {
    condition     = var.backend_max_instances >= 1 && var.backend_max_instances <= 1000
    error_message = "Max instances must be between 1 and 1000."
  }
}

variable "backend_request_timeout" {
  description = "Request timeout in seconds (3600 max)"
  type        = number
  default     = 60

  validation {
    condition     = var.backend_request_timeout >= 1 && var.backend_request_timeout <= 3600
    error_message = "Timeout must be between 1 and 3600 seconds."
  }
}

variable "backend_health_check_path" {
  description = "Health check path for backend"
  type        = string
  default     = "/"
}

variable "backend_startup_probe_delay" {
  description = "Startup probe initial delay in seconds"
  type        = number
  default     = 0
}

variable "backend_startup_probe_timeout" {
  description = "Startup probe timeout in seconds"
  type        = number
  default     = 1
}

variable "backend_startup_probe_period" {
  description = "Startup probe period in seconds"
  type        = number
  default     = 10
}

variable "backend_startup_probe_threshold" {
  description = "Startup probe failure threshold"
  type        = number
  default     = 3
}

variable "backend_liveness_probe_delay" {
  description = "Liveness probe initial delay in seconds"
  type        = number
  default     = 0
}

variable "backend_liveness_probe_timeout" {
  description = "Liveness probe timeout in seconds"
  type        = number
  default     = 1
}

variable "backend_liveness_probe_period" {
  description = "Liveness probe period in seconds"
  type        = number
  default     = 10
}

variable "backend_liveness_probe_threshold" {
  description = "Liveness probe failure threshold"
  type        = number
  default     = 3
}

variable "backend_volume_mount_path" {
  description = "Path to mount ephemeral storage (empty string to disable)"
  type        = string
  default     = ""
}

variable "backend_ingress_setting" {
  description = "Ingress setting (all, internal, internal-and-cloud-load-balancing)"
  type        = string
  default     = "all"

  validation {
    condition     = contains(["all", "internal", "internal-and-cloud-load-balancing"], var.backend_ingress_setting)
    error_message = "Ingress must be all, internal, or internal-and-cloud-load-balancing."
  }
}

variable "enable_backend_public_access" {
  description = "Allow public access to backend service"
  type        = bool
  default     = false
}

# Frontend Service Configuration

variable "frontend_service_name" {
  description = "Name of the frontend Cloud Run service"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.frontend_service_name)) && length(var.frontend_service_name) <= 63
    error_message = "Service name must be lowercase alphanumeric with hyphens."
  }
}

variable "frontend_image" {
  description = "Container image for frontend (from Artifact Registry)"
  type        = string

  validation {
    condition     = can(regex("^[a-z]+-docker\\.pkg\\.dev/.+$", var.frontend_image)) || can(regex("^gcr\\.io/.+$", var.frontend_image))
    error_message = "Image must be from Artifact Registry or Container Registry."
  }
}

variable "frontend_cpu" {
  description = "CPU allocation per instance (0.25, 0.5, 1, 2, 4)"
  type        = string
  default     = "0.5"

  validation {
    condition     = contains(["0.25", "0.5", "1", "2", "4"], var.frontend_cpu)
    error_message = "CPU must be 0.25, 0.5, 1, 2, or 4."
  }
}

variable "frontend_memory" {
  description = "Memory allocation per instance (128Mi, 256Mi, 512Mi, 1Gi, 2Gi, 4Gi, 8Gi, 16Gi)"
  type        = string
  default     = "256Mi"

  validation {
    condition = contains([
      "128Mi", "256Mi", "512Mi", "1Gi", "2Gi", "4Gi", "8Gi", "16Gi"
    ], var.frontend_memory)
    error_message = "Memory must be a valid Cloud Run memory specification."
  }
}

variable "frontend_port" {
  description = "Port the frontend container listens on"
  type        = number
  default     = 3000

  validation {
    condition     = var.frontend_port > 0 && var.frontend_port <= 65535
    error_message = "Port must be between 1 and 65535."
  }
}

variable "frontend_environment_variables" {
  description = "Non-sensitive environment variables for frontend"
  type        = map(string)
  default     = {}
}

variable "frontend_secret_environment_variables" {
  description = "Secret environment variables from Secret Manager"
  type = map(object({
    secret  = string
    version = string
  }))
  default = {}
}

variable "frontend_concurrency" {
  description = "Maximum concurrent requests per instance (1-1000)"
  type        = number
  default     = 80

  validation {
    condition     = var.frontend_concurrency >= 1 && var.frontend_concurrency <= 1000
    error_message = "Concurrency must be between 1 and 1000."
  }
}

variable "frontend_min_instances" {
  description = "Minimum number of instances"
  type        = number
  default     = 1

  validation {
    condition     = var.frontend_min_instances >= 0 && var.frontend_min_instances <= 100
    error_message = "Min instances must be between 0 and 100."
  }
}

variable "frontend_max_instances" {
  description = "Maximum number of instances"
  type        = number
  default     = 100

  validation {
    condition     = var.frontend_max_instances >= 1 && var.frontend_max_instances <= 1000
    error_message = "Max instances must be between 1 and 1000."
  }
}

variable "frontend_request_timeout" {
  description = "Request timeout in seconds (3600 max)"
  type        = number
  default     = 30

  validation {
    condition     = var.frontend_request_timeout >= 1 && var.frontend_request_timeout <= 3600
    error_message = "Timeout must be between 1 and 3600 seconds."
  }
}

variable "frontend_health_check_path" {
  description = "Health check path for frontend"
  type        = string
  default     = "/"
}

variable "frontend_startup_probe_delay" {
  description = "Startup probe initial delay in seconds"
  type        = number
  default     = 0
}

variable "frontend_startup_probe_timeout" {
  description = "Startup probe timeout in seconds"
  type        = number
  default     = 1
}

variable "frontend_startup_probe_period" {
  description = "Startup probe period in seconds"
  type        = number
  default     = 10
}

variable "frontend_startup_probe_threshold" {
  description = "Startup probe failure threshold"
  type        = number
  default     = 3
}

variable "frontend_liveness_probe_delay" {
  description = "Liveness probe initial delay in seconds"
  type        = number
  default     = 0
}

variable "frontend_liveness_probe_timeout" {
  description = "Liveness probe timeout in seconds"
  type        = number
  default     = 1
}

variable "frontend_liveness_probe_period" {
  description = "Liveness probe period in seconds"
  type        = number
  default     = 10
}

variable "frontend_liveness_probe_threshold" {
  description = "Liveness probe failure threshold"
  type        = number
  default     = 3
}

variable "frontend_volume_mount_path" {
  description = "Path to mount ephemeral storage (empty string to disable)"
  type        = string
  default     = ""
}

variable "frontend_ingress_setting" {
  description = "Ingress setting (all, internal, internal-and-cloud-load-balancing)"
  type        = string
  default     = "all"

  validation {
    condition     = contains(["all", "internal", "internal-and-cloud-load-balancing"], var.frontend_ingress_setting)
    error_message = "Ingress must be all, internal, or internal-and-cloud-load-balancing."
  }
}

variable "frontend_enable_vpc_connector" {
  description = "Enable VPC Connector for frontend (for private backend access)"
  type        = bool
  default     = false
}

variable "enable_frontend_public_access" {
  description = "Allow public access to frontend service"
  type        = bool
  default     = true
}

# Global Configuration

variable "labels" {
  description = "Labels to apply to Cloud Run services"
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
