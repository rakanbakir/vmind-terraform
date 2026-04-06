output "argocd_release_name" {
  value = helm_release.argocd.name
}

output "argocd_release" {
  description = "ArgoCD Helm release object (for use as a dependency)"
  value       = helm_release.argocd
}

output "argocd_namespace" {
  value = helm_release.argocd.namespace
}

output "argocd_version" {
  value = helm_release.argocd.version
}