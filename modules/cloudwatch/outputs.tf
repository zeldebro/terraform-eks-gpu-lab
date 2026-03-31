output "cloudwatch_addon_arn" {
  description = "ARN of the Amazon CloudWatch Observability EKS add-on."
  value       = var.enabled ? aws_eks_addon.cloudwatch_observability[0].arn : null
}

output "cloudwatch_addon_version" {
  description = "Installed version of the Amazon CloudWatch Observability EKS add-on."
  value       = var.enabled ? aws_eks_addon.cloudwatch_observability[0].addon_version : null
}

output "cloudwatch_log_group_names" {
  description = "Container Insights log groups created for the cluster."
  value = var.enabled ? [
    aws_cloudwatch_log_group.application[0].name,
    aws_cloudwatch_log_group.host[0].name,
    aws_cloudwatch_log_group.dataplane[0].name,
  ] : []
}
