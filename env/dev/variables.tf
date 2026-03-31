# ─── AWS / Region ────────────────────────────────────────────────────────────────
variable "region" {
  description = "AWS region to deploy all resources."
  type        = string
}

# ─── VPC ────────────────────────────────────────────────────────────────────────
variable "vpc_cidr_block" {
  description = "CIDR block for the tenant VPC."
  type        = string
}

variable "vpc_name" {
  description = "Name tag applied to the VPC and derived resources."
  type        = string
}

variable "tenant_public_subnet" {
  description = "Map of public subnets — each entry needs name, az, and subnet_cidr_block."
  type = map(object({
    name              = string
    az                = string
    subnet_cidr_block = string
  }))
}

variable "tenant_private_subnet" {
  description = "Map of private subnets — each entry needs name, az, and subnet_cidr_block."
  type = map(object({
    name              = string
    az                = string
    subnet_cidr_block = string
  }))
}

# ─── Security Groups ────────────────────────────────────────────────────────────
variable "security_groups" {
  description = "Map of security group definitions. Keys: cluster, nodegroup, alb."
  type = map(object({
    sg_name     = string
    description = string
    ingress_rules = list(object({
      description = string
      from_port   = number
      to_port     = number
      protocol    = string
      cidr_blocks = list(string)
    }))
    egress_rules = list(object({
      description = string
      from_port   = number
      to_port     = number
      protocol    = string
      cidr_blocks = list(string)
    }))
  }))
}

# ─── IAM Roles ──────────────────────────────────────────────────────────────────
variable "role_name_prefix" {
  description = "Prefix for auto-generated IAM role names when explicit names are not given."
  type        = string
}

variable "cluster_role_name" {
  description = "Optional explicit IAM role name for the EKS control plane."
  type        = string
  default     = null
}

variable "node_role_name" {
  description = "Optional explicit IAM role name for the EKS node group."
  type        = string
  default     = null
}

variable "alb_role_name" {
  description = "Optional explicit IAM role name for the ALB controller IRSA role."
  type        = string
  default     = null
}

variable "enable_node_ssm_access" {
  description = "Attach AmazonSSMManagedInstanceCore to node role for shell access without public SSH."
  type        = bool
  default     = true
}

variable "node_additional_policy_arns" {
  description = "Extra IAM policy ARNs to attach to the node group role."
  type        = list(string)
  default     = []
}

variable "enable_alb_controller_role" {
  description = "Create IAM IRSA role for the AWS Load Balancer Controller."
  type        = bool
  default     = true
}

# These two are used only internally for backward-compat — OIDC values are now
# auto-wired from the live cluster in main.tf. Keep as empty defaults.
variable "oidc_provider_arn" {
  description = "Reserved — OIDC provider ARN is auto-resolved from the EKS cluster."
  type        = string
  default     = ""
}

variable "oidc_provider_url" {
  description = "Reserved — OIDC issuer URL is auto-resolved from the EKS cluster."
  type        = string
  default     = ""
}

# ─── ALB Controller ─────────────────────────────────────────────────────────────
variable "alb_controller_namespace" {
  description = "Kubernetes namespace for the AWS Load Balancer Controller."
  type        = string
  default     = "kube-system"
}

variable "alb_controller_service_account_name" {
  description = "Kubernetes service account name for the AWS Load Balancer Controller."
  type        = string
  default     = "aws-load-balancer-controller"
}

variable "alb_controller_policy_arn" {
  description = "IAM policy ARN attached to the ALB controller IRSA role."
  type        = string
  default     = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"
}

variable "alb_controller_helm_version" {
  description = "Helm chart version for aws-load-balancer-controller."
  type        = string
  default     = "1.8.1"
}

# ─── EKS Cluster ────────────────────────────────────────────────────────────────
variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
  default     = "1.31"
}

variable "endpoint_private_access" {
  description = "Enable private API server endpoint."
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Enable public API server endpoint."
  type        = bool
  default     = true
}

variable "node_common_tags" {
  description = "Common tags applied to both CPU and GPU node groups."
  type        = map(string)
  default     = {}
}

