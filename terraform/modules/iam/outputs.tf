output "terraform_service_account_email" {
  description = "Email of the Terraform service account"
  value       = google_service_account.terraform.email
}

output "terraform_service_account_name" {
  description = "Name of the Terraform service account"
  value       = google_service_account.terraform.account_id
}

output "terraform_service_account_id" {
  description = "Unique ID of the Terraform service account"
  value       = google_service_account.terraform.unique_id
}

output "github_actions_service_account_email" {
  description = "Email of the GitHub Actions service account"
  value       = google_service_account.github_actions.email
}

output "github_actions_service_account_name" {
  description = "Name of the GitHub Actions service account"
  value       = google_service_account.github_actions.account_id
}

output "github_actions_service_account_id" {
  description = "Unique ID of the GitHub Actions service account"
  value       = google_service_account.github_actions.unique_id
}

output "cloud_run_service_account_email" {
  description = "Email of the Cloud Run service account"
  value       = google_service_account.cloud_run.email
}

output "cloud_run_service_account_name" {
  description = "Name of the Cloud Run service account"
  value       = google_service_account.cloud_run.account_id
}

output "cloud_run_service_account_id" {
  description = "Unique ID of the Cloud Run service account"
  value       = google_service_account.cloud_run.unique_id
}
