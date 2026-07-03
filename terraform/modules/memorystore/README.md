# Memorystore Redis Module

Production-grade module for creating private Google Cloud Memorystore Redis instances for secure caching and data storage within GCP.

## Purpose

This module provisions a managed Redis instance with:
- **Private IP only** - No public internet exposure, accessible only via VPC
- **Configurable memory** - Scale from 1 GB to 300 GB based on requirements
- **High availability** - Optional replication and automatic failover for STANDARD tier
- **Security** - AUTH support, private service connection, encrypted transit
- **Data durability** - Automatic backups and RDB persistence for STANDARD tier

## Module Overview

```
google_redis_instance
├── Private network connectivity (VPC authorized network)
├── Reserved IP range (for private service connection)
├── AUTH support (password-based access control)
├── Tier configuration (BASIC single-node, STANDARD HA)
├── Persistence and backups (RDB snapshots, automatic backups)
└── Maintenance window (scheduled updates)
```

## Architecture

```
┌─────────────────────────────────────────────┐
│         Memorystore Redis Instance          │
├─────────────────────────────────────────────┤
│  Private IP: 10.1.0.3                       │
│  Port: 6379                                 │
│  Memory: 25 GB (configurable)               │
│  Tier: STANDARD (HA with replication)       │
├─────────────────────────────────────────────┤
│  VPC: myapp-vpc                             │
│  Reserved Range: 10.1.0.0/28                │
│  Connect Mode: PRIVATE_SERVICE_ACCESS       │
└─────────────────────────────────────────────┘
          │
          ├─────────────────────────────────┐
          │                                 │
    ┌─────────────┐           ┌──────────────────┐
    │  Cloud Run  │           │ VPC Connector    │
    │ (Backend)   │ ─────────>│ (Private Access) │
    └─────────────┘           └──────────────────┘
```

## Prerequisites

1. **Networking module** - VPC network must exist
2. **VPC reservation** - Reserved IP range (e.g., 10.1.0.0/28) for private service connection
3. **Cloud Redis API** - Must be enabled (handled by APIs module)

## Usage

### Basic Single-Node Redis (Development)

```hcl
module "redis" {
  source = "./modules/memorystore"

  project_id           = var.project_id
  region               = "us-central1"
  instance_name        = "myapp-cache-dev"
  memory_size_gb       = 5
  tier                 = "BASIC"
  
  authorized_network   = google_compute_network.vpc.name
  reserved_ip_range    = "10.0.0.0/28"
  
  auth_enabled         = true
  auth_string          = var.redis_password  # Use Secret Manager in production
}
```

### High Availability Redis with Replication (Production)

```hcl
module "redis" {
  source = "./modules/memorystore"

  project_id           = var.project_id
  region               = "us-central1"
  instance_name        = "myapp-cache-prod"
  memory_size_gb       = 100
  tier                 = "STANDARD"
  
  authorized_network   = google_compute_network.vpc.name
  reserved_ip_range    = "10.1.0.0/28"
  
  # High Availability
  replica_count        = 2
  persistence_type     = "RDB"
  rdb_snapshot_period  = "6h"
  backup_enabled       = true
  
  # Security
  auth_enabled         = true
  auth_string          = var.redis_password
  transit_encryption_mode = "SERVER_AUTHENTICATION"
  
  # Maintenance
  maintenance_day      = "SUNDAY"
  maintenance_hour     = 2
  
  labels = {
    environment = "production"
    tier        = "standard"
  }
}
```

### Multi-Connector Setup (Multiple Services)

```hcl
module "redis" {
  source = "./modules/memorystore"

  project_id           = var.project_id
  region               = "us-central1"
  instance_name        = "shared-cache"
  memory_size_gb       = 50
  tier                 = "STANDARD"
  
  authorized_network   = google_compute_network.vpc.name
  reserved_ip_range    = "10.2.0.0/28"  # Larger range for multiple connectors
  
  replica_count        = 2
  persistence_type     = "RDB"
  
  labels = {
    shared = "true"
  }
}
```

