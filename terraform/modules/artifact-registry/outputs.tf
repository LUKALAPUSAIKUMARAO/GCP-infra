output "repository_id" {
  description = "The repository ID"
  value       = google_artifact_registry_repository.docker_repo.repository_id
}

output "repository_name" {
  description = "The repository name (unique identifier)"
  value       = google_artifact_registry_repository.docker_repo.name
}

output "repository_url" {
  description = "The full repository URL for Docker operations"
  value       = google_artifact_registry_repository.docker_repo.id
}

output "docker_registry_url" {
  description = "Docker registry URL for pulling/pushing images"
  value       = "${var.location}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.docker_repo.name}"
}

output "docker_registry_hostname" {
  description = "Docker registry hostname"
  value       = "${var.location}-docker.pkg.dev"
}

output "project_id" {
  description = "Project ID where repository is located"
  value       = google_artifact_registry_repository.docker_repo.project
}

output "location" {
  description = "Location of the repository"
  value       = google_artifact_registry_repository.docker_repo.location
}

output "format" {
  description = "Repository format (always DOCKER)"
  value       = google_artifact_registry_repository.docker_repo.format
}

output "description" {
  description = "Repository description"
  value       = google_artifact_registry_repository.docker_repo.description
}

output "create_time" {
  description = "The creation timestamp of the repository"
  value       = google_artifact_registry_repository.docker_repo.create_time
}

output "update_time" {
  description = "Last update timestamp of the repository"
  value       = google_artifact_registry_repository.docker_repo.update_time
}

output "repository_full_resource_name" {
  description = "Full resource name of the repository"
  value       = google_artifact_registry_repository.docker_repo.id
}

output "immutable_tags_enabled" {
  description = "Whether immutable tags are enabled"
  value       = var.immutable_tags
}

output "labels" {
  description = "Labels applied to the repository"
  value       = google_artifact_registry_repository.docker_repo.labels
}

output "public_read_enabled" {
  description = "Whether public read access is enabled"
  value       = var.enable_public_read
}

output "docker_auth_command" {
  description = "Command to configure Docker authentication"
  value       = "gcloud auth configure-docker ${var.location}-docker.pkg.dev"
}

output "example_image_url" {
  description = "Example image URL for reference"
  value       = "${var.location}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.docker_repo.name}/myapp:latest"
}