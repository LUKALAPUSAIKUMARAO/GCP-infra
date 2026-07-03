# Cloud Run Module

Production-grade module for deploying containerized backend and frontend services on Google Cloud Run with VPC Connector integration for private Redis access, autoscaling, and secret management.

## Purpose

This module provisions Cloud Run services to:
- **Deploy backend and frontend applications** - Containerized services from Artifact Registry
- **Private Redis access** - VPC Connector for secure Memorystore connectivity
- **Flexible autoscaling** - CPU, memory, and concurrency-based autoscaling
- **Secret management** - Seamless integration with Secret Manager for sensitive values
- **Health probes** - Startup and liveness probes for reliability
- **Access control** - Granular ingress settings and IAM-based authorization

## Key Features

- ✅ Two separate services (backend and frontend)
- ✅ Artifact Registry image support
- ✅ VPC Connector for private Memorystore access (backend always, frontend optional)
- ✅ Secret Manager environment variables
- ✅ Configurable autoscaling (min/max instances, CPU, memory, concurrency)
- ✅ Health checks (startup and liveness probes)
- ✅ Ephemeral storage support
- ✅ Custom environment variables
- ✅ Ingress control (public/private)
- ✅ IAM-based access control

## Module Overview

```
Cloud Run Services
├── Backend Service
│   ├── Artifact Registry Image
│   ├── VPC Connector (mandatory)
│   ├── Redis Access (via VPC)
│   └── Autoscaling (CPU, Memory, Concurrency)
└── Frontend Service
    ├── Artifact Registry Image
    ├── VPC Connector (optional)
    └── Autoscaling (CPU, Memory, Concurrency)
```

## Architecture

```
┌──────────────────────────────────────────────────┐
│         Cloud Run Services                       │
├──────────────────────────────────────────────────┤
│  Frontend (Public) ──── Backend (Private/Public) │
│  ├─ Image: Registry     ├─ Image: Registry      │
│  ├─ Port: 3000          ├─ Port: 8080           │
│  ├─ CPU: 0.5            ├─ CPU: 1               │
│  ├─ Memory: 256Mi        ├─ Memory: 512Mi        │
│  └─ Concurrency: 80     └─ Concurrency: 80      │
├──────────────────────────────────────────────────┤
│  VPC Connector Access                            │
│  └─ Backend → Memorystore Redis (Private IP)    │
│                                                  │
│  Secret Manager Integration                      │
│  ├─ Redis password (Backend)                     │
│  ├─ Database password (Backend)                  │
│  └─ API keys (Backend/Frontend)                  │
└──────────────────────────────────────────────────┘
          │                         │
    ┌─────────────────┐    ┌────────────────┐
    │ Internet        │    │ Private VPC    │
    │ (Frontend)      │    │ (Backend ↔     │
    │                 │    │  Memorystore)  │
    └─────────────────┘    └────────────────┘
```

## Prerequisites

1. **Container images** - Built and pushed to Artifact Registry
2. **VPC Connector** - Created via vpc-connector module (backend mandatory)
3. **Service account** - Created via IAM module (Cloud Run SA)
4. **Secrets** - Created via secret-manager module
5. **APIs enabled** - Cloud Run API (from apis module)

## Usage

### Basic Deployment

```hcl
module "cloud_run" {
  source = "./modules/cloud-run"

  project_id = var.project_id
  region     = "us-central1"

  # Service account for runtime
  cloud_run_service_account_email = module.iam.cloud_run_service_account_email

  # VPC Connector for Redis access
  vpc_connector_name = module.vpc_connector.connector_id

  # Backend Service
  backend_service_name = "myapp-backend"
  backend_image        = "us-central1-docker.pkg.dev/PROJECT/repo/backend:latest"
  backend_cpu          = "1"
  backend_memory       = "512Mi"
  backend_environment_variables = {
    LOG_LEVEL = "info"
  }
  backend_secret_environment_variables = {
    REDIS_PASSWORD = {
      secret  = "redis-password"
      version = "latest"
    }
  }

  # Frontend Service
  frontend_service_name = "myapp-frontend"
  frontend_image        = "us-central1-docker.pkg.dev/PROJECT/repo/frontend:latest"
  frontend_cpu          = "0.5"
  frontend_memory       = "256Mi"
  frontend_environment_variables = {
    API_ENDPOINT = module.cloud_run.backend_service_url
  }

  # Labels
  labels = {
    environment = "production"
  }
}
```

### With Production Autoscaling

