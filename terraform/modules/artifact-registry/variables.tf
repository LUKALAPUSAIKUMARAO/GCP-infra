variable "project_id" {
  description = "GCP Project ID where the repository will be created"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be a valid GCP project ID format."
  }
}

variable "location" {
  description = "GCP region for the Artifact Registry repository"
  type        = string
  default     = "us-central1"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.location))
    error_message = "Location must be a valid GCP region (e.g., us-central1, europe-west1)."
  }
}

variable "repository_name" {
  description = "Name of the Docker repository"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.repository_name)) && length(var.repository_name) <= 63
    error_message = "Repository name must be lowercase alphanumeric with optional hyphens, max 63 characters."
  }
}

variable "description" {
  description = "Description of the Docker repository"
  type        = string
  default     = "Docker container repository managed by Terraform"
}

variable "immutable_tags" {
  description = "Enable immutable tags for Docker images"
  type        = bool
  default     = false
}

variable "enable_public_read" {
  description = "Allow public read access to the repository (allUsers)"
  type        = bool
  default     = false
}

variable "labels" {
  description = "Labels to apply to the repository"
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
  description = "Prevent destruction of the repository (terraform destroy will fail)"
  type        = bool
  default     = false
}

variable "ignore_changes" {
  description = "Attributes to ignore changes for (lifecycle ignore_changes)"
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for attr in var.ignore_changes :
      contains(["labels", "description"], attr)
    ])
    error_message = "Valid ignore_changes values: labels, description."
  }
}

variable "service_account_roles" {
  description = "Map of service account emails to IAM roles to grant access"
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for role in values(var.service_account_roles) :
      can(regex("^roles/artifactregistry\\.(reader|writer|admin)$", role))
    ])
    error_message = "Valid roles: roles/artifactregistry.reader, roles/artifactregistry.writer, roles/artifactregistry.admin."
  }
}