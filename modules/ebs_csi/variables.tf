variable "cluster_name" {
  description = "EKS cluster name."
  type        = string
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version used to resolve compatible addon version."
  type        = string
}

variable "oidc_provider_arn" {
  description = "OIDC provider ARN for IRSA."
  type        = string
}

variable "oidc_provider_url" {
  description = "OIDC issuer URL for IRSA trust policy construction."
  type        = string
}

variable "role_name" {
  description = "IAM role name for the EBS CSI controller service account."
  type        = string
  default     = "gpu-lab-ebs-csi-role"
}

variable "storage_class_name" {
  description = "Name of the default Kubernetes storage class backed by EBS CSI."
  type        = string
  default     = "gp3"
}