```hcl
module "cloud_run" {
  source = "./modules/cloud-run"

  project_id                         = var.project_id
  region                             = "us-central1"
  cloud_run_service_account_email    = module.iam.cloud_run_service_account_email
  vpc_connector_name                 = module.vpc_connector.connector_id

  # Backend - Production Config
  backend_service_name               = "api-backend"
  backend_image                      = "us-central1-docker.pkg.dev/PROJECT/repo/backend:latest"
  backend_cpu                        = "2"
  backend_memory                     = "1Gi"
  backend_port                       = 8080
  backend_concurrency                = 100
  backend_min_instances              = 2    # Always keep 2 running
  backend_max_instances              = 50
  backend_request_timeout            = 120
  backend_health_check_path          = "/health"
  
  backend_secret_environment_variables = {
    REDIS_PASSWORD    = { secret = "redis-password", version = "latest" }
    DATABASE_PASSWORD = { secret = "database-password", version = "latest" }
  }

  # Frontend - Production Config
  frontend_service_name              = "web-frontend"
  frontend_image                     = "us-central1-docker.pkg.dev/PROJECT/repo/frontend:latest"
  frontend_cpu                       = "1"
  frontend_memory                    = "512Mi"
  frontend_port                      = 3000
  frontend_concurrency               = 100
  frontend_min_instances             = 1
  frontend_max_instances             = 30
  frontend_request_timeout           = 60
  frontend_health_check_path         = "/"
  frontend_enable_vpc_connector      = true  # For backend API calls via private network

  enable_frontend_public_access      = true   # Frontend is public
  enable_backend_public_access       = false  # Backend private (frontend calls it)

  labels = {
    environment = "production"
    team        = "platform"
  }
}
```

### With Custom Health Checks

```hcl
module "cloud_run" {
  source = "./modules/cloud-run"

  backend_service_name = "myapp-backend"
  backend_image        = "..."

  # Startup probe - wait for app to initialize
  backend_startup_probe_delay      = 5     # Wait 5 seconds before probing
  backend_startup_probe_timeout    = 3     # 3 second timeout per probe
  backend_startup_probe_period     = 1     # Check every 1 second
  backend_startup_probe_threshold  = 3     # Fail after 3 failures
  backend_health_check_path        = "/ready"

  # Liveness probe - keep app alive
  backend_liveness_probe_delay     = 0     # Start immediately after startup succeeds
  backend_liveness_probe_timeout   = 1
  backend_liveness_probe_period    = 10    # Check every 10 seconds
  backend_liveness_probe_threshold = 3     # Restart after 3 consecutive failures

  # ... other config ...
}
```

## Inputs

### Required

| Input | Type | Description |
|-------|------|-------------|
| `project_id` | `string` | GCP Project ID |
| `region` | `string` | GCP region (e.g., `us-central1`) |
| `cloud_run_service_account_email` | `string` | Service account email for runtime |
| `vpc_connector_name` | `string` | VPC Connector name for private Redis access |
| `backend_service_name` | `string` | Backend service name |
| `backend_image` | `string` | Backend container image (Artifact Registry URL) |
| `frontend_service_name` | `string` | Frontend service name |
| `frontend_image` | `string` | Frontend container image (Artifact Registry URL) |

### Backend Service Configuration

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `backend_cpu` | `string` | `1` | CPU: 0.25, 0.5, 1, 2, 4 |
| `backend_memory` | `string` | `512Mi` | Memory: 128Mi-16Gi |
| `backend_port` | `number` | `8080` | Container port |
| `backend_concurrency` | `number` | `80` | Max requests per instance (1-1000) |
| `backend_min_instances` | `number` | `0` | Minimum instances (0-100) |
| `backend_max_instances` | `number` | `100` | Maximum instances (1-1000) |
| `backend_request_timeout` | `number` | `60` | Request timeout (1-3600 seconds) |
| `backend_environment_variables` | `map(string)` | `{}` | Non-sensitive env vars |
| `backend_secret_environment_variables` | `map(object)` | `{}` | Secret Manager references |
| `backend_health_check_path` | `string` | `/` | Health check endpoint |
| `backend_ingress_setting` | `string` | `all` | `all`, `internal`, or `internal-and-cloud-load-balancing` |
| `enable_backend_public_access` | `bool` | `false` | Allow public access |

### Frontend Service Configuration

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `frontend_cpu` | `string` | `0.5` | CPU: 0.25, 0.5, 1, 2, 4 |
| `frontend_memory` | `string` | `256Mi` | Memory: 128Mi-16Gi |
| `frontend_port` | `number` | `3000` | Container port |
| `frontend_concurrency` | `number` | `80` | Max requests per instance (1-1000) |
| `frontend_min_instances` | `number` | `1` | Minimum instances (0-100) |
| `frontend_max_instances` | `number` | `100` | Maximum instances (1-1000) |
| `frontend_request_timeout` | `number` | `30` | Request timeout (1-3600 seconds) |
| `frontend_environment_variables` | `map(string)` | `{}` | Non-sensitive env vars |
| `frontend_secret_environment_variables` | `map(object)` | `{}` | Secret Manager references |
| `frontend_health_check_path` | `string` | `/` | Health check endpoint |
| `frontend_enable_vpc_connector` | `bool` | `false` | Enable VPC Connector |
| `frontend_ingress_setting` | `string` | `all` | Ingress setting |
| `enable_frontend_public_access` | `bool` | `true` | Allow public access |

