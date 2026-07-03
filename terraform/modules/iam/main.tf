# Terraform Service Account - manages infrastructure
resource "google_service_account" "terraform" {
  project      = var.project_id
  account_id   = var.terraform_service_account_name
  display_name = "Terraform Service Account"
  description  = "Service account for Terraform infrastructure management"
}

# GitHub Actions Service Account - CI/CD pipeline
resource "google_service_account" "github_actions" {
  project      = var.project_id
  account_id   = var.github_actions_service_account_name
  display_name = "GitHub Actions Service Account"
  description  = "Service account for GitHub Actions CI/CD workflows"
}

# Cloud Run Runtime Service Account - container runtime
resource "google_service_account" "cloud_run" {
  project      = var.project_id
  account_id   = var.cloud_run_service_account_name
  display_name = "Cloud Run Runtime Service Account"
  description  = "Service account for Cloud Run services at runtime"
}

# ===========================
# Terraform Service Account Roles
# ===========================
resource "google_project_iam_member" "terraform_roles" {
  for_each = toset(var.terraform_service_account_roles)

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.terraform.email}"
}

# ===========================
# GitHub Actions Service Account Roles
# ===========================
resource "google_project_iam_member" "github_actions_roles" {
  for_each = toset(var.github_actions_service_account_roles)

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.github_actions.email}"
}

# ===========================
# Cloud Run Service Account Roles
# ===========================
resource "google_project_iam_member" "cloud_run_roles" {
  for_each = toset(var.cloud_run_service_account_roles)

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.cloud_run.email}"
}
