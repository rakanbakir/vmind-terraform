output "minio_namespace" {
  description = "MinIO namespace"
  value       = var.namespace
}

output "minio_chart_version" {
  description = "MinIO chart version"
  value       = var.chart_version
}

output "minio_status" {
  description = "MinIO Helm release status"
  value       = helm_release.minio.status
}

output "minio_api_endpoint" {
  description = "MinIO internal API endpoint"
  value       = "http://minio.${var.namespace}.svc.cluster.local:9000"
}

output "minio_console_endpoint" {
  description = "MinIO internal Console endpoint"
  value       = "http://minio.${var.namespace}.svc.cluster.local:9090"
}
