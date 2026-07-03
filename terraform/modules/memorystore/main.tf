# Memorystore Redis Instance for Private Cache Access
# Provides in-memory data store for Cloud Run via VPC Access Connector

resource "google_redis_instance" "redis" {
  provider           = google
  project            = var.project_id
  name               = var.instance_name
  memory_size_gb     = var.memory_size_gb
  tier               = var.tier
  region             = var.region
  location_id        = var.location_id
  redis_version      = var.redis_version
  display_name       = var.display_name
  labels             = var.labels

  # Private IP configuration - no public internet access
  authorized_network = var.authorized_network

  # Reserved IP range for private service connection
  reserved_ip_range = var.reserved_ip_range

  # AUTH configuration for secure access
  auth_enabled      = var.auth_enabled
  auth_string       = var.auth_enabled ? var.auth_string : null

  # High availability for production workloads
  replica_count = var.tier == "STANDARD" ? var.replica_count : 0

  # Connection policy with timeout
  connect_mode = var.connect_mode

  # Maintenance window for Redis updates
  maintenance_policy {
    weekly_maintenance_window {
      day      = var.maintenance_day
      hour     = var.maintenance_hour
      duration = var.maintenance_duration
    }
  }

  # Persistence for data durability
  persistence_config {
    persistence_type = var.persistence_type
    rdb_snapshot_period = var.tier == "STANDARD" && var.persistence_type == "RDB" ? var.rdb_snapshot_period : null
  }

  # Automatic backup for disaster recovery
  backup_configuration {
    enabled = var.tier == "STANDARD" ? var.backup_enabled : false
  }

  # Encryption with Google-managed keys
  transit_encryption_mode = var.transit_encryption_mode
  server_ca_certs = []

  # Prevent accidental destruction in production
  lifecycle {
    prevent_destroy = var.prevent_destroy
  }

  depends_on = [
    # VPC must exist before creating the Redis instance
    # Ensure networking module is applied first
  ]
}

# Reservation for the specified IP range if it doesn't exist
# This is typically created before the Redis instance
# Note: google_compute_address is managed separately in the networking module
