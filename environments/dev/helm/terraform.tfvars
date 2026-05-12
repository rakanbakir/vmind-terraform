# OpenStack Authentication
# Set these via environment variables when running terraform:
#   export TF_VAR_user_name=$OS_USERNAME
#   export TF_VAR_password=$OS_PASSWORD
#   export TF_VAR_auth_url=$OS_AUTH_URL
#   export TF_VAR_user_domain_name=$OS_USER_DOMAIN_NAME
# Or uncomment and populate below (not recommended for production):
# user_name           = ""
# password            = ""
# auth_url            = ""
# user_domain_name    = "Default"

# user_name          = ""
# password           = ""
auth_url           = "https://tr-ist-01-apigw.portvmind.com/v3"
portvmind_auth_url = "https://tr-ist-01-apigw.portvmind.com"
endpoint           = "https://tr-ist-01-apigw.portvmind.com/vke/api/v1"
user_domain_name   = "Default"

# Network Configuration
environment         = "dev"
public_subnet_cidr  = "10.0.1.0/24"
private_subnet_cidr = "10.0.10.0/24"
external_network    = "a35a0723-9600-4473-b29b-222b50e0fe10"
dns_nameservers     = ["1.1.1.1"]
master_flavor       = "fd9ee6ed-a56d-483e-98c9-1a05d634ffcb" # g1.medium (2 vCPU, 4 GB)
node_flavor         = "27214b9a-5f54-43e6-9d2c-aba341a7d41a" # g1.xlarge (4 vCPU, 16 GB)

project_id                = "4cf69f440ea046e3a62fe41c6c0505a1"
allowed_cidrs             = ["0.0.0.0/0"]
public_subnet_gateway_ip  = "10.0.1.1"
private_subnet_gateway_ip = "10.0.10.1"
cluster_api_access        = "public"
keypair_public_key_path   = "~/.ssh/id_ed25519.pub"
kubernetes_version        = "v1.35.1+rke2r1"
worker_node_min_size      = 3
worker_node_max_size      = 4
worker_node_disk_size     = 90


# Certificate Manager Configuration
acme_email                         = "rakan.bakir@ics.jo" # Email for ACME registration (Let's Encrypt)
cert_manager_enable_servicemonitor = true

# Monitoring Stack Configuration
grafana_hostname          = "grafana-dev.workspace.icsdev.net"
prometheus_storage_size   = "50Gi"
alertmanager_storage_size = "10Gi"
grafana_storage_size      = "10Gi"

# Grafana users – actual passwords are stored in Vault (secret/grafana/dev)
# The CronJob reads viewer-password directly from the grafana-vault-credentials K8s secret
grafana_users = {
  viewer = {
    password = "VAULT_MANAGED"
    role     = "Viewer"
    email    = "viewer@vmind.local"
  }
}

# Monitoring feature flags
deploy_opencost                 = true
deploy_blackbox_exporter        = true
blackbox_exporter_chart_version = "11.8.0"

# Prometheus MSTeams (set deploy_prometheus_msteams=true and provide webhook URL to enable)
deploy_prometheus_msteams      = true
prometheus_msteams_webhook_url = "https://defaultdc466238c581426aa521db08478864.5d.environment.api.powerplatform.com:443/powerautomate/automations/direct/workflows/6f179018f23c4c718c8af6f512b8da2b/triggers/manual/paths/invoke?api-version=1&sp=%2Ftriggers%2Fmanual%2Frun&sv=1.0&sig=6tgqFIfaH8Tm9ckoDVMwqT2A0o8S4JFxIBfGLQLTzvM"
cert_issuer                    = "http-01-dev"
default_timezone               = "UTC"
storage_class                  = "csi-cinder-sc-retain" # OpenStack Cinder storage class with Retain policy (safer)

# ArgoCD Configuration
argocd_namespace         = "argocd"
argocd_enable_deployment = true
argocd_hostname          = "argocd-dev.workspace.icsdev.net"
argocd_admin_password    = "changeme-argocd" # Change this securely in production
argocd_chart_version     = "7.3.4"
enable_argocd_monitoring = true

