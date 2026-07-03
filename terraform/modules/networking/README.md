# Networking Module

Manages Google Cloud Platform networking infrastructure including VPC, subnets, and firewall rules with Private Google Access enabled.

## Purpose

This module provides:

- Custom VPC network with configurable routing
- Private subnet with Google Private Access enabled
- Firewall rules for internal traffic, health checks, and SSH
- Optional flow logs for network monitoring
- Deny-all egress with explicit allow rules (optional)
- Production-ready security configuration

## Features

✅ **Custom VPC** - No default routes, explicit configuration  
✅ **Private Google Access** - Access Google APIs without internet gateway  
✅ **Firewall Rules** - Internal, SSH, health checks, egress control  
✅ **Flow Logs** - Optional network traffic monitoring  
✅ **Variable Driven** - All configuration through variables  
✅ **Production Ready** - Zero-trust security options  

## Architecture

```
VPC Network
├── Subnet (Private)
│   └── Private Google Access enabled
├── Firewall Rules
│   ├── Allow internal (TCP, UDP, ICMP)
│   ├── Allow SSH (optional)
│   ├── Allow health checks (optional)
│   └── Deny all egress (optional, with API allowlist)
└── Flow Logs (optional)
```

## Usage

### Basic Setup

```hcl
module "networking" {
  source = "./modules/networking"

  project_id    = var.project_id
  region        = "us-central1"
  network_name  = "myapp-vpc"
  subnet_name   = "myapp-subnet"
  subnet_cidr   = "10.0.0.0/24"
}

output "vpc_network_name" {
  value = module.networking.vpc_network_name
}

output "subnet_self_link" {
  value = module.networking.subnet_self_link
}
```

### With Flow Logs and SSH Access

```hcl
module "networking" {
  source = "./modules/networking"

  project_id             = var.project_id
  region                 = "us-central1"
  network_name           = "myapp-vpc"
  subnet_name            = "myapp-subnet"
  subnet_cidr            = "10.0.0.0/24"

  # Enable flow logs
  enable_flow_logs       = true
  flow_log_sampling_rate = 1.0  # Log all packets (100%)

  # Allow SSH from bastion
  allow_ssh         = true
  ssh_source_ranges = ["203.0.113.0/32"]  # Your bastion IP

  labels = {
    environment = "production"
    team        = "platform"
  }
}
```

### Zero-Trust with Deny-All Egress

