# Cloud Run Service Outputs

# Backend Service Outputs

output "backend_service_url" {
  description = "Public URL of the backend Cloud Run service"
  value       = google_cloud_run_service.backend.status[0].url
}

output "backend_service_name" {
  description = "Name of the backend service"
  value       = google_cloud_run_service.backend.name
}

output "backend_service_id" {
  description = "Service identifier for backend"
  value       = google_cloud_run_service.backend.id
}

output "backend_revision_name" {
  description = "Latest revision name for backend"
  value       = google_cloud_run_service.backend.status[0].latest_revision_name
}

output "backend_service_status" {
  description = "Complete status information for backend service"
  value = {
    url                    = google_cloud_run_service.backend.status[0].url
    latest_revision_name   = google_cloud_run_service.backend.status[0].latest_revision_name
    observed_generation    = google_cloud_run_service.backend.status[0].observed_generation
  }
}

output "backend_configuration" {
  description = "Backend service configuration summary"
  value = {
    service_name    = google_cloud_run_service.backend.name
    region          = var.region
    image           = var.backend_image
    cpu             = var.backend_cpu
    memory          = var.backend_memory
    port            = var.backend_port
    concurrency     = var.backend_concurrency
    min_instances   = var.backend_min_instances
    max_instances   = var.backend_max_instances
    timeout_seconds = var.backend_request_timeout
    url             = google_cloud_run_service.backend.status[0].url
  }
}

# Frontend Service Outputs

output "frontend_service_url" {
  description = "Public URL of the frontend Cloud Run service"
  value       = google_cloud_run_service.frontend.status[0].url
}

output "frontend_service_name" {
  description = "Name of the frontend service"
  value       = google_cloud_run_service.frontend.name
}

output "frontend_service_id" {
  description = "Service identifier for frontend"
  value       = google_cloud_run_service.frontend.id
}

output "frontend_revision_name" {
  description = "Latest revision name for frontend"
  value       = google_cloud_run_service.frontend.status[0].latest_revision_name
}

output "frontend_service_status" {
  description = "Complete status information for frontend service"
  value = {
    url                    = google_cloud_run_service.frontend.status[0].url
    latest_revision_name   = google_cloud_run_service.frontend.status[0].latest_revision_name
    observed_generation    = google_cloud_run_service.frontend.status[0].observed_generation
  }
}

output "frontend_configuration" {
  description = "Frontend service configuration summary"
  value = {
    service_name    = google_cloud_run_service.frontend.name
    region          = var.region
    image           = var.frontend_image
    cpu             = var.frontend_cpu
    memory          = var.frontend_memory
    port            = var.frontend_port
    concurrency     = var.frontend_concurrency
    min_instances   = var.frontend_min_instances
    max_instances   = var.frontend_max_instances
    timeout_seconds = var.frontend_request_timeout
    url             = google_cloud_run_service.frontend.status[0].url
  }
}

# Service URLs for Client Configuration

output "backend_api_url" {
  description = "Backend API endpoint URL for client configuration"
  value       = google_cloud_run_service.backend.status[0].url
}

output "frontend_app_url" {
  description = "Frontend application URL"
  value       = google_cloud_run_service.frontend.status[0].url
}

output "service_urls" {
  description = "All service URLs for application deployment"
  value = {
    backend  = google_cloud_run_service.backend.status[0].url
    frontend = google_cloud_run_service.frontend.status[0].url
  }
}

# Autoscaling Configuration

output "backend_autoscaling_config" {
  description = "Backend autoscaling configuration"
  value = {
    min_instances = var.backend_min_instances
    max_instances = var.backend_max_instances
    concurrency   = var.backend_concurrency
    cpu           = var.backend_cpu
    memory        = var.backend_memory
  }
}

output "frontend_autoscaling_config" {
  description = "Frontend autoscaling configuration"
  value = {
    min_instances = var.frontend_min_instances
    max_instances = var.frontend_max_instances
    concurrency   = var.frontend_concurrency
    cpu           = var.frontend_cpu
    memory        = var.frontend_memory
  }
}

# Environment and Integration

output "backend_environment_variables" {
  description = "Backend environment variables applied"
  value = {
    non_secret = var.backend_environment_variables
    secrets    = keys(var.backend_secret_environment_variables)
  }
}

output "frontend_environment_variables" {
  description = "Frontend environment variables applied"
  value = {
    non_secret = var.frontend_environment_variables
    secrets    = keys(var.frontend_secret_environment_variables)
  }
}

# Gcloud Command References

output "gcloud_backend_logs_command" {
  description = "Command to view backend service logs"
  value       = "gcloud run logs read ${google_cloud_run_service.backend.name} --region=${var.region} --project=${var.project_id}"
}

output "gcloud_frontend_logs_command" {
  description = "Command to view frontend service logs"
  value       = "gcloud run logs read ${google_cloud_run_service.frontend.name} --region=${var.region} --project=${var.project_id}"
}

output "gcloud_describe_backend_command" {
  description = "Command to describe backend service"
  value       = "gcloud run services describe ${google_cloud_run_service.backend.name} --region=${var.region} --project=${var.project_id}"
}

output "gcloud_describe_frontend_command" {
  description = "Command to describe frontend service"
  value       = "gcloud run services describe ${google_cloud_run_service.frontend.name} --region=${var.region} --project=${var.project_id}"
}

# Deployment Information

output "deployment_info" {
  description = "Complete deployment information"
  value = {
    project_id       = var.project_id
    region           = var.region
    backend_service  = google_cloud_run_service.backend.name
    backend_url      = google_cloud_run_service.backend.status[0].url
    frontend_service = google_cloud_run_service.frontend.name
    frontend_url     = google_cloud_run_service.frontend.status[0].url
    vpc_connector    = var.vpc_connector_name
  }
}

# Service Account Reference

output "service_account_email" {
  description = "Service account email used by Cloud Run services"
  value       = var.cloud_run_service_account_email
}

output "vpc_connector_name" {
  description = "VPC Connector name for private Redis access"
  value       = var.vpc_connector_name
}

# Connectivity Summary

output "backend_connectivity_config" {
  description = "Backend connectivity configuration"
  value = {
    service_url       = google_cloud_run_service.backend.status[0].url
    vpc_connector     = var.vpc_connector_name
    service_account   = var.cloud_run_service_account_email
    port              = var.backend_port
    public_access     = var.enable_backend_public_access
  }
}

output "frontend_connectivity_config" {
  description = "Frontend connectivity configuration"
  value = {
    service_url       = google_cloud_run_service.frontend.status[0].url
    vpc_connector     = var.frontend_enable_vpc_connector ? var.vpc_connector_name : "disabled"
    service_account   = var.cloud_run_service_account_email
    port              = var.frontend_port
    public_access     = var.enable_frontend_public_access
  }
}

# Ingress Settings

output "backend_ingress_setting" {
  description = "Backend ingress setting"
  value       = var.backend_ingress_setting
}

output "frontend_ingress_setting" {
  description = "Frontend ingress setting"
  value       = var.frontend_ingress_setting
}

# Container Image References

output "backend_image_reference" {
  description = "Full backend image reference"
  value       = var.backend_image
}

output "frontend_image_reference" {
  description = "Full frontend image reference"
  value       = var.frontend_image
}
