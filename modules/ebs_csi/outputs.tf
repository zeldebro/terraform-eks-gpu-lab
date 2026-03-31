output "ebs_csi_role_arn" {
  description = "IAM role ARN used by the EBS CSI controller service account."
  value       = aws_iam_role.ebs_csi.arn
}

output "ebs_csi_addon_arn" {
  description = "ARN of the managed EBS CSI addon."
  value       = aws_eks_addon.ebs_csi.arn
}

output "ebs_csi_addon_version" {
  description = "Installed version of the managed EBS CSI addon."
  value       = aws_eks_addon.ebs_csi.addon_version
}

output "default_storage_class_name" {
  description = "Default Kubernetes storage class created for dynamic PVC provisioning."
  value       = kubernetes_storage_class_v1.gp3_default.metadata[0].name
}

