# GCP Infrastructure Repository

A production-grade, enterprise-ready Terraform infrastructure-as-code repository for Google Cloud Platform (GCP).

## Overview

This repository provides a complete, modular, and scalable infrastructure setup for deploying containerized applications on GCP using:

- **Cloud Run** - Serverless container orchestration
- **Artifact Registry** - Container image storage
- **Memorystore (Redis)** - In-memory caching
- **Secret Manager** - Secrets management
- **Serverless VPC Connector** - Private connectivity between Cloud Run and Redis
- **VPC** - Custom networking
- **Cloud Monitoring & Logging** - Observability

## Repository Structure

```
gcp-infra/
├── terraform/
│   ├── versions.tf                 # Terraform and provider versions
│   ├── providers.tf                # Provider configuration
│   ├── variables.tf                # Root-level variables
│   ├── locals.tf                   # Local values
│   ├── outputs.tf                  # Root-level outputs
│   ├── modules/                    # Reusable Terraform modules
│   │   ├── apis/                   # Enable required GCP services
│   │   ├── artifact-registry/      # Docker repository
│   │   ├── iam/                    # Service accounts and roles
│   │   ├── networking/             # VPC and firewall
│   │   ├── vpc-connector/          # Serverless VPC Connector
│   │   ├── memorystore/            # Redis instance
│   │   ├── secret-manager/         # Secrets storage
│   │   ├── cloud-run/              # Cloud Run services
│   │   └── monitoring/             # Logging and alerting
│   └── environments/               # Environment-specific configurations
│       ├── dev/                    # Development environment
│       └── prod/                   # Production environment
├── .github/
│   └── workflows/                  # GitHub Actions CI/CD
│       ├── terraform-fmt.yml
│       ├── terraform-validate.yml
│       ├── terraform-plan.yml
│       ├── terraform-apply.yml
│       ├── docker-build-backend.yml
│       ├── docker-build-frontend.yml
│       └── deploy-services.yml
├── docs/                           # Documentation
│   ├── ARCHITECTURE.md
│   ├── DEPLOYMENT_GUIDE.md
│   ├── ENVIRONMENT_GUIDE.md
│   ├── NAMING_CONVENTIONS.md
│   └── MODULES.md
├── scripts/                        # Utility scripts
│   └── init-backend.sh
├── README.md                       # This file
└── .gitignore

```

## Key Features

✅ **Modular Design** - Each component is a reusable module  
✅ **No Hardcoded Values** - Everything is configurable  
✅ **Multi-Environment** - Dev and Prod setups  
✅ **Enterprise Standards** - Professional naming and structure  
✅ **Complete CI/CD** - GitHub Actions workflows  
✅ **Private Networking** - Cloud Run connects privately to Redis  
✅ **Security Best Practices** - Least privilege IAM, Secret Manager integration  
✅ **Comprehensive Documentation** - Architecture guides and deployment instructions  

## Quick Start

### Prerequisites

- Terraform >= 1.10
- Google Cloud Provider v6.x
- GCP Project with billing enabled
- Service account with appropriate permissions
- Backend GCS bucket created

### Setup

1. **Initialize Terraform Backend**

```bash
cd terraform/environments/dev
terraform init -backend-config="bucket=<your-backend-bucket>" \
               -backend-config="prefix=dev"
```

2. **Review Variables**

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

3. **Plan Infrastructure**

```bash
terraform plan
```

4. **Apply Configuration**

```bash
terraform apply
```

See [DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md) for detailed instructions.

## Module Dependencies

```
APIs (foundation)
 ├── Artifact Registry
 ├── IAM
 ├── Networking
 │   └── VPC Connector
 │       └── Memorystore
 ├── Secret Manager
 └── Cloud Run
     └── Monitoring
```

## Environments

### Development (`terraform/environments/dev`)
- Lower resource limits
- Faster resource cleanup
- Development-focused monitoring

