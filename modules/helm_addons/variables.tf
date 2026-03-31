variable "cluster_name" {
  description = "EKS cluster name used by ALB controller."
  type        = string
}

variable "region" {
  description = "AWS region."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID used by ALB controller to create load balancers."
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for ALB controller."
  type        = string
  default     = "kube-system"
}

variable "helm_version" {
  description = "Helm chart version for aws-load-balancer-controller."
  type        = string
  default     = "1.8.1"
}

variable "service_account_name" {
  description = "Kubernetes service account name for ALB controller."
  type        = string
  default     = "aws-load-balancer-controller"
}

variable "irsa_role_arn" {
  description = "IRSA IAM role ARN annotated on the ALB controller service account."
  type        = string
}

# ─── GPU Operator ───────────────────────────────────────────────────────────────
variable "gpu_operator_namespace" {
  description = "Kubernetes namespace for the NVIDIA GPU Operator."
  type        = string
  default     = "gpu-operator"
}

variable "enable_gpu_operator" {
  description = "Deploy the NVIDIA GPU Operator only when GPU workloads are required."
  type        = bool
  default     = false
}

variable "gpu_operator_helm_version" {
  description = "Helm chart version for the NVIDIA GPU Operator."
  type        = string
  default     = "v24.3.0"
}

variable "enable_dcgm_exporter" {
  description = "Enable DCGM Exporter inside GPU Operator to expose GPU metrics to Prometheus."
  type        = bool
  default     = true
}

variable "enable_toolkit" {
  description = "Enable NVIDIA Container Toolkit management via GPU Operator to configure nvidia runtime on nodes."
  type        = bool
  default     = true
}

variable "enable_mig_manager" {
  description = "Enable MIG Manager for A100/H100 GPU partitioning. Disable for g5 (A10G)."
  type        = bool
  default     = false
}

