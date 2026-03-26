module "infra" {
  source              = "../../modules/infra"
  environment         = var.environment
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  external_network    = var.external_network
  dns_nameservers     = var.dns_nameservers
}

# Local values
locals {
  cluster_name = "vmind-${var.environment}"
  common_tags = {
    Environment = var.environment
    Project     = "vmind"
    ManagedBy   = "terraform"
  }
}

# Nginx LoadBalancer for ingress
module "nginx_lb" {
  source = "../../modules/nginx-lb"

  namespace     = "kube-system"
  service_name  = "rke2-ingress-nginx-controller-lb"
  instance_name = "rke2-ingress-nginx"
  helm_chart    = "rke2-ingress-nginx"
}

# # ArgoCD module
# module "argocd" {
#   source      = "../../modules/argocd"
#   namespace   = "argocd"
#   values_file = "../../helm_values/argocd-values.yaml"
# }

# ArgoCD module for GitOps deployments
module "argocd" {
  source         = "../../modules/argocd"
  namespace      = var.argocd_namespace
  values_file    = "../../helm_values/argocd-values.yaml"
  argocd_version = var.argocd_chart_version
}

# Monitoring stack module (Prometheus + Grafana + AlertManager)
module "monitoring" {
  source                    = "../../modules/monitoring"
  namespace                 = "monitoring"
  values_file               = "../../helm_values/kube-prometheus-stack.yaml"
  environment               = var.environment
  cluster_name              = local.cluster_name
  grafana_hostname          = var.grafana_hostname
  prometheus_storage_size   = var.prometheus_storage_size
  alertmanager_storage_size = var.alertmanager_storage_size
  grafana_storage_size      = var.grafana_storage_size
  storage_class             = var.storage_class
  ingress_class             = "nginx"
  cert_issuer               = var.cert_issuer
  default_timezone          = var.default_timezone
}

# Cert-manager module for certificate management
module "cert_manager" {
  source               = "../../modules/cert-manager"
  namespace            = "cert-manager"
  values_file          = "../../helm_values/cert-manager-values.yaml"
  cert_manager_version = var.cert_manager_version
  acme_email           = var.acme_email
  environment          = var.environment
}

# External Secrets Operator module for secrets management
module "external_secrets_operator" {
  source = "../../modules/eso"

  cluster_name      = local.cluster_name
  namespace         = var.external_secrets_operator_namespace
  chart_version     = var.external_secrets_operator_chart_version
  deploy_monitoring = true
  environment       = var.environment
  common_tags       = local.common_tags
  helm_values_path  = "${path.module}/../../helm_values/external-secrets-operator.yaml"
}

# Keycloak-Opt module for identity management
module "keycloak_opt" {
  source = "../../modules/keycloak-opt"

  namespace                  = var.keycloak_opt_namespace
  values_file                = "../../helm_values/keycloak-opt.yaml"
  keycloak_opt_chart_version = var.keycloak_opt_chart_version
  admin_username             = var.keycloak_opt_admin_username
  admin_password             = var.keycloak_opt_admin_password
  production_mode            = var.keycloak_opt_production_mode
  service_type               = var.keycloak_opt_service_type
  enable_ingress             = var.keycloak_opt_enable_ingress
  hostname                   = var.keycloak_opt_hostname
  cpu_limit                  = var.keycloak_opt_cpu_limit
  cpu_request                = var.keycloak_opt_cpu_request
  memory_limit               = var.keycloak_opt_memory_limit
  memory_request             = var.keycloak_opt_memory_request
  replicas                   = var.keycloak_opt_replicas
  storage_class              = var.storage_class
  postgres_enabled           = var.keycloak_opt_postgres_enabled
  postgres_password          = var.keycloak_opt_postgres_password
  postgres_storage_size      = var.keycloak_opt_postgres_storage_size
  persistence_size           = var.keycloak_opt_persistence_size
  enable_metrics             = var.keycloak_opt_enable_metrics
  enable_servicemonitor      = var.keycloak_opt_enable_servicemonitor
}

# Vault module for secrets management
module "vault" {
  source = "../../modules/vault"

  namespace             = var.vault_namespace
  values_file           = "../../helm_values/vault.yaml"
  vault_chart_version   = var.vault_chart_version
  environment           = var.environment
  cluster_name          = local.cluster_name
  vault_image_tag       = "1.20.4"
  enable_ui             = var.vault_enable_ui
  storage_size          = var.vault_storage_size
  storage_class         = var.storage_class
  cpu_limit             = var.vault_cpu_limit
  cpu_request           = var.vault_cpu_request
  memory_limit          = var.vault_memory_limit
  memory_request        = var.vault_memory_request
  ha_replicas           = var.vault_ha_replicas
  service_type          = var.vault_service_type
  enable_servicemonitor = var.vault_enable_servicemonitor
  vault_enable_ingress  = var.vault_enable_ingress
  vault_hostname        = var.vault_hostname
}

# Jenkins module for CI/CD
module "jenkins" {
  source                 = "../../modules/jenkins"
  count                  = var.jenkins_enable_deployment ? 1 : 0
  namespace              = var.jenkins_namespace
  values_file            = "../../helm_values/jenkins.yaml"
  jenkins_chart_version  = var.jenkins_chart_version
  jenkins_service_type   = var.jenkins_service_type
  jenkins_enable_ingress = var.jenkins_enable_ingress
  jenkins_hostname       = var.jenkins_hostname
  jenkins_admin_username = var.jenkins_admin_username
  jenkins_admin_password = var.jenkins_admin_password
  jenkins_cpu_limit      = var.jenkins_cpu_limit
  jenkins_cpu_request    = var.jenkins_cpu_request
  jenkins_memory_limit   = var.jenkins_memory_limit
  jenkins_memory_request = var.jenkins_memory_request
  storage_class          = var.storage_class
  storage_size           = var.jenkins_storage_size
  cert_issuer            = var.cert_issuer
  ingress_class          = "nginx"
  environment            = var.environment
  enable_jenkins_viewer  = var.jenkins_enable_viewer
  jenkins_site_name      = var.jenkins_site_name
  jenkins_webhook_url    = var.jenkins_webhook_url
  redis_password         = var.jenkins_redis_password
}

# Harbor module for container image registry
module "harbor" {
  source          = "../../modules/harbor"
  count           = var.harbor_enable_deployment ? 1 : 0
  namespace       = var.harbor_namespace
  values_file     = "../../helm_values/harbor.yaml"
  chart_version   = var.harbor_chart_version
  harbor_hostname = var.harbor_hostname
  admin_password  = var.harbor_admin_password
  environment     = var.environment
  storage_class   = var.storage_class
  storage_size    = var.harbor_storage_size
  cert_issuer     = var.cert_issuer
  enable_ingress  = var.harbor_enable_ingress
  ingress_class   = "nginx"
}
