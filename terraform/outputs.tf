# Output values from the infrastructure

# Project outputs
output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}

output "region" {
  description = "Primary GCP Region"
  value       = var.region
}

output "environment" {
  description = "Environment name"
  value       = var.environment
}

# Resource naming
output "resource_name_prefix" {
  description = "Resource name prefix used for all resources"
  value       = local.resource_name_prefix
}

# Artifact Registry outputs
output "artifact_registry_repository_url" {
  description = "Artifact Registry repository URL"
  value       = module.artifact_registry.repository_url
}

output "artifact_registry_repository_name" {
  description = "Artifact Registry repository name"
  value       = module.artifact_registry.repository_name
}

# Service account outputs
output "terraform_service_account_email" {
  description = "Terraform service account email"
  value       = module.iam.terraform_service_account_email
}

output "github_actions_service_account_email" {
  description = "GitHub Actions service account email"
  value       = module.iam.github_actions_service_account_email
}

output "cloud_run_service_account_email" {
  description = "Cloud Run service account email"
  value       = module.iam.cloud_run_service_account_email
}

# Network outputs
output "vpc_network_name" {
  description = "VPC network name"
  value       = module.networking.vpc_network_name
}

output "subnet_name" {
  description = "Subnet name"
  value       = module.networking.subnet_name
}

output "subnet_cidr" {
  description = "Subnet CIDR range"
  value       = module.networking.subnet_cidr
}

# VPC Connector outputs
output "vpc_connector_id" {
  description = "VPC Connector ID"
  value       = module.vpc_connector.vpc_connector_id
}

output "vpc_connector_name" {
  description = "VPC Connector name"
  value       = module.vpc_connector.vpc_connector_name
}

# Memorystore Redis outputs
output "redis_host" {
  description = "Redis instance host"
  value       = module.memorystore.redis_host
  sensitive   = true
}

output "redis_port" {
  description = "Redis instance port"
  value       = module.memorystore.redis_port
}

output "redis_instance_name" {
  description = "Redis instance name"
  value       = module.memorystore.redis_instance_name
}

# Secret Manager outputs
output "secret_manager_secrets" {
  description = "Created secret names in Secret Manager"
  value       = module.secret_manager.secret_names
}

# Cloud Run outputs
output "backend_service_url" {
  description = "Backend Cloud Run service URL"
  value       = module.cloud_run.backend_service_url
}

output "frontend_service_url" {
  description = "Frontend Cloud Run service URL"
  value       = module.cloud_run.frontend_service_url
}

output "backend_service_name" {
  description = "Backend Cloud Run service name"
  value       = module.cloud_run.backend_service_name
}

output "frontend_service_name" {
  description = "Frontend Cloud Run service name"
  value       = module.cloud_run.frontend_service_name
}

# Monitoring outputs
output "log_sink_destinations" {
  description = "Cloud Logging sink destinations"
  value       = module.monitoring.log_sink_destinations
}

output "alert_policy_ids" {
  description = "Alert policy IDs created"
  value       = module.monitoring.alert_policy_ids
}