```hcl
module "networking" {
  source = "./modules/networking"

  project_id     = var.project_id
  network_name   = "secure-vpc"
  subnet_name    = "secure-subnet"
  subnet_cidr    = "10.0.0.0/24"

  # Enable zero-trust egress
  enable_deny_all_egress = true
  # Automatically allows egress to Google APIs (199.36.0.0/10)
  # Additional rules needed for other destinations
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `project_id` | GCP Project ID | `string` | - | Yes |
| `region` | GCP region | `string` | `us-central1` | No |
| `network_name` | VPC network name | `string` | - | Yes |
| `network_description` | VPC description | `string` | `Custom VPC network...` | No |
| `routing_mode` | REGIONAL or GLOBAL | `string` | `REGIONAL` | No |
| `delete_default_routes` | Delete default internet route | `bool` | `true` | No |
| `subnet_name` | Subnet name | `string` | - | Yes |
| `subnet_description` | Subnet description | `string` | `Private subnet...` | No |
| `subnet_cidr` | Subnet CIDR block | `string` | - | Yes |
| `enable_flow_logs` | Enable VPC Flow Logs | `bool` | `false` | No |
| `flow_log_aggregation_interval` | INTERVAL_5_SEC or INTERVAL_30_SEC | `string` | `INTERVAL_5_SEC` | No |
| `flow_log_sampling_rate` | Sampling rate 0.0-1.0 | `number` | `0.5` | No |
| `flow_log_metadata` | Include or exclude metadata | `string` | `INCLUDE_ALL_METADATA` | No |
| `allow_ssh` | Enable SSH access | `bool` | `false` | No |
| `ssh_source_ranges` | CIDR ranges for SSH | `list(string)` | `[]` | No |
| `allow_health_checks` | Allow health checks | `bool` | `true` | No |
| `enable_deny_all_egress` | Deny all egress by default | `bool` | `false` | No |
| `labels` | Labels for resources | `map(string)` | `{}` | No |

## Outputs

### VPC Network Outputs

| Name | Description |
|------|-------------|
| `vpc_network_id` | VPC network ID |
| `vpc_network_name` | VPC network name |
| `vpc_network_self_link` | VPC self-link |
| `vpc_routing_mode` | Routing mode (REGIONAL/GLOBAL) |
| `vpc_self_link` | VPC self-link for other resources |

### Subnet Outputs

| Name | Description |
|------|-------------|
| `subnet_id` | Subnet ID |
| `subnet_name` | Subnet name |
| `subnet_self_link` | Subnet self-link |
| `subnet_cidr` | Subnet CIDR block |
| `subnet_region` | Subnet region |
| `subnet_private_google_access` | Private Google Access status |
| `subnet_gateway_address` | Gateway address (first IP in range) |

### Firewall Rules Outputs

| Name | Description |
|------|-------------|
| `allow_internal_firewall_id` | Allow-internal rule ID |
| `allow_ssh_firewall_id` | Allow-SSH rule ID (if enabled) |
| `allow_health_checks_firewall_id` | Health checks rule ID (if enabled) |
| `deny_all_egress_firewall_id` | Deny-all-egress rule ID (if enabled) |

### Convenience Outputs

| Name | Description |
|------|-------------|
| `network_config` | Summary of network configuration |
| `subnet_self_link` | Subnet self-link for Cloud Run/Compute |

## Private Google Access

This module enables **Private Google Access** at the subnet level, allowing resources to access Google APIs without:
- Internet gateway
- Floating IP addresses
- NAT gateway
- Internet routes

This is automatically enabled on the subnet and provides:

- Access to Google APIs (Cloud Storage, BigQuery, etc.)
- Access to Google Cloud services
- No external IP required for API access
- Reduced attack surface

## Firewall Rules Reference

### Allow Internal
- **Protocol**: TCP, UDP, ICMP
- **Source**: Subnet CIDR
- **Target**: All resources in VPC
- **Priority**: 1000 (lowest, applied after specific rules)

### Allow SSH (Optional)
- **Protocol**: TCP port 22
- **Source**: Configurable (via `ssh_source_ranges`)
- **Target**: Resources tagged `ssh`
- **Priority**: 1001

### Allow Health Checks (Optional)
- **Protocol**: TCP (all ports)
- **Source**: Google Cloud health check IPs (35.191.0.0/16, 130.211.0.0/22)
- **Target**: Resources tagged `health-check`
- **Priority**: 1002

### Deny All Egress (Optional)
- **Priority**: 65534 (lowest priority, explicit rules override)
- **Requires**: Allow rules for needed destinations
- **Auto-included**: Google APIs (199.36.0.0/10)

## CIDR Planning

### Recommended Subnet Sizes

| Scenario | CIDR | IPs | Use Case |
|----------|------|-----|----------|
| Development | /28 | 16 | Small dev environment |
| Testing | /26 | 64 | Multiple services |
| Production | /24 | 256 | Production workloads |
| Large Scale | /20 | 4,096 | Multi-region setup |

### Example: Production Setup

```hcl
module "networking" {
  source = "./modules/networking"

  project_id    = var.project_id
  region        = "us-central1"
  network_name  = "prod-vpc"
  subnet_name   = "prod-subnet"
  subnet_cidr   = "10.0.0.0/20"  # 4,096 IPs for growth

  enable_flow_logs       = true
  allow_health_checks    = true
  enable_deny_all_egress = true

