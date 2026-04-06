output "loki_namespace" {
  description = "Namespace where Loki is deployed"
  value       = var.loki_namespace
}

output "loki_release" {
  description = "Loki Helm release object (for use as a dependency)"
  value       = var.deploy_loki ? helm_release.loki[0] : null
}

output "promtail_release" {
  description = "Promtail Helm release object (for use as a dependency)"
  value       = var.deploy_promtail ? helm_release.promtail[0] : null
}
