# ─── kube-prometheus-stack ───────────────────────────────────────────────────────
# Installs: Prometheus, Alertmanager, Grafana, node-exporter, kube-state-metrics
# GPU metrics are scraped automatically from the DCGM exporter ServiceMonitor
# created by the GPU Operator in helm_addons module.
resource "helm_release" "kube_prometheus_stack" {
  count = var.enabled ? 1 : 0

  name             = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  namespace        = var.namespace
  version          = var.helm_version
  create_namespace = true

  set = [
    {
      name  = "grafana.enabled"
      value = "true"
    },
    {
      name  = "grafana.adminPassword"
      value = var.grafana_admin_password
    },
    {
      name  = "grafana.grafana\\.ini.server.root_url"
      value = "%(protocol)s://%(domain)s/grafana"
    },
    {
      name  = "grafana.grafana\\.ini.server.serve_from_sub_path"
      value = "true"
    },
    {
      name  = "grafana.nodeSelector.role"
      value = "cpu"
    },
    {
      name  = "grafana.resources.requests.cpu"
      value = "50m"
    },
    {
      name  = "grafana.resources.requests.memory"
      value = "128Mi"
    },
    # ClusterIP — exposed via ALB Ingress defined in route53 module
    {
      name  = "grafana.service.type"
      value = "ClusterIP"
    },
    {
      name  = "grafana.persistence.enabled"
      value = "false"
    },
    # Auto-load dashboards from ConfigMaps (e.g. NVIDIA DCGM GPU dashboard)
    {
      name  = "grafana.sidecar.dashboards.enabled"
      value = "true"
    },
    {
      name  = "prometheus.prometheusSpec.nodeSelector.role"
      value = "cpu"
    },
    {
      name  = "prometheus.prometheusSpec.retention"
      value = "24h"
    },
    {
      name  = "prometheus.prometheusSpec.replicas"
      value = "1"
    },
    {
      name  = "prometheus.prometheusSpec.resources.requests.cpu"
      value = "100m"
    },
    {
      name  = "prometheus.prometheusSpec.resources.requests.memory"
      value = "512Mi"
    },
    {
      name  = "prometheus.prometheusSpec.storageSpec.volumeClaimTemplate.spec.storageClassName"
      value = "gp3"
    },
    {
      name  = "prometheus.prometheusSpec.storageSpec.volumeClaimTemplate.spec.resources.requests.storage"
      value = "5Gi"
    },
    {
      name  = "alertmanager.alertmanagerSpec.nodeSelector.role"
      value = "cpu"
    },
    {
      name  = "alertmanager.alertmanagerSpec.replicas"
      value = "1"
    },
    {
      name  = "alertmanager.alertmanagerSpec.resources.requests.cpu"
      value = "25m"
    },
    {
      name  = "alertmanager.alertmanagerSpec.resources.requests.memory"
      value = "128Mi"
    },
    {
      name  = "alertmanager.alertmanagerSpec.storage.volumeClaimTemplate.spec.storageClassName"
      value = "gp3"
    },
    {
      name  = "alertmanager.alertmanagerSpec.storage.volumeClaimTemplate.spec.resources.requests.storage"
      value = "2Gi"
    },
    # Allow Prometheus to scrape ServiceMonitors from ALL namespaces (GPU Operator, etc.)
    {
      name  = "prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues"
      value = "false"
    },
    {
      name  = "prometheus.prometheusSpec.podMonitorSelectorNilUsesHelmValues"
      value = "false"
    }
  ]
}
