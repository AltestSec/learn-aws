# Production Environment Configuration
terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Configure remote state for production
  # backend "s3" {
  #   bucket = "your-terraform-state-bucket-prod"
  #   key    = "prod/terraform.tfstate"
  #   region = "us-west-2"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "prod"
      Project     = var.project_name
      ManagedBy   = "terraform"
    }
  }
}

# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

# VPC with enhanced security for production
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-prod-vpc"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-prod-igw"
  }
}

# Public Subnets (3 AZs for production)
resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-prod-public-subnet-${count.index + 1}"
    Type = "public"
  }
}

# Private Subnets (3 AZs for production)
resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "${var.project_name}-prod-private-subnet-${count.index + 1}"
    Type = "private"
  }
}

# NAT Gateways (Multi-AZ for production)
resource "aws_eip" "nat" {
  count = length(aws_subnet.public)

  domain = "vpc"
  depends_on = [aws_internet_gateway.main]

  tags = {
    Name = "${var.project_name}-prod-nat-eip-${count.index + 1}"
  }
}

resource "aws_nat_gateway" "main" {
  count = length(aws_subnet.public)

  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  tags = {
    Name = "${var.project_name}-prod-nat-gateway-${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.main]
}

# Route Tables
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-prod-public-rt"
  }
}

resource "aws_route_table" "private" {
  count = length(aws_nat_gateway.main)

  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[count.index].id
  }

  tags = {
    Name = "${var.project_name}-prod-private-rt-${count.index + 1}"
  }
}

# Route Table Associations
resource "aws_route_table_association" "public" {
  count = length(aws_subnet.public)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  count = length(aws_subnet.private)

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

# ECS Module (Production configuration)
module "ecs" {
  source = "../../modules/ecs"

  cluster_name        = "${var.project_name}-prod-ecs"
  vpc_id              = aws_vpc.main.id
  private_subnet_ids  = aws_subnet.private[*].id
  public_subnet_ids   = aws_subnet.public[*].id
  container_image     = var.ecs_container_image
  container_port      = var.ecs_container_port
  desired_count       = var.ecs_desired_count
  min_capacity        = var.ecs_min_capacity
  max_capacity        = var.ecs_max_capacity
  task_cpu            = var.ecs_task_cpu
  task_memory         = var.ecs_task_memory

  tags = {
    Environment = "prod"
    Service     = "ecs"
  }
}

# EKS Module (Production configuration with on-demand nodes)
module "eks" {
  source = "../../modules/eks"

  cluster_name            = "${var.project_name}-prod-eks"
  kubernetes_version      = var.eks_kubernetes_version
  vpc_id                 = aws_vpc.main.id
  private_subnet_ids     = aws_subnet.private[*].id
  public_subnet_ids      = aws_subnet.public[*].id
  spot_instance_types    = var.eks_spot_instance_types
  on_demand_instance_types = var.eks_on_demand_instance_types
  desired_capacity       = var.eks_desired_capacity
  min_capacity           = var.eks_min_capacity
  max_capacity           = var.eks_max_capacity
  enable_fargate         = var.eks_enable_fargate
  enable_on_demand_nodes = true  # Enable on-demand for production stability

  tags = {
    Environment = "prod"
    Service     = "eks"
  }
}

# Monitoring Module (Enhanced for production)
module "monitoring" {
  source = "../../modules/monitoring"

  project_name          = "${var.project_name}-prod"
  enable_ecs_monitoring = true
  enable_eks_monitoring = true
  ecs_cluster_name      = module.ecs.cluster_name
  ecs_service_name      = module.ecs.service_name
  eks_cluster_name      = module.eks.cluster_name
  alb_name              = split("/", split(":", module.ecs.load_balancer_dns)[0])[1]
  cost_threshold        = var.cost_threshold

  tags = {
    Environment = "prod"
    Service     = "monitoring"
  }
}