# IAM Module

Manages Google Cloud Platform service accounts and IAM role assignments for infrastructure management, CI/CD, and Cloud Run runtime.

## Purpose

This module provides:

- **Terraform Service Account** - Infrastructure-as-Code management
- **GitHub Actions Service Account** - CI/CD pipeline automation
- **Cloud Run Service Account** - Container runtime identity

Each service account has minimum required IAM roles following the principle of least privilege.

## Features

✅ **Three Service Accounts** - Terraform, GitHub Actions, Cloud Run  
✅ **Minimum Required Roles** - Least privilege by default  
✅ **Variable Driven** - All roles configurable  
✅ **Production Ready** - Role separation for security  
✅ **Outputs for Integration** - Ready for other modules  

## Architecture

```
IAM Module
├── Terraform Service Account
│   └── Infrastructure management roles
├── GitHub Actions Service Account
│   └── CI/CD deployment roles
└── Cloud Run Service Account
    └── Runtime access roles
```

## Usage

### Basic Setup

```hcl
module "iam" {
  source = "./modules/iam"

  project_id                           = var.project_id
  terraform_service_account_name       = "terraform-sa"
  github_actions_service_account_name  = "github-actions-sa"
  cloud_run_service_account_name       = "cloud-run-sa"
}

output "terraform_sa_email" {
  value = module.iam.terraform_service_account_email
}

output "github_actions_sa_email" {
  value = module.iam.github_actions_service_account_email
}

output "cloud_run_sa_email" {
  value = module.iam.cloud_run_service_account_email
}
```

### Custom Roles

```hcl
module "iam" {
  source = "./modules/iam"

  project_id                           = var.project_id
  terraform_service_account_name       = "terraform-sa"
  github_actions_service_account_name  = "github-actions-sa"
  cloud_run_service_account_name       = "cloud-run-sa"

  # Override default roles
  terraform_service_account_roles = [
    "roles/iam.serviceAccountUser",
    "roles/compute.networkAdmin",
    "roles/run.admin",
    "roles/artifactregistry.admin",
    # Custom roles as needed
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `project_id` | GCP Project ID | `string` | - | Yes |
| `terraform_service_account_name` | Terraform SA name | `string` | - | Yes |
| `github_actions_service_account_name` | GitHub Actions SA name | `string` | - | Yes |
| `cloud_run_service_account_name` | Cloud Run SA name | `string` | - | Yes |
| `terraform_service_account_roles` | IAM roles for Terraform | `list(string)` | [see below] | No |
| `github_actions_service_account_roles` | IAM roles for GitHub Actions | `list(string)` | [see below] | No |
| `cloud_run_service_account_roles` | IAM roles for Cloud Run | `list(string)` | [see below] | No |

## Outputs

### Terraform Service Account

| Name | Description |
|------|-------------|
| `terraform_service_account_email` | Email address |
| `terraform_service_account_name` | Account ID |
| `terraform_service_account_id` | Unique ID |

### GitHub Actions Service Account

| Name | Description |
|------|-------------|
| `github_actions_service_account_email` | Email address |
| `github_actions_service_account_name` | Account ID |
| `github_actions_service_account_id` | Unique ID |

### Cloud Run Service Account

| Name | Description |
|------|-------------|
| `cloud_run_service_account_email` | Email address |
| `cloud_run_service_account_name` | Account ID |
| `cloud_run_service_account_id` | Unique ID |

## Default IAM Roles

### Terraform Service Account (12 roles)

Minimum required for infrastructure management:

```
roles/iam.serviceAccountUser          # Use other service accounts
roles/iam.serviceAccountAdmin         # Create and manage service accounts
roles/compute.networkAdmin            # Manage VPC networks and firewall
roles/run.admin                       # Manage Cloud Run services
roles/artifactregistry.admin          # Manage Artifact Registry
roles/redis.admin                     # Manage Memorystore Redis
roles/secretmanager.admin             # Manage Secret Manager secrets
roles/vpcaccess.admin                 # Manage Serverless VPC Connector
roles/monitoring.admin                # Manage Cloud Monitoring
roles/logging.admin                   # Manage Cloud Logging
roles/serviceusage.serviceUsageAdmin  # Enable/disable APIs
roles/resourcemanager.projectIamAdmin # Manage project IAM
```

### GitHub Actions Service Account (2 roles)

Minimum required for CI/CD deployment:

```
roles/artifactregistry.writer  # Push Docker images to Artifact Registry
roles/run.developer            # Deploy to Cloud Run services
```

### Cloud Run Service Account (2 roles)

Minimum required for runtime operations:

```
roles/logging.logWriter        # Write application logs
roles/monitoring.metricWriter  # Write custom metrics
```

## Examples

### Using Terraform Service Account

```bash
# Create service account key
gcloud iam service-accounts keys create terraform-key.json \
  --iam-account=terraform-sa@my-project.iam.gserviceaccount.com

# Export for authentication
export GOOGLE_APPLICATION_CREDENTIALS=terraform-key.json

# Run terraform
terraform plan
terraform apply
```

### Using GitHub Actions Service Account

```yaml
# GitHub Actions workflow
- name: Authenticate with GCP
  uses: google-github-actions/auth@v1
  with:
    credentials_json: ${{ secrets.GCP_CREDENTIALS }}

- name: Deploy to Cloud Run
  run: |
    gcloud run deploy backend \
      --image ${{ env.DOCKER_IMAGE }} \
      --service-account github-actions-sa@${{ env.GCP_PROJECT }}.iam.gserviceaccount.com
```

### Using Cloud Run Service Account

```hcl
# Cloud Run service configuration
resource "google_cloud_run_service" "backend" {
  name   = "backend"
  
  template {
    spec {
      service_account_name = module.iam.cloud_run_service_account_email
    }
  }
}
```

## Principle of Least Privilege

This module implements least privilege by default:

- **Terraform SA** - Only infrastructure management roles
- **GitHub Actions SA** - Only deployment roles (no read-all access)
- **Cloud Run SA** - Only logging/monitoring roles (applications pull secrets separately)

### Additional Resource Access

For resources like Artifact Registry or Secret Manager:
1. Grant access through resource-specific IAM bindings
2. Create custom roles for specific workloads
3. Use resource-level permissions instead of project-wide roles

Example: Cloud Run accessing Artifact Registry

```hcl
resource "google_artifact_registry_repository_iam_member" "cloud_run_access" {
  project    = var.project_id
  location   = var.artifact_registry_location
  repository = var.artifact_registry_name
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${module.iam.cloud_run_service_account_email}"
}
```

## Security Best Practices

1. **Separate Service Accounts** - Different accounts for different purposes
2. **Minimum Roles** - Grant only necessary permissions
3. **Key Rotation** - Regularly rotate service account keys
4. **Audit Logging** - Monitor service account usage
5. **No Human Users** - Service accounts for automation only
6. **Resource-Level Access** - Use resource IAM for fine-grained control

## Service Account Keys

### Creating Keys

```bash
# Create JSON key (use with caution)
gcloud iam service-accounts keys create key.json \
  --iam-account=terraform-sa@my-project.iam.gserviceaccount.com

# Create P12 key (deprecated, avoid)
gcloud iam service-accounts keys create key.p12 \
  --iam-account=terraform-sa@my-project.iam.gserviceaccount.com \
  --key-file-type=p12
```

### Rotating Keys

```bash
# List keys
gcloud iam service-accounts keys list \
  --iam-account=terraform-sa@my-project.iam.gserviceaccount.com

# Delete old key
gcloud iam service-accounts keys delete KEY_ID \
  --iam-account=terraform-sa@my-project.iam.gserviceaccount.com
```

## Role Descriptions

### Core Management Roles

| Role | Purpose |
|------|---------|
| `roles/iam.serviceAccountUser` | Impersonate service accounts for delegation |
| `roles/iam.serviceAccountAdmin` | Manage service accounts and keys |
| `roles/compute.networkAdmin` | Create and manage VPC networks |
| `roles/run.admin` | Full Cloud Run service management |
| `roles/run.developer` | Deploy and manage Cloud Run services |

### Service-Specific Roles

| Role | Purpose |
|------|---------|
| `roles/artifactregistry.admin` | Manage repositories and permissions |
| `roles/artifactregistry.writer` | Push/pull images |
| `roles/artifactregistry.reader` | Pull images only |
| `roles/redis.admin` | Manage Redis instances |
| `roles/secretmanager.admin` | Manage secrets |
| `roles/vpcaccess.admin` | Manage Serverless VPC Connector |

### Observability Roles

| Role | Purpose |
|------|---------|
| `roles/logging.admin` | Manage Cloud Logging |
| `roles/logging.logWriter` | Write logs |
| `roles/monitoring.admin` | Manage Cloud Monitoring |
| `roles/monitoring.metricWriter` | Write metrics |

## Troubleshooting

### Permission Denied Errors

```bash
# Check current service account
gcloud auth list

# Check service account roles
gcloud projects get-iam-policy my-project \
  --flatten="bindings[].members" \
  --filter="bindings.members:terraform-sa@*"
```

### Service Account Not Found

```bash
# List all service accounts
gcloud iam service-accounts list

# Describe specific service account
gcloud iam service-accounts describe terraform-sa@my-project.iam.gserviceaccount.com
```

### Key Errors

```bash
# List service account keys
gcloud iam service-accounts keys list \
  --iam-account=terraform-sa@my-project.iam.gserviceaccount.com
```

## Related Modules

- **apis** - Enables required GCP APIs
- **artifact-registry** - Docker repository (Cloud Run reads from this)
- **cloud-run** - Uses Cloud Run service account
- **secret-manager** - Cloud Run accesses secrets
- **monitoring** - Logs and metrics from services

## Future Enhancements

- Workload Identity Federation for GitHub
- Custom roles for specific use cases
- Key rotation policies
- Audit logging integration
- Cross-project service account access
