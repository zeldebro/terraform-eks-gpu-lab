variable "name_prefix" {
  description = "Prefix used when role names are not explicitly provided."
  type        = string
  default     = "gpu-lab"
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
  description = "Optional explicit IAM role name for AWS Load Balancer Controller (IRSA)."
  type        = string
  default     = null
}

variable "enable_node_ssm_access" {
  description = "Attach AmazonSSMManagedInstanceCore to node role for shell access without public SSH."
  type        = bool
  default     = true
}

variable "node_additional_policy_arns" {
  description = "Extra IAM policies to attach to the node group role."
  type        = list(string)
  default     = []
}

variable "create_cluster_role" {
  description = "Whether to create the EKS control plane IAM role in this module call."
  type        = bool
  default     = true
}

variable "create_node_role" {
  description = "Whether to create the EKS node group IAM role in this module call."
  type        = bool
  default     = true
}

variable "create_alb_controller_role" {
  description = "Whether to create the AWS Load Balancer Controller IRSA role in this module call."
  type        = bool
  default     = false
}

variable "enable_alb_controller_role" {
  description = "Create IAM role for AWS Load Balancer Controller using IRSA."
  type        = bool
  default     = true
}

variable "oidc_provider_arn" {
  description = "EKS OIDC provider ARN used by IRSA trust policy for ALB controller."
  type        = string
  default     = ""
}

variable "oidc_provider_url" {
  description = "EKS OIDC issuer URL used by IRSA trust policy for ALB controller."
  type        = string
  default     = ""
}

variable "alb_controller_namespace" {
  description = "Kubernetes namespace of aws-load-balancer-controller service account."
  type        = string
  default     = "kube-system"
}

variable "alb_controller_service_account_name" {
  description = "Kubernetes service account name of aws-load-balancer-controller."
  type        = string
  default     = "aws-load-balancer-controller"
}

variable "alb_controller_policy_arn" {
  description = "IAM policy ARN attached to ALB controller role."
  type        = string
  default     = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"
}

