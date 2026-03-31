resource "aws_cloudwatch_log_group" "application" {
  count             = var.enabled ? 1 : 0
  name              = "/aws/containerinsights/${var.cluster_name}/application"
  retention_in_days = var.log_retention_in_days
}

resource "aws_cloudwatch_log_group" "host" {
  count             = var.enabled ? 1 : 0
  name              = "/aws/containerinsights/${var.cluster_name}/host"
  retention_in_days = var.log_retention_in_days
}

resource "aws_cloudwatch_log_group" "dataplane" {
  count             = var.enabled ? 1 : 0
  name              = "/aws/containerinsights/${var.cluster_name}/dataplane"
  retention_in_days = var.log_retention_in_days
}

data "aws_eks_addon_version" "cloudwatch_observability" {
  count              = var.enabled ? 1 : 0
  addon_name         = "amazon-cloudwatch-observability"
  kubernetes_version = var.kubernetes_version
  most_recent        = true
}

# ─── Wait for ALB webhook to be ready before creating CloudWatch add-on ──────────
# CloudWatch add-on install touches the ALB webhook (mservice.elbv2.k8s.aws).
# If ALB controller is not ready yet the add-on creation fails with AdmissionRequestDenied.
resource "time_sleep" "wait_for_alb_webhook" {
  count           = var.enabled ? 1 : 0
  create_duration = "60s"

  # triggered only when depends_on_addons changes (i.e. on fresh installs)
  triggers = {
    addons = var.depends_on_addons != null ? jsonencode(var.depends_on_addons) : ""
  }

  depends_on = [
    aws_cloudwatch_log_group.application,
    aws_cloudwatch_log_group.host,
    aws_cloudwatch_log_group.dataplane,
  ]
}

resource "aws_eks_addon" "cloudwatch_observability" {
  count                       = var.enabled ? 1 : 0
  cluster_name                = var.cluster_name
  addon_name                  = "amazon-cloudwatch-observability"
  addon_version               = data.aws_eks_addon_version.cloudwatch_observability[0].version
  configuration_values        = jsonencode({ dcgmExporter = { enabled = false } })
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [time_sleep.wait_for_alb_webhook]
}
