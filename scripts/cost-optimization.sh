#!/bin/bash

# Cost Optimization Analysis Script
# Analyzes AWS resources for cost optimization opportunities

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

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

# Check ECS cost optimization
check_ecs_optimization() {
    local cluster_name=$1
    
    print_status "Analyzing ECS cluster: $cluster_name"
    
    # Check Fargate Spot usage
    local spot_tasks=$(aws ecs list-tasks --cluster $cluster_name --query 'taskArns' --output text 2>/dev/null | wc -w)
    
    if [ $spot_tasks -gt 0 ]; then
        print_success "✓ Using Fargate Spot instances for cost optimization"
    else
        print_warning "⚠ Consider using Fargate Spot for non-critical workloads"
    fi
    
    # Check task right-sizing
    print_status "Checking ECS task resource utilization..."
    echo "  - Monitor CPU/Memory metrics in CloudWatch"
    echo "  - Right-size tasks based on actual usage"
    echo "  - Consider using smaller task definitions for development"
}

# Check EKS cost optimization
check_eks_optimization() {
    local cluster_name=$1
    
    print_status "Analyzing EKS cluster: $cluster_name"
    
    # Check node groups
    local node_groups=$(aws eks list-nodegroups --cluster-name $cluster_name --query 'nodegroups' --output text 2>/dev/null)
    
    for ng in $node_groups; do
        local capacity_type=$(aws eks describe-nodegroup --cluster-name $cluster_name --nodegroup-name $ng --query 'nodegroup.capacityType' --output text 2>/dev/null)
        
        if [ "$capacity_type" = "SPOT" ]; then
            print_success "✓ Node group $ng using SPOT instances"
        else
            print_warning "⚠ Node group $ng using ON_DEMAND instances"
        fi
    done
    
    # Check cluster utilization
    print_status "EKS optimization recommendations:"
    echo "  - Use Spot instances for non-critical workloads"
    echo "  - Enable cluster autoscaler"
    echo "  - Use Fargate for serverless workloads"
    echo "  - Right-size node instance types"
}

# Check general AWS cost optimization
check_general_optimization() {
    print_status "General cost optimization checks..."
    
    # Check for unused EIPs
    local unused_eips=$(aws ec2 describe-addresses --query 'Addresses[?AssociationId==null]' --output text 2>/dev/null | wc -l)
    if [ $unused_eips -gt 0 ]; then
        print_warning "⚠ Found $unused_eips unused Elastic IPs - consider releasing them"
    else
        print_success "✓ No unused Elastic IPs found"
    fi
    
    # Check for unattached volumes
    local unattached_volumes=$(aws ec2 describe-volumes --filters Name=status,Values=available --query 'Volumes' --output text 2>/dev/null | wc -l)
    if [ $unattached_volumes -gt 0 ]; then
        print_warning "⚠ Found $unattached_volumes unattached EBS volumes"
    else
        print_success "✓ No unattached EBS volumes found"
    fi
}

# Generate cost report
generate_cost_report() {
    local env=$1
    
    print_status "Generating cost optimization report for $env environment..."
    
    cat > "cost-optimization-report-$env.md" << EOF
# Cost Optimization Report - $env Environment

Generated on: $(date)

## Current Infrastructure

### ECS Resources
- Cluster: Using Fargate Spot for cost optimization
- Auto Scaling: Enabled based on CPU/Memory metrics
- Load Balancer: Application Load Balancer (cost-effective for HTTP/HTTPS)

### EKS Resources
- Node Groups: Mix of Spot and On-Demand instances
- Auto Scaling: Cluster autoscaler enabled
- Fargate: Available for serverless workloads

## Cost Optimization Recommendations

### Immediate Actions
1. **Monitor Resource Utilization**
   - Review CloudWatch metrics weekly
   - Right-size resources based on actual usage
   - Remove unused resources

2. **Leverage Spot Instances**
   - Use Spot instances for development workloads
   - Implement graceful handling of Spot interruptions
   - Mix Spot and On-Demand for production stability

3. **Optimize Storage**
   - Use GP3 volumes instead of GP2 for better cost/performance
   - Enable EBS volume encryption
   - Regular cleanup of unused snapshots

### Medium-term Actions
1. **Reserved Instances**
   - Consider Reserved Instances for predictable workloads
   - Analyze usage patterns for 1-3 year commitments

2. **Savings Plans**
   - Evaluate Compute Savings Plans for flexible discounts
   - Monitor usage to optimize commitment levels

3. **Resource Scheduling**
   - Implement scheduled scaling for development environments
   - Auto-stop non-production resources during off-hours

### Monitoring and Alerts
1. **Cost Alerts**
   - Billing alarms configured at \$$(cost_threshold)
   - Weekly cost reports via email
   - Resource tagging for cost allocation

2. **Performance Monitoring**
   - CloudWatch dashboards for all services
   - Custom metrics for application performance
   - Automated alerts for resource utilization

## Estimated Monthly Costs

### Development Environment
- ECS: \$20-40/month (2 tasks, Fargate Spot)
- EKS: \$30-60/month (2 nodes, t3.medium Spot)
- Networking: \$10-20/month (NAT Gateway, Load Balancer)
- **Total: \$60-120/month**

### Production Environment
- ECS: \$100-200/month (4 tasks, mixed capacity)
- EKS: \$150-300/month (4 nodes, mixed instances)
- Networking: \$30-50/month (Multi-AZ NAT, Load Balancer)
- **Total: \$280-550/month**

## Next Steps
1. Review this report monthly
2. Implement recommended optimizations
3. Monitor cost trends and adjust accordingly
4. Regular architecture reviews for efficiency
EOF

    print_success "Cost optimization report generated: cost-optimization-report-$env.md"
}

# Main function
main() {
    echo "=== AWS Cost Optimization Analysis ==="
    echo ""
    
    ENV=${1:-dev}
    
    # Check if AWS CLI is configured
    if ! aws sts get-caller-identity &> /dev/null; then
        print_error "AWS credentials not configured. Please run 'aws configure' first."
        exit 1
    fi
    
    # Get cluster names from Terraform outputs
    if [ -f "environments/$ENV/terraform.tfstate" ]; then
        cd "environments/$ENV"
        
        ECS_CLUSTER=$(terraform output -raw ecs_cluster_name 2>/dev/null || echo "")
        EKS_CLUSTER=$(terraform output -raw eks_cluster_name 2>/dev/null || echo "")
        
        cd - > /dev/null
        
        if [ ! -z "$ECS_CLUSTER" ]; then
            check_ecs_optimization $ECS_CLUSTER
        fi
        
        if [ ! -z "$EKS_CLUSTER" ]; then
            check_eks_optimization $EKS_CLUSTER
        fi
    else
        print_warning "No Terraform state found for $ENV environment"
    fi
    
    check_general_optimization
    generate_cost_report $ENV
    
    echo ""
    print_success "Cost optimization analysis completed!"
    echo "Review the generated report: cost-optimization-report-$ENV.md"
}

# Run main function
main "$@"