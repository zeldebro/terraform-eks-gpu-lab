output "vpc_id" {
  description = "VPC ID created for dev."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs created for dev."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs created for dev."
  value       = module.vpc.private_subnet_ids
}

output "security_group_ids" {
  description = "Security group IDs by key (cluster/nodegroup/alb)."
  value       = { for k, sg in module.security_groups : k => sg.sg_id }
}

output "eks_cluster_role_arn" {
  description = "IAM role ARN for EKS control plane."
  value       = module.role.eks_cluster_role_arn
}

output "eks_node_role_arn" {
  description = "IAM role ARN for EKS node group."
  value       = module.role.eks_node_role_arn
}

output "alb_controller_role_arn" {
  description = "IAM role ARN for ALB controller IRSA."
  value       = module.role_alb.alb_controller_role_arn
}

output "eks_cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "eks_cluster_arn" {
  description = "EKS cluster ARN."
  value       = module.eks.cluster_arn
}

output "eks_cluster_endpoint" {
  description = "EKS cluster API endpoint."
  value       = module.eks.cluster_endpoint
}

output "eks_cpu_node_group_name" {
  description = "Managed CPU node group name."
  value       = module.eks.cpu_node_group_name
}

output "eks_gpu_node_group_name" {
  description = "Managed GPU node group name."
  value       = module.eks.gpu_node_group_name
}

output "eks_oidc_provider_arn" {
  description = "OIDC provider ARN used by IRSA."
  value       = aws_iam_openid_connect_provider.eks_oidc.arn
}

# ─── Helm Status ────────────────────────────────────────────────────────────────
output "alb_controller_helm_status" {
  description = "Helm release status for ALB controller."
  value       = module.helm_addons.alb_controller_status
}

output "gpu_operator_helm_status" {
  description = "Helm release status for NVIDIA GPU Operator."
  value       = module.helm_addons.gpu_operator_status
}

output "prometheus_helm_status" {
  description = "Helm release status for kube-prometheus-stack."
  value       = module.helm_monitoring.prometheus_status
}

output "cloudwatch_addon_arn" {
  description = "ARN of the Amazon CloudWatch Observability add-on."
  value       = module.cloudwatch.cloudwatch_addon_arn
}

output "cloudwatch_addon_version" {
  description = "Installed version of the Amazon CloudWatch Observability add-on."
  value       = module.cloudwatch.cloudwatch_addon_version
}

output "vpc_cni_addon_arn" {
  description = "ARN of the managed VPC CNI add-on."
  value       = module.vpc_cni.vpc_cni_addon_arn
}

output "vpc_cni_addon_version" {
  description = "Installed version of the managed VPC CNI add-on."
  value       = module.vpc_cni.vpc_cni_addon_version
}

output "ebs_csi_role_arn" {
  description = "IAM role ARN used by the EBS CSI controller service account."
  value       = module.ebs_csi.ebs_csi_role_arn
}

output "ebs_csi_addon_arn" {
  description = "ARN of the managed EBS CSI add-on."
  value       = module.ebs_csi.ebs_csi_addon_arn
}

output "ebs_csi_addon_version" {
  description = "Installed version of the managed EBS CSI add-on."
  value       = module.ebs_csi.ebs_csi_addon_version
}

output "default_storage_class_name" {
  description = "Default storage class used for PVCs that do not specify one."
  value       = module.ebs_csi.default_storage_class_name
}

# ─── Public URLs ────────────────────────────────────────────────────────────────
locals {
  grafana_alb_hostname = try(kubernetes_ingress_v1.grafana_shared_alb[0].status[0].load_balancer[0].ingress[0].hostname, null)
  shared_alb_hostname  = local.grafana_alb_hostname
}

output "grafana_url" {
  description = "Public URL for Grafana dashboard via shared ALB DNS."
  value       = local.shared_alb_hostname != null && var.enable_monitoring ? "http://${local.shared_alb_hostname}/grafana" : null
}

output "shared_alb_hostname" {
  description = "ALB hostname currently backing shared ingress resources."
  value       = local.shared_alb_hostname
}

output "shared_alb_path_urls" {
  description = "Direct ALB URL map for exposed apps."
  value = local.shared_alb_hostname != null ? merge(
    var.enable_monitoring ? { grafana = "http://${local.shared_alb_hostname}/grafana" } : {}
  ) : null
}

