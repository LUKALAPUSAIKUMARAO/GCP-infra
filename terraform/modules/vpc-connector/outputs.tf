# VPC Access Connector Outputs

output "connector_id" {
  description = "The ID of the VPC Access Connector"
  value       = google_vpc_access_connector.connector.id
}

output "connector_name" {
  description = "The name of the VPC Access Connector"
  value       = google_vpc_access_connector.connector.name
}

output "connector_self_link" {
  description = "The self-link of the VPC Access Connector"
  value       = google_vpc_access_connector.connector.self_link
}

output "connector_state" {
  description = "The state of the connector (READY, CREATING, DELETING, ERROR)"
  value       = google_vpc_access_connector.connector.state
}

output "connector_network" {
  description = "The network the connector is attached to"
  value       = google_vpc_access_connector.connector.network
}

output "connector_region" {
  description = "The region of the connector"
  value       = google_vpc_access_connector.connector.region
}

output "connector_subnet" {
  description = "The subnet used by the connector"
  value       = google_vpc_access_connector.connector.subnet
}

output "connector_machine_type" {
  description = "The machine type of the connector"
  value       = google_vpc_access_connector.connector.machine_type
}

output "connector_min_instances" {
  description = "Minimum instances for the connector"
  value       = google_vpc_access_connector.connector.min_instances
}

output "connector_max_instances" {
  description = "Maximum instances for the connector"
  value       = google_vpc_access_connector.connector.max_instances
}

output "connector_min_throughput" {
  description = "Minimum throughput (Mbps) for the connector"
  value       = google_vpc_access_connector.connector.min_throughput
}

output "connector_max_throughput" {
  description = "Maximum throughput (Mbps) for the connector"
  value       = google_vpc_access_connector.connector.max_throughput
}

output "connector_ip_cidr_range" {
  description = "CIDR range used by the connector"
  value       = google_vpc_access_connector.connector.ip_cidr_range
}

output "connector_labels" {
  description = "Labels applied to the connector"
  value       = google_vpc_access_connector.connector.labels
}

# For Cloud Run Integration

output "vpc_connector_id" {
  description = "VPC Connector ID for use in Cloud Run (e.g., projects/PROJECT/locations/REGION/connectors/NAME)"
  value       = google_vpc_access_connector.connector.id
}

output "cloud_run_vpc_connector" {
  description = "VPC Connector resource path for Cloud Run configuration"
  value       = google_vpc_access_connector.connector.id
}

# Configuration Summary

output "connector_config" {
  description = "Summary of the VPC Access Connector configuration"
  value = {
    project_id        = var.project_id
    region            = var.region
    connector_name    = google_vpc_access_connector.connector.name
    subnet_name       = var.subnet_name
    machine_type      = var.machine_type
    min_instances     = var.min_instances
    max_instances     = var.max_instances
    min_throughput    = var.min_throughput
    max_throughput    = var.max_throughput
    state             = google_vpc_access_connector.connector.state
  }
}