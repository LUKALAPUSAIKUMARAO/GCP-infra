locals {
  # List of required Google Cloud APIs
  required_apis = [
    "run.googleapis.com",                   # Cloud Run
    "artifactregistry.googleapis.com",      # Artifact Registry
    "secretmanager.googleapis.com",         # Secret Manager
    "compute.googleapis.com",               # Compute Engine (required for VPC)
    "redis.googleapis.com",                 # Memorystore Redis
    "logging.googleapis.com",               # Cloud Logging
    "monitoring.googleapis.com",            # Cloud Monitoring
    "iam.googleapis.com",                   # Identity and Access Management
    "serviceusage.googleapis.com",          # Service Usage
    "vpcaccess.googleapis.com",             # Serverless VPC Access
  ]
}

# Enable required Google Cloud APIs
resource "google_project_service" "required_apis" {
  for_each = toset(local.required_apis)

  project = var.project_id
  service = each.value

  # Keep APIs enabled even after terraform destroy
  disable_on_destroy = false

  # Prevent API deletion if there are dependent resources
  disable_on_destroy_depends_on = []
}