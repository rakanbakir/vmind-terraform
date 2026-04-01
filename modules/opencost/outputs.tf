output "opencost_namespace" {
  description = "The namespace where OpenCost is deployed"
  value       = var.opencost_namespace
}

output "opencost_release" {
  description = "The OpenCost Helm release"
  value       = helm_release.opencost.name
}
