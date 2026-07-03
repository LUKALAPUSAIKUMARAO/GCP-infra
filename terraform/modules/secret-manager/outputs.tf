# Secret Manager Outputs
# Exports secret metadata and references for use in other modules
# NOTE: Does NOT export secret values - values must be retrieved via Cloud Run service account access

output "secret_ids" {
  description = "Map of secret names to their resource IDs (for terraform references)"
  value = {
    for key, secret in google_secret_manager_secret.secrets :
    secret.secret_id => secret.id
  }
}

output "secret_names" {
  description = "Map of secret identifiers to secret names"
  value = {
    for key, secret in google_secret_manager_secret.secrets :
    key => secret.secret_id
  }
}

output "secret_projects" {
  description = "Map of secret names to project IDs"
  value = {
    for key, secret in google_secret_manager_secret.secrets :
    secret.secret_id => var.project_id
  }
}

output "secret_resource_names" {
  description = "Full resource names for each secret (projects/PROJECT/secrets/NAME)"
  value = {
    for key, secret in google_secret_manager_secret.secrets :
    secret.secret_id => "projects/${var.project_id}/secrets/${secret.secret_id}"
  }
}

# Secret reference paths for Cloud Run environment variables
output "secret_references" {
  description = "Secret references for Cloud Run (use in environment_variables)"
  value = {
    for key, secret in google_secret_manager_secret.secrets :
    key => {
      resource_name = "projects/${var.project_id}/secrets/${secret.secret_id}/versions/latest"
      env_var_path  = "${var.project_id}/secrets/${secret.secret_id}/versions/latest"
      secret_name   = secret.secret_id
    }
  }
}

# Individual secret outputs
output "secret_metadata" {
  description = "Complete metadata for each secret"
  value = {
    for key, secret in google_secret_manager_secret.secrets :
    secret.secret_id => {
      id                = secret.id
      secret_id         = secret.secret_id
      project           = var.project_id
      resource_name     = "projects/${var.project_id}/secrets/${secret.secret_id}"
      labels            = secret.labels
      created_time      = secret.created_time
      automatic_replication = secret.replication[0].automatic
      replication       = secret.replication
    }
  }
}

# Service account access mapping
output "secret_service_account_access" {
  description = "Map of secrets and their authorized service accounts"
  value = {
    for key, secret in var.secrets :
    secret.name => {
      secret_id        = google_secret_manager_secret.secrets[key].secret_id
      service_accounts = secret.service_account_roles
    }
  }
}

# Cloud Run Integration Outputs

output "redis_password_reference" {
  description = "Reference path for Redis password in Cloud Run environment"
  value = try(
    "projects/${var.project_id}/secrets/${var.secrets["redis_password"].name}/versions/latest",
    null
  )
}

output "database_password_reference" {
  description = "Reference path for database password in Cloud Run environment"
  value = try(
    "projects/${var.project_id}/secrets/${var.secrets["database_password"].name}/versions/latest",
    null
  )
}

output "api_key_reference" {
  description = "Reference path for API key in Cloud Run environment"
  value = try(
    "projects/${var.project_id}/secrets/${var.secrets["api_key"].name}/versions/latest",
    null
  )
}

# Gcloud Command References

output "gcloud_add_secret_value_commands" {
  description = "Gcloud commands to add secret values (reference for manual injection)"
  value = {
    for key, secret in google_secret_manager_secret.secrets :
    secret.secret_id => "gcloud secrets versions add ${secret.secret_id} --data-file=- --project=${var.project_id}"
  }
}

output "gcloud_read_secret_commands" {
  description = "Gcloud commands to read secret values for verification"
  value = {
    for key, secret in google_secret_manager_secret.secrets :
    secret.secret_id => "gcloud secrets versions access latest --secret=${secret.secret_id} --project=${var.project_id}"
  }
}

# Summary Output

output "secrets_summary" {
  description = "Summary of all created secrets"
  value = {
    total_secrets_created = length(google_secret_manager_secret.secrets)
    project_id            = var.project_id
    secrets               = [
      for key, secret in google_secret_manager_secret.secrets :
      {
        name              = secret.secret_id
        resource_name     = "projects/${var.project_id}/secrets/${secret.secret_id}"
        labels            = secret.labels
        created_time      = secret.created_time
      }
    ]
  }
}

# Detailed Access Configuration

output "secret_access_configuration" {
  description = "Complete access configuration for each secret"
  value = {
    for key, secret in var.secrets :
    secret.name => {
      secret_id            = google_secret_manager_secret.secrets[key].secret_id
      resource_name        = "projects/${var.project_id}/secrets/${secret.name}"
      accessor_role        = "roles/secretmanager.secretAccessor"
      authorized_accounts  = secret.service_account_roles
      custom_roles         = [
        for role_entry in secret.custom_iam_roles :
        {
          role    = role_entry.role
          members = role_entry.members
        }
      ]
    }
  }
}
