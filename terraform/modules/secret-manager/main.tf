# Secret Manager Resources
# Creates secrets without storing values
# Secret values must be injected externally via gcloud CLI or GitHub Actions

resource "google_secret_manager_secret" "secrets" {
  provider = google
  for_each = var.secrets

  project = var.project_id
  secret_id = each.value.name

  # Labels for organization and tracking
  labels = merge(
    each.value.labels,
    var.labels
  )

  # Replication policy for high availability
  replication {
    automatic = each.value.automatic_replication
    dynamic "user_managed" {
      for_each = each.value.automatic_replication ? [] : each.value.user_managed_replicas
      content {
        replicas {
          location = user_managed.value.location
        }
      }
    }
  }

  # Rotation schedule for regular key rotation (optional)
  dynamic "rotation" {
    for_each = each.value.rotation_enabled ? [1] : []
    content {
      rotation_period    = each.value.rotation_period
      next_rotation_time = each.value.next_rotation_time
    }
  }

  # TTL for automatic expiration (optional)
  dynamic "ttl" {
    for_each = each.value.ttl != null ? [each.value.ttl] : []
    content {
      seconds = ttl.value
    }
  }

  lifecycle {
    prevent_destroy = each.value.prevent_destroy
  }

  depends_on = []
}

# IAM bindings for service account access
resource "google_secret_manager_secret_iam_binding" "service_account_access" {
  for_each = {
    for key, secret in var.secrets : key => secret
    if length(secret.service_account_roles) > 0
  }

  secret_id = google_secret_manager_secret.secrets[each.key].id
  role      = "roles/secretmanager.secretAccessor"
  members   = each.value.service_account_roles
}

# Additional IAM roles for specific access patterns
resource "google_secret_manager_secret_iam_binding" "custom_roles" {
  for_each = {
    for combo in flatten([
      for secret_key, secret in var.secrets : [
        for role_entry in secret.custom_iam_roles : {
          secret_key = secret_key
          role       = role_entry.role
          members    = role_entry.members
        }
      ]
    ]) : "${combo.secret_key}-${combo.role}" => combo
  }

  secret_id = google_secret_manager_secret.secrets[each.value.secret_key].id
  role      = each.value.role
  members   = each.value.members
}