### Health Check Configuration

Each service has startup and liveness probe settings:
- `{service}_startup_probe_delay` (seconds)
- `{service}_startup_probe_timeout` (seconds)
- `{service}_startup_probe_period` (seconds)
- `{service}_startup_probe_threshold` (failure count)
- `{service}_liveness_probe_*` (same structure)

### Optional

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `labels` | `map(string)` | `{}` | Resource labels |

## Outputs

### Service URLs

| Output | Description |
|--------|-------------|
| `backend_service_url` | Backend API endpoint |
| `frontend_service_url` | Frontend application URL |
| `service_urls` | Map of both service URLs |

### Configuration Summaries

| Output | Description |
|--------|-------------|
| `backend_configuration` | Complete backend config summary |
| `frontend_configuration` | Complete frontend config summary |
| `backend_autoscaling_config` | Backend autoscaling settings |
| `frontend_autoscaling_config` | Frontend autoscaling settings |

### Integration Details

| Output | Description |
|--------|-------------|
| `service_account_email` | Cloud Run service account |
| `vpc_connector_name` | VPC Connector name |
| `backend_connectivity_config` | Backend connectivity details |
| `frontend_connectivity_config` | Frontend connectivity details |

### Administration

| Output | Description |
|--------|-------------|
| `deployment_info` | Complete deployment information |
| `gcloud_backend_logs_command` | Command to view backend logs |
| `gcloud_frontend_logs_command` | Command to view frontend logs |
| `gcloud_describe_backend_command` | Command to describe backend service |
| `gcloud_describe_frontend_command` | Command to describe frontend service |

## CPU and Memory Combinations

### Recommended Configurations

**Development (cost-optimized)**
- CPU: 0.25 or 0.5
- Memory: 128Mi or 256Mi
- Min: 0, Max: 10

**Small Production (balanced)**
- CPU: 0.5 or 1
- Memory: 256Mi or 512Mi
- Min: 1, Max: 50

**Medium Production (balanced)**
- CPU: 1 or 2
- Memory: 512Mi or 1Gi
- Min: 2, Max: 100

**Large Production (performance)**
- CPU: 2 or 4
- Memory: 2Gi or 4Gi
- Min: 3+, Max: 200+

### CPU-Memory Pairs (Valid)

| CPU | Valid Memory |
|-----|--------------|
| 0.25 | 128Mi |
| 0.5 | 128Mi, 256Mi |
| 1 | 256Mi, 512Mi |
| 2 | 512Mi, 1Gi, 2Gi |
| 4 | 1Gi, 2Gi, 4Gi, 8Gi, 16Gi |

## Autoscaling Guide

### Min Instances

- **0 (cold start)** - Cost-optimized, slight latency on first request
- **1** - Small services, can afford constant baseline
- **2+** - Production critical, want always-on availability

### Max Instances

- **10-50** - Most applications (handles typical spikes)
- **100+** - High-traffic services (sustained load)
- **500+** - Extreme scale (rare)

### Concurrency

- **1** - Single threaded/blocking
- **10-30** - Light I/O workloads
- **50-100** - Typical web services
- **200+** - High concurrency, async workloads

### Request Timeout

- **30s** - Most APIs, quick responses
- **60s** - Heavier compute, batch operations
- **120s+** - Long-running jobs, data processing

## Integration Examples

### Backend Accessing Redis

```hcl
module "cloud_run" {
  backend_secret_environment_variables = {
    REDIS_HOST     = { secret = "redis-host", version = "latest" }
    REDIS_PORT     = { secret = "redis-port", version = "latest" }
    REDIS_PASSWORD = { secret = "redis-password", version = "latest" }
  }
}

# In backend code (Node.js):
const redis = require('redis');
const client = redis.createClient({
  host: process.env.REDIS_HOST,
  port: process.env.REDIS_PORT,
  password: process.env.REDIS_PASSWORD,
});
```

### Frontend Calling Backend

```hcl
module "cloud_run" {
  frontend_environment_variables = {
    API_ENDPOINT = module.cloud_run.backend_service_url
  }
  frontend_enable_vpc_connector = true  # Private call to backend
}

# In frontend code (React):
const apiUrl = process.env.REACT_APP_API_ENDPOINT;
fetch(`${apiUrl}/api/data`).then(r => r.json());
```

