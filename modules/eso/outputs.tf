output "namespace" {
  description = "Namespace where external-secrets-operator is deployed"
  value       = helm_release.external_secrets_operator.namespace
}

output "status" {
  description = "Status of external-secrets-operator Helm release"
  value       = helm_release.external_secrets_operator.status
}

output "version" {
  description = "Version of external-secrets-operator deployed"
  value       = helm_release.external_secrets_operator.version
}