# AWS ECS & EKS Terraform Infrastructure

This repository contains Terraform modules for deploying cost-optimized ECS and EKS clusters on AWS with comprehensive monitoring and CI/CD pipelines.

## Architecture Overview

- **ECS Module**: Fargate-based container service with cost optimization
- **EKS Module**: Managed Kubernetes cluster with spot instances
- **Monitoring**: CloudWatch dashboards for both services
- **CI/CD**: GitHub Actions for deployment and destruction

## Cost Optimization Features

- ECS uses Fargate Spot for cost savings
- EKS uses spot instances for worker nodes
- Auto-scaling based on CPU/memory utilization
- Scheduled scaling for predictable workloads

## Quick Start

1. Clone the repository
2. Configure AWS credentials
3. Update `terraform.tfvars` with your values
4. Deploy using GitHub Actions or locally

## Directory Structure

```
├── modules/
│   ├── ecs/          # ECS Fargate module
│   ├── eks/          # EKS cluster module
│   └── monitoring/   # CloudWatch dashboards
├── environments/
│   ├── dev/          # Development environment
│   └── prod/         # Production environment
├── .github/workflows/ # CI/CD pipelines
├── git-hooks/        # Git pre-receive hooks for branch protection
└── scripts/          # Helper scripts
```

## Deployment

### Using GitHub Actions (Recommended)

1. Set up AWS credentials in GitHub Secrets
2. Push to `main` branch to trigger deployment
3. Use workflow dispatch for manual deployments

### Local Deployment

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

## Monitoring

Access CloudWatch dashboards after deployment:
- ECS Dashboard: Monitor container metrics, CPU, memory
- EKS Dashboard: Monitor cluster health, node utilization
- Cost Dashboard: Track spending and optimization opportunities

## Security

- IAM roles follow least privilege principle
- VPC with private subnets for workloads
- Security groups with minimal required access
- Encryption at rest and in transit
- Git pre-receive hooks prevent direct pushes to main branch

## Cost Monitoring

- CloudWatch billing alarms
- Resource tagging for cost allocation
- Automated scaling policies
- Spot instance utilization reports

## Git Branch Protection

The repository includes Git pre-receive hooks that enforce a pull request workflow:

### Features
- Prevents direct pushes to main branch for non-admin users
- Allows admin users and CI/CD systems to bypass restrictions
- Provides clear error messages with workflow instructions
- Validates commit message formats

### Installation
```bash
# For self-hosted Git repositories
./git-hooks/install-hooks.sh server /path/to/repo.git

# For GitHub repositories (use branch protection rules)
./git-hooks/install-hooks.sh github

# Test the hook
./git-hooks/install-hooks.sh test
./git-hooks/test-hook.sh
```

### Configuration
Edit `git-hooks/pre-receive` to configure admin users:
```bash
ADMIN_USERS=("admin" "devops" "your-username")
BYPASS_USERS=("github-actions[bot]" "dependabot[bot]")
```

See `git-hooks/README.md` for detailed setup and configuration instructions.