variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "aws-infrastructure"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (3 AZs for production)"
  type        = list(string)
  default     = ["10.1.1.0/24", "10.1.2.0/24", "10.1.3.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets (3 AZs for production)"
  type        = list(string)
  default     = ["10.1.10.0/24", "10.1.20.0/24", "10.1.30.0/24"]
}

# ECS Variables (Production sizing)
variable "ecs_container_image" {
  description = "Docker image for ECS container"
  type        = string
  default     = "nginx:latest"
}

variable "ecs_container_port" {
  description = "Port exposed by the ECS container"
  type        = number
  default     = 80
}

variable "ecs_desired_count" {
  description = "Desired number of ECS tasks"
  type        = number
  default     = 4
}

variable "ecs_min_capacity" {
  description = "Minimum number of ECS tasks"
  type        = number
  default     = 2
}

variable "ecs_max_capacity" {
  description = "Maximum number of ECS tasks"
  type        = number
  default     = 20
}

variable "ecs_task_cpu" {
  description = "CPU units for ECS task"
  type        = number
  default     = 512
}

variable "ecs_task_memory" {
  description = "Memory for ECS task in MB"
  type        = number
  default     = 1024
}

# EKS Variables (Production sizing)
variable "eks_kubernetes_version" {
  description = "Kubernetes version for EKS"
  type        = string
  default     = "1.28"
}

variable "eks_spot_instance_types" {
  description = "Instance types for EKS spot nodes"
  type        = list(string)
  default     = ["m5.large", "m5a.large", "m4.large"]
}

variable "eks_on_demand_instance_types" {
  description = "Instance types for EKS on-demand nodes"
  type        = list(string)
  default     = ["m5.large"]
}

variable "eks_desired_capacity" {
  description = "Desired number of EKS worker nodes"
  type        = number
  default     = 4
}

variable "eks_min_capacity" {
  description = "Minimum number of EKS worker nodes"
  type        = number
  default     = 2
}

variable "eks_max_capacity" {
  description = "Maximum number of EKS worker nodes"
  type        = number
  default     = 20
}

variable "eks_enable_fargate" {
  description = "Enable EKS Fargate profile"
  type        = bool
  default     = true
}

# Monitoring Variables (Production thresholds)
variable "cost_threshold" {
  description = "Cost threshold for billing alarm (USD)"
  type        = number
  default     = 500
}