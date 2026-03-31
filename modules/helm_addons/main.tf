# ─── ALB Controller ─────────────────────────────────────────────────────────────
# Installs AWS Load Balancer Controller via Helm.
# Requires an IRSA role ARN so the controller can call AWS ELB/EC2 APIs.
resource "kubernetes_service_account_v1" "alb_controller" {
  metadata {
    name      = var.service_account_name
    namespace = var.namespace
    annotations = {
      "eks.amazonaws.com/role-arn" = var.irsa_role_arn
    }
    labels = {
      "app.kubernetes.io/name" = "aws-load-balancer-controller"
    }
  }
}

resource "helm_release" "alb_controller" {
  name      = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = var.namespace
  version    = var.helm_version

  set = [
    {
      name  = "clusterName"
      value = var.cluster_name
    },
    {
      name  = "region"
      value = var.region
    },
    {
      name  = "vpcId"
      value = var.vpc_id
    },
    {
      name  = "serviceAccount.create"
      value = "false"
    },
    {
      name  = "serviceAccount.name"
      value = var.service_account_name
    },
    {
      name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
      value = var.irsa_role_arn
    },
    {
      name  = "nodeSelector.role"
      value = "cpu"
    }
  ]

  depends_on = [kubernetes_service_account_v1.alb_controller]
}

# ─── NVIDIA GPU Operator ─────────────────────────────────────────────────────────
# Manages all NVIDIA software on GPU nodes as one lifecycle unit:
#   - device-plugin      : registers nvidia.com/gpu resource in Kubernetes scheduler
#   - container-toolkit  : configures containerd NVIDIA runtime on each node
#   - dcgm-exporter      : exposes per-GPU metrics scraped by Prometheus
#   - nfd                : labels GPU nodes with hardware details (gpu model, driver etc)
#   - mig-manager        : partitions A100/H100 GPUs into slices (disabled for g5/A10G)
resource "helm_release" "gpu_operator" {
  count            = var.enable_gpu_operator ? 1 : 0
  name             = "gpu-operator"
  repository       = "https://helm.ngc.nvidia.com/nvidia"
  chart            = "gpu-operator"
  namespace        = var.gpu_operator_namespace
  version          = var.gpu_operator_helm_version
  create_namespace = true

  set = [
    # Keep the operator minimal but complete for EKS GPU nodes:
    # install drivers, toolkit, and device plugin; skip optional observability bits.
    {
      name  = "driver.enabled"
      value = "true"
    },
    # Enable toolkit when node runtime needs nvidia runtime registration.
    {
      name  = "toolkit.enabled"
      value = tostring(var.enable_toolkit)
    },
    {
      name  = "devicePlugin.enabled"
      value = "true"
    },
    {
      name  = "dcgmExporter.enabled"
      value = tostring(var.enable_dcgm_exporter)
    },
    {
      name  = "dcgmExporter.serviceMonitor.enabled"
      value = tostring(var.enable_dcgm_exporter)
    },
    {
      name  = "migManager.enabled"
      value = tostring(var.enable_mig_manager)
    },
    {
      name  = "nfd.enabled"
      value = "true"
    },
    {
      name  = "operator.defaultRuntime"
      value = "containerd"
    }
  ]

  depends_on = [helm_release.alb_controller]
}
