variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.34"
}

variable "cluster_role_arn" {
  type = string
}

variable "cluster_subnet_ids" {
  type = list(string)
}

variable "cluster_security_group_id" {
  type = string
}

variable "endpoint_private_access" {
  type    = bool
  default = true
}

variable "endpoint_public_access" {
  type    = bool
  default = true
}

variable "node_common_tags" {
  description = "Common tags applied to all EKS managed node groups."
  type        = map(string)
  default     = {}
}

variable "cpu_node_tags" {
  description = "Additional tags for the CPU node group."
  type        = map(string)
  default     = {}
}

variable "gpu_node_tags" {
  description = "Additional tags for the GPU node group."
  type        = map(string)
  default     = {}
}

variable "enable_gpu_node_group" {
  description = "Whether to create the managed GPU node group. Keep false to avoid idle GPU cost."
  type        = bool
  default     = false
}

variable "cpu_node_group_name" {
  type = string
}

variable "cpu_node_subnet_ids" {
  type = list(string)
}

variable "cpu_instance_types" {
  type    = list(string)
  default = ["t3.large"]
}

variable "cpu_ami_type" {
  type    = string
  default = "AL2_x86_64"
}

variable "cpu_capacity_type" {
  type    = string
  default = "SPOT"
}

variable "cpu_disk_size" {
  type    = number
  default = 20
}

variable "cpu_desired_size" {
  type    = number
  default = 2
}

variable "cpu_min_size" {
  type    = number
  default = 2
}

variable "cpu_max_size" {
  type    = number
  default = 2
}

variable "enable_cpu_node_ssh" {
  type    = bool
  default = false
}

variable "cpu_node_ssh_key_name" {
  type    = string
  default = ""
}

variable "cpu_node_ssh_source_security_group_ids" {
  type    = list(string)
  default = []
}

variable "gpu_node_group_name" {
  type = string
}

variable "node_role_arn" {
  type = string
}


variable "gpu_node_subnet_ids" {
  type = list(string)
}

variable "gpu_instance_types" {
  type    = list(string)
  default = ["g4dn.xlarge"]
}

variable "gpu_ami_type" {
  type    = string
  default = "AL2_x86_64_GPU"
}

variable "gpu_capacity_type" {
  type    = string
  default = "SPOT"
}

variable "gpu_disk_size" {
  type    = number
  default = 20
}

variable "gpu_desired_size" {
  type    = number
  default = 0
}

variable "gpu_min_size" {
  type    = number
  default = 0
}

variable "gpu_max_size" {
  type    = number
  default = 0
}

variable "enable_gpu_node_ssh" {
  type    = bool
  default = false
}

variable "gpu_node_ssh_key_name" {
  type    = string
  default = ""
}

variable "gpu_node_ssh_source_security_group_ids" {
  type    = list(string)
  default = []
}