variable "cpu_node_tags" {
  description = "Additional tags applied only to the CPU node group."
  type        = map(string)
  default     = {}
}

variable "gpu_node_tags" {
  description = "Additional tags applied only to the GPU node group."
  type        = map(string)
  default     = {}
}

variable "enable_gpu_node_group" {
  description = "Create the managed GPU node group only when needed to avoid idle GPU cost."
  type        = bool
  default     = false
}

# ─── CPU Node Group ─────────────────────────────────────────────────────────────
variable "cpu_node_group_name" {
  description = "Name of the managed CPU node group."
  type        = string
}

variable "cpu_instance_types" {
  description = "EC2 instance types for CPU/general-purpose nodes."
  type        = list(string)
  default     = ["t3.large"]
}

variable "cpu_ami_type" {
  description = "AMI type for CPU nodes."
  type        = string
  default     = "AL2_x86_64"
}

variable "cpu_capacity_type" {
  description = "ON_DEMAND or SPOT capacity for CPU nodes."
  type        = string
  default     = "SPOT"
}

variable "cpu_disk_size" {
  description = "Root EBS disk size (GB) for each CPU node."
  type        = number
  default     = 20
}

variable "cpu_desired_size" {
  description = "Desired number of CPU nodes."
  type        = number
  default     = 2
}

variable "cpu_min_size" {
  description = "Minimum number of CPU nodes."
  type        = number
  default     = 2
}

variable "cpu_max_size" {
  description = "Maximum number of CPU nodes."
  type        = number
  default     = 2
}

variable "enable_cpu_node_ssh" {
  description = "Enable SSH remote access on CPU nodes via EC2 key pair."
  type        = bool
  default     = false
}

variable "cpu_node_ssh_key_name" {
  description = "EC2 key pair name for CPU node SSH access."
  type        = string
  default     = ""
}

variable "cpu_node_ssh_source_security_group_ids" {
  description = "Source SG IDs allowed to SSH into CPU nodes."
  type        = list(string)
  default     = []
}

# ─── GPU Node Group ─────────────────────────────────────────────────────────────
variable "gpu_node_group_name" {
  description = "Name of the managed GPU node group."
  type        = string
}

variable "gpu_instance_types" {
  description = "EC2 instance types for GPU nodes. g5 = A10G, p3 = V100, p4 = A100."
  type        = list(string)
  default     = ["g5.xlarge"]
}

variable "gpu_ami_type" {
  description = "AMI type for GPU nodes. AL2_x86_64_GPU uses Amazon Linux 2 with NVIDIA drivers."
  type        = string
  default     = "AL2_x86_64_GPU"
}

variable "gpu_capacity_type" {
  description = "ON_DEMAND or SPOT capacity for GPU nodes."
  type        = string
  default     = "SPOT"
}

variable "gpu_disk_size" {
  description = "Root EBS disk size (GB) for each GPU node."
  type        = number
  default     = 20
}

variable "gpu_desired_size" {
  description = "Desired number of GPU nodes."
  type        = number
  default     = 0
}

variable "gpu_min_size" {
  description = "Minimum number of GPU nodes."
  type        = number
  default     = 0
}

variable "gpu_max_size" {
  description = "Maximum number of GPU nodes."
  type        = number
  default     = 0
}

variable "enable_gpu_node_ssh" {
  description = "Enable SSH remote access on GPU nodes via EC2 key pair."
  type        = bool
  default     = false
}

variable "gpu_node_ssh_key_name" {
  description = "EC2 key pair name for GPU node SSH access. Required when enable_gpu_node_ssh = true."
  type        = string
  default     = ""
}

variable "gpu_node_ssh_source_security_group_ids" {
  description = "Source SG IDs allowed to SSH into GPU nodes."
  type        = list(string)
  default     = []
}

# ─── Prometheus + Grafana ────────────────────────────────────────────────────────
variable "prometheus_namespace" {
  description = "Kubernetes namespace for kube-prometheus-stack."
  type        = string
  default     = "monitoring"
}

variable "prometheus_helm_version" {
  description = "Helm chart version for kube-prometheus-stack."
  type        = string
  default     = "65.1.1"
}

