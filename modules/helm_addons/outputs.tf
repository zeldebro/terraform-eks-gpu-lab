output "alb_controller_status" {
  description = "Helm release status for ALB controller."
  value       = helm_release.alb_controller.status
}

output "alb_controller_helm_name" {
  description = "Helm release name for ALB controller."
  value       = helm_release.alb_controller.name
}

output "gpu_operator_status" {
  description = "Helm release status for NVIDIA GPU Operator."
  value       = var.enable_gpu_operator ? helm_release.gpu_operator[0].status : "disabled"
}

output "gpu_operator_helm_name" {
  description = "Helm release name for NVIDIA GPU Operator."
  value       = var.enable_gpu_operator ? helm_release.gpu_operator[0].name : null
}

output "alb_webhook_ready" {
  description = "Marker output used by other modules to depend on ALB controller being fully deployed."
  value       = helm_release.alb_controller.status
}
