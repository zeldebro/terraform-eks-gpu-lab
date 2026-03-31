output "prometheus_status" {
  description = "Helm release status for kube-prometheus-stack."
  value       = var.enabled ? helm_release.kube_prometheus_stack[0].status : "disabled"
}

output "prometheus_helm_name" {
  description = "Helm release name for kube-prometheus-stack."
  value       = var.enabled ? helm_release.kube_prometheus_stack[0].name : null
}

output "prometheus_namespace" {
  description = "Namespace where kube-prometheus-stack is deployed."
  value       = var.enabled ? helm_release.kube_prometheus_stack[0].namespace : null
}
