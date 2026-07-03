module "apis" {
  source = "../../modules/apis"

  project_id = var.project_id
}

module "artifact_registry" {
  source = "../../modules/artifact-registry"

  project_id      = var.project_id
  region          = var.region
  repository_name = "app-images-dev"
  environment     = "dev"
}