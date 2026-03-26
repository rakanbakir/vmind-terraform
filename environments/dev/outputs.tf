# output "Instance_IP" {
#   value = openstack_networking_floatingip_v2.myip.address
# }

output "Username" {
  value = "ubuntu"
}

# output "Cluster_Name" {
#   value = module.cluster.cluster_name
# }

# output "Cluster_API_Endpoint" {
#   value = module.cluster.cluster_api_endpoint
# }

output "Network_ID" {
  value = module.infra.network_id
}

output "Router_ID" {
  value = module.infra.router_id
}

output "Public_Subnet_ID" {
  value = module.infra.public_subnet_id
}

output "Private_Subnet_ID" {
  value = module.infra.private_subnet_id
}

output "Nginx_LoadBalancer_IP" {
  value       = module.nginx_lb.load_balancer_ip
  description = "External IP of nginx LoadBalancer (may be pending)"
}

output "Nginx_LoadBalancer_Service" {
  value       = "${module.nginx_lb.service_name} in ${module.nginx_lb.service_namespace}"
  description = "Nginx LoadBalancer service info"
}

output "Monitoring_Namespace" {
  value       = module.monitoring.kube_prometheus_stack_namespace
  description = "Namespace where monitoring stack is deployed"
}

output "Monitoring_Status" {
  value       = module.monitoring.kube_prometheus_stack_status
  description = "Status of kube-prometheus-stack Helm release"
}

output "ESO_Namespace" {
  value       = module.external_secrets_operator.namespace
  description = "Namespace where external-secrets-operator is deployed"
}

output "ESO_Status" {
  value       = module.external_secrets_operator.status
  description = "Status of external-secrets-operator Helm release"
}

output "ESO_Version" {
  value       = module.external_secrets_operator.version
  description = "Version of external-secrets-operator deployed"
}

output "Monitoring_Chart_Version" {
  value       = module.monitoring.kube_prometheus_stack_version
  description = "Version of kube-prometheus-stack Helm chart deployed"
}

output "Cert_Manager_Namespace" {
  value       = module.cert_manager.namespace
  description = "Namespace where cert-manager is deployed"
}

output "Cert_Manager_Status" {
  value       = module.cert_manager.status
  description = "Status of cert-manager Helm release"
}

output "Cert_Manager_Version" {
  value       = module.cert_manager.version
  description = "Version of cert-manager deployed"
}

output "Cert_Manager_Staging_Issuer" {
  value       = kubernetes_manifest.http_01_dev.manifest.metadata.name
  description = "Name of Let's Encrypt staging ClusterIssuer"
}

# Keycloak-Opt Outputs
output "Keycloak_Opt_Namespace" {
  value       = module.keycloak_opt.namespace
  description = "Kubernetes namespace where Keycloak-Opt is deployed"
}

output "Keycloak_Opt_Status" {
  value       = module.keycloak_opt.status
  description = "Status of Keycloak-Opt Helm release"
}

output "Keycloak_Opt_Version" {
  value       = module.keycloak_opt.version
  description = "Version of Keycloak-Opt Helm chart deployed"
}

output "Keycloak_Opt_Hostname" {
  value       = module.keycloak_opt.hostname
  description = "Hostname for accessing Keycloak-Opt"
}

# Vault Outputs
output "Vault_Namespace" {
  value       = module.vault.namespace
  description = "Kubernetes namespace where Vault is deployed"
}

output "Vault_Status" {
  value       = module.vault.status
  description = "Status of Vault Helm release"
}

output "Vault_Version" {
  value       = module.vault.version
  description = "Version of Vault Helm chart deployed"
}

output "Vault_Service_Endpoint" {
  value       = module.vault.service_endpoint
  description = "Vault service endpoint for in-cluster access"
}