## Inputs

### Required

| Input | Type | Description |
|-------|------|-------------|
| `project_id` | `string` | GCP Project ID |
| `region` | `string` | GCP region (e.g., `us-central1`) |
| `instance_name` | `string` | Redis instance name (1-40 chars, lowercase alphanumeric + hyphens) |
| `memory_size_gb` | `number` | Memory size: 1-50 GB (BASIC), 1-300 GB (STANDARD) |
| `authorized_network` | `string` | VPC network name for private access |
| `reserved_ip_range` | `string` | CIDR block for private service connection (e.g., `10.1.0.0/28`) |

### Optional

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `tier` | `string` | `STANDARD` | Redis tier: `BASIC` (single-node) or `STANDARD` (HA) |
| `redis_version` | `string` | `7.0` | Redis version: `7.0`, `6.x`, or `5.0` |
| `location_id` | `string` | `""` | Zone for single-zone deployment (multi-zone if empty) |
| `display_name` | `string` | `""` | Human-readable instance name |
| `auth_enabled` | `bool` | `true` | Enable password authentication |
| `auth_string` | `string` | `""` | AUTH password (16-128 chars, required if auth_enabled=true) |
| `replica_count` | `number` | `1` | Replicas (1-4, STANDARD tier only) |
| `connect_mode` | `string` | `PRIVATE_SERVICE_ACCESS` | `PRIVATE_SERVICE_ACCESS` or `PUBLIC_SERVICE_ACCESS` |
| `maintenance_day` | `string` | `SUNDAY` | Maintenance day (MONDAY-SUNDAY) |
| `maintenance_hour` | `number` | `2` | Maintenance hour (0-23 UTC) |
| `persistence_type` | `string` | `RDB` | Persistence: `RDB` (snapshots) or `NONE` |
| `rdb_snapshot_period` | `string` | `6h` | Snapshot period: `1h`, `6h`, or `12h` |
| `backup_enabled` | `bool` | `true` | Enable automatic backups (STANDARD only) |
| `transit_encryption_mode` | `string` | `SERVER_AUTHENTICATION` | `SERVER_AUTHENTICATION` or `DISABLED` |
| `labels` | `map(string)` | `{}` | Resource labels |
| `prevent_destroy` | `bool` | `true` | Prevent accidental destruction |

## Outputs

### Primary Outputs

| Output | Description |
|--------|-------------|
| `redis_host` | Private IP address for client connections |
| `redis_port` | Redis port (6379) |
| `redis_connection_string` | Connection string format (host:port) |
| `redis_instance_name` | Redis instance name |

### Configuration Outputs

| Output | Description |
|--------|-------------|
| `redis_tier` | Configured tier (BASIC/STANDARD) |
| `redis_memory_size_gb` | Configured memory size |
| `redis_version` | Redis version |
| `redis_replica_count` | Number of replicas |
| `redis_auth_enabled` | AUTH status |

### VPC Configuration Outputs

| Output | Description |
|--------|-------------|
| `redis_vpc_config` | Map with network, reserved range, and connect mode |
| `redis_client_config` | Map with host, port, auth status, connection string |

### High Availability Outputs

| Output | Description |
|--------|-------------|
| `redis_ha_config` | HA configuration including tier and replica count |

## Tier Comparison

| Feature | BASIC | STANDARD |
|---------|-------|----------|
| **Use Case** | Development, testing, non-critical caching | Production, high availability required |
| **Availability** | Single-zone, no failover | Multi-zone with automatic failover |
| **Memory** | 1-50 GB | 1-300 GB |
| **Replicas** | Not supported | 1-4 replicas |
| **Persistence** | RDB only | RDB or snapshot-based |
| **Backups** | Manual | Automatic |
| **SLA** | 99.9% | 99.95% |
| **Cost** | Lower | Higher |

