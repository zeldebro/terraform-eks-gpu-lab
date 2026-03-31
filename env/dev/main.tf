terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.81.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.13.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.30.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0.0"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.9.0"
    }
    null = {
      source  = "hashicorp/null"
      version = ">= 3.2.1"
    }
  }
}

provider "aws" {
  region = var.region
}

# ─── VPC ────────────────────────────────────────────────────────────────────────
module "vpc" {
  source                = "../../modules/vpc"
  vpc_cidr_block        = var.vpc_cidr_block
  vpc_name              = var.vpc_name
  cluster_name          = var.cluster_name
  tenant_public_subnet  = var.tenant_public_subnet
  tenant_private_subnet = var.tenant_private_subnet
}

# ─── Security Groups ────────────────────────────────────────────────────────────
module "security_groups" {
  source   = "../../modules/security_groups"
  for_each = var.security_groups

  sg_name       = each.value.sg_name
  description   = each.value.description
  vpc_id        = module.vpc.vpc_id
  ingress_rules = each.value.ingress_rules
  egress_rules  = each.value.egress_rules
}

# ─── ALB → Node security group rule (allows ALB to reach pods on any port) ──────
# This must be a separate rule resource because the security_groups module only
# supports CIDR-based ingress, not source-security-group ingress rules.
resource "aws_security_group_rule" "alb_to_nodes" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "tcp"
  description              = "Allow ALB to reach pods on all ports"
  security_group_id        = module.security_groups["nodegroup"].sg_id
  source_security_group_id = module.security_groups["alb"].sg_id

  depends_on = [module.security_groups]
}

# ─── Phase 1: Cluster + Node IAM Roles ──────────────────────────────────────────
# ALB controller role is disabled — OIDC does not exist until EKS cluster is up.
module "role" {
  source = "../../modules/role"

  name_prefix                         = var.role_name_prefix
  cluster_role_name                   = var.cluster_role_name
  node_role_name                      = var.node_role_name
  alb_role_name                       = var.alb_role_name
  enable_node_ssm_access              = var.enable_node_ssm_access
  node_additional_policy_arns         = var.node_additional_policy_arns
  create_cluster_role                 = true
  create_node_role                    = true
  create_alb_controller_role          = false
  enable_alb_controller_role          = false
  oidc_provider_arn                   = ""
  oidc_provider_url                   = ""
  alb_controller_namespace            = var.alb_controller_namespace
  alb_controller_service_account_name = var.alb_controller_service_account_name
  alb_controller_policy_arn           = var.alb_controller_policy_arn
}

# ─── EKS Cluster + GPU Node Group ───────────────────────────────────────────────
module "eks" {
  source = "../../modules/eks"

  cluster_name              = var.cluster_name
  kubernetes_version        = var.kubernetes_version
  cluster_role_arn          = module.role.eks_cluster_role_arn
  cluster_subnet_ids        = concat(module.vpc.public_subnet_ids, module.vpc.private_subnet_ids)
  cluster_security_group_id = module.security_groups["cluster"].sg_id
  endpoint_private_access   = var.endpoint_private_access
  endpoint_public_access    = var.endpoint_public_access
  node_common_tags          = var.node_common_tags
  cpu_node_tags             = var.cpu_node_tags
  gpu_node_tags             = var.gpu_node_tags
  enable_gpu_node_group     = var.enable_gpu_node_group

  cpu_node_group_name                    = var.cpu_node_group_name
  cpu_node_subnet_ids                    = module.vpc.private_subnet_ids
  cpu_instance_types                     = var.cpu_instance_types
  cpu_ami_type                           = var.cpu_ami_type
  cpu_capacity_type                      = var.cpu_capacity_type
  cpu_disk_size                          = var.cpu_disk_size
  cpu_desired_size                       = var.cpu_desired_size
  cpu_min_size                           = var.cpu_min_size
  cpu_max_size                           = var.cpu_max_size
  enable_cpu_node_ssh                    = var.enable_cpu_node_ssh
  cpu_node_ssh_key_name                  = var.cpu_node_ssh_key_name
  cpu_node_ssh_source_security_group_ids = var.cpu_node_ssh_source_security_group_ids