  labels = {
    environment = "production"
    tier        = "infrastructure"
  }
}
```

## Flow Logs

Enable VPC Flow Logs for network monitoring:

```hcl
module "networking" {
  enable_flow_logs               = true
  flow_log_aggregation_interval  = "INTERVAL_5_SEC"    # More frequent
  flow_log_sampling_rate         = 1.0                  # 100% sampling
  flow_log_metadata              = "INCLUDE_ALL_METADATA"
}
```

**Considerations:**
- **Aggregation Interval**: 5 second (more data) vs 30 second (less data)
- **Sampling Rate**: 0.0-1.0 (1.0 = all packets, 0.5 = 50%)
- **Metadata**: INCLUDE or EXCLUDE flow log metadata
- **Costs**: Flow logs incur logging charges

## Use Cases

### Cloud Run with Private Access

```hcl
module "networking" {
  source = "./modules/networking"
  
  network_name = "cloudrun-vpc"
  subnet_cidr  = "10.0.0.0/28"
}

# Cloud Run uses this subnet via VPC Connector
module "vpc_connector" {
  subnet = module.networking.subnet_self_link
}
```

### Memorystore Redis Connection

```hcl
module "networking" {
  source = "./modules/networking"
  
  network_name = "redis-vpc"
  subnet_cidr  = "10.1.0.0/24"
}

# Redis uses this VPC for private connectivity
module "memorystore" {
  network = module.networking.vpc_self_link
}
```

### Multi-Subnet Design

```hcl
# Control plane subnet
module "control_subnet" {
  source = "./modules/networking"
  
  network_name = "shared-vpc"
  subnet_name  = "control-subnet"
  subnet_cidr  = "10.0.0.0/25"
}

# Data plane subnet (separate)
module "data_subnet" {
  source = "./modules/networking"
  
  network_name = "shared-vpc"  # Same VPC
  subnet_name  = "data-subnet"
  subnet_cidr  = "10.0.1.0/25"
}
```

## Security Best Practices

1. **Private Google Access** - Automatically enabled (no internet gateway)
2. **Health Checks** - Enabled by default for load balancers
3. **SSH Access** - Disabled by default (explicitly enable when needed)
4. **Firewall Priority** - Standard priorities (1000+, with 65534 as deny-all baseline)
5. **Flow Logs** - Enable in production for audit/troubleshooting
6. **CIDR Planning** - Leave room for growth (use /20 or larger)

## Troubleshooting

### Resources Can't Reach Google APIs

```bash
# Verify Private Google Access is enabled
gcloud compute networks subnets describe my-subnet \
  --region=us-central1 \
  --format='value(privateIpGoogleAccess)'
# Should return: True
```

### Health Checks Failing

```bash
# Ensure health check rule is created
gcloud compute firewall-rules list --filter="name:health-check"

# Verify resources have the correct tag
gcloud compute instances list --format='table(name,tags.items)'
```

### Firewall Rule Not Applied

```bash
# List all firewall rules in VPC
gcloud compute firewall-rules list --filter="network:projects/PROJECT_ID/global/networks/VPC_NAME"

# Check rule priority
gcloud compute firewall-rules describe RULE_NAME --format='value(priority)'
```

### SSH Not Working

```bash
# Verify SSH rule exists
gcloud compute firewall-rules list --filter="name:allow-ssh"

# Check source ranges
gcloud compute firewall-rules describe RULE_NAME --format='value(sourceRanges[])'
```

## Related Modules

- **vpc-connector** - Connects Cloud Run to this VPC
- **memorystore** - Uses this VPC for Redis
- **iam** - Service accounts for VPC management
- **apis** - Enables required Compute Engine APIs
- **monitoring** - Flow logs destination

## Limitations

- Single subnet per module instance (use multiple modules for multi-subnet)
- No cross-region peering (use separate module instances)
- No VPN configuration (manage separately)
- Cloud NAT not included (manage separately)

## Future Enhancements

- Cloud NAT configuration
- VPC Peering setup
- VPN tunnel management
- Route configuration
- Cloud Armor integration
- Cross-region replication
