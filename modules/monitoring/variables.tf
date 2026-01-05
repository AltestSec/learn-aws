variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "enable_ecs_monitoring" {
  description = "Enable ECS monitoring dashboard"
  type        = bool
  default     = false
}

variable "enable_eks_monitoring" {
  description = "Enable EKS monitoring dashboard"
  type        = bool
  default     = false
}

variable "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
  default     = ""
}

variable "ecs_service_name" {
  description = "Name of the ECS service"
  type        = string
  default     = ""
}

variable "eks_cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = ""
}

variable "alb_name" {
  description = "Name of the Application Load Balancer"
  type        = string
  default     = ""
}

variable "cost_threshold" {
  description = "Cost threshold for billing alarm (USD)"
  type        = number
  default     = 100
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}