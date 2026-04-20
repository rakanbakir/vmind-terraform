output "sonarqube_namespace" {
  description = "Namespace where SonarQube is deployed"
  value       = var.namespace
}

output "sonarqube_chart_version" {
  description = "SonarQube Helm chart version deployed"
  value       = var.chart_version
}

output "sonarqube_status" {
  description = "SonarQube Helm release status"
  value       = var.deploy_sonarqube ? helm_release.sonarqube[0].status : "not deployed"
}
