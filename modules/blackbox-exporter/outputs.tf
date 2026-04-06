output "blackbox_exporter_release" {
  description = "Blackbox Exporter Helm release object (for use as a dependency)"
  value       = var.deploy_blackbox_exporter ? helm_release.blackbox_exporter[0] : null
}
