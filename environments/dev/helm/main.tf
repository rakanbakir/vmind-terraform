data "terraform_remote_state" "global" {
  backend = "s3"
  config = {
    bucket                      = "vmind-terraform-state"
    key                         = "dev/global/terraform.tfstate"
    region                      = "tr-ist-01"
    endpoint                    = "https://pvos-tr-ist-01.portvmind.com"
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    force_path_style            = true
    insecure                    = true
  }
}

locals {
  cluster_name = data.terraform_remote_state.global.outputs.cluster_name
  common_tags = {
    Environment = var.environment
    Project     = "vmind"
    ManagedBy   = "terraform"
  }
}

module "cert_manager" {
  source                = "../../../modules/cert-manager"
  namespace             = "cert-manager"
  values_file           = "../../../helm_values/cert-manager-values.yaml"
  cert_manager_version  = var.cert_manager_version
  acme_email            = var.acme_email
  environment           = var.environment
  ingress_class         = "nginx"
  enable_servicemonitor = var.cert_manager_enable_servicemonitor
}

# Nginx LoadBalancer for ingress
module "nginx_lb" {
  source = "../../../modules/nginx-lb"

  namespace                   = "kube-system"
  service_name                = "rke2-ingress-nginx-controller-lb"
  instance_name               = "rke2-ingress-nginx"
  helm_chart                  = "rke2-ingress-nginx"
  enable_service_monitor      = true
  prometheus_stack_dependency = module.monitoring.kube_prometheus_stack_release
}

# Monitoring stack module (Prometheus + Grafana + AlertManager)
module "monitoring" {
  source                    = "../../../modules/monitoring"
  namespace                 = "monitoring"
  values_file               = "../../../helm_values/kube-prometheus-stack.yaml"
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

  # Feature flags — dashboard ConfigMaps are only created when the component is deployed
  deploy_opencost              = var.deploy_opencost
  deploy_blackbox_exporter     = var.deploy_blackbox_exporter
  blackbox_exporter_dependency = module.blackbox_exporter.blackbox_exporter_release

  # Grafana users
  grafana_users                   = var.grafana_users
  grafana_viewer_cronjob_schedule = var.grafana_viewer_cronjob_schedule

  # Prometheus MSTeams
  deploy_prometheus_msteams      = var.deploy_prometheus_msteams
  prometheus_msteams_webhook_url = var.prometheus_msteams_webhook_url
}

# ArgoCD module for GitOps deployments
module "argocd" {
  source                      = "../../../modules/argocd"
  namespace                   = var.argocd_namespace
  values_file                 = "../../../helm_values/argocd-values.yaml"
  argocd_version              = var.argocd_chart_version
  argocd_hostname             = var.argocd_hostname
  cert_issuer                 = var.cert_issuer
  enable_argocd_monitoring    = var.enable_argocd_monitoring
  prometheus_stack_dependency = module.monitoring.kube_prometheus_stack_release
}

# Pre-create the harbor namespace so ESO ExternalSecrets can be provisioned
# before Helm installs (ESO needs the namespace to exist to create secrets in it).
resource "kubernetes_namespace" "harbor" {
  count = var.harbor_enable_deployment ? 1 : 0
  metadata {
    name = var.harbor_namespace
  }
}

# Harbor module for container image registry
# Admin password is read directly from Vault at apply time
data "vault_kv_secret_v2" "harbor" {
  mount = "secret"
  name  = "harbor/${var.environment}"
}

module "harbor" {
  source                  = "../../../modules/harbor"
  count                   = var.harbor_enable_deployment ? 1 : 0
  namespace               = var.harbor_namespace
  values_file             = "../../../helm_values/harbor.yaml"
  chart_version           = var.harbor_chart_version
  harbor_hostname         = var.harbor_hostname
  admin_password          = data.vault_kv_secret_v2.harbor.data["HARBOR_ADMIN_PASSWORD"]
  environment             = var.environment
  storage_class           = var.storage_class
  storage_size            = var.harbor_storage_size
  cert_issuer             = var.cert_issuer
  enable_ingress          = var.harbor_enable_ingress
  ingress_class           = "nginx"
  cpu_request             = var.harbor_cpu_request
  cpu_limit               = var.harbor_cpu_limit
  memory_request          = var.harbor_memory_request
  memory_limit            = var.harbor_memory_limit
  skip_namespace_creation = true

  # Ensure ESO pre-creates harbor-database secret with the correct Vault password
  # before Helm installs, so PostgreSQL initializes with the right password.
  depends_on = [module.harbor_database_vault, kubernetes_namespace.harbor]
}

# Jenkins module for CI/CD
# Admin password is read directly from Vault at apply time
data "vault_kv_secret_v2" "jenkins" {
  mount = "secret"
  name  = "jenkins/${var.environment}"
}

