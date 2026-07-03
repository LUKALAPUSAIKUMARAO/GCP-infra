# APIs Module

Enables required Google Cloud Platform APIs for the infrastructure using Terraform.

## Purpose

This module must be applied **first** to enable all necessary GCP APIs before deploying other resources. It uses `for_each` for scalable, variable-driven API management.

### Enabled APIs

- `run.googleapis.com` - Cloud Run
- `artifactregistry.googleapis.com` - Artifact Registry
- `secretmanager.googleapis.com` - Secret Manager
- `compute.googleapis.com` - Compute Engine (VPC, Firewall, Networks)
- `redis.googleapis.com` - Memorystore Redis
- `logging.googleapis.com` - Cloud Logging
- `monitoring.googleapis.com` - Cloud Monitoring
- `iam.googleapis.com` - Identity and Access Management
- `serviceusage.googleapis.com` - Service Usage
- `vpcaccess.googleapis.com` - Serverless VPC Access

## Usage

```hcl
module "apis" {
  source = "./modules/apis"

  project_id = var.project_id
}

# Use in other modules
module "iam" {
  source = "./modules/iam"

  project_id = var.project_id

  depends_on = [module.apis]
}
```

## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `project_id` | GCP Project ID where APIs will be enabled | `string` | Yes |

## Outputs

| Name | Description |
|------|-------------|
| `enabled_services` | List of all enabled GCP API services |
| `api_service_ids` | Map of API names to their resource IDs |
| `project_id` | The project ID where APIs were enabled |

## Example Outputs Usage

```hcl
# Get all enabled services
locals {
  enabled_apis = module.apis.enabled_services
}

# Get specific API status
output "run_api_id" {
  value = module.apis.api_service_ids["run.googleapis.com"]
}
```

## Key Features

- ✅ **Variable-Driven** - API list is defined in locals, easily maintainable
- ✅ **for_each Loop** - Scalable resource creation without duplication
- ✅ **No Hardcoding** - All APIs defined in code, not implicit
- ✅ **Persistence** - `disable_on_destroy = false` keeps APIs active after destroy
- ✅ **Dependency Ready** - Designed to be used with `depends_on` in other modules

## Dependency Usage

This module establishes dependencies for:

```hcl
module "artifact_registry" {
  depends_on = [module.apis]
  # ...
}

module "iam" {
  depends_on = [module.apis]
  # ...
}

module "networking" {
  depends_on = [module.apis]
  # ...
}
```

## Adding New APIs

To enable additional APIs, update the `required_apis` local in `main.tf`:

```hcl
locals {
  required_apis = [
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    # Add new API here
    "newfservice.googleapis.com",
  ]
}
```

Then run `terraform apply`.

## Troubleshooting

### API Enable Times Out
```bash
terraform apply -target=module.apis
```

### Verify APIs are Enabled
```bash
gcloud services list --enabled --project=<project-id>
```

### Check API Enablement Status
```bash
terraform state show 'module.apis.google_project_service.required_apis["run.googleapis.com"]'
```

### Disable on Destroy (if needed)

To disable APIs when running `terraform destroy`, change in `main.tf`:

```hcl
disable_on_destroy = true  # Default is false
```

## Best Practices

1. **Apply First** - Always run this module before others
2. **Version Control** - Keep the API list in git
3. **No Manual Changes** - Don't enable/disable APIs via Console
4. **Monitor Usage** - Check Cloud Console for API quota usage
5. **Plan for Future** - Design to easily add Cloud SQL, Pub/Sub, etc. later

## IAM Requirements

The service account applying this module needs:
- `serviceusage.services.enable` - Enable services
- `serviceusage.services.get` - Check service status

## Related Modules

All other modules depend on this module being applied first:
- [Artifact Registry Module](../artifact-registry/README.md)
- [IAM Module](../iam/README.md)
- [Networking Module](../networking/README.md)
- [VPC Connector Module](../vpc-connector/README.md)
- [Memorystore Module](../memorystore/README.md)
- [Secret Manager Module](../secret-manager/README.md)
- [Cloud Run Module](../cloud-run/README.md)
- [Monitoring Module](../monitoring/README.md)
