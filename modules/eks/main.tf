resource "aws_eks_cluster" "tenant_cluster" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn
  version  = var.kubernetes_version

  vpc_config {
    subnet_ids              = var.cluster_subnet_ids
    endpoint_private_access = var.endpoint_private_access
    endpoint_public_access  = var.endpoint_public_access
    security_group_ids      = [var.cluster_security_group_id]
  }
}

locals {
  cpu_instance_tags = merge(
    var.node_common_tags,
    var.cpu_node_tags,
    {
      Name             = var.cpu_node_group_name
      eks_node_group   = var.cpu_node_group_name
      workload_profile = "cpu"
    }
  )

  gpu_instance_tags = merge(
    var.node_common_tags,
    var.gpu_node_tags,
    {
      Name             = var.gpu_node_group_name
      eks_node_group   = var.gpu_node_group_name
      workload_profile = "gpu"
    }
  )
}

resource "aws_eks_node_group" "cpu" {
  cluster_name    = aws_eks_cluster.tenant_cluster.name
  node_group_name = var.cpu_node_group_name
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.cpu_node_subnet_ids
  ami_type        = var.cpu_ami_type
  capacity_type   = var.cpu_capacity_type
  disk_size       = var.cpu_disk_size
  instance_types  = var.cpu_instance_types

  labels = {
    workload = "general"
    role     = "cpu"
  }

  tags = local.cpu_instance_tags

  scaling_config {
    desired_size = var.cpu_desired_size
    min_size     = var.cpu_min_size
    max_size     = var.cpu_max_size
  }

  dynamic "remote_access" {
    for_each = var.enable_cpu_node_ssh ? [1] : []
    content {
      ec2_ssh_key               = var.cpu_node_ssh_key_name
      source_security_group_ids = var.cpu_node_ssh_source_security_group_ids
    }
  }

  update_config {
    max_unavailable = 1
  }

  depends_on = [
    aws_eks_cluster.tenant_cluster
  ]
}

resource "aws_eks_node_group" "gpu" {
  count           = var.enable_gpu_node_group ? 1 : 0
  cluster_name    = aws_eks_cluster.tenant_cluster.name
  node_group_name = var.gpu_node_group_name
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.gpu_node_subnet_ids
  ami_type        = var.gpu_ami_type
  capacity_type   = var.gpu_capacity_type
  disk_size       = var.gpu_disk_size
  instance_types  = var.gpu_instance_types

  labels = {
    accelerator = "nvidia"
    role        = "gpu"
  }

  tags = local.gpu_instance_tags

  scaling_config {
    desired_size = var.gpu_desired_size
    min_size     = var.gpu_min_size
    max_size     = var.gpu_max_size
  }

  dynamic "remote_access" {
    for_each = var.enable_gpu_node_ssh ? [1] : []
    content {
      ec2_ssh_key               = var.gpu_node_ssh_key_name
      source_security_group_ids = var.gpu_node_ssh_source_security_group_ids
    }
  }

  update_config {
    max_unavailable = 1
  }

  depends_on = [
    aws_eks_cluster.tenant_cluster
  ]
}

resource "aws_autoscaling_group_tag" "cpu_instance_tags" {
  for_each = local.cpu_instance_tags

  autoscaling_group_name = one(aws_eks_node_group.cpu.resources[0].autoscaling_groups).name

  tag {
    key                 = each.key
    value               = each.value
    propagate_at_launch = true
  }
}

resource "aws_autoscaling_group_tag" "gpu_instance_tags" {
  for_each = var.enable_gpu_node_group ? local.gpu_instance_tags : {}

  autoscaling_group_name = one(aws_eks_node_group.gpu[0].resources[0].autoscaling_groups).name

  tag {
    key                 = each.key
    value               = each.value
    propagate_at_launch = true
  }
}
