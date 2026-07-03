locals {
  # Common naming convention
  resource_name_prefix = "${var.resource_prefix}-${var.environment}"

  # Common labels for all resources
  common_labels = merge(
    {
      managed_by  = "terraform"
      project     = "gcp-infra"
      environment = var.environment
      region      = var.region
    },
    var.labels
  )

  # Backend service naming
  backend_service_name = "${local.resource_name_prefix}-backend"

  # Frontend service naming
  frontend_service_name = "${local.resource_name_prefix}-frontend"

  # Redis naming
  redis_instance_name = "${local.resource_name_prefix}-redis"

  # Artifact Registry naming
  artifact_registry_name = "${var.resource_prefix}-artifacts"

  # VPC naming
  vpc_network_name = "${local.resource_name_prefix}-vpc"
  subnet_name      = "${local.resource_name_prefix}-subnet"

  # VPC Connector naming
  vpc_connector_name = "${local.resource_name_prefix}-connector"

  # Service account naming (with sanitized prefix for compatibility)
  terraform_sa_name      = "${replace(var.resource_prefix, "-", "")}-terraform-sa"
  github_actions_sa_name = "${replace(var.resource_prefix, "-", "")}-github-sa"
  cloud_run_sa_name      = "${replace(var.resource_prefix, "-", "")}-cloudrun-sa"

  # Network tags
  network_tags = concat(
    var.tags,
    [var.environment]
  )
}