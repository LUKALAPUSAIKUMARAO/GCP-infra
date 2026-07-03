variable "project_id" {
  description = "GCP Project ID"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be a valid GCP project ID format."
  }
}

variable "terraform_service_account_name" {
  description = "Name for Terraform service account"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.terraform_service_account_name)) && length(var.terraform_service_account_name) <= 30
    error_message = "Service account name must be lowercase alphanumeric with hyphens, max 30 characters."
  }
}

variable "github_actions_service_account_name" {
  description = "Name for GitHub Actions service account"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.github_actions_service_account_name)) && length(var.github_actions_service_account_name) <= 30
    error_message = "Service account name must be lowercase alphanumeric with hyphens, max 30 characters."
  }
}

variable "cloud_run_service_account_name" {
  description = "Name for Cloud Run runtime service account"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.cloud_run_service_account_name)) && length(var.cloud_run_service_account_name) <= 30
    error_message = "Service account name must be lowercase alphanumeric with hyphens, max 30 characters."
  }
}

variable "terraform_service_account_roles" {
  description = "IAM roles to grant to Terraform service account (minimum required for infrastructure management)"
  type        = list(string)
  default = [
    "roles/iam.serviceAccountUser",           # Use other service accounts
    "roles/iam.serviceAccountAdmin",          # Create and manage service accounts
    "roles/compute.networkAdmin",             # Manage VPC networks and firewall
    "roles/run.admin",                        # Manage Cloud Run services
    "roles/artifactregistry.admin",           # Manage Artifact Registry
    "roles/redis.admin",                      # Manage Memorystore Redis
    "roles/secretmanager.admin",              # Manage Secret Manager secrets
    "roles/vpcaccess.admin",                  # Manage Serverless VPC Connector
    "roles/monitoring.admin",                 # Manage Cloud Monitoring
    "roles/logging.admin",                    # Manage Cloud Logging
    "roles/serviceusage.serviceUsageAdmin",   # Enable/disable APIs
    "roles/resourcemanager.projectIamAdmin",  # Manage project IAM
  ]
}

variable "github_actions_service_account_roles" {
  description = "IAM roles to grant to GitHub Actions service account (minimum for CI/CD)"
  type        = list(string)
  default = [
    "roles/artifactregistry.writer",    # Push Docker images to Artifact Registry
    "roles/run.developer",              # Deploy to Cloud Run
  ]
}

variable "cloud_run_service_account_roles" {
  description = "IAM roles to grant to Cloud Run runtime service account (minimum for runtime)"
  type        = list(string)
  default = [
    "roles/logging.logWriter",              # Write application logs
    "roles/monitoring.metricWriter",        # Write custom metrics
  ]
}
