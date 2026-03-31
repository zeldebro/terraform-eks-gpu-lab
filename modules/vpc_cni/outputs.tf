output "vpc_cni_addon_arn" {
  description = "ARN of the managed VPC CNI EKS add-on."
  value       = aws_eks_addon.vpc_cni.arn
}

output "vpc_cni_addon_version" {
  description = "Installed VPC CNI add-on version."
  value       = aws_eks_addon.vpc_cni.addon_version
}

