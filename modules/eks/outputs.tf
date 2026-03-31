output "cluster_name" {
  value = aws_eks_cluster.tenant_cluster.name
}

output "cluster_arn" {
  value = aws_eks_cluster.tenant_cluster.arn
}

output "cluster_endpoint" {
  value = aws_eks_cluster.tenant_cluster.endpoint
}

output "cluster_certificate_authority_data" {
  value = aws_eks_cluster.tenant_cluster.certificate_authority[0].data
}

output "cluster_primary_security_group_id" {
  description = "EKS-managed cluster primary security group ID."
  value       = aws_eks_cluster.tenant_cluster.vpc_config[0].cluster_security_group_id
}

output "cpu_node_group_name" {
  value = aws_eks_node_group.cpu.node_group_name
}

output "cpu_node_group_arn" {
  value = aws_eks_node_group.cpu.arn
}

output "gpu_node_group_name" {
  value = var.enable_gpu_node_group ? aws_eks_node_group.gpu[0].node_group_name : null
}

output "gpu_node_group_arn" {
  value = var.enable_gpu_node_group ? aws_eks_node_group.gpu[0].arn : null
}

output "cluster_oidc_issuer_url" {
  description = "OIDC issuer URL of the EKS cluster for IRSA."
  value       = aws_eks_cluster.tenant_cluster.identity[0].oidc[0].issuer
}