### Production (`terraform/environments/prod`)
- High availability configuration
- Production-grade monitoring and alerting
- Reserved capacity and autoscaling

## Naming Conventions

All resources follow enterprise naming standards:

```
<resource_prefix>-<environment>-<component>-<suffix>
```

Examples:
- `myapp-dev-redis` - Development Redis instance
- `myapp-prod-backend-service` - Production backend Cloud Run service
- `myapp-dev-artifacts` - Development Artifact Registry repository

See [NAMING_CONVENTIONS.md](docs/NAMING_CONVENTIONS.md) for complete guidelines.

## Module Documentation

Each module includes comprehensive documentation:

- [APIs Module](terraform/modules/apis/README.md)
- [Artifact Registry Module](terraform/modules/artifact-registry/README.md)
- [IAM Module](terraform/modules/iam/README.md)
- [Networking Module](terraform/modules/networking/README.md)
- [VPC Connector Module](terraform/modules/vpc-connector/README.md)
- [Memorystore Module](terraform/modules/memorystore/README.md)
- [Secret Manager Module](terraform/modules/secret-manager/README.md)
- [Cloud Run Module](terraform/modules/cloud-run/README.md)
- [Monitoring Module](terraform/modules/monitoring/README.md)

## Architecture

See [ARCHITECTURE.md](docs/ARCHITECTURE.md) for detailed architecture diagrams and design decisions.

## CI/CD Pipeline

GitHub Actions workflows automate:

- **terraform-fmt.yml** - Code formatting checks
- **terraform-validate.yml** - Configuration validation
- **terraform-plan.yml** - Infrastructure plan generation
- **terraform-apply.yml** - Infrastructure deployment
- **docker-build-backend.yml** - Backend container build and push
- **docker-build-frontend.yml** - Frontend container build and push
- **deploy-services.yml** - Automated Cloud Run deployment

## Security

- All secrets stored in Secret Manager (no hardcoded values)
- Least privilege IAM roles
- Private networking via VPC and VPC Connector
- Private Google Access enabled
- Service account separation per workload

## Cost Optimization

- Serverless architecture (pay per use)
- Autoscaling configured appropriately
- Resource deletion in dev environment for testing
- Reserved capacity options in production

## Extending the Infrastructure

To add Cloud SQL in the future:

1. Create `terraform/modules/cloud-sql/` module
2. Add DNS records to networking module
3. Update VPC Connector with Cloud SQL endpoint
4. Add IAM roles for Cloud SQL access
5. Update monitoring for new database metrics

The modular design supports seamless extensibility.

## Troubleshooting

### Terraform State Issues
```bash
# Refresh state
terraform refresh

# Show current state
terraform state list
terraform state show <resource>
```

### Backend Configuration
```bash
# Validate backend configuration
terraform init -backend=false
terraform validate
```

### GCP Permission Issues
Ensure your service account has these base roles:
- `roles/iam.serviceAccountAdmin`
- `roles/compute.admin`
- `roles/container.admin`
- `roles/secretmanager.admin`

## Contributing

1. Run `terraform fmt` before committing
2. Run `terraform validate` to check syntax
3. Ensure all variables have descriptions
4. Update module READMEs when making changes
5. Follow naming conventions

## Support & Documentation

- [ARCHITECTURE.md](docs/ARCHITECTURE.md) - System design and decisions
- [DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md) - Step-by-step deployment
- [ENVIRONMENT_GUIDE.md](docs/ENVIRONMENT_GUIDE.md) - Environment configuration
- [NAMING_CONVENTIONS.md](docs/NAMING_CONVENTIONS.md) - Resource naming standards
- [MODULES.md](docs/MODULES.md) - Detailed module reference

## License

[Specify your license here]

## Authors

Platform Engineering Team

---

**Last Updated**: 2025  
**Terraform Version**: >= 1.10  
**GCP Provider Version**: >= 6.0