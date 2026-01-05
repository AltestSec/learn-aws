output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

# ECS Outputs
output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "Name of the ECS service"
  value       = module.ecs.service_name
}

output "ecs_load_balancer_dns" {
  description = "DNS name of the ECS load balancer"
  value       = module.ecs.load_balancer_dns
}

output "ecs_load_balancer_url" {
  description = "URL of the ECS application"
  value       = "http://${module.ecs.load_balancer_dns}"
}

# EKS Outputs
output "eks_cluster_name" {
  description = "Name of the EKS cluster"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Endpoint for EKS control plane"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_security_group_id" {
  description = "Security group ID attached to the EKS cluster"
  value       = module.eks.cluster_security_group_id
}

output "eks_cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data required to communicate with the cluster"
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

# Monitoring Outputs
output "ecs_dashboard_url" {
  description = "URL of the ECS CloudWatch dashboard"
  value       = module.monitoring.ecs_dashboard_url
}

output "eks_dashboard_url" {
  description = "URL of the EKS CloudWatch dashboard"
  value       = module.monitoring.eks_dashboard_url
}

output "cost_dashboard_url" {
  description = "URL of the Cost CloudWatch dashboard"
  value       = module.monitoring.cost_dashboard_url
}

# kubectl configuration command
output "kubectl_config_command" {
  description = "Command to configure kubectl"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}