# Harbor Container Registry Configuration
harbor_namespace         = "harbor"
harbor_enable_deployment = true
harbor_chart_version     = "1.15.0"
harbor_hostname          = "registry-dev.workspace.icsdev.net"
# harbor_admin_password = ""  # managed by Vault at secret/harbor/dev → HARBOR_ADMIN_PASSWORD
harbor_storage_size   = "80Gi"
harbor_enable_ingress = true
harbor_cpu_request    = "30m"
harbor_cpu_limit      = "500m"
harbor_memory_request = "112Mi"
harbor_memory_limit   = "256Mi"

# Jenkins Configuration
jenkins_namespace         = "jenkins"
jenkins_chart_version     = "5.8.101"
jenkins_enable_deployment = true
jenkins_service_type      = "ClusterIP"
jenkins_enable_ingress    = true
jenkins_hostname          = "jenkins-dev.workspace.icsdev.net"
jenkins_admin_username    = "admin"
# jenkins_admin_password = ""  # managed by Vault at secret/jenkins/dev → admin_password
jenkins_cpu_limit             = "1000m"
jenkins_cpu_request           = "200m"
jenkins_memory_limit          = "2Gi"
jenkins_memory_request        = "1Gi"
jenkins_storage_size          = "20Gi"
jenkins_enable_servicemonitor = true

# Keycloak-Opt Configuration
keycloak_opt_namespace      = "keycloak-opt"
keycloak_opt_chart_version  = "0.13.6"
keycloak_opt_admin_username = "admin"
# keycloak_opt_admin_password      = ""  # managed by Vault at secret/keycloak/dev → admin_password
keycloak_opt_production_mode  = false
keycloak_opt_service_type     = "ClusterIP"
keycloak_opt_enable_ingress   = true
keycloak_opt_hostname         = "keycloak-dev.workspace.icsdev.net"
keycloak_opt_cpu_limit        = "500m"
keycloak_opt_cpu_request      = "100m"
keycloak_opt_memory_limit     = "768Mi"
keycloak_opt_memory_request   = "600Mi"
keycloak_opt_replicas         = 1
keycloak_opt_postgres_enabled = true
# keycloak_opt_postgres_password   = ""  # managed by Vault at secret/keycloak/dev → postgres_password
keycloak_opt_postgres_storage_size   = "10Gi"
keycloak_opt_persistence_size        = "10Gi"
keycloak_opt_enable_metrics          = true
keycloak_opt_enable_servicemonitor   = false
keycloak_opt_postgres_backup_enabled = true
# Vault Configuration
vault_namespace             = "vault"
vault_chart_version         = "0.31.0"
vault_enable_ui             = true
vault_storage_size          = "10Gi"
vault_cpu_limit             = "250m"
vault_cpu_request           = "100m"
vault_memory_limit          = "256Mi"
vault_memory_request        = "160Mi"
vault_ha_replicas           = 1 # Set to 3 or more for HA in production
vault_service_type          = "ClusterIP"
vault_enable_servicemonitor = false
vault_storage_class         = "csi-cinder-sc-retain" # OpenStack Cinder storage class with Retain policy (safer)
vault_enable_ingress        = true
vault_hostname              = "vault-dev.workspace.icsdev.net"
vault_ha_enabled            = true

# OpenCost
opencost_enable_ingress = false
opencost_hostname       = "opencost-dev.workspace.icsdev.net"
opencost_memory_request = "100Mi"
opencost_memory_limit   = "100Mi"
opencost_cpu_request    = "10m"
opencost_cpu_limit      = "100m"

