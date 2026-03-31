data "aws_eks_addon_version" "vpc_cni" {
  addon_name         = "vpc-cni"
  kubernetes_version = var.kubernetes_version
  most_recent        = true
}

resource "aws_eks_addon" "vpc_cni" {
  cluster_name                = var.cluster_name
  addon_name                  = "vpc-cni"
  addon_version               = data.aws_eks_addon_version.vpc_cni.version
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  configuration_values = jsonencode({
    env = {
      ENABLE_PREFIX_DELEGATION = tostring(var.enable_prefix_delegation)
      WARM_PREFIX_TARGET       = tostring(var.warm_prefix_target)
      WARM_IP_TARGET           = tostring(var.warm_ip_target)
      MINIMUM_IP_TARGET        = tostring(var.minimum_ip_target)
      AWS_VPC_K8S_CNI_LOGLEVEL = var.cni_log_level
    }
  })
}
