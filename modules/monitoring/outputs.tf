output "ecs_dashboard_url" {
  description = "URL of the ECS CloudWatch dashboard"
  value       = var.enable_ecs_monitoring ? "https://console.aws.amazon.com/cloudwatch/home?region=${data.aws_region.current.name}#dashboards:name=${aws_cloudwatch_dashboard.ecs[0].dashboard_name}" : ""
}

output "eks_dashboard_url" {
  description = "URL of the EKS CloudWatch dashboard"
  value       = var.enable_eks_monitoring ? "https://console.aws.amazon.com/cloudwatch/home?region=${data.aws_region.current.name}#dashboards:name=${aws_cloudwatch_dashboard.eks[0].dashboard_name}" : ""
}

output "cost_dashboard_url" {
  description = "URL of the Cost CloudWatch dashboard"
  value       = "https://console.aws.amazon.com/cloudwatch/home?region=${data.aws_region.current.name}#dashboards:name=${aws_cloudwatch_dashboard.cost.dashboard_name}"
}

output "cost_alarm_arn" {
  description = "ARN of the cost monitoring alarm"
  value       = aws_cloudwatch_metric_alarm.high_cost.arn
}