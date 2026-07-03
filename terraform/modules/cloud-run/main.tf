# Cloud Run Services - Backend and Frontend
# Serverless container orchestration with VPC Connector for private Redis access

# Backend Cloud Run Service
resource "google_cloud_run_service" "backend" {
  provider = google
  project  = var.project_id
  name     = var.backend_service_name
  location = var.region

  template {
    spec {
      # Service account for Cloud Run runtime
      service_account_name = var.cloud_run_service_account_email

      # Container configuration
      containers {
        image = var.backend_image

        # CPU and Memory allocation
        resources {
          limits = {
            cpu    = var.backend_cpu
            memory = var.backend_memory
          }
        }

        # Environment variables (non-sensitive)
        dynamic "env" {
          for_each = var.backend_environment_variables
          content {
            name  = env.key
            value = env.value
          }
        }

        # Secret environment variables (from Secret Manager)
        dynamic "env" {
          for_each = var.backend_secret_environment_variables
          content {
            name = env.key
            value_from {
              secret_key_ref {
                name = env.value.secret
                key  = env.value.version
              }
            }
          }
        }

        # Port configuration
        ports {
          container_port = var.backend_port
        }

        # Health check probe
        startup_probe {
          initial_delay_seconds = var.backend_startup_probe_delay
          timeout_seconds       = var.backend_startup_probe_timeout
          period_seconds        = var.backend_startup_probe_period
          failure_threshold     = var.backend_startup_probe_threshold
          http_get {
            path = var.backend_health_check_path
            port = var.backend_port
          }
        }

        # Liveness probe
        liveness_probe {
          initial_delay_seconds = var.backend_liveness_probe_delay
          timeout_seconds       = var.backend_liveness_probe_timeout
          period_seconds        = var.backend_liveness_probe_period
          failure_threshold     = var.backend_liveness_probe_threshold
          http_get {
            path = var.backend_health_check_path
            port = var.backend_port
          }
        }

        # Volume mounts for temporary storage
        dynamic "volume_mounts" {
          for_each = var.backend_volume_mount_path != "" ? [1] : []
          content {
            name       = "ephemeral"
            mount_path = var.backend_volume_mount_path
          }
        }
      }

      # Volume for temporary storage (ephemeral)
      dynamic "volumes" {
        for_each = var.backend_volume_mount_path != "" ? [1] : []
        content {
          name = "ephemeral"
          empty_dir {}
        }
      }

      # Timeout for requests
      timeout_seconds = var.backend_request_timeout

      # Max concurrent requests per instance
      container_concurrency = var.backend_concurrency

      # Service account for Cloud Run
      service_account_name = var.cloud_run_service_account_email
    }

    # VPC Connector for private Redis access
    vpc_access_connector {
      name = var.vpc_connector_name
    }

    # Service metadata
    metadata {
      annotations = {
        "autoscaling.knative.dev/maxScale"      = var.backend_max_instances
        "autoscaling.knative.dev/minScale"      = var.backend_min_instances
        "run.googleapis.com/client-name"         = "terraform"
        "run.googleapis.com/vpc-access-connector" = var.vpc_connector_name
      }
      labels = merge(
        var.labels,
        {
          "service" = "backend"
        }
      )
    }
  }

  traffic {
    percent         = 100
    latest_revision = true
  }

  # Annotations for the service
  metadata {
    annotations = {
      "run.googleapis.com/ingress" = var.backend_ingress_setting
    }
    labels = merge(
      var.labels,
      {
        "app" = "backend"
      }
    )
  }

  depends_on = []
}

# Frontend Cloud Run Service
resource "google_cloud_run_service" "frontend" {
  provider = google
  project  = var.project_id
  name     = var.frontend_service_name
  location = var.region

  template {
    spec {
      # Service account for Cloud Run runtime
      service_account_name = var.cloud_run_service_account_email

      # Container configuration
      containers {
        image = var.frontend_image

        # CPU and Memory allocation
        resources {
          limits = {
            cpu    = var.frontend_cpu
            memory = var.frontend_memory
          }
        }

        # Environment variables (non-sensitive)
        dynamic "env" {
          for_each = var.frontend_environment_variables
          content {
            name  = env.key
            value = env.value
          }
        }

        # Secret environment variables (from Secret Manager)
        dynamic "env" {
          for_each = var.frontend_secret_environment_variables
          content {
            name = env.key
            value_from {
              secret_key_ref {
                name = env.value.secret
                key  = env.value.version
              }
            }
          }
        }

        # Port configuration
        ports {
          container_port = var.frontend_port
        }

        # Health check probe
        startup_probe {
          initial_delay_seconds = var.frontend_startup_probe_delay
          timeout_seconds       = var.frontend_startup_probe_timeout
          period_seconds        = var.frontend_startup_probe_period
          failure_threshold     = var.frontend_startup_probe_threshold
          http_get {
            path = var.frontend_health_check_path
            port = var.frontend_port
          }
        }

        # Liveness probe
        liveness_probe {
          initial_delay_seconds = var.frontend_liveness_probe_delay
          timeout_seconds       = var.frontend_liveness_probe_timeout
          period_seconds        = var.frontend_liveness_probe_period
          failure_threshold     = var.frontend_liveness_probe_threshold
          http_get {
            path = var.frontend_health_check_path
            port = var.frontend_port
          }
        }

        # Volume mounts for temporary storage
        dynamic "volume_mounts" {
          for_each = var.frontend_volume_mount_path != "" ? [1] : []
          content {
            name       = "ephemeral"
            mount_path = var.frontend_volume_mount_path
          }
        }
      }

      # Volume for temporary storage (ephemeral)
      dynamic "volumes" {
        for_each = var.frontend_volume_mount_path != "" ? [1] : []
        content {
          name = "ephemeral"
          empty_dir {}
        }
      }

      # Timeout for requests
      timeout_seconds = var.frontend_request_timeout

      # Max concurrent requests per instance
      container_concurrency = var.frontend_concurrency

      # Service account for Cloud Run
      service_account_name = var.cloud_run_service_account_email
    }

    # VPC Connector for private network access (optional for frontend)
    dynamic "vpc_access_connector" {
      for_each = var.frontend_enable_vpc_connector ? [1] : []
      content {
        name = var.vpc_connector_name
      }
    }

    # Service metadata
    metadata {
      annotations = {
        "autoscaling.knative.dev/maxScale"      = var.frontend_max_instances
        "autoscaling.knative.dev/minScale"      = var.frontend_min_instances
        "run.googleapis.com/client-name"         = "terraform"
      }
      labels = merge(
        var.labels,
        {
          "service" = "frontend"
        }
      )
    }
  }

  traffic {
    percent         = 100
    latest_revision = true
  }

  # Annotations for the service
  metadata {
    annotations = {
      "run.googleapis.com/ingress" = var.frontend_ingress_setting
    }
    labels = merge(
      var.labels,
      {
        "app" = "frontend"
      }
    )
  }

  depends_on = []
}

# IAM: Allow public access to Frontend
resource "google_cloud_run_service_iam_member" "frontend_invoker" {
  count   = var.enable_frontend_public_access ? 1 : 0
  service = google_cloud_run_service.frontend.name
  role    = "roles/run.invoker"
  member  = "allUsers"
  location = var.region
  project = var.project_id
}

# IAM: Allow public access to Backend (if enabled)
resource "google_cloud_run_service_iam_member" "backend_invoker" {
  count   = var.enable_backend_public_access ? 1 : 0
  service = google_cloud_run_service.backend.name
  role    = "roles/run.invoker"
  member  = "allUsers"
  location = var.region
  project = var.project_id
}
