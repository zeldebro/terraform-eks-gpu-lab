terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.81.0"
    }
  }
}

locals {
  cluster_role_name = coalesce(var.cluster_role_name, "${var.name_prefix}-eks-cluster-role")
  node_role_name    = coalesce(var.node_role_name, "${var.name_prefix}-eks-node-role")
  alb_role_name     = coalesce(var.alb_role_name, "${var.name_prefix}-alb-controller-role")
  oidc_issuer_host  = replace(var.oidc_provider_url, "https://", "")
}

data "aws_iam_policy_document" "cluster_assume" {
  count = var.create_cluster_role ? 1 : 0

  statement {
    effect = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_cluster" {
  count              = var.create_cluster_role ? 1 : 0
  name               = local.cluster_role_name
  assume_role_policy = data.aws_iam_policy_document.cluster_assume[0].json
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  count      = var.create_cluster_role ? 1 : 0
  role       = aws_iam_role.eks_cluster[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

data "aws_iam_policy_document" "node_assume" {
  count = var.create_node_role ? 1 : 0

  statement {
    effect = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_nodegroup" {
  count              = var.create_node_role ? 1 : 0
  name               = local.node_role_name
  assume_role_policy = data.aws_iam_policy_document.node_assume[0].json
}

resource "aws_iam_role_policy_attachment" "eks_node_base" {
  for_each = var.create_node_role ? toset([
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
  ]) : toset([])

  role       = aws_iam_role.eks_nodegroup[0].name
  policy_arn = each.value
}

# Optional SSM policy gives shell access without opening SSH to the internet.
resource "aws_iam_role_policy_attachment" "eks_node_ssm" {
  count      = var.create_node_role && var.enable_node_ssm_access ? 1 : 0
  role       = aws_iam_role.eks_nodegroup[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "eks_node_extra" {
  for_each = var.create_node_role ? toset(var.node_additional_policy_arns) : toset([])

  role       = aws_iam_role.eks_nodegroup[0].name
  policy_arn = each.value
}

data "aws_iam_policy_document" "alb_assume" {
  count = var.create_alb_controller_role ? 1 : 0

  statement {
    effect = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_issuer_host}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_issuer_host}:sub"
      values = [
        "system:serviceaccount:${var.alb_controller_namespace}:${var.alb_controller_service_account_name}"
      ]
    }
  }
}

resource "aws_iam_role" "alb_controller" {
  count              = var.create_alb_controller_role ? 1 : 0
  name               = local.alb_role_name
  assume_role_policy = data.aws_iam_policy_document.alb_assume[0].json
}

resource "aws_iam_role_policy_attachment" "alb_controller_policy" {
  count      = var.create_alb_controller_role ? 1 : 0
  role       = aws_iam_role.alb_controller[0].name
  policy_arn = var.alb_controller_policy_arn
}