## Memory Sizing

### Development (BASIC)
- Small cache: 5 GB (testing, development)
- Medium cache: 10 GB (local development with moderate data)

### Production (STANDARD)
- Small app: 25 GB (session cache, simple counters)
- Medium app: 50-100 GB (session cache, user data, leaderboards)
- Large app: 200+ GB (distributed caching across multiple services)

**Formula:** `working_set_size × 1.5` (account for memory overhead and growth)

## Security Best Practices

### 1. Private Connectivity Only
```hcl
connect_mode = "PRIVATE_SERVICE_ACCESS"  # Never PUBLIC_SERVICE_ACCESS
```

### 2. Strong Authentication
```hcl
auth_enabled  = true
auth_string   = random_password.redis.result  # 16+ chars, alphanumeric + symbols
```

### 3. Encrypted Transit
```hcl
transit_encryption_mode = "SERVER_AUTHENTICATION"
```

### 4. VPC Isolation
```hcl
authorized_network  = google_compute_network.vpc.name
reserved_ip_range   = "10.1.0.0/28"  # Use /28 for up to 14 connectors
```

### 5. Protect AUTH Password
```hcl
# Use Secret Manager instead of tfvars
auth_string = data.google_secret_manager_secret_version.redis_password.secret_data
```

### 6. Regular Backups
```hcl
tier                 = "STANDARD"  # Enables backups
backup_enabled       = true
persistence_type     = "RDB"
rdb_snapshot_period  = "6h"
```

## Integration with Cloud Run

### Reference Redis in Cloud Run Module

```hcl
module "cloud_run_backend" {
  source = "./modules/cloud-run"
  
  # ... other config ...
  
  # Redis connection via VPC Connector
  vpc_connector_name = module.vpc_connector.connector_id
  
  # Pass Redis connection details
  environment_variables = {
    REDIS_HOST     = module.redis.redis_host
    REDIS_PORT     = tostring(module.redis.redis_port)
    REDIS_PASSWORD = data.google_secret_manager_secret_version.redis_password.secret_data
  }
  
  depends_on = [module.redis]
}
```

### Application Code (Node.js Example)

```javascript
const redis = require('redis');

const client = redis.createClient({
  host: process.env.REDIS_HOST,
  port: process.env.REDIS_PORT,
  password: process.env.REDIS_PASSWORD,
  db: 0,
  retryStrategy: (options) => {
    if (options.error && options.error.code === 'ECONNREFUSED') {
      return new Error('Redis connection refused');
    }
    if (options.total_retry_time > 1000 * 60 * 60) {
      return new Error('Retry time exhausted');
    }
    if (options.attempt > 10) {
      return undefined;
    }
    return Math.min(options.attempt * 100, 3000);
  }
});

client.on('error', (err) => console.error('Redis error:', err));
client.on('connect', () => console.log('Redis connected'));
```

## Troubleshooting

### Connection Issues

**Problem:** Cannot connect to Redis from Cloud Run
```
Error: Connection refused / No route to host
```

**Solutions:**
1. Verify VPC Connector is created and READY state
2. Verify reserved_ip_range matches networking module configuration
3. Check IAM permissions for Cloud Run service account
4. Verify authorized_network exists and matches your VPC

**Diagnosis:**
```bash
# Check Redis instance status
gcloud redis instances describe myapp-cache \
  --project=PROJECT_ID \
  --region=us-central1

# Verify VPC Connector
gcloud compute networks vpc-access connectors describe connector-name \
  --region=us-central1
```

### Authentication Failures

**Problem:** AUTH password not accepted
```
Error: ERR invalid password
```

**Solutions:**
1. Verify auth_string is 16-128 characters
2. Check password doesn't contain invalid characters
3. Ensure environment variable is correctly set in Cloud Run
4. Use Secret Manager for password rotation

### Memory Issues

