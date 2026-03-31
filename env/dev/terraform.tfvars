# ─── NVIDIA AI Infrastructure Certification Lab — Cost-Optimized Defaults ───────
# This lab is designed for the NVIDIA-Certified Professional: AI Infrastructure
# exam. Every setting prioritizes low cost for learning.
# ────────────────────────────────────────────────────────────────────────────────

region         = "us-east-1"
vpc_cidr_block = "10.0.0.0/16"
vpc_name       = "gpu-lab-vpc"

role_name_prefix                    = "gpu-lab"
enable_node_ssm_access              = true
enable_alb_controller_role          = true
node_additional_policy_arns         = ["arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"]
oidc_provider_arn                   = ""
oidc_provider_url                   = ""
alb_controller_namespace            = "kube-system"
alb_controller_service_account_name = "aws-load-balancer-controller"
# ALB controller uses ElasticLoadBalancingFullAccess by default (variables.tf).
# For tighter permissions, create a custom policy and set the ARN here:
#   curl -o iam_policy.json https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/main/docs/install/iam_policy.json
#   aws iam create-policy --policy-name AWSLoadBalancerControllerIAMPolicy --policy-document file://iam_policy.json
#   alb_controller_policy_arn = "arn:aws:iam::<YOUR_ACCOUNT_ID>:policy/AWSLoadBalancerControllerIAMPolicy"
alb_controller_helm_version         = "1.8.1"

cluster_name            = "gpu-lab-eks"
kubernetes_version      = "1.31"
endpoint_private_access = true
endpoint_public_access  = true

node_common_tags = {
  Environment = "dev"
  Project     = "nvidia-cert-gpu-lab"
  ManagedBy   = "terraform"
  Purpose     = "NVIDIA-AI-Infrastructure-Certification"
}

cpu_node_tags = {
  NodeType = "cpu"
}

gpu_node_tags = {
  NodeType = "gpu"
}

# ─── GPU Node Group ─────────────────────────────────────────────────────────────
# Disabled by default to avoid GPU cost when not training/testing.
# Set enable_gpu_node_group = true only when you need to run GPU workloads.
enable_gpu_node_group = false

# ─── CPU Node Group — SPOT for lowest cost ──────────────────────────────────────
cpu_node_group_name                    = "gpu-lab-cpu-ng"
cpu_instance_types                     = ["t3.medium"]
cpu_ami_type                           = "AL2023_x86_64_STANDARD"
cpu_capacity_type                      = "SPOT"
cpu_disk_size                          = 20
cpu_desired_size                       = 2
cpu_min_size                           = 1
cpu_max_size                           = 3
enable_cpu_node_ssh                    = false
cpu_node_ssh_key_name                  = ""
cpu_node_ssh_source_security_group_ids = []

# ─── GPU Node Group — g4dn.xlarge SPOT (cheapest NVIDIA GPU on AWS) ─────────────
# g4dn.xlarge: 1x NVIDIA T4 (16 GB), 4 vCPU, 16 GB RAM — ~$0.16/hr SPOT
gpu_node_group_name                    = "gpu-lab-gpu-ng"
gpu_instance_types                     = ["g4dn.xlarge"]
gpu_ami_type                           = "AL2023_x86_64_NVIDIA"
gpu_capacity_type                      = "SPOT"
gpu_disk_size                          = 30
gpu_desired_size                       = 0
gpu_min_size                           = 0
gpu_max_size                           = 1
enable_gpu_node_ssh                    = false
gpu_node_ssh_key_name                  = ""
gpu_node_ssh_source_security_group_ids = []

# ─── Prometheus + Grafana ────────────────────────────────────────────────────────
enable_monitoring       = true
prometheus_namespace    = "monitoring"
prometheus_helm_version = "65.1.1"
# Change this before deploying — do NOT commit real passwords to git.
grafana_admin_password  = "CHANGE_ME_before_apply"

