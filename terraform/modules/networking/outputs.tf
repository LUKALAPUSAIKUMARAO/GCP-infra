# VPC Network Outputs
output "vpc_network_id" {
  description = "The VPC network ID"
  value       = google_compute_network.vpc.id
}

output "vpc_network_name" {
  description = "The VPC network name"
  value       = google_compute_network.vpc.name
}

output "vpc_network_self_link" {
  description = "The self-link of the VPC network"
  value       = google_compute_network.vpc.self_link
}

output "vpc_routing_mode" {
  description = "The routing mode of the VPC network"
  value       = google_compute_network.vpc.routing_mode
}

# Subnet Outputs
output "subnet_id" {
  description = "The subnet ID"
  value       = google_compute_subnetwork.subnet.id
}

output "subnet_name" {
  description = "The subnet name"
  value       = google_compute_subnetwork.subnet.name
}

output "subnet_self_link" {
  description = "The self-link of the subnet"
  value       = google_compute_subnetwork.subnet.self_link
}

output "subnet_cidr" {
  description = "The CIDR range of the subnet"
  value       = google_compute_subnetwork.subnet.ip_cidr_range
}

output "subnet_region" {
  description = "The region of the subnet"
  value       = google_compute_subnetwork.subnet.region
}

output "subnet_private_google_access" {
  description = "Whether Private Google Access is enabled"
  value       = google_compute_subnetwork.subnet.private_ip_google_access
}

output "subnet_gateway_address" {
  description = "The gateway address of the subnet"
  value       = google_compute_subnetwork.subnet.gateway_address
}

# Firewall Rules Outputs
output "allow_internal_firewall_id" {
  description = "ID of the allow-internal firewall rule"
  value       = google_compute_firewall.allow_internal.id
}

output "allow_internal_firewall_name" {
  description = "Name of the allow-internal firewall rule"
  value       = google_compute_firewall.allow_internal.name
}

output "allow_ssh_firewall_id" {
  description = "ID of the allow-ssh firewall rule (if created)"
  value       = try(google_compute_firewall.allow_ssh[0].id, null)
}

output "allow_ssh_firewall_name" {
  description = "Name of the allow-ssh firewall rule (if created)"
  value       = try(google_compute_firewall.allow_ssh[0].name, null)
}

output "allow_health_checks_firewall_id" {
  description = "ID of the allow-health-checks firewall rule (if created)"
  value       = try(google_compute_firewall.allow_health_checks[0].id, null)
}

output "allow_health_checks_firewall_name" {
  description = "Name of the allow-health-checks firewall rule (if created)"
  value       = try(google_compute_firewall.allow_health_checks[0].name, null)
}

output "deny_all_egress_firewall_id" {
  description = "ID of the deny-all-egress firewall rule (if created)"
  value       = try(google_compute_firewall.deny_all_egress[0].id, null)
}

output "allow_google_apis_egress_firewall_id" {
  description = "ID of the allow-google-apis-egress firewall rule (if created)"
  value       = try(google_compute_firewall.allow_google_apis_egress[0].id, null)
}

# Network Configuration Summary
output "network_config" {
  description = "Network configuration summary"
  value = {
    project_id            = var.project_id
    network_name          = google_compute_network.vpc.name
    subnet_name           = google_compute_subnetwork.subnet.name
    subnet_cidr           = google_compute_subnetwork.subnet.ip_cidr_range
    region                = google_compute_subnetwork.subnet.region
    private_google_access = google_compute_subnetwork.subnet.private_ip_google_access
    routing_mode          = google_compute_network.vpc.routing_mode
  }
}

# VPC Self-Link for resource creation
output "vpc_self_link" {
  description = "VPC network self-link for use in other resources"
  value       = google_compute_network.vpc.self_link
}

output "subnet_self_link" {
  description = "Subnet self-link for use in other resources (e.g., Cloud Run, Compute Engine)"
  value       = google_compute_subnetwork.subnet.self_link
}