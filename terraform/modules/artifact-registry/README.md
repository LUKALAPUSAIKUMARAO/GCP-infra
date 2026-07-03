# Artifact Registry Module

Manages Docker container repositories in Google Artifact Registry for storing and serving application images.

## Purpose

This module provides a production-ready Docker repository with:

- Docker format repository creation
- Variable-driven configuration (no hardcoding)
- IAM access management ready
- Lifecycle configuration options
- Immutable tag support
- Public access control
- Comprehensive outputs for CI/CD integration

## Features

✅ **Docker Repository** - DOCKER format for container images  
✅ **Variable Driven** - All configuration via variables  
✅ **IAM Ready** - Service account role mappings  
✅ **Lifecycle Configuration** - prevent_destroy, ignore_changes options  
✅ **Immutable Tags** - Optional protection for image versions  
✅ **Public/Private** - Control read access  
✅ **Labels & Tags** - Resource organization  

## Usage

### Basic Setup

```hcl
module "artifact_registry" {
  source = "./modules/artifact-registry"

  project_id       = var.project_id
  location         = "us-central1"
  repository_name  = "myapp-artifacts"
  description      = "Docker images for MyApp"
  immutable_tags   = true
  enable_public_read = false

  labels = {
    environment = "production"
    team        = "platform"
  }
}

output "docker_registry_url" {
  value = module.artifact_registry.docker_registry_url
}
```

### With Service Account Access

```hcl
module "artifact_registry" {
  source = "./modules/artifact-registry"

  project_id       = var.project_id
  repository_name  = "myapp-artifacts"

  service_account_roles = {
    "cloud-run-sa@my-project.iam.gserviceaccount.com" = "roles/artifactregistry.reader"
    "github-actions-sa@my-project.iam.gserviceaccount.com" = "roles/artifactregistry.writer"
  }

  # Prevent accidental deletion
  prevent_destroy = true
}
```

### With Immutable Tags

```hcl
module "artifact_registry" {
  source = "./modules/artifact-registry"

  project_id      = var.project_id
  repository_name = "production-images"
  immutable_tags  = true  # Enforce image version immutability

  # Ignore label changes
  ignore_changes = ["labels"]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `project_id` | GCP Project ID | `string` | - | Yes |
| `location` | GCP region for repository | `string` | `us-central1` | No |
| `repository_name` | Name of the Docker repository | `string` | - | Yes |
| `description` | Repository description | `string` | `Docker container repository managed by Terraform` | No |
| `immutable_tags` | Enable immutable tags for images | `bool` | `false` | No |
| `enable_public_read` | Allow public read access (allUsers) | `bool` | `false` | No |
| `labels` | Labels to apply to repository | `map(string)` | `{}` | No |
| `prevent_destroy` | Prevent repository destruction | `bool` | `false` | No |
| `ignore_changes` | Attributes to ignore in lifecycle | `list(string)` | `[]` | No |
| `service_account_roles` | Service account email → IAM role mappings | `map(string)` | `{}` | No |

## Outputs

### Repository Identity

| Name | Description |
|------|-------------|
| `repository_id` | The repository ID |
| `repository_name` | The repository name |
| `repository_full_resource_name` | Full resource name (GCP path) |

### Docker Registry URLs

| Name | Description | Example |
|------|-------------|---------|
| `docker_registry_url` | Full Docker registry URL | `us-central1-docker.pkg.dev/my-project/myapp-artifacts` |
| `docker_registry_hostname` | Docker registry hostname | `us-central1-docker.pkg.dev` |
| `example_image_url` | Example image path | `us-central1-docker.pkg.dev/my-project/myapp-artifacts/myapp:latest` |

### Repository Details

| Name | Description |
|------|-------------|
| `location` | Repository location |
| `project_id` | GCP Project ID |
| `format` | Repository format (always DOCKER) |
| `description` | Repository description |
| `labels` | Applied labels |

### Metadata

| Name | Description |
|------|-------------|
| `create_time` | Creation timestamp |
| `update_time` | Last update timestamp |
| `immutable_tags_enabled` | Immutable tags status |
| `public_read_enabled` | Public read access status |

### Helper Commands

| Name | Description |
|------|-------------|
| `docker_auth_command` | Command to configure Docker auth |

## Examples

### Docker Push/Pull

```bash
# Configure authentication (one-time)
gcloud auth configure-docker us-central1-docker.pkg.dev

# Build and tag image
docker build -t us-central1-docker.pkg.dev/my-project/myapp-artifacts/backend:1.0.0 .

# Push to Artifact Registry
docker push us-central1-docker.pkg.dev/my-project/myapp-artifacts/backend:1.0.0

