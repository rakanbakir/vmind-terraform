output "harbor_namespace" {
  description = "Harbor namespace"
  value       = var.namespace
}

output "harbor_chart_version" {
  description = "Harbor chart version"
  value       = var.chart_version
}

output "harbor_endpoint" {
  description = "Harbor registry endpoint"
  value       = "https://${var.harbor_hostname}"
}

output "harbor_status" {
  description = "Harbor deployment status"
  value       = helm_release.harbor.status
}

output "harbor_service_endpoint" {
  description = "Harbor internal service endpoint"
  value       = "http://harbor.${var.namespace}.svc.cluster.local:80"
}

output "harbor_registry_endpoint" {
  description = "Harbor registry pull endpoint"
  value       = "${var.harbor_hostname}:443"
}
