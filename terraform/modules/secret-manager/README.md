# Secret Manager Module

Production-grade module for creating and managing Google Cloud Secret Manager secrets for secure credential storage without storing secret values in Terraform.

## Purpose

This module provisions Secret Manager infrastructure to:
- **Create secrets without storing values** - Infrastructure-only, values injected separately
- **Reusable across services** - Configure multiple secrets for different purposes
- **Manage IAM access** - Grant service accounts access to specific secrets
- **Support high availability** - Automatic or user-managed replication
- **Enable rotation schedules** - Optional automatic secret rotation
- **Cloud Run integration** - Seamless reference in Cloud Run environment variables

## Key Principle

**Secret values are NOT stored in Terraform.** This module creates the secret infrastructure only. Actual secret values are injected externally via:
- `gcloud secrets versions add` (manual)
- GitHub Actions workflows (automated)
- Secret Manager API (programmatic)

## Module Overview

```
Secrets (no values)
├── Metadata (labels, replication, rotation)
├── IAM Access (service account roles)
└── References (for Cloud Run environment variables)
```

## Architecture

```
┌─────────────────────────────────────────────┐
│      Google Cloud Secret Manager            │
├─────────────────────────────────────────────┤
│  Secrets (Infrastructure Only - No Values)  │
│  ├── redis-password                         │
│  ├── database-password                      │
│  └── api-key                                │
├─────────────────────────────────────────────┤
│  IAM Access Control                         │
│  ├── Cloud Run SA → Accessor                │
│  └── Other SAs → Custom Roles               │
├─────────────────────────────────────────────┤
│  Secret Versions (Managed Separately)       │
│  └── Values added via gcloud/GitHub Actions │
└─────────────────────────────────────────────┘
          │
          ├─────────────────────────────────┐
          │                                 │
    ┌──────────────────┐          ┌──────────────────┐
    │   Cloud Run      │          │  GitHub Actions  │
    │ (Access secret   │          │ (Inject values)  │
    │  at runtime)     │          │                  │
    └──────────────────┘          └──────────────────┘
```

## Prerequisites

1. **APIs module** - Must enable `secretmanager.googleapis.com`
2. **IAM module** - Service accounts created (for IAM access)
3. **No actual secrets in code** - Values managed externally

## Usage

### Basic Setup - Creating Secrets

```hcl
module "secrets" {
  source = "./modules/secret-manager"

  project_id = var.project_id

  secrets = {
    redis_password = {
      name                  = "redis-password"
      automatic_replication = true
      labels = {
        secret-type = "cache"
      }
      service_account_roles = [
        "serviceAccount:${module.iam.cloud_run_service_account_email}"
      ]
      prevent_destroy = true
    }

    database_password = {
      name                  = "database-password"
      automatic_replication = true
      labels = {
        secret-type = "database"
      }
      service_account_roles = [
        "serviceAccount:${module.iam.cloud_run_service_account_email}"
      ]
      prevent_destroy = true
    }

    api_key = {
      name                  = "api-key"
      automatic_replication = true
      labels = {
        secret-type = "api"
      }
      service_account_roles = [
        "serviceAccount:${module.iam.cloud_run_service_account_email}"
      ]
      prevent_destroy = true
    }
  }

  labels = {
    environment = var.environment
  }
}
```

### Inject Secret Values (After Terraform Apply)

```bash
# Add Redis password
echo "your-redis-password-here" | gcloud secrets versions add redis-password \
  --data-file=- \
  --project=YOUR_PROJECT_ID

# Add database password
echo "your-database-password-here" | gcloud secrets versions add database-password \
  --data-file=- \
  --project=YOUR_PROJECT_ID

# Add API key
echo "your-api-key-here" | gcloud secrets versions add api-key \
  --data-file=- \
  --project=YOUR_PROJECT_ID

# Verify secrets were created (value not exposed)
gcloud secrets list --project=YOUR_PROJECT_ID
```

### With Secret Rotation (Production)

```hcl
module "secrets" {
  source = "./modules/secret-manager"

  project_id = var.project_id

  secrets = {
    api_key = {
      name                  = "api-key"
      automatic_replication = true
      service_account_roles = [
        "serviceAccount:${module.iam.cloud_run_service_account_email}"
      ]
      
      # Enable automatic rotation every 30 days
      rotation_enabled   = true
      rotation_period    = "2592000s"  # 30 days in seconds
      next_rotation_time = "2025-02-01T00:00:00Z"  # RFC 3339 format
      
      prevent_destroy = true
    }
  }
}
```

### User-Managed Replication (Regional Control)

```hcl
module "secrets" {
  source = "./modules/secret-manager"

  project_id = var.project_id

  secrets = {
    sensitive_key = {
      name                  = "sensitive-key"
      automatic_replication = false  # Use user-managed
      
      # Specify exact regions
      user_managed_replicas = [
        { location = "us-central1" },
        { location = "europe-west1" }
      ]
      
      service_account_roles = [
        "serviceAccount:${module.iam.cloud_run_service_account_email}"
      ]
    }
  }
}
```

