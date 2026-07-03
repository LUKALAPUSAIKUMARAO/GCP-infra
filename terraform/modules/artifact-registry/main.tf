# Docker Repository in Artifact Registry
resource "google_artifact_registry_repository" "docker_repo" {
  project           = var.project_id
  location          = var.location
  repository_id     = var.repository_name
  format            = "DOCKER"
  description       = var.description
  docker_config {
    immutable_tags = var.immutable_tags
  }

  labels = merge(
    var.labels,
    {
      repository_type = "docker"
      managed_by      = "terraform"
    }
  )

  lifecycle {
    prevent_destroy       = var.prevent_destroy
    ignore_changes        = var.ignore_changes
    create_before_destroy = false
  }
}

# Optional: IAM binding for public read access
resource "google_artifact_registry_repository_iam_binding" "public_readers" {
  count = var.enable_public_read ? 1 : 0

  project    = google_artifact_registry_repository.docker_repo.project
  location   = google_artifact_registry_repository.docker_repo.location
  repository = google_artifact_registry_repository.docker_repo.name
  role       = "roles/artifactregistry.reader"
  members    = ["allUsers"]
}

# Optional: IAM binding for service accounts
resource "google_artifact_registry_repository_iam_member" "service_account_access" {
  for_each = var.service_account_roles

  project    = google_artifact_registry_repository.docker_repo.project
  location   = google_artifact_registry_repository.docker_repo.location
  repository = google_artifact_registry_repository.docker_repo.name
  role       = each.value
  member     = each.key
}
