output "namespace" {
  value       = helm_release.vault.namespace
  description = "Kubernetes namespace where Vault is deployed"
}

output "status" {
  value       = helm_release.vault.status
  description = "Status of the Vault Helm release"
}

output "version" {
  value       = helm_release.vault.version
  description = "Version of Vault Helm chart deployed"
}

output "release_name" {
  value       = helm_release.vault.name
  description = "Name of the Helm release"
}

output "service_name" {
  value       = "vault"
  description = "Vault service name in Kubernetes"
}

output "service_endpoint" {
  value       = "http://vault.${helm_release.vault.namespace}.svc.cluster.local:8200"
  description = "Vault service endpoint within the cluster"
}
