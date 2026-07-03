output "enabled_services" {
  description = "List of enabled GCP APIs"
  value       = local.required_apis
}

output "api_service_ids" {
  description = "Map of API names to their resource IDs"
  value = {
    for service in google_project_service.required_apis :
    service.service => service.id
  }
}

output "project_id" {
  description = "The project ID where APIs were enabled"
  value       = var.project_id
}