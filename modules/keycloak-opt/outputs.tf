output "namespace" {
  value       = helm_release.keycloak_opt.namespace
  description = "Kubernetes namespace where Keycloak-Opt is deployed"
}

output "status" {
  value       = helm_release.keycloak_opt.status
  description = "Status of the Keycloak-Opt Helm release"
}

output "version" {
  value       = helm_release.keycloak_opt.version
  description = "Version of Keycloak-Opt Helm chart deployed"
}

output "release_name" {
  value       = helm_release.keycloak_opt.name
  description = "Name of the Helm release"
}

output "hostname" {
  value       = var.hostname
  description = "Hostname for accessing Keycloak-Opt"
}