### Cloud Run Integration

Reference secrets in Cloud Run deployment:

```hcl
module "cloud_run" {
  source = "./modules/cloud-run"

  # ... other config ...

  # Reference secrets without storing values
  secret_environment_variables = {
    REDIS_PASSWORD = {
      secret  = module.secrets.secret_references["redis_password"].secret_name
      version = "latest"
    }
    DATABASE_PASSWORD = {
      secret  = module.secrets.secret_references["database_password"].secret_name
      version = "latest"
    }
    API_KEY = {
      secret  = module.secrets.secret_references["api_key"].secret_name
      version = "latest"
    }
  }
}
```

## Inputs

### Required

| Input | Type | Description |
|-------|------|-------------|
| `project_id` | `string` | GCP Project ID |

### Optional

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `secrets` | `map(object)` | `{}` | Map of secrets to create (see structure below) |
| `labels` | `map(string)` | `{}` | Global labels for all secrets |

### Secret Object Structure

Each secret in the `secrets` map requires:

```hcl
{
  # Required
  name = "secret-name"  # 1-255 lowercase alphanumeric + hyphens

  # Optional - Replication
  automatic_replication = true  # Use Google-managed (default: true)
  user_managed_replicas = [     # Required if automatic_replication=false
    { location = "us-central1" }
  ]

  # Optional - Access Control
  labels = {}                    # Secret-specific labels
  service_account_roles = []     # Service accounts with secretAccessor role
  custom_iam_roles = [           # Additional custom roles
    {
      role    = "roles/secretmanager.secretVersionAdder"
      members = ["serviceAccount:admin@project.iam.gserviceaccount.com"]
    }
  ]

  # Optional - Rotation
  rotation_enabled = false              # Enable rotation schedule
  rotation_period = "2592000s"          # Rotation interval (seconds)
  next_rotation_time = "2025-01-01T00:00:00Z"  # RFC 3339 format

  # Optional - Expiration
  ttl = 31536000  # Seconds (1 year), or null for no expiration

  # Optional - Lifecycle
  prevent_destroy = true  # Prevent accidental deletion
}
```

## Outputs

### Secret References

| Output | Description |
|--------|-------------|
| `secret_names` | Map of secret keys to secret names |
| `secret_ids` | Map of secret names to resource IDs |
| `secret_references` | Ready-to-use references for Cloud Run (resource_name, env_var_path) |
| `secret_resource_names` | Full resource names (projects/PROJECT/secrets/NAME) |

### IAM & Access

| Output | Description |
|--------|-------------|
| `secret_service_account_access` | Service accounts authorized for each secret |
| `secret_access_configuration` | Complete IAM setup for each secret |

### Cloud Run Integration

| Output | Description |
|--------|-------------|
| `redis_password_reference` | Reference path for Redis password |
| `database_password_reference` | Reference path for database password |
| `api_key_reference` | Reference path for API key |

### Administration

| Output | Description |
|--------|-------------|
| `gcloud_add_secret_value_commands` | Commands to add secret values |
| `gcloud_read_secret_commands` | Commands to verify secret creation |
| `secrets_summary` | Overview of all created secrets |

## Best Practices

### 1. Never Store Secret Values in Terraform

✅ **DO** - Store only secret names:
```hcl
secrets = {
  api_key = {
    name = "api-key"
    # Value added separately
  }
}
```

❌ **DON'T** - Include secret values:
```hcl
secrets = {
  api_key = {
    name = "api-key"
    value = "sk_live_abc123..."  # NEVER DO THIS
  }
}
```

### 2. Use Secret Rotation for Long-Lived Credentials

```hcl
api_key = {
  name                = "api-key"
  rotation_enabled    = true
  rotation_period     = "2592000s"  # 30 days
  next_rotation_time  = "2025-02-01T00:00:00Z"
}
```

### 3. Grant Least Privilege Access

```hcl
service_account_roles = [
  "serviceAccount:cloud-run-sa@project.iam.gserviceaccount.com"
]
# Only service accounts that need access
```

### 4. Use Separate Secrets for Different Purposes

```hcl
secrets = {
  redis_password    = { ... }        # Caching
  database_password = { ... }        # Database
  api_key           = { ... }        # External API
}
```

### 5. Protect with prevent_destroy

```hcl
secrets = {
  critical_secret = {
    name            = "critical-secret"
    prevent_destroy = true  # Prevent accidental deletion
  }
}
```

### 6. Enable Automatic Replication for High Availability

```hcl
secrets = {
  production_secret = {
    name                  = "production-secret"
    automatic_replication = true  # Multi-region availability
  }
}
```

### 7. Use Labels for Organization

```hcl
secrets = {
  api_key = {
    name = "api-key"
    labels = {
      secret-type = "api"
      rotation    = "monthly"
      team        = "backend"
    }
  }
}
```

## Secret Injection Methods

### Method 1: Manual gcloud CLI