# ─── CloudWatch — disabled to avoid duplicate monitoring cost ───────────────────
enable_cloudwatch                = false
cloudwatch_log_retention_in_days = 3

# ─── NVIDIA GPU Operator ────────────────────────────────────────────────────────
# The GPU Operator manages:
#   • NVIDIA driver lifecycle on GPU nodes
#   • NVIDIA Container Toolkit (containerd runtime hook)
#   • Kubernetes device plugin (nvidia.com/gpu resource)
#   • DCGM Exporter (GPU telemetry → Prometheus)
#   • Node Feature Discovery (auto-labels GPU hardware)
#   • MIG Manager (A100/H100 partitioning — disabled here, T4 does not support MIG)
enable_gpu_operator                = false
gpu_operator_namespace             = "gpu-operator"
gpu_operator_helm_version          = "24.9.2"
gpu_operator_enable_dcgm_exporter  = true
gpu_operator_enable_toolkit        = true
gpu_operator_enable_mig_manager    = false

# ─── EBS CSI / Default Storage ─────────────────────────────────────────────────
ebs_csi_role_name              = "gpu-lab-ebs-csi-role"
ebs_default_storage_class_name = "gp3"

# ─── VPC CNI (IP pre-allocation tuning) ─────────────────────────────────────────
vpc_cni_enable_prefix_delegation = true
vpc_cni_warm_prefix_target       = 1
vpc_cni_warm_ip_target           = 5
vpc_cni_minimum_ip_target        = 10
vpc_cni_enable_network_policy    = false
vpc_cni_log_level                = "INFO"

# ─── Route53 + Ingress ───────────────────────────────────────────────────────────
enable_shared_alb_ingress = true
enable_route53            = false
hosted_zone_name          = ""
shared_alb_name           = "gpu-lab-shared-platform-alb"
acm_certificate_arn       = ""

# ─── Subnet Definitions ─────────────────────────────────────────────────────────
tenant_public_subnet = {
  pub-a = {
    subnet_cidr_block = "10.0.1.0/24"
    az                = "us-east-1a"
    name              = "gpu-lab-public-a"
  }
  pub-b = {
    subnet_cidr_block = "10.0.2.0/24"
    az                = "us-east-1b"
    name              = "gpu-lab-public-b"
  }
}

tenant_private_subnet = {
  pvt-a = {
    subnet_cidr_block = "10.0.11.0/24"
    az                = "us-east-1a"
    name              = "gpu-lab-private-a"
  }
  pvt-b = {
    subnet_cidr_block = "10.0.12.0/24"
    az                = "us-east-1b"
    name              = "gpu-lab-private-b"
  }
}

# ─── Security Groups ────────────────────────────────────────────────────────────
security_groups = {
  cluster = {
    sg_name     = "gpu-lab-eks-cluster-sg"
    description = "Security group for EKS control plane"
    ingress_rules = [
      {
        description = "Kubernetes API from VPC"
        from_port   = 443
        to_port     = 443
        protocol    = "tcp"
        cidr_blocks = ["10.0.0.0/16"]
      }
    ]
    egress_rules = [
      {
        description = "Allow all outbound"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  }

  nodegroup = {
    sg_name     = "gpu-lab-eks-nodegroup-sg"
    description = "Security group for EKS nodes"
    ingress_rules = [
      {
        description = "Node to node communication"
        from_port   = 0
        to_port     = 65535
        protocol    = "tcp"
        cidr_blocks = ["10.0.0.0/16"]
      }
    ]
    egress_rules = [
      {
        description = "Allow all outbound"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  }

  alb = {
    sg_name     = "gpu-lab-alb-sg"
    description = "Security group for ALB"
    ingress_rules = [
      {
        description = "Allow HTTP"
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "Allow HTTPS"
        from_port   = 443
        to_port     = 443
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
    egress_rules = [
      {
        description = "Allow all outbound"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  }
}
