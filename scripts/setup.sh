#!/bin/bash

# AWS ECS & EKS Infrastructure Setup Script
# This script helps you set up the infrastructure quickly

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if AWS CLI is installed
    if ! command -v aws &> /dev/null; then
        print_error "AWS CLI is not installed. Please install it first."
        exit 1
    fi
    
    # Check if Terraform is installed
    if ! command -v terraform &> /dev/null; then
        print_error "Terraform is not installed. Please install it first."
        exit 1
    fi
    
    # Check if kubectl is installed
    if ! command -v kubectl &> /dev/null; then
        print_warning "kubectl is not installed. You'll need it to manage the EKS cluster."
    fi
    
    print_success "Prerequisites check completed"
}

# Configure AWS credentials
configure_aws() {
    print_status "Checking AWS credentials..."
    
    if ! aws sts get-caller-identity &> /dev/null; then
        print_error "AWS credentials not configured. Please run 'aws configure' first."
        exit 1
    fi
    
    print_success "AWS credentials are configured"
}

# Setup environment
setup_environment() {
    local env=$1
    
    print_status "Setting up $env environment..."
    
    # Create terraform.tfvars from example if it doesn't exist
    if [ ! -f "environments/$env/terraform.tfvars" ]; then
        if [ -f "environments/$env/terraform.tfvars.example" ]; then
            cp "environments/$env/terraform.tfvars.example" "environments/$env/terraform.tfvars"
            print_warning "Created terraform.tfvars from example. Please review and update the values."
        else
            print_error "terraform.tfvars.example not found in environments/$env/"
            exit 1
        fi
    fi
    
    # Initialize Terraform
    cd "environments/$env"
    
    print_status "Initializing Terraform..."
    terraform init
    
    print_status "Validating Terraform configuration..."
    terraform validate
    
    print_status "Planning Terraform deployment..."
    terraform plan
    
    cd - > /dev/null
    
    print_success "$env environment setup completed"
}

# Deploy infrastructure
deploy_infrastructure() {
    local env=$1
    
    print_status "Deploying $env infrastructure..."
    
    cd "environments/$env"
    
    # Apply Terraform configuration
    terraform apply -auto-approve
    
    # Get outputs
    print_status "Getting deployment outputs..."
    
    ECS_URL=$(terraform output -raw ecs_load_balancer_url 2>/dev/null || echo "N/A")
    EKS_CLUSTER=$(terraform output -raw eks_cluster_name 2>/dev/null || echo "N/A")
    KUBECTL_CMD=$(terraform output -raw kubectl_config_command 2>/dev/null || echo "N/A")
    
    cd - > /dev/null
    
    print_success "Infrastructure deployed successfully!"
    echo ""
    echo "=== Deployment Summary ==="
    echo "Environment: $env"
    echo "ECS Application URL: $ECS_URL"
    echo "EKS Cluster Name: $EKS_CLUSTER"
    echo ""
    echo "=== Next Steps ==="
    echo "1. Configure kubectl: $KUBECTL_CMD"
    echo "2. Check CloudWatch dashboards for monitoring"
    echo "3. Review cost optimization in AWS Console"
}

# Main function
main() {
    echo "=== AWS ECS & EKS Infrastructure Setup ==="
    echo ""
    
    # Parse command line arguments
    ENV=${1:-dev}
    ACTION=${2:-setup}
    
    case $ACTION in
        "setup")
            check_prerequisites
            configure_aws
            setup_environment $ENV
            ;;
        "deploy")
            check_prerequisites
            configure_aws
            deploy_infrastructure $ENV
            ;;
        "plan")
            check_prerequisites
            configure_aws
            cd "environments/$ENV"
            terraform plan
            cd - > /dev/null
            ;;
        *)
            echo "Usage: $0 [environment] [action]"
            echo ""
            echo "Environments: dev, prod"
            echo "Actions: setup, deploy, plan"
            echo ""
            echo "Examples:"
            echo "  $0 dev setup    # Setup dev environment"
            echo "  $0 dev deploy   # Deploy dev infrastructure"
            echo "  $0 prod plan    # Plan prod deployment"
            exit 1
            ;;
    esac
}

# Run main function
main "$@"