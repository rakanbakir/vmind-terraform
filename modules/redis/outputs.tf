output "redis_namespace" {
  description = "Kubernetes namespace where Redis is deployed"
  value       = kubernetes_namespace.redis.metadata[0].name
}

output "redis_chart_version" {
  description = "Deployed Redis Helm chart version"
  value       = helm_release.redis.version
}

output "redis_release_status" {
  description = "Helm release status"
  value       = helm_release.redis.status
}

output "redis_master_endpoint" {
  description = "Redis master in-cluster endpoint"
  value       = "redis-master.${var.namespace}.svc.cluster.local:6379"
}

output "redis_replica_endpoint" {
  description = "Redis replica in-cluster endpoint (read-only)"
  value       = "redis-replicas.${var.namespace}.svc.cluster.local:6379"
}