```bash
# Simple value
gcloud secrets versions add redis-password \
  --data-file=- \
  --project=PROJECT_ID < password.txt

# From environment variable
echo $REDIS_PASSWORD | gcloud secrets versions add redis-password \
  --data-file=- \
  --project=PROJECT_ID

# JSON secret
gcloud secrets versions add db-config \
  --data-file=db-config.json \
  --project=PROJECT_ID
```

### Method 2: GitHub Actions Automated

```yaml
name: Add Secrets
on:
  workflow_dispatch:
  
jobs:
  add-secrets:
    runs-on: ubuntu-latest
    steps:
      - uses: google-github-actions/auth@v1
        with:
          credentials_json: ${{ secrets.GCP_SA_KEY }}
      
      - name: Add Redis Password
        run: |
          echo "${{ secrets.REDIS_PASSWORD }}" | \
          gcloud secrets versions add redis-password \
            --data-file=- \
            --project=${{ secrets.GCP_PROJECT_ID }}
      
      - name: Add Database Password
        run: |
          echo "${{ secrets.DATABASE_PASSWORD }}" | \
          gcloud secrets versions add database-password \
            --data-file=- \
            --project=${{ secrets.GCP_PROJECT_ID }}
```

### Method 3: Terraform External Data (Not Recommended)

For reference only - use gcloud/GitHub Actions instead:
```hcl
# Read secret value from external source
data "external" "secret_value" {
  program = ["bash", "-c", "echo '{\"value\": \"${var.secret_value}\"}'"]
}

# Add version (use google_secret_manager_secret_version resource)
resource "google_secret_manager_secret_version" "api_key" {
  secret      = google_secret_manager_secret.secrets["api_key"].id
  secret_data = data.external.secret_value.result.value
}
```

## Troubleshooting

### Secret Not Accessible from Cloud Run

**Problem:** Cloud Run cannot access the secret
```
Error: Permission denied
```

**Solutions:**
1. Verify service account has secretAccessor role:
```bash
gcloud projects get-iam-policy PROJECT_ID \
  --flatten="bindings[].members" \
  --filter="bindings.members:serviceAccount:cloud-run-sa@PROJECT_ID.iam.gserviceaccount.com"
```

2. Check secret exists:
```bash
gcloud secrets describe redis-password --project=PROJECT_ID
```

3. Verify secret has at least one version:
```bash
gcloud secrets versions list redis-password --project=PROJECT_ID
```

### Cannot Create Secret with Name

**Problem:** Secret name validation fails
```
Error: Invalid secret name format
```

**Solutions:**
- Use only lowercase letters, numbers, hyphens
- Don't start or end with hyphen
- Maximum 255 characters
- Example: `redis-password`, `db-password-prod`, `api-key-external`

### Rotation Not Working

**Problem:** Secret rotation scheduled but not happening
```
Rotation status: NOT_RUNNING
```

**Solutions:**
1. Set `next_rotation_time` in the future:
```hcl
rotation_enabled   = true
rotation_period    = "2592000s"  # 30 days
next_rotation_time = "2025-02-01T00:00:00Z"
```

2. Verify `rotation_period` format (seconds):
```hcl
# Valid formats:
"86400s"      # 1 day
"604800s"     # 7 days
"2592000s"    # 30 days
```

## Integration Examples

### With Redis (Memorystore)

```hcl
# Create secret for Redis password
module "secrets" {
  source = "./modules/secret-manager"

  secrets = {
    redis_password = {
      name = "redis-password"
      service_account_roles = [
        "serviceAccount:${module.iam.cloud_run_service_account_email}"
      ]
    }
  }
}

# Inject password
gcloud secrets versions add redis-password \
  --data-file=- \
  --project=PROJECT_ID < redis-password.txt

# Reference in Cloud Run
module "cloud_run" {
  secret_environment_variables = {
    REDIS_PASSWORD = {
      secret  = module.secrets.secret_names["redis_password"]
      version = "latest"
    }
  }
}
```

### With Cloud SQL

```hcl
module "secrets" {
  source = "./modules/secret-manager"

  secrets = {
    cloudsql_password = {
      name = "cloudsql-password"
      service_account_roles = [
        "serviceAccount:${module.iam.cloud_run_service_account_email}"
      ]
    }
  }
}
```

### With API Keys

```hcl
module "secrets" {
  source = "./modules/secret-manager"

  secrets = {
    external_api_key = {
      name = "external-api-key"
      service_account_roles = [
        "serviceAccount:${module.iam.cloud_run_service_account_email}"
      ]
      rotation_enabled = true
      rotation_period  = "2592000s"  # Rotate monthly
    }
  }
}
```

## Dependencies

- **APIs module** - Must enable Secret Manager API
- **IAM module** - Service accounts for IAM access
- **Cloud Run module** (optional) - For environment variable integration

## Related Modules

- [iam](../iam/) - Service account creation for secret access
- [cloud-run](../cloud-run/) - Reference secrets in applications
- [memorystore](../memorystore/) - Store Redis password