  gpu_node_group_name                    = var.gpu_node_group_name
  node_role_arn                          = module.role.eks_node_role_arn
  gpu_node_subnet_ids                    = module.vpc.private_subnet_ids
  gpu_instance_types                     = var.gpu_instance_types
  gpu_ami_type                           = var.gpu_ami_type
  gpu_capacity_type                      = var.gpu_capacity_type
  gpu_disk_size                          = var.gpu_disk_size
  gpu_desired_size                       = var.gpu_desired_size
  gpu_min_size                           = var.gpu_min_size
  gpu_max_size                           = var.gpu_max_size
  enable_gpu_node_ssh                    = var.enable_gpu_node_ssh
  gpu_node_ssh_key_name                  = var.gpu_node_ssh_key_name
  gpu_node_ssh_source_security_group_ids = var.gpu_node_ssh_source_security_group_ids

  depends_on = [module.role]
}

# ─── Phase 2: OIDC Provider (requires EKS cluster to exist) ─────────────────────
data "tls_certificate" "eks_oidc" {
  url        = module.eks.cluster_oidc_issuer_url
  depends_on = [module.eks]
}

resource "aws_iam_openid_connect_provider" "eks_oidc" {
  url             = module.eks.cluster_oidc_issuer_url
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks_oidc.certificates[0].sha1_fingerprint]

  depends_on = [module.eks]
}

# ─── Phase 2: ALB Controller IAM Role (IRSA — requires OIDC provider) ───────────
module "role_alb" {
  source = "../../modules/role"

  name_prefix                         = var.role_name_prefix
  cluster_role_name                   = var.cluster_role_name
  node_role_name                      = var.node_role_name
  alb_role_name                       = var.alb_role_name
  enable_node_ssm_access              = false
  node_additional_policy_arns         = []
  create_cluster_role                 = false
  create_node_role                    = false
  create_alb_controller_role          = var.enable_alb_controller_role
  enable_alb_controller_role          = var.enable_alb_controller_role
  oidc_provider_arn                   = aws_iam_openid_connect_provider.eks_oidc.arn
  oidc_provider_url                   = module.eks.cluster_oidc_issuer_url
  alb_controller_namespace            = var.alb_controller_namespace
  alb_controller_service_account_name = var.alb_controller_service_account_name
  alb_controller_policy_arn           = var.alb_controller_policy_arn

  depends_on = [aws_iam_openid_connect_provider.eks_oidc]
}

# ─── Wait for cluster API readiness before Kubernetes provider operations ──────
resource "time_sleep" "cluster_ready" {
  create_duration = "30s"
  depends_on      = [module.eks]
}

provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.region, "--output", "json"]
  }
}

provider "helm" {
  kubernetes = {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.region, "--output", "json"]
    }
  }
}

# ─── EBS CSI: IRSA-backed addon + default gp3 storage class ───────────────────
module "ebs_csi" {
  source = "../../modules/ebs_csi"

  cluster_name        = module.eks.cluster_name
  kubernetes_version  = var.kubernetes_version
  oidc_provider_arn   = aws_iam_openid_connect_provider.eks_oidc.arn
  oidc_provider_url   = module.eks.cluster_oidc_issuer_url
  role_name           = coalesce(var.ebs_csi_role_name, "${var.role_name_prefix}-ebs-csi-role")
  storage_class_name  = var.ebs_default_storage_class_name

  depends_on = [
    module.eks,
    aws_iam_openid_connect_provider.eks_oidc,
    time_sleep.cluster_ready
  ]
}

# ─── Helm Addons: ALB Controller + GPU Operator ──────────────────────────────────
module "helm_addons" {
  source = "../../modules/helm_addons"

