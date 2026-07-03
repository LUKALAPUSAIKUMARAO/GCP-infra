variable "project_id" {
  description = "GCP Project ID"
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be a valid GCP project ID format."
  }
}

variable "region" {
  description = "GCP Region for primary resources"
  type        = string
  default     = "us-central1"
  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.region))
    error_message = "Region must be a valid GCP region."
  }
}

variable "environment" {
  description = "Environment name (dev, prod, staging)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "resource_prefix" {
  description = "Prefix for all resource names"
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*[a-z0-9]$", var.resource_prefix)) && length(var.resource_prefix) <= 15
    error_message = "Resource prefix must start with lowercase letter, contain only lowercase letters, numbers, and hyphens, and be max 15 characters."
  }
}

variable "enable_apis" {
  description = "Enable required GCP APIs"
  type        = bool
  default     = true
}

variable "artifact_registry_location" {
  description = "Location for Artifact Registry repository"
  type        = string
  default     = "us-central1"
}

variable "artifact_registry_repository_format" {
  description = "Format of Artifact Registry repository"
  type        = string
  default     = "DOCKER"
}

variable "memorystore_region" {
  description = "Region for Memorystore Redis"
  type        = string
  default     = "us-central1"
}

variable "memorystore_tier" {
  description = "Memorystore tier (BASIC or STANDARD)"
  type        = string
  default     = "BASIC"
  validation {
    condition     = contains(["BASIC", "STANDARD"], var.memorystore_tier)
    error_message = "Tier must be BASIC or STANDARD."
  }
}

variable "memorystore_memory_size_gb" {
  description = "Memorystore memory size in GB"
  type        = number
  default     = 1
  validation {
    condition     = var.memorystore_memory_size_gb >= 1 && var.memorystore_memory_size_gb <= 300
    error_message = "Memory size must be between 1 and 300 GB."
  }
}

variable "cloud_run_region" {
  description = "Region for Cloud Run services"
  type        = string
  default     = "us-central1"
}

variable "cloud_run_concurrency" {
  description = "Cloud Run maximum concurrent requests per instance"
  type        = number
  default     = 80
  validation {
    condition     = var.cloud_run_concurrency >= 1 && var.cloud_run_concurrency <= 1000
    error_message = "Concurrency must be between 1 and 1000."
  }
}

variable "cloud_run_cpu" {
  description = "Cloud Run CPU allocation"
  type        = string
  default     = "1"
  validation {
    condition     = contains(["0.25", "0.5", "1", "2", "4"], var.cloud_run_cpu)
    error_message = "CPU must be one of: 0.25, 0.5, 1, 2, 4."
  }
}

variable "cloud_run_memory" {
  description = "Cloud Run memory allocation"
  type        = string
  default     = "512Mi"
  validation {
    condition     = can(regex("^[0-9]+(Mi|Gi)$", var.cloud_run_memory))
    error_message = "Memory must be in format like 512Mi, 1Gi, etc."
  }
}

variable "cloud_run_min_instances" {
  description = "Cloud Run minimum number of instances"
  type        = number
  default     = 0
  validation {
    condition     = var.cloud_run_min_instances >= 0 && var.cloud_run_min_instances <= 100
    error_message = "Min instances must be between 0 and 100."
  }
}

variable "cloud_run_max_instances" {
  description = "Cloud Run maximum number of instances"
  type        = number
  default     = 100
  validation {
    condition     = var.cloud_run_max_instances >= 1 && var.cloud_run_max_instances <= 10000
    error_message = "Max instances must be between 1 and 10000."
  }
}

variable "vpc_connector_machine_type" {
  description = "VPC Connector machine type (f1-micro or e2-micro)"
  type        = string
  default     = "e2-micro"
  validation {
    condition     = contains(["f1-micro", "e2-micro"], var.vpc_connector_machine_type)
    error_message = "Machine type must be f1-micro or e2-micro."
  }
}

variable "vpc_connector_max_throughput" {
  description = "VPC Connector max throughput"
  type        = number
  default     = 200
  validation {
    condition     = var.vpc_connector_max_throughput >= 200 && var.vpc_connector_max_throughput <= 1000
    error_message = "Max throughput must be between 200 and 1000."
  }
}

variable "labels" {
  description = "Labels to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Network tags"
  type        = list(string)
  default     = []
}