# Custom VPC Network
resource "google_compute_network" "vpc" {
  project                 = var.project_id
  name                    = var.network_name
  description             = var.network_description
  auto_create_subnetworks = false
  routing_mode            = var.routing_mode

  delete_default_routes_on_create = var.delete_default_routes

  labels = var.labels
}

# Subnet with Private Google Access
resource "google_compute_subnetwork" "subnet" {
  project       = var.project_id
  network       = google_compute_network.vpc.id
  name          = var.subnet_name
  description   = var.subnet_description
  ip_cidr_range = var.subnet_cidr
  region        = var.region

  # Enable Private Google Access
  private_ip_google_access = true

  # Log configuration (optional)
  dynamic "log_config" {
    for_each = var.enable_flow_logs ? [1] : []
    content {
      aggregation_interval = var.flow_log_aggregation_interval
      flow_sampling        = var.flow_log_sampling_rate
      metadata             = var.flow_log_metadata
    }
  }

  labels = var.labels
}

# Allow internal communication (intra-VPC)
resource "google_compute_firewall" "allow_internal" {
  project   = var.project_id
  network   = google_compute_network.vpc.name
  name      = "${var.network_name}-allow-internal"
  direction = "INGRESS"
  priority  = 1000

  description = "Allow internal communication between resources in VPC"

  source_ranges = [var.subnet_cidr]

  allow {
    protocol = "tcp"
  }

  allow {
    protocol = "udp"
  }

  allow {
    protocol = "icmp"
  }

  target_tags = []
}

# Allow SSH access (if enabled)
resource "google_compute_firewall" "allow_ssh" {
  count = var.allow_ssh ? 1 : 0

  project   = var.project_id
  network   = google_compute_network.vpc.name
  name      = "${var.network_name}-allow-ssh"
  direction = "INGRESS"
  priority  = 1001

  description = "Allow SSH access from specified sources"

  source_ranges = var.ssh_source_ranges

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  target_tags = ["ssh"]
}

# Allow Health Checks (for load balancers, Cloud Run, etc.)
resource "google_compute_firewall" "allow_health_checks" {
  count = var.allow_health_checks ? 1 : 0

  project   = var.project_id
  network   = google_compute_network.vpc.name
  name      = "${var.network_name}-allow-health-checks"
  direction = "INGRESS"
  priority  = 1002

  description = "Allow health checks from Google Cloud"

  # Google Cloud health check IPs
  source_ranges = [
    "35.191.0.0/16",
    "130.211.0.0/22"
  ]

  allow {
    protocol = "tcp"
  }

  target_tags = ["health-check"]
}

# Deny all egress (if enabled) - explicit allow rules required
resource "google_compute_firewall" "deny_all_egress" {
  count = var.enable_deny_all_egress ? 1 : 0

  project   = var.project_id
  network   = google_compute_network.vpc.name
  name      = "${var.network_name}-deny-all-egress"
  direction = "EGRESS"
  priority  = 65534

  description = "Deny all egress traffic by default"

  destination_ranges = ["0.0.0.0/0"]

  deny {
    protocol = "all"
  }
}

# Allow egress to Google APIs (if deny-all-egress is enabled)
resource "google_compute_firewall" "allow_google_apis_egress" {
  count = var.enable_deny_all_egress ? 1 : 0

  project   = var.project_id
  network   = google_compute_network.vpc.name
  name      = "${var.network_name}-allow-google-apis-egress"
  direction = "EGRESS"
  priority  = 1000

  description = "Allow egress to Google APIs and services"

  destination_ranges = [
    "199.36.0.0/10"  # Google Cloud global IP range
  ]

  allow {
    protocol = "all"
  }
}

# Route for private Google access (automatically created, but documented here)
# Private Google Access is enabled at subnet level (private_ip_google_access = true)
