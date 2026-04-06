output "kube_prometheus_stack_namespace" {
  description = "Kubernetes namespace for kube-prometheus-stack"
  value       = helm_release.kube_prometheus_stack.namespace
}

output "kube_prometheus_stack_status" {
  description = "Status of kube-prometheus-stack Helm release"
  value       = helm_release.kube_prometheus_stack.status
}

output "kube_prometheus_stack_version" {
  description = "Helm chart version deployed"
  value       = helm_release.kube_prometheus_stack.version
}

output "kube_prometheus_stack_release" {
  description = "kube-prometheus-stack Helm release object (for use as a dependency)"
  value       = helm_release.kube_prometheus_stack
}