module "jenkins" {
  source                      = "../../../modules/jenkins"
  count                       = var.jenkins_enable_deployment ? 1 : 0
  namespace                   = var.jenkins_namespace
  values_file                 = "../../../helm_values/jenkins.yaml"
  jenkins_chart_version       = var.jenkins_chart_version
  jenkins_service_type        = var.jenkins_service_type
  jenkins_enable_ingress      = var.jenkins_enable_ingress
  jenkins_hostname            = var.jenkins_hostname
  jenkins_admin_username      = var.jenkins_admin_username
  jenkins_admin_password      = data.vault_kv_secret_v2.jenkins.data["admin_password"]
  jenkins_cpu_limit           = var.jenkins_cpu_limit
  jenkins_cpu_request         = var.jenkins_cpu_request
  jenkins_memory_limit        = var.jenkins_memory_limit
  jenkins_memory_request      = var.jenkins_memory_request
  storage_class               = var.storage_class
  storage_size                = var.jenkins_storage_size
  cert_issuer                 = var.cert_issuer
  ingress_class               = "nginx"
  environment                 = var.environment
  enable_jenkins_viewer       = var.jenkins_enable_viewer
  jenkins_site_name           = var.jenkins_site_name
  jenkins_webhook_url         = var.jenkins_webhook_url
  redis_password              = var.jenkins_redis_password
  enable_servicemonitor       = var.jenkins_enable_servicemonitor
  prometheus_stack_dependency = module.monitoring.kube_prometheus_stack_release
}

# External Secrets Operator module for secrets management
module "external_secrets_operator" {
  source = "../../../modules/eso"

  cluster_name      = local.cluster_name
  namespace         = var.external_secrets_operator_namespace
  chart_version     = var.external_secrets_operator_chart_version
  deploy_monitoring = true
  environment       = var.environment
  common_tags       = local.common_tags
  helm_values_path  = "${path.module}/../../../helm_values/external-secrets-operator.yaml"
}
# Keycloak-Opt module for identity management
# Passwords are read directly from Vault at apply time
data "vault_kv_secret_v2" "keycloak" {
  mount = "secret"
  name  = "keycloak/${var.environment}"
}

module "keycloak_opt" {
  source = "../../../modules/keycloak-opt"

  namespace                  = var.keycloak_opt_namespace
  values_file                = "../../../helm_values/keycloak-opt.yaml"
  keycloak_opt_chart_version = var.keycloak_opt_chart_version
  admin_username             = var.keycloak_opt_admin_username
  admin_password             = data.vault_kv_secret_v2.keycloak.data["admin_password"]
  production_mode            = var.keycloak_opt_production_mode
  service_type               = var.keycloak_opt_service_type
  enable_ingress             = var.keycloak_opt_enable_ingress
  hostname                   = var.keycloak_opt_hostname
  cert_issuer                = var.cert_issuer
  cpu_limit                  = var.keycloak_opt_cpu_limit
  cpu_request                = var.keycloak_opt_cpu_request
  memory_limit               = var.keycloak_opt_memory_limit
  memory_request             = var.keycloak_opt_memory_request
  replicas                   = var.keycloak_opt_replicas
  storage_class              = var.storage_class
  postgres_enabled           = var.keycloak_opt_postgres_enabled
  postgres_password          = data.vault_kv_secret_v2.keycloak.data["postgres_password"]
  postgres_storage_size      = var.keycloak_opt_postgres_storage_size
  persistence_size           = var.keycloak_opt_persistence_size
  enable_metrics             = var.keycloak_opt_enable_metrics
  enable_servicemonitor      = var.keycloak_opt_enable_servicemonitor
  postgres_backup_enabled    = var.keycloak_opt_postgres_backup_enabled
}

# MinIO module for S3-compatible object storage
# Credentials are read directly from Vault at apply time
data "vault_kv_secret_v2" "minio" {
  mount = "secret"
  name  = "minio/${var.environment}"
}

module "minio" {
  source = "../../../modules/minio"
  count  = var.minio_enable_deployment ? 1 : 0

  namespace              = var.minio_namespace
  values_file            = "../../../helm_values/minio.yaml"
  chart_version          = var.minio_chart_version
  root_user              = var.minio_root_user
  root_password          = data.vault_kv_secret_v2.minio.data["root_password"]
  environment            = var.environment
  storage_class          = var.storage_class
  storage_size           = var.minio_storage_size
  enable_ingress         = var.minio_enable_ingress
  enable_console_ingress = var.minio_enable_console_ingress
  minio_hostname         = var.minio_hostname
  minio_console_hostname = var.minio_console_hostname
  ingress_class          = "nginx"
  cert_issuer            = var.cert_issuer
  cpu_request            = var.minio_cpu_request
  cpu_limit              = var.minio_cpu_limit
  memory_request         = var.minio_memory_request
  memory_limit           = var.minio_memory_limit
  default_buckets        = var.minio_default_buckets
}

# Loki log aggregation + Promtail log shipper
module "loki" {
  source = "../../../modules/loki"

