output "secret_name" {
  description = "Name of the K8s Secret created by ESO in the target namespace."
  value       = var.target_secret_name
}

output "secret_store_name" {
  description = "Name of the ESO ClusterSecretStore created for this service."
  value       = var.enabled ? "${var.service_name}-vault-store" : ""
}

output "vault_policy_name" {
  description = "Name of the Vault policy created for this service."
  value       = var.enabled ? vault_policy.this[0].name : ""
}