variable "grafana_admin_password" {
  description = "Grafana admin password. Treat as secret — use a secrets manager in production."
  type        = string
  sensitive   = true
  default     = "admin"
}

variable "enable_monitoring" {
  description = "Deploy kube-prometheus-stack (Prometheus + Grafana). Set false to reduce cost."
  type        = bool
  default     = true
}

variable "enable_cloudwatch" {
  description = "Deploy the CloudWatch Observability EKS add-on and Container Insights log groups."
  type        = bool
  default     = false
}

# ─── NVIDIA GPU Operator ────────────────────────────────────────────────────────
variable "gpu_operator_namespace" {
  description = "Kubernetes namespace for the NVIDIA GPU Operator."
  type        = string
  default     = "gpu-operator"
}

variable "enable_gpu_operator" {
  description = "Deploy the NVIDIA GPU Operator only when the GPU node group is enabled for short-lived jobs."
  type        = bool
  default     = false
}

variable "gpu_operator_helm_version" {
  description = "Helm chart version for the NVIDIA GPU Operator."
  type        = string
  default     = "24.9.2"
}

variable "gpu_operator_enable_dcgm_exporter" {
  description = "Enable DCGM Exporter inside the GPU Operator for Prometheus GPU metrics."
  type        = bool
  default     = true
}

variable "gpu_operator_enable_toolkit" {
  description = "Enable NVIDIA Container Toolkit management via GPU Operator."
  type        = bool
  default     = false
}

variable "gpu_operator_enable_mig_manager" {
  description = "Enable MIG Manager for multi-instance GPU partitioning (A100/H100 only)."
  type        = bool
  default     = false
}

# ─── EBS CSI / Default Storage ─────────────────────────────────────────────────
variable "ebs_csi_role_name" {
  description = "IAM role name for the EBS CSI controller IRSA role."
  type        = string
  default     = null
}

variable "ebs_default_storage_class_name" {
  description = "Default Kubernetes storage class name used for PVCs without an explicit storageClassName."
  type        = string
  default     = "gp3"
}

# ─── CloudWatch ─────────────────────────────────────────────────────────────────
variable "cloudwatch_log_retention_in_days" {
  description = "Retention for Container Insights log groups."
  type        = number
  default     = 3
}

# ─── VPC CNI (IP pre-allocation tuning) ─────────────────────────────────────────
variable "vpc_cni_enable_prefix_delegation" {
  description = "Enable prefix delegation in VPC CNI so nodes can keep IP prefixes warm for faster pod startup."
  type        = bool
  default     = true
}

variable "vpc_cni_warm_prefix_target" {
  description = "Number of free prefixes to keep warm on each node."
  type        = number
  default     = 1
}

variable "vpc_cni_warm_ip_target" {
  description = "Number of free pod IPs to keep warm per node."
  type        = number
  default     = 5
}

variable "vpc_cni_minimum_ip_target" {
  description = "Minimum total pod IPs to pre-allocate per node."
  type        = number
  default     = 10
}

variable "vpc_cni_enable_network_policy" {
  description = "Enable VPC CNI network policy support."
  type        = bool
  default     = false
}

variable "vpc_cni_log_level" {
  description = "Log level for aws-node (VPC CNI): DEBUG, INFO, WARN, ERROR."
  type        = string
  default     = "INFO"
}

# ─── Route53 + Ingress ───────────────────────────────────────────────────────────
variable "hosted_zone_name" {
  description = "Optional Route53 public hosted zone domain name for shared ingress records."
  type        = string
  default     = ""
}

variable "shared_alb_name" {
  description = "Shared ALB group name so exposed platform services reuse one ALB instead of creating multiple load balancers."
  type        = string
  default     = "platform-shared-alb"
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for HTTPS on ALB ingresses. Certificate must cover the hosted zone domain."
  type        = string
  default     = ""
}

variable "enable_route53" {
  description = "Enable Route53 + ingress exposure module. When false, Route53 module is not managed."
  type        = bool
  default     = false
}

variable "enable_shared_alb_ingress" {
  description = "Enable shared ALB ingress for platform services. Keep true to use ALB DNS even when Route53 records are disabled."
  type        = bool
  default     = true
}

