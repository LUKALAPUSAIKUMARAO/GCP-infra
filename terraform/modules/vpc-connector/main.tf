# Serverless VPC Access Connector
# Enables Cloud Run to access resources in the VPC (e.g., Memorystore, Cloud SQL)
resource "google_vpc_access_connector" "connector" {
  provider = google
  project  = var.project_id
  name     = var.connector_name
  region   = var.region

  subnet {
    name = var.subnet_name
  }

  machine_type   = var.machine_type
  min_throughput = var.min_throughput
  max_throughput = var.max_throughput
  min_instances  = var.min_instances
  max_instances  = var.max_instances

  # Use IP CIDR range if provided (for multi-connector setups)
  ip_cidr_range = var.ip_cidr_range

  labels = var.labels

  depends_on = []
}

# Optional: Create secondary range in subnet for connector (if needed)
# This is advanced configuration for multi-connector setups
# Typically, the subnet provides the IP range for the connector
