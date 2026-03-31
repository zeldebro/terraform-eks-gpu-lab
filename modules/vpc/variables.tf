variable "vpc_cidr_block" {}
variable "vpc_name" {}
variable "tenant_public_subnet"{
  type = map(object({
    name = string
    az   = string
    subnet_cidr_block = string
  }))
}
variable "tenant_private_subnet" {
  type = map(object({
    name = string
    az   = string
    subnet_cidr_block = string
  }))
}

variable "cluster_name" {
  type    = string
  default = ""
}