  deploy_loki            = var.loki_deploy_loki
  deploy_promtail        = var.loki_deploy_promtail
  loki_namespace         = var.loki_namespace
  loki_chart_version     = var.loki_chart_version
  loki_values_file       = "../../../helm_values/loki.yaml"
  promtail_values_file   = "../../../helm_values/promtail.yaml"
  promtail_namespace     = var.loki_namespace
  promtail_chart_version = var.loki_promtail_chart_version
  loki_storage_size      = var.loki_storage_size
  loki_storage_class     = var.storage_class
  loki_cpu_request       = var.loki_cpu_request
  loki_cpu_limit         = var.loki_cpu_limit
  loki_memory_request    = var.loki_memory_request
  loki_memory_limit      = var.loki_memory_limit
  coredns_resolver       = var.coredns_resolver

  deploy_kube_prometheus_stack = true
  monitoring_dependency        = module.monitoring.kube_prometheus_stack_release
}

# Blackbox Exporter module for endpoint and SSL probing
module "blackbox_exporter" {
  source = "../../../modules/blackbox-exporter"

  namespace                       = "monitoring"
  deploy_blackbox_exporter        = var.deploy_blackbox_exporter
  blackbox_exporter_chart_version = var.blackbox_exporter_chart_version
  prometheus_stack_dependency     = module.monitoring.kube_prometheus_stack_release
}

# Redis cache server
module "redis" {
  source = "../../../modules/redis"
  count  = var.redis_enable_deployment ? 1 : 0

  namespace                   = var.redis_namespace
  values_file                 = "../../../helm_values/redis.yaml"
  chart_version               = var.redis_chart_version
  environment                 = var.environment
  auth_enabled                = true
  persistence_enabled         = var.redis_persistence_enabled
  persistence_size            = var.redis_persistence_size
  storage_class               = var.storage_class
  replica_count               = var.redis_replica_count
  memory_limit                = var.redis_memory_limit
  cpu_limit                   = var.redis_cpu_limit
  memory_request              = var.redis_memory_request
  cpu_request                 = var.redis_cpu_request
  enable_metrics              = var.redis_enable_metrics
  enable_servicemonitor       = var.redis_enable_servicemonitor
  prometheus_stack_dependency = module.monitoring.kube_prometheus_stack_release

  # ESO must create redis-vault-credentials secret before Helm deploys Redis
  depends_on = [module.redis_vault]
}

# Vault module for secrets management
module "vault" {
  source = "../../../modules/vault"

  namespace             = var.vault_namespace
  values_file           = "../../../helm_values/vault.yaml"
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
  vault_ha_enabled      = var.vault_ha_enabled

  # Backup
  vault_backup_enabled  = var.vault_backup_enabled

}

# ============================================================================
# Developer Database Access - academy-platform-dev
# ============================================================================
module "dev_db_access_academy" {
  source             = "../../../modules/dev-db-access"
  developer_username = "backenddeveloper"
  namespace          = "academy-platform-dev"
}

# ============================================================================
# SonarQube — Code Quality & Security
# ============================================================================
# Pre-create the sonarqube namespace so ESO ExternalSecrets can be provisioned
# before Helm installs (same pattern as harbor namespace).
resource "kubernetes_namespace" "sonarqube" {
  count = var.deploy_sonarqube ? 1 : 0
  metadata {
    name = var.sonarqube_namespace
  }
}

module "sonarqube" {
  source                  = "../../../modules/sonarqube"
  count                   = var.deploy_sonarqube ? 1 : 0
  deploy_sonarqube        = var.deploy_sonarqube
  skip_namespace_creation = true
  namespace               = var.sonarqube_namespace
  values_file             = "../../../helm_values/sonarqube.yaml"
  chart_version           = var.sonarqube_chart_version
  environment             = var.environment

  # Ingress
  hostname       = var.sonarqube_hostname
  enable_ingress = var.sonarqube_enable_ingress
  cert_issuer    = var.cert_issuer

  # Credentials
  admin_username      = var.sonarqube_admin_username
  monitoring_passcode = var.sonarqube_monitoring_passcode

  # Storage
  storage_class = var.storage_class

  # Resource sizing
  cpu_request      = var.sonarqube_cpu_request
  memory_request   = var.sonarqube_memory_request
  cpu_limit        = var.sonarqube_cpu_limit
  memory_limit     = var.sonarqube_memory_limit
  persistence_size = var.sonarqube_persistence_size

  # Embedded PostgreSQL
  postgresql_cpu_request      = var.sonarqube_postgresql_cpu_request
  postgresql_memory_request   = var.sonarqube_postgresql_memory_request
  postgresql_cpu_limit        = var.sonarqube_postgresql_cpu_limit
  postgresql_memory_limit     = var.sonarqube_postgresql_memory_limit
  postgresql_persistence_size = var.sonarqube_postgresql_persistence_size

  postgres_backup_enabled  = var.sonarqube_postgres_backup_enabled
  postgres_backup_schedule = var.sonarqube_postgres_backup_schedule

  depends_on = [module.sonarqube_vault, kubernetes_namespace.sonarqube]
}