  cluster_name              = module.eks.cluster_name
  region                    = var.region
  vpc_id                    = module.vpc.vpc_id
  namespace                 = var.alb_controller_namespace
  helm_version              = var.alb_controller_helm_version
  service_account_name      = var.alb_controller_service_account_name
  irsa_role_arn             = module.role_alb.alb_controller_role_arn
  enable_gpu_operator       = var.enable_gpu_operator && var.enable_gpu_node_group
  gpu_operator_namespace    = var.gpu_operator_namespace
  gpu_operator_helm_version = var.gpu_operator_helm_version
  enable_dcgm_exporter      = var.gpu_operator_enable_dcgm_exporter
  enable_toolkit            = var.gpu_operator_enable_toolkit
  enable_mig_manager        = var.gpu_operator_enable_mig_manager

  depends_on = [
    module.eks,
    module.role_alb,
    aws_iam_openid_connect_provider.eks_oidc
  ]
}

# ─── Helm Monitoring: Prometheus + Grafana ───────────────────────────────────────
module "helm_monitoring" {
  source = "../../modules/helm_monitoring"

  enabled                = var.enable_monitoring
  namespace              = var.prometheus_namespace
  helm_version           = var.prometheus_helm_version
  grafana_admin_password = var.grafana_admin_password

  depends_on = [module.helm_addons]
}

# ─── Shared ALB Ingresses (Route53-free) ───────────────────────────────────────
# Keep app Services as ClusterIP and expose paths via one shared ALB DNS.
resource "kubernetes_ingress_v1" "grafana_shared_alb" {
  count = var.enable_shared_alb_ingress && var.enable_monitoring ? 1 : 0

  metadata {
    name      = "grafana-ingress"
    namespace = var.prometheus_namespace
    annotations = {
      "kubernetes.io/ingress.class"                = "alb"
      "alb.ingress.kubernetes.io/group.name"       = var.shared_alb_name
      "alb.ingress.kubernetes.io/group.order"      = "10"
      "alb.ingress.kubernetes.io/scheme"           = "internet-facing"
      "alb.ingress.kubernetes.io/target-type"      = "ip"
      "alb.ingress.kubernetes.io/security-groups"  = module.security_groups["alb"].sg_id
      "alb.ingress.kubernetes.io/listen-ports"     = "[{\"HTTP\":80}]"
      "alb.ingress.kubernetes.io/healthcheck-path" = "/grafana/api/health"
    }
  }

  spec {
    rule {
      http {
        path {
          path      = "/grafana"
          path_type = "Prefix"
          backend {
            service {
              name = "kube-prometheus-stack-grafana"
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [module.helm_monitoring, module.helm_addons]
}


# ─── CloudWatch: Container Insights / EKS Observability ─────────────────────────
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  enabled               = var.enable_cloudwatch
  cluster_name          = module.eks.cluster_name
  kubernetes_version    = var.kubernetes_version
  log_retention_in_days = var.cloudwatch_log_retention_in_days
  depends_on_addons     = module.helm_addons.alb_webhook_ready

  depends_on = [module.helm_addons]
}

# ─── VPC CNI: Prefix Delegation + Warm IP/Prefix targets ───────────────────────
module "vpc_cni" {
  source = "../../modules/vpc_cni"

  cluster_name              = module.eks.cluster_name
  kubernetes_version        = var.kubernetes_version
  enable_prefix_delegation  = var.vpc_cni_enable_prefix_delegation
  warm_prefix_target        = var.vpc_cni_warm_prefix_target
  warm_ip_target            = var.vpc_cni_warm_ip_target
  minimum_ip_target         = var.vpc_cni_minimum_ip_target
  enable_network_policy     = var.vpc_cni_enable_network_policy
  cni_log_level             = var.vpc_cni_log_level

  depends_on = [module.eks]
}

// Route53 module removed: ingress is managed directly by Kubernetes ingress resources.
