# Prod Environment Configuration
environment = "prod"

# Certificate Manager Configuration
acme_email                         = "rakan.bakri@ics.jo" # Update with your email
cert_manager_enable_servicemonitor = true

# Monitoring Stack Configuration
grafana_hostname          = "grafana-prod.workspace.icsdev.net" # Update with your domain
prometheus_storage_size   = "10Gi"                              # Reduced for smaller cluster
alertmanager_storage_size = "5Gi"                               # Reduced
grafana_storage_size      = "5Gi"                               # Reduced
storage_class             = "microk8s-hostpath"                 # Correct storage class for microk8s
cert_issuer               = "http-01-prod"                      # Update as needed
cluster_issuer            = "http-01-prod"
default_timezone          = "UTC"

# ArgoCD Configuration
argocd_namespace         = "argocd"
argocd_hostname          = "argocd-prod.workspace.icsdev.net" # Update with your domain
argocd_chart_version     = "7.3.4"
enable_argocd_monitoring = true


# Harbor Configuration
harbor_enable_deployment = true # Enable Harbor deployment
harbor_hostname          = "harbor-prod.workspace.icsdev.net"
harbor_admin_password    = "changeme-harbor"
harbor_storage_size      = "20Gi" # Reduced

# Jenkins Configuration
jenkins_enable_deployment = false     # Disable for now
jenkins_chart_version     = "5.8.101" # Use same version as dev
jenkins_hostname          = "jenkins-prod.yourdomain.com"
jenkins_admin_username    = "admin"
jenkins_admin_password    = "changeme-jenkins"
jenkins_storage_size      = "20Gi" # Reduced

# Keycloak Configuration
keycloak_opt_hostname          = "keycloak-prod.workspace.icsdev.net"
keycloak_opt_admin_username    = "admin"
keycloak_opt_admin_password    = "changeme-keycloak"
keycloak_opt_postgres_password = "changeme-postgres"
keycloak_opt_storage_class     = "microk8s-hostpath"

# MinIO Configuration
minio_enable_deployment = true # Enable MinIO deployment
minio_hostname          = "minio-prod.workspace.icsdev.net"
minio_console_hostname  = "minio-console-prod.workspace.icsdev.net"
minio_root_user         = "minioadmin"
minio_root_password     = "changeme-minio"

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
prometheus_msteams_webhook_url = "https://defaultdc466238c581426aa521db08478864.5d.environment.api.powerplatform.com:443/powerautomate/automations/direct/workflows/6f179018f23c4c718c8af6f512b8da2b/triggers/manual/paths/invoke?api-version=1&sp=%2Ftriggers%2Fmanual%2Frun&sv=1.0&sig=6tgqFIfaH8Tm9ckoDVMwqT2A0o8S4JFxIBfGLQLTzvM"