**Problem:** Redis runs out of memory (OOM)
```
Error: OOM command not allowed when used memory > 'maxmemory'
```

**Solutions:**
1. Increase memory_size_gb
2. Implement cache eviction policy (LRU)
3. Reduce working set size
4. Use separate caches for different data types

### Performance Issues

**Problem:** High latency or slow responses
```
Latency: 50-100ms instead of expected <5ms
```

**Solutions:**
1. Verify VPC Connector has sufficient instances (min_instances ≥ 3)
2. Increase throughput settings
3. Use connection pooling in application
4. Monitor with Cloud Monitoring
5. Consider upgrading to larger machine_type

### Persistence Failures

**Problem:** RDB snapshots failing
```
Error: Unable to save RDB snapshot
```

**Solutions:**
1. Verify STANDARD tier is used (BASIC doesn't support RDB)
2. Check available storage space
3. Review maintenance window logs
4. Increase snapshot period (from 1h to 6h)

## Maintenance and Operations

### Scaling Memory

```hcl
# Update memory_size_gb in configuration
memory_size_gb = 100  # Scale from 50 to 100

# Apply changes
terraform apply
```

**Note:** Scaling causes brief downtime (~2 minutes)

### Version Upgrades

```hcl
redis_version = "7.0"  # Upgrade from 6.x

# Apply during maintenance window to minimize impact
terraform apply
```

### Backup and Restore

**Export snapshot:**
```bash
gcloud redis instances export redis-instance \
  --project=PROJECT_ID \
  --region=us-central1 \
  --output-redis-uri=gs://bucket/redis-backup.rdb
```

**Restore snapshot:**
```bash
gcloud redis instances import redis-instance \
  --project=PROJECT_ID \
  --region=us-central1 \
  --input-redis-uri=gs://bucket/redis-backup.rdb
```

## Cost Optimization

1. **Use BASIC for non-critical caching** - Significant cost savings
2. **Right-size memory** - Avoid over-provisioning
3. **Batch small instances** - Consider shared cache with multiple services
4. **Monitor usage** - Cloud Monitoring to identify unused instances
5. **Regional location** - Multi-zone adds minimal cost for HA

## Examples

### Development Cache
```hcl
module "redis_dev" {
  source = "./modules/memorystore"
  
  project_id         = var.project_id
  region             = var.region
  instance_name      = "myapp-cache-dev"
  memory_size_gb     = 5
  tier               = "BASIC"
  authorized_network = module.networking.vpc_network_name
  reserved_ip_range  = "10.0.0.0/28"
  auth_enabled       = false  # Development only
  prevent_destroy    = false
  
  labels = {
    environment = "dev"
  }
}
```

### Production Cache with Full HA
```hcl
module "redis_prod" {
  source = "./modules/memorystore"
  
  project_id              = var.project_id
  region                  = var.region
  instance_name           = "myapp-cache-prod"
  memory_size_gb          = 100
  tier                    = "STANDARD"
  replica_count           = 2
  authorized_network      = module.networking.vpc_network_name
  reserved_ip_range       = "10.1.0.0/28"
  auth_enabled            = true
  auth_string             = random_password.redis.result
  persistence_type        = "RDB"
  backup_enabled          = true
  transit_encryption_mode = "SERVER_AUTHENTICATION"
  
  labels = {
    environment = "production"
    tier        = "standard"
  }
  
  prevent_destroy = true
}
```

## Dependencies

- **networking module** - Must create VPC and reserve IP range
- **APIs module** - Must enable `redis.googleapis.com`
- **Secret Manager** (optional) - For storing AUTH passwords

## Related Modules

- [networking](../networking/) - VPC and private service connections
- [vpc-connector](../vpc-connector/) - Cloud Run to Redis connectivity
- [cloud-run](../cloud-run/) - Services accessing Redis
- [secret-manager](../secret-manager/) - Secure password storage