### Health Checks for Node.js

```hcl
backend_health_check_path = "/health"
backend_startup_probe_delay = 2
```

Express app:
```javascript
app.get('/health', (req, res) => {
  // Check database connection, cache, etc.
  res.json({ status: 'ok' });
});
```

## Troubleshooting

### Service Fails to Deploy

**Problem:** "Error: missing image"
```
Error: Unable to find image
```

**Solutions:**
1. Verify image exists in Artifact Registry:
```bash
gcloud artifacts docker images list \
  --repository=repo \
  --location=us-central1 \
  --project=PROJECT_ID
```

2. Use full image path:
```hcl
backend_image = "us-central1-docker.pkg.dev/PROJECT_ID/repo-name/backend:tag"
```

### Cannot Access Secrets

**Problem:** "Secret not found" in runtime
```
Error: Secret redis-password not found
```

**Solutions:**
1. Verify secret exists:
```bash
gcloud secrets list --project=PROJECT_ID
```

2. Verify service account has access:
```bash
gcloud secrets get-iam-policy redis-password \
  --project=PROJECT_ID
```

3. Check secret version exists:
```bash
gcloud secrets versions list redis-password \
  --project=PROJECT_ID
```

### Startup Probes Failing

**Problem:** Service killed before app starts
```
Error: Failed to serve on port 8080
```

**Solutions:**
1. Increase startup probe delay:
```hcl
backend_startup_probe_delay = 10  # Wait 10 seconds
```

2. Reduce probe failure threshold:
```hcl
backend_startup_probe_threshold = 10  # Allow more retries
```

3. Verify app listens on correct port:
```hcl
backend_port = 8080
backend_health_check_path = "/health"
```

### High Latency

**Problem:** Slow response times

**Solutions:**
1. Increase CPU allocation:
```hcl
backend_cpu = "2"  # From 1
```

2. Increase memory:
```hcl
backend_memory = "1Gi"  # From 512Mi
```

3. Increase min instances (less cold starts):
```hcl
backend_min_instances = 2
```

4. Increase timeout:
```hcl
backend_request_timeout = 120  # 2 minutes
```

### Out of Memory

**Problem:** "OOMKilled" errors

**Solutions:**
1. Increase memory:
```hcl
backend_memory = "1Gi"  # Increase allocation
```

2. Reduce concurrency:
```hcl
backend_concurrency = 50  # From 80
```

3. Fix memory leak in app code

### Cold Start Issues

**Problem:** Requests slow on first invocation

**Solutions:**
1. Keep instances warm:
```hcl
backend_min_instances = 1  # Always keep 1 running
```

2. Use smaller image or optimize build
3. Optimize app startup code

## Viewing Logs

### Cloud Console

```
Cloud Run → Services → Select service → Logs
```

### Gcloud CLI

```bash
# Real-time logs
gcloud run logs read SERVICE_NAME \
  --region=REGION \
  --project=PROJECT_ID \
  --limit=50

# Follow logs
gcloud run logs read SERVICE_NAME \
  --region=REGION \
  --project=PROJECT_ID \
  --limit=50 \
  --follow
```

## Updating Services

### Update Image

```bash
gcloud run deploy SERVICE_NAME \
  --image=NEW_IMAGE:TAG \
  --region=REGION \
  --project=PROJECT_ID
```

### Update Environment Variables

```hcl
# Update via Terraform
backend_environment_variables = {
  LOG_LEVEL = "debug"
}

terraform apply
```

### Rollback to Previous Revision

```bash
gcloud run services update SERVICE_NAME \
  --region=REGION \
  --revision=REVISION_NAME \
  --traffic=100 \
  --project=PROJECT_ID
```

## Best Practices

1. **Always set min_instances ≥ 1 for production** - Avoid cold starts
2. **Use health checks** - Ensure proper startup and liveness
3. **Separate backend/frontend** - Different scaling needs
4. **Enable VPC Connector for backend** - Secure Redis access
5. **Use Secret Manager** - Never hardcode credentials
6. **Set appropriate timeouts** - Match your workload
7. **Monitor concurrency** - Adjust based on metrics
8. **Regular image updates** - Keep dependencies current

## Dependencies

- **artifact-registry module** - Container images must exist
- **vpc-connector module** - For private Redis access
- **iam module** - Service account required
- **secret-manager module** - For sensitive values
- **memorystore module** - Redis instance (optional but recommended)

## Related Modules

- [artifact-registry](../artifact-registry/) - Container image repository
- [vpc-connector](../vpc-connector/) - Private network access
- [iam](../iam/) - Service account management
- [secret-manager](../secret-manager/) - Credential storage
- [memorystore](../memorystore/) - Redis caching
