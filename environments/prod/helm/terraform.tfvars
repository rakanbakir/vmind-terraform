# Prod Environment Configuration
environment = "prod"

# Certificate Manager Configuration
acme_email                         = "rakan.bakri@ics.jo" # Update with your email
cert_manager_enable_servicemonitor = true

# Monitoring Stack Configuration
grafana_hostname          = "grafana-prod.workspace.icsdev.net" # Update with your domain
prometheus_storage_size   = "10Gi"                              # Reduced for smaller cluster
alertmanager_storage_size = "5Gi"                               # Reduced
grafana_storage_size      = "10Gi"                              # Matches existing PVC capacity
storage_class             = "microk8s-hostpath"                 # Correct storage class for microk8s
cert_issuer               = "http-01-prod"                      # Update as needed
cluster_issuer            = "http-01-prod"
default_timezone          = "UTC"

# ArgoCD Configuration
argocd_namespace         = "argocd"
argocd_hostname          = "argocd-prod.workspace.icsdev.net" # Update with your domain
argocd_chart_version     = "7.3.4"
enable_argocd_monitoring = true

# Loki Log Aggregation + Promtail
loki_deploy_loki            = true
loki_deploy_promtail        = true
loki_namespace              = "loki"
loki_chart_version          = "6.18.0"
loki_promtail_chart_version = "6.16.6"
loki_storage_size           = "50Gi"
loki_cpu_request            = "200m"
loki_cpu_limit              = "500m"
loki_memory_request         = "256Mi"
loki_memory_limit           = "512Mi"
coredns_resolver            = "10.152.183.10"  # MicroK8s CoreDNS — change to 10.43.0.10 for k3s/RKE2
# Harbor Configuration
harbor_enable_deployment = true # Enable Harbor deployment
harbor_hostname          = "registry-prod.workspace.icsdev.net"
# harbor admin password is managed entirely by ESO → Vault secret/harbor/prod → K8s secret harbor-vault-credentials
# No harbor_admin_password variable needed here — the harbor module does not use it
harbor_storage_size      = "20Gi" # Reduced

# Jenkins Configuration
# jenkins_enable_deployment = false     # Disable for now
# jenkins_chart_version     = "5.8.101" # Use same version as dev
# jenkins_hostname          = "jenkins-prod.yourdomain.com"
# jenkins_admin_username    = "admin"
# jenkins_admin_password    = "changeme-jenkins"
# jenkins_storage_size      = "20Gi" # Reduced

jenkins_namespace         = "jenkins"
jenkins_chart_version     = "5.8.101"
jenkins_enable_deployment = true
jenkins_service_type      = "ClusterIP"
jenkins_enable_ingress    = true
jenkins_hostname          = "jenkins-prod.workspace.icsdev.net"
# jenkins credentials managed by ESO → Vault secret/jenkins/prod → jenkins-vault-credentials
# jenkins_admin_password = ""  # managed by Vault at secret/jenkins/prod → admin_password
jenkins_cpu_limit             = "2000m"
jenkins_cpu_request           = "1000m"
jenkins_memory_limit          = "2Gi"
jenkins_memory_request        = "1Gi"
jenkins_storage_size          = "20Gi"
jenkins_enable_servicemonitor = true

# Keycloak Configuration
keycloak_opt_chart_version     = "0.13.6"  # Chart version for Keycloak app 26.5.2
keycloak_opt_hostname          = "keycloak-prod.workspace.icsdev.net"
keycloak_opt_admin_username    = "admin"
# keycloak admin + postgres passwords managed by ESO → Vault secret/keycloak/prod
# keycloak_opt_admin_password    = ""  # sourced from keycloak-vault-credentials
# keycloak_opt_postgres_password = ""  # sourced from keycloak-vault-credentials
keycloak_opt_storage_class     = "microk8s-hostpath"

# MinIO Configuration
minio_enable_deployment = true # Enable MinIO deployment
minio_hostname          = "minio-prod.workspace.icsdev.net"
minio_console_hostname  = "minio-console-prod.workspace.icsdev.net"
# minio credentials managed by ESO → Vault secret/minio/prod → minio-vault-credentials
# minio_root_user     = ""  # sourced from minio-vault-credentials
# minio_root_password = ""  # sourced from minio-vault-credentials

# SonarQube Configuration
deploy_sonarqube              = false # Disable for now
sonarqube_hostname            = "sonarqube-prod.workspace.icsdev.net"
sonarqube_admin_username      = "admin"
sonarqube_monitoring_passcode = "changeme-sonarqube"

# Vault Configuration
vault_enable_ingress        = true
vault_hostname              = "vault-prod.workspace.icsdev.net"
vault_namespace             = "vault"
vault_chart_version         = "0.31.0"
vault_enable_ui             = true
vault_storage_size          = "10Gi"
vault_cpu_limit             = "1000m"
vault_cpu_request           = "500m"
vault_memory_limit          = "1Gi"
vault_memory_request        = "512Mi"
vault_ha_replicas           = 1 # Set to 3 or more for HA in production
vault_service_type          = "ClusterIP"
vault_enable_servicemonitor = false
vault_ha_enabled            = true
# Other defaults
deploy_opencost                = false
deploy_blackbox_exporter       = false
deploy_prometheus_msteams      = true
prometheus_msteams_webhook_url = "https://defaultdc466238c581426aa521db08478864.5d.environment.api.powerplatform.com:443/powerautomate/automations/direct/workflows/1c4bca7f35454ac4a5f3000fe1e0d42b/triggers/manual/paths/invoke?api-version=1&sp=%2Ftriggers%2Fmanual%2Frun&sv=1.0&sig=VXDK-DzDzM8j19ufsZqDElZO77xbA8WdzDlWe8SE7RQ"
