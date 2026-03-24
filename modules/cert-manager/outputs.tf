output "namespace" {
  description = "Namespace where cert-manager is deployed"
  value       = helm_release.cert_manager.namespace
}

output "status" {
  description = "Status of cert-manager Helm release"
  value       = helm_release.cert_manager.status
}

output "version" {
  description = "Version of cert-manager deployed"
  value       = helm_release.cert_manager.version
}

output "staging_issuer_name" {
  description = "Name of Let's Encrypt staging ClusterIssuer (dev only)"
  value       = var.environment == "dev" ? "letsencrypt-staging" : null
}
