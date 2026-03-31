variable "cluster_name" {
  description = "EKS cluster name where the VPC CNI add-on is installed."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version used to resolve a compatible VPC CNI add-on version."
  type        = string
}

variable "enable_prefix_delegation" {
  description = "Enable prefix delegation so each ENI can allocate prefixes and keep more pod IPs ready."
  type        = bool
  default     = true
}

variable "warm_prefix_target" {
  description = "Number of free prefixes to keep warm on each node when prefix delegation is enabled."
  type        = number
  default     = 1
}

variable "warm_ip_target" {
  description = "Number of free pod IP addresses to keep warm per node."
  type        = number
  default     = 5
}

variable "minimum_ip_target" {
  description = "Minimum total pod IP addresses to pre-allocate per node."
  type        = number
  default     = 10
}

variable "enable_network_policy" {
  description = "Enable network policy support in the VPC CNI plugin."
  type        = bool
  default     = false
}

variable "cni_log_level" {
  description = "VPC CNI log level (DEBUG, INFO, WARN, ERROR)."
  type        = string
  default     = "INFO"
}

