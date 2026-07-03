# Memorystore Redis Outputs

output "redis_host" {
  description = "The private IP address of the Redis instance"
  value       = google_redis_instance.redis.host
}

output "redis_port" {
  description = "The port of the Redis instance (default 6379)"
  value       = google_redis_instance.redis.port
}

output "redis_instance_name" {
  description = "The name of the Redis instance"
  value       = google_redis_instance.redis.name
}

output "redis_instance_id" {
  description = "The unique identifier of the Redis instance"
  value       = google_redis_instance.redis.id
}

output "redis_self_link" {
  description = "Self-link of the Redis instance"
  value       = google_redis_instance.redis.self_link
}

output "redis_connection_string" {
  description = "Connection string for Redis client (host:port format)"
  value       = "${google_redis_instance.redis.host}:${google_redis_instance.redis.port}"
}

output "redis_tier" {
  description = "Redis tier (BASIC or STANDARD)"
  value       = google_redis_instance.redis.tier
}

output "redis_memory_size_gb" {
  description = "Configured memory size in GB"
  value       = google_redis_instance.redis.memory_size_gb
}

output "redis_version" {
  description = "Redis version"
  value       = google_redis_instance.redis.redis_version
}

output "redis_region" {
  description = "GCP region of the Redis instance"
  value       = google_redis_instance.redis.region
}

output "redis_location_id" {
  description = "Zone location ID (empty for multi-zone)"
  value       = google_redis_instance.redis.location_id
}

output "redis_state" {
  description = "Current state of the Redis instance (CREATING, READY, UPDATING, DELETING, FAILED)"
  value       = google_redis_instance.redis.current_location_id
}

output "redis_authorized_network" {
  description = "The VPC network the instance is authorized in"
  value       = google_redis_instance.redis.authorized_network
}

output "redis_reserved_ip_range" {
  description = "The reserved IP range for the Redis instance"
  value       = google_redis_instance.redis.reserved_ip_range
}

output "redis_replica_count" {
  description = "Number of replica nodes (0 for BASIC, 1-4 for STANDARD)"
  value       = google_redis_instance.redis.replica_count
}

output "redis_auth_enabled" {
  description = "Whether AUTH is enabled for the instance"
  value       = google_redis_instance.redis.auth_enabled
}

output "redis_connect_mode" {
  description = "Connection mode (PRIVATE_SERVICE_ACCESS or PUBLIC_SERVICE_ACCESS)"
  value       = google_redis_instance.redis.connect_mode
}

output "redis_display_name" {
  description = "Human-readable display name"
  value       = google_redis_instance.redis.display_name
}

output "redis_labels" {
  description = "Labels applied to the Redis instance"
  value       = google_redis_instance.redis.labels
}

output "redis_create_time" {
  description = "Timestamp when the Redis instance was created"
  value       = google_redis_instance.redis.create_time
}

# Client Configuration Outputs

output "redis_client_config" {
  description = "Configuration for Redis client libraries"
  value = {
    host              = google_redis_instance.redis.host
    port              = google_redis_instance.redis.port
    auth_enabled      = google_redis_instance.redis.auth_enabled
    connection_string = "${google_redis_instance.redis.host}:${google_redis_instance.redis.port}"
    database          = 0
  }
}

# VPC Access Information

output "redis_vpc_config" {
  description = "VPC configuration for the Redis instance"
  value = {
    network              = google_redis_instance.redis.authorized_network
    reserved_ip_range    = google_redis_instance.redis.reserved_ip_range
    connect_mode         = google_redis_instance.redis.connect_mode
    private_ip           = google_redis_instance.redis.host
  }
}

# High Availability Information

output "redis_ha_config" {
  description = "High availability configuration (STANDARD tier)"
  value = {
    tier           = google_redis_instance.redis.tier
    replica_count  = google_redis_instance.redis.replica_count
    is_high_availability = google_redis_instance.redis.tier == "STANDARD"
  }
}

# Summary Output

output "redis_config_summary" {
  description = "Complete Redis instance configuration summary"
  value = {
    project_id           = var.project_id
    instance_name        = google_redis_instance.redis.name
    region               = google_redis_instance.redis.region
    tier                 = google_redis_instance.redis.tier
    memory_size_gb       = google_redis_instance.redis.memory_size_gb
    redis_version        = google_redis_instance.redis.redis_version
    replica_count        = google_redis_instance.redis.replica_count
    host                 = google_redis_instance.redis.host
    port                 = google_redis_instance.redis.port
    connection_string    = "${google_redis_instance.redis.host}:${google_redis_instance.redis.port}"
    auth_enabled         = google_redis_instance.redis.auth_enabled
    network              = google_redis_instance.redis.authorized_network
    reserved_ip_range    = google_redis_instance.redis.reserved_ip_range
    connect_mode         = google_redis_instance.redis.connect_mode
    transit_encryption   = var.transit_encryption_mode
  }
}