# Loki Log Aggregation + Promtail
loki_deploy_loki            = true
loki_deploy_promtail        = true
loki_namespace              = "loki"
loki_chart_version          = "6.18.0"
loki_promtail_chart_version = "6.16.6"
loki_storage_size           = "50Gi"
loki_cpu_request            = "20m"
loki_cpu_limit              = "100m"
loki_memory_request         = "256Mi"
loki_memory_limit           = "512Mi"
coredns_resolver            = "10.43.0.10"
# MinIO Configuration (S3-compatible object storage)
minio_namespace         = "minio"
minio_enable_deployment = true
minio_chart_version     = "0.11.0"
minio_root_user         = "admin"
# minio root_password is managed by Vault at secret/minio/dev → root_password
minio_storage_size           = "10Gi"
minio_enable_ingress         = true
minio_enable_console_ingress = true
minio_hostname               = "minio-dev.workspace.icsdev.net"
minio_console_hostname       = "minio-console-dev.workspace.icsdev.net"
minio_cpu_request            = "50m"
minio_cpu_limit              = "300m"
minio_memory_request         = "256Mi"
minio_memory_limit           = "512Mi"
minio_default_buckets        = ""

# Redis Configuration
# Password is managed by Vault at secret/redis/dev → password key
# Vault command: vault kv put secret/redis/dev password="<redis-password>"
redis_enable_deployment     = false
redis_namespace             = "redis"
redis_chart_version         = "23.1.3"
redis_replica_count         = 1
redis_persistence_enabled   = true
redis_persistence_size      = "8Gi"
redis_cpu_request           = "100m"
redis_cpu_limit             = "250m"
redis_memory_request        = "128Mi"
redis_memory_limit          = "256Mi"
redis_enable_metrics        = true
redis_enable_servicemonitor = false

# ============================================================================
# SonarQube Configuration
# ============================================================================
# Admin password is managed by Vault at secret/sonarqube/dev → SONARQUBE_ADMIN_PASSWORD
# Vault command: vault kv put secret/sonarqube/dev SONARQUBE_ADMIN_PASSWORD="<password>"
deploy_sonarqube                      = false
sonarqube_namespace                   = "sonarqube"
sonarqube_chart_version               = "2025.6.0"
sonarqube_hostname                    = "sonarqube-dev.workspace.icsdev.net"
sonarqube_enable_ingress              = true
sonarqube_admin_username              = "admin"
sonarqube_monitoring_passcode         = "sonarqube-dev-monitoring-2024"
sonarqube_cpu_request                 = "100m"
sonarqube_memory_request              = "1700Mi"
sonarqube_cpu_limit                   = "1"
sonarqube_memory_limit                = "2Gi"
sonarqube_persistence_size            = "3Gi"
sonarqube_postgresql_cpu_request      = "50m"
sonarqube_postgresql_memory_request   = "128Mi"
sonarqube_postgresql_cpu_limit        = "200m"
sonarqube_postgresql_memory_limit     = "256Mi"
sonarqube_postgresql_persistence_size = "2Gi"
sonarqube_postgres_backup_enabled     = true

# ── Vault backup ──────────────────────────────────────────────────────────────
# Before enabling: create the vault-snapshot-token secret manually:
#   vault policy write vault-snapshot - <<EOF
#   path "sys/storage/raft/snapshot" { capabilities = ["read"] }
#   EOF
#   TOKEN=$(vault token create -policy=vault-snapshot -period=768h -format=json | jq -r .auth.client_token)
#   kubectl -n vault create secret generic vault-snapshot-token --from-literal=token=$TOKEN
vault_backup_enabled = true

# NOTE:
# # 1. Create a Vault policy + token
# vault policy write vault-snapshot - <<EOF
# path "sys/storage/raft/snapshot" { capabilities = ["read"] }
# EOF
# TOKEN=$(vault token create -policy=vault-snapshot -period=768h -format=json | jq -r .auth.client_token)

# # 2. Store it in Kubernetes
# kubectl -n vault create secret generic vault-snapshot-token --from-literal=token=$TOKEN

# # 3. Add swift_container_vault key to Swift Vault path (if not already there)
# vault kv patch secret/swift-backup swift_container_vault=<your-swift-container>