# Pull image
docker pull us-central1-docker.pkg.dev/my-project/myapp-artifacts/backend:1.0.0
```

### GitHub Actions Integration

```yaml
- name: Configure Docker
  run: gcloud auth configure-docker ${{ env.DOCKER_REGISTRY_HOSTNAME }}

- name: Build and Push
  run: |
    docker build -t ${{ env.DOCKER_REGISTRY_URL }}/backend:${{ github.sha }} .
    docker push ${{ env.DOCKER_REGISTRY_URL }}/backend:${{ github.sha }}

env:
  DOCKER_REGISTRY_URL: ${{ module.artifact_registry.docker_registry_url }}
  DOCKER_REGISTRY_HOSTNAME: ${{ module.artifact_registry.docker_registry_hostname }}
```

### Terraform Output in CI/CD

```bash
export DOCKER_REGISTRY_URL=$(terraform output -raw docker_registry_url)
export DOCKER_AUTH_CMD=$(terraform output -raw docker_auth_command)

eval $DOCKER_AUTH_CMD
docker push $DOCKER_REGISTRY_URL/myapp:latest
```

## IAM Roles

### Artifact Registry IAM Roles

| Role | Description |
|------|-------------|
| `roles/artifactregistry.reader` | Read images (pull only) |
| `roles/artifactregistry.writer` | Read and write images (push/pull) |
| `roles/artifactregistry.admin` | Full repository management |

### Example Service Account Setup

```hcl
# Cloud Run service account - read only
service_account_roles = {
  "cloud-run-sa@my-project.iam.gserviceaccount.com" = "roles/artifactregistry.reader"
}

# CI/CD service account - write access
service_account_roles = {
  "github-actions-sa@my-project.iam.gserviceaccount.com" = "roles/artifactregistry.writer"
}
```

## Lifecycle Configuration

### Prevent Destruction

```hcl
# Prevent accidental deletion
prevent_destroy = true

# Apply: Will fail if you try terraform destroy
# Must manually set to false or remove rule
```

### Ignore Changes

```hcl
# Ignore label changes (useful if labels are managed externally)
ignore_changes = ["labels"]

# Ignore multiple attributes
ignore_changes = ["labels", "description"]
```

## Region Selection

Choose based on deployment:

| Region | Use Case |
|--------|----------|
| `us-central1` | US-based applications |
| `us-west1` | US West Coast |
| `europe-west1` | European applications |
| `asia-east1` | Asia Pacific |

For multi-region deployments, create multiple module instances with different locations.

## Image Tagging Best Practices

### Semantic Versioning
```
v1.0.0 - Stable release
v1.0.1 - Patch
v1.1.0 - Minor version
v2.0.0 - Major version
```

### Rolling Tags
```
latest - Most recent build
staging - Pre-production
production - Production images
```

### Commit-Based
```
git-abc1234 - Specific commit
pr-42 - Pull request
```

## Security Best Practices

1. **Public Access** - Keep `enable_public_read = false` unless necessary
2. **Immutable Tags** - Use `immutable_tags = true` in production
3. **IAM Least Privilege** - Grant minimal required roles
4. **Vulnerability Scanning** - Enable in Cloud Console
5. **Image Retention** - Set up retention policies for old images
6. **Access Audit** - Monitor access via Cloud Audit Logs

## Troubleshooting

### Docker Authentication Error
```bash
gcloud auth login
gcloud auth configure-docker us-central1-docker.pkg.dev
```

### Permission Denied
```bash
# Check IAM roles
gcloud projects get-iam-policy my-project \
  --flatten="bindings[].members" \
  --filter="bindings.role:artifactregistry.*"
```

### Repository Not Found
```bash
# List repositories
gcloud artifacts repositories list --location=us-central1

# Verify repository exists
gcloud artifacts repositories describe myapp-artifacts \
  --location=us-central1
```

### Push Fails
```bash
# Ensure API is enabled
gcloud services enable artifactregistry.googleapis.com

# Re-authenticate
gcloud auth configure-docker us-central1-docker.pkg.dev --quiet
```

## Environment-Specific Patterns

### Development
```hcl
module "artifact_registry_dev" {
  repository_name = "myapp-artifacts-dev"
  location        = "us-central1"
  prevent_destroy = false
}
```

### Production
```hcl
module "artifact_registry_prod" {
  repository_name = "myapp-artifacts-prod"
  location        = "us-central1"
  immutable_tags  = true
  prevent_destroy = true
}
```

## Related Resources

- [Artifact Registry Documentation](https://cloud.google.com/artifact-registry/docs)
- [Docker Authentication](https://cloud.google.com/artifact-registry/docs/docker/authentication)
- [Vulnerability Scanning](https://cloud.google.com/artifact-registry/docs/container-analysis/scanning)

## Future Enhancements

- KMS encryption at rest
- Image retention policies
- Container vulnerability scanning
- Cross-region replication
- Container analysis integration
