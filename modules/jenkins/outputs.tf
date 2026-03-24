output "jenkins_namespace" {
  description = "Kubernetes namespace for Jenkins"
  value       = helm_release.jenkins.namespace
}

output "jenkins_status" {
  description = "Jenkins Helm release status"
  value       = helm_release.jenkins.status
}

output "jenkins_version" {
  description = "Jenkins chart version deployed"
  value       = helm_release.jenkins.version
}

output "jenkins_service_endpoint" {
  description = "Jenkins service endpoint"
  value       = "http://jenkins.${helm_release.jenkins.namespace}.svc.cluster.local:8080"
}

output "jenkins_agents_namespace" {
  description = "Kubernetes namespace for Jenkins build agents"
  value       = kubernetes_namespace.jenkins_agents.metadata[0].name
}

output "jenkins_hostname" {
  description = "Jenkins hostname from ingress (if enabled)"
  value       = "jenkins.${var.namespace}.svc.cluster.local"
}
