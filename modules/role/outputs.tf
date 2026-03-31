output "eks_cluster_role_name" {
  description = "IAM role name for EKS control plane."
  value       = try(aws_iam_role.eks_cluster[0].name, null)
}

output "eks_cluster_role_arn" {
  description = "IAM role ARN for EKS control plane."
  value       = try(aws_iam_role.eks_cluster[0].arn, null)
}

output "eks_node_role_name" {
  description = "IAM role name for EKS node group."
  value       = try(aws_iam_role.eks_nodegroup[0].name, null)
}

output "eks_node_role_arn" {
  description = "IAM role ARN for EKS node group."
  value       = try(aws_iam_role.eks_nodegroup[0].arn, null)
}

output "alb_controller_role_name" {
  description = "IAM role name for ALB controller (null when disabled or OIDC inputs are missing)."
  value       = try(aws_iam_role.alb_controller[0].name, null)
}

output "alb_controller_role_arn" {
  description = "IAM role ARN for ALB controller (null when disabled or OIDC inputs are missing)."
  value       = try(aws_iam_role.alb_controller[0].arn, null)
}

