variable "namespace" {
  description = "Kubernetes namespace for kube-prometheus-stack."
  type        = string
  default     = "monitoring"
}

variable "helm_version" {
  description = "Helm chart version for kube-prometheus-stack."
  type        = string
  default     = "58.3.3"
}

variable "grafana_admin_password" {
  description = "Grafana admin password. Use a secrets manager in production."
  type        = string
  sensitive   = true
}

variable "enabled" {
  description = "Deploy kube-prometheus-stack (Prometheus + Grafana). Set false to skip monitoring entirely."
  type        = bool
  default     = true
}
