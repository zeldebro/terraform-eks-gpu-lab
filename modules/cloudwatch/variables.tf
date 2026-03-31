variable "cluster_name" {
  description = "EKS cluster name used by the CloudWatch Observability add-on."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version used to resolve the compatible CloudWatch add-on version."
  type        = string
}

variable "log_retention_in_days" {
  description = "Retention for Container Insights log groups."
  type        = number
  default     = 30
}

variable "depends_on_addons" {
  description = "Pass module.helm_addons output here to ensure ALB webhook is ready before CloudWatch add-on is created."
  type        = any
  default     = null
}

variable "enabled" {
  description = "Deploy the CloudWatch Observability add-on and log groups. Set false to skip entirely."
  type        = bool
  default     = true
}
