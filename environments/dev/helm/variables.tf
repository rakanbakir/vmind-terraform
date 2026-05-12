
variable "environment" {
  type        = string
  description = "Environment name (e.g., dev, test, prod)"
}
# Cert-Manager Variables
variable "cert_manager_version" {
  type        = string
  description = "Cert-manager Helm chart version"
  default     = "v1.14.4"
}

variable "cert_manager_enable_servicemonitor" {
  type        = bool
  description = "Enable Prometheus ServiceMonitor for cert-manager"
  default     = false
}
variable "acme_email" {
  type        = string
  description = "Email address for ACME certificate registration with Let's Encrypt"
}

# Monitoring Stack Variables
variable "grafana_hostname" {
  type        = string
  description = "Grafana ingress hostname"
}

variable "prometheus_storage_size" {
  type        = string
  description = "Prometheus storage size"
  default     = "50Gi"
}

variable "alertmanager_storage_size" {
  type        = string
  description = "AlertManager storage size"
  default     = "10Gi"
}

variable "grafana_storage_size" {
  type        = string
  description = "Grafana storage size"
  default     = "10Gi"
}

# ============================================================================
# Monitoring Feature Flags
# ============================================================================

variable "deploy_blackbox_exporter" {
  type        = bool
  description = "Deploy Prometheus Blackbox Exporter for endpoint and SSL probing"
  default     = false
}

variable "blackbox_exporter_chart_version" {
  type        = string
  description = "Prometheus Blackbox Exporter Helm chart version"
  default     = "11.8.0"
}

# ============================================================================
# Grafana Users
# ============================================================================

variable "grafana_users" {
  description = "Map of Grafana users to create. Each entry requires password, role, and optional email."
  type = map(object({
    password = string
    email    = optional(string)
    role     = string
  }))
  default   = {}
  sensitive = true
}

variable "grafana_viewer_cronjob_schedule" {
  description = "Cron schedule for the Grafana viewer-user reconciliation CronJob (default: every 6 hours)"
  type        = string
  default     = "0 */6 * * *"
}

# ============================================================================
# Prometheus MSTeams
# ============================================================================

variable "deploy_prometheus_msteams" {
  type        = bool
  description = "Deploy Prometheus MSTeams integration for alert notifications"
  default     = false
}

variable "prometheus_msteams_webhook_url" {
  type        = string
  description = "Microsoft Teams webhook URL for Prometheus alerts"
  default     = ""
  sensitive   = true
}

variable "cert_issuer" {
  type        = string
  description = "Cert-manager cluster issuer name"
}

variable "deploy_opencost" {
  type        = bool
  description = "Deploy OpenCost for cost monitoring"
  default     = true
}

variable "opencost_hostname" {
  type        = string
  description = "Hostname for OpenCost UI"
  default     = "opencost-dev.workspace.icsdev.net"
}

variable "opencost_chart_version" {
  description = "OpenCost Helm chart version"
  type        = string
  default     = "2.5.7"
}

variable "opencost_namespace" {
  description = "Namespace for OpenCost"
  type        = string
  default     = "opencost"
}

variable "opencost_enable_ingress" {
  description = "Enable ingress for OpenCost"
  type        = bool
  default     = false
}

variable "default_timezone" {
  type        = string
  description = "Grafana default timezone"
  default     = "UTC"
}

variable "storage_class" {
  type        = string
  description = "Kubernetes storage class for PersistentVolumes (e.g., gp3 for AWS EBS, cinder for OpenStack)"
  default     = "cinder" # dev runs on VKE (OpenStack)
}

# ============================================================================
# ArgoCD Variables
# ============================================================================
variable "argocd_namespace" {
  type        = string
  description = "Kubernetes namespace for ArgoCD"
  default     = "argocd"
}

variable "argocd_enable_deployment" {
  type        = bool
  description = "Enable ArgoCD deployment"
  default     = true
}

variable "argocd_hostname" {
  type        = string
  description = "ArgoCD hostname for ingress"
  default     = "argocd-dev.workspace.icsdev.net"
}

variable "argocd_admin_password" {
  type        = string
  description = "ArgoCD admin password"
  default     = "changeme-argocd"
  sensitive   = true
}

variable "argocd_chart_version" {
  type        = string
  description = "ArgoCD Helm chart version"
  default     = "7.3.4"
}

variable "enable_argocd_monitoring" {
  type        = bool
  description = "Enable ArgoCD metrics services and Prometheus ServiceMonitors"
  default     = false
}

# ============================================================================
# Harbor Variables
# ============================================================================
variable "harbor_namespace" {
  type        = string
  description = "Kubernetes namespace for Harbor"
  default     = "harbor"
}

variable "harbor_enable_deployment" {
  type        = bool
  description = "Enable Harbor deployment"
  default     = true
}

variable "harbor_chart_version" {
  type        = string
  description = "Harbor Helm chart version"
  default     = "1.15.0"
}

variable "harbor_hostname" {
  type        = string
  description = "Harbor registry hostname"
  default     = "registry-dev.workspace.icsdev.net"
}

variable "harbor_admin_password" {
  type        = string
  description = "Harbor admin password — deprecated, now sourced from Vault (secret/harbor/<env>)"
  sensitive   = true
  default     = ""
}

variable "harbor_storage_size" {
  type        = string
  description = "Storage size for Harbor registry images"
  default     = "10Gi"
}

variable "harbor_enable_ingress" {
  type        = bool
  description = "Enable ingress for Harbor"
  default     = true
}

variable "harbor_cpu_request" {
  type        = string
  description = "CPU request for Harbor core"
  default     = "30m"
}

variable "harbor_cpu_limit" {
  type        = string
  description = "CPU limit for Harbor core"
  default     = "500m"
}

variable "harbor_memory_request" {
  type        = string
  description = "Memory request for Harbor core"
  default     = "112Mi"
}

variable "harbor_memory_limit" {
  type        = string
  description = "Memory limit for Harbor core"
  default     = "256Mi"
}

# ============================================================================
# Jenkins Variables
# ============================================================================
variable "jenkins_namespace" {
  type        = string
  description = "Kubernetes namespace for Jenkins"
  default     = "jenkins"
}

variable "jenkins_chart_version" {
  type        = string
  description = "Jenkins Helm chart version"
  default     = "4.3.29"
}

variable "jenkins_enable_deployment" {
  type        = bool
  description = "Enable Jenkins deployment"
  default     = true
}

variable "jenkins_service_type" {
  type        = string
  description = "Jenkins service type (ClusterIP, NodePort, LoadBalancer)"
  default     = "ClusterIP"
}

variable "jenkins_enable_ingress" {
  type        = bool
  description = "Enable ingress for Jenkins"
  default     = true
}

variable "jenkins_hostname" {
  type        = string
  description = "Jenkins hostname for ingress"
  default     = "jenkins-dev.workspace.icsdev.net"
}

variable "jenkins_admin_username" {
  type        = string
  description = "Jenkins admin username"
  default     = "admin"
  sensitive   = true
}

variable "jenkins_admin_password" {
  type        = string
  description = "Jenkins admin password — managed by Vault at secret/jenkins/dev → admin_password"
  sensitive   = true
  default     = ""
}

variable "jenkins_cpu_limit" {
  type        = string
  description = "Jenkins CPU limit"
  default     = "2000m"
}

variable "jenkins_cpu_request" {
  type        = string
  description = "Jenkins CPU request"
  default     = "1000m"
}

variable "jenkins_memory_limit" {
  type        = string
  description = "Jenkins memory limit"
  default     = "2Gi"
}

variable "jenkins_memory_request" {
  type        = string
  description = "Jenkins memory request"
  default     = "1Gi"
}

variable "jenkins_storage_size" {
  type        = string
  description = "Storage size for Jenkins data"
  default     = "20Gi"
}

variable "jenkins_enable_viewer" {
  type        = bool
  description = "Enable Jenkins viewer user with read-only permissions"
  default     = false
}

variable "jenkins_site_name" {
  type        = string
  description = "Jira site name for Jenkins integration"
  default     = ""
}

variable "jenkins_webhook_url" {
  type        = string
  description = "Jira webhook URL for Jenkins integration"
  default     = ""
}

variable "jenkins_redis_password" {
  type        = string
  description = "Redis password for Jenkins jobs"
  default     = ""
  sensitive   = true
}
variable "jenkins_enable_servicemonitor" {
  type        = bool
  description = "Enable Prometheus ServiceMonitor for Jenkins"
  default     = false
}
# ============================================================================
# External Secrets Operator Variables
# ============================================================================
variable "deploy_external_secrets_operator" {
  type        = bool
  description = "Enable external-secrets-operator deployment"
  default     = true
}

variable "external_secrets_operator_namespace" {
  type        = string
  description = "Namespace for external-secrets-operator"
  default     = "external-secrets-system"
}

variable "external_secrets_operator_chart_version" {
  type        = string
  description = "Helm chart version for external-secrets-operator"
  default     = "0.20.3"
}

# ============================================================================
# Keycloak-Opt Variables
# ============================================================================
variable "keycloak_opt_namespace" {
  type        = string
  description = "Kubernetes namespace for Keycloak-Opt"
  default     = "keycloak-opt"
}

variable "keycloak_opt_chart_version" {
  type        = string
  description = "Keycloak-Opt Helm chart version"
  default     = "0.1.0"
}

variable "keycloak_opt_admin_username" {
  type        = string
  description = "Keycloak admin username"
  default     = "admin"
}

variable "keycloak_opt_admin_password" {
  type        = string
  description = "Keycloak admin password — deprecated, now sourced from Vault (secret/keycloak/<env>)"
  sensitive   = true
  default     = ""
}

variable "keycloak_opt_production_mode" {
  type        = bool
  description = "Enable production mode for Keycloak"
  default     = false
}

variable "keycloak_opt_service_type" {
  type        = string
  description = "Kubernetes service type for Keycloak"
  default     = "ClusterIP"
}

variable "keycloak_opt_enable_ingress" {
  type        = bool
  description = "Enable Ingress for Keycloak"
  default     = true
}

variable "keycloak_opt_hostname" {
  type        = string
  description = "Hostname for Keycloak"
}

variable "keycloak_opt_cpu_limit" {
  type        = string
  description = "CPU limit for Keycloak pods"
  default     = "1000m"
}

variable "keycloak_opt_cpu_request" {
  type        = string
  description = "CPU request for Keycloak pods"
  default     = "500m"
}

variable "keycloak_opt_memory_limit" {
  type        = string
  description = "Memory limit for Keycloak pods"
  default     = "1Gi"
}

variable "keycloak_opt_memory_request" {
  type        = string
  description = "Memory request for Keycloak pods"
  default     = "512Mi"
}

variable "keycloak_opt_replicas" {
  type        = number
  description = "Number of Keycloak replicas"
  default     = 1
}

variable "keycloak_opt_postgres_enabled" {
  type        = bool
  description = "Enable PostgreSQL for Keycloak"
  default     = true
}

variable "keycloak_opt_postgres_password" {
  type        = string
  description = "PostgreSQL password for Keycloak — deprecated, now sourced from Vault (secret/keycloak/<env>)"
  sensitive   = true
  default     = ""
}

variable "keycloak_opt_postgres_storage_size" {
  type        = string
  description = "PostgreSQL storage size"
  default     = "10Gi"
}

variable "keycloak_opt_persistence_size" {
  type        = string
  description = "Keycloak persistence storage size"
  default     = "10Gi"
}

variable "keycloak_opt_enable_metrics" {
  type        = bool
  description = "Enable metrics endpoint for Keycloak"
  default     = true
}

variable "keycloak_opt_enable_servicemonitor" {
  type        = bool
  description = "Enable ServiceMonitor for Prometheus (requires Prometheus to be deployed)"
  default     = false
}

# ============================================================================
# Vault Variables
# ============================================================================
variable "vault_namespace" {
  type        = string
  description = "Kubernetes namespace for Vault"
  default     = "vault"
}

variable "vault_chart_version" {
  type        = string
  description = "Vault Helm chart version"
  default     = "0.31.0"
}

variable "vault_enable_ui" {
  type        = bool
  description = "Enable Vault UI"
  default     = true
}

variable "vault_storage_size" {
  type        = string
  description = "Storage size for Vault data"
  default     = "10Gi"
}

variable "vault_storage_class" {
  type        = string
  description = "Storage class for Vault data persistence"
  default     = "csi-cinder-sc-retain"
}

variable "vault_cpu_limit" {
  type        = string
  description = "CPU limit for Vault pods"
  default     = "1000m"
}

variable "vault_cpu_request" {
  type        = string
  description = "CPU request for Vault pods"
  default     = "500m"
}

variable "vault_memory_limit" {
  type        = string
  description = "Memory limit for Vault pods"
  default     = "1Gi"
}

variable "vault_memory_request" {
  type        = string
  description = "Memory request for Vault pods"
  default     = "512Mi"
}

variable "vault_ha_replicas" {
  type        = number
  description = "Number of Vault replicas for HA"
  default     = 3
}

variable "vault_service_type" {
  type        = string
  description = "Kubernetes service type for Vault"
  default     = "ClusterIP"
}

variable "vault_enable_servicemonitor" {
  type        = bool
  description = "Enable ServiceMonitor for Prometheus (requires Prometheus to be deployed)"
  default     = false
}

variable "vault_enable_ingress" {
  type        = bool
  description = "Enable Ingress for Vault"
  default     = false
}

variable "vault_hostname" {
  type        = string
  description = "Hostname for Vault ingress"
  default     = ""
}

variable "vault_root_token" {
  type        = string
  description = "Vault root token for Terraform authentication. Leave empty to use VAULT_TOKEN env variable."
  default     = ""
  sensitive   = true
}

variable "vault_ha_enabled" {
  type        = bool
  description = "Enable Vault HA mode with Raft storage"
  default     = false
}

variable "vault_backup_enabled" {
  type        = bool
  description = "Enable Vault Raft snapshot CronJob that uploads to OpenStack Swift"
  default     = false
}


# ============================================================================
# MinIO Variables
# ============================================================================
variable "minio_namespace" {
  type        = string
  description = "Kubernetes namespace for MinIO"
  default     = "minio"
}

variable "minio_enable_deployment" {
  type        = bool
  description = "Enable MinIO deployment"
  default     = true
}

variable "minio_chart_version" {
  type        = string
  description = "MinIO Helm chart version"
  default     = "0.11.0"
}

variable "minio_root_user" {
  type        = string
  description = "MinIO root username"
  default     = "admin"
}

variable "minio_storage_size" {
  type        = string
  description = "Storage size for MinIO persistence"
  default     = "10Gi"
}

variable "minio_enable_ingress" {
  type        = bool
  description = "Enable ingress for MinIO API"
  default     = false
}

variable "minio_enable_console_ingress" {
  type        = bool
  description = "Enable ingress for MinIO Console"
  default     = false
}

variable "minio_hostname" {
  type        = string
  description = "MinIO API ingress hostname"
  default     = ""
}

variable "minio_console_hostname" {
  type        = string
  description = "MinIO Console ingress hostname"
  default     = ""
}

variable "minio_cpu_request" {
  type        = string
  description = "CPU request for MinIO"
  default     = "250m"
}

variable "minio_cpu_limit" {
  type        = string
  description = "CPU limit for MinIO"
  default     = "500m"
}

variable "minio_memory_request" {
  type        = string
  description = "Memory request for MinIO"
  default     = "512Mi"
}

variable "minio_memory_limit" {
  type        = string
  description = "Memory limit for MinIO"
  default     = "1Gi"
}

variable "minio_default_buckets" {
  type        = string
  description = "Comma-separated list of buckets to create at installation"
  default     = ""
}

# ============================================================================
# Loki Variables
# ============================================================================
variable "loki_deploy_loki" {
  type        = bool
  description = "Deploy Loki log aggregation system"
  default     = true
}

variable "loki_deploy_promtail" {
  type        = bool
  description = "Deploy Promtail log shipping agent"
  default     = true
}

variable "loki_namespace" {
  type        = string
  description = "Kubernetes namespace for Loki and Promtail"
  default     = "loki"
}

variable "loki_chart_version" {
  type        = string
  description = "Loki Helm chart version"
  default     = "6.18.0"
}

variable "loki_promtail_chart_version" {
  type        = string
  description = "Promtail Helm chart version"
  default     = "6.16.6"
}

variable "loki_storage_size" {
  type        = string
  description = "Loki persistent volume size"
  default     = "50Gi"
}

variable "loki_cpu_request" {
  type        = string
  description = "Loki CPU request"
  default     = "200m"
}

variable "loki_cpu_limit" {
  type        = string
  description = "Loki CPU limit"
  default     = "500m"
}

variable "loki_memory_request" {
  type        = string
  description = "Loki memory request"
  default     = "256Mi"
}

variable "loki_memory_limit" {
  type        = string
  description = "Loki memory limit"
  default     = "512Mi"
}


variable "coredns_resolver" {
  type        = string
  description = "CoreDNS service ClusterIP used by the Loki gateway nginx resolver. Varies by distribution: MicroK8s=10.152.183.10, k3s/RKE2=10.43.0.10, EKS=172.20.0.10"
  default     = "10.152.183.10"
}
# ============================================================================
# Redis Variables
# ============================================================================

variable "redis_enable_deployment" {
  description = "Deploy Redis cache server"
  type        = bool
  default     = false
}

variable "redis_namespace" {
  description = "Kubernetes namespace for Redis"
  type        = string
  default     = "redis"
}

variable "redis_chart_version" {
  description = "Bitnami Redis Helm chart version"
  type        = string
  default     = "23.1.3"
}

variable "redis_replica_count" {
  description = "Number of Redis replica pods (0 = standalone)"
  type        = number
  default     = 1
}

variable "redis_persistence_enabled" {
  description = "Enable Redis data persistence"
  type        = bool
  default     = true
}

variable "redis_persistence_size" {
  description = "Redis persistent volume size"
  type        = string
  default     = "8Gi"
}

variable "redis_memory_limit" {
  description = "Redis container memory limit"
  type        = string
  default     = "256Mi"
}

variable "redis_cpu_limit" {
  description = "Redis container CPU limit"
  type        = string
  default     = "250m"
}

variable "redis_memory_request" {
  description = "Redis container memory request"
  type        = string
  default     = "128Mi"
}

variable "redis_cpu_request" {
  description = "Redis container CPU request"
  type        = string
  default     = "100m"
}

variable "redis_enable_metrics" {
  description = "Enable Prometheus metrics exporter sidecar"
  type        = bool
  default     = true
}

variable "redis_enable_servicemonitor" {
  description = "Create Prometheus ServiceMonitor for Redis metrics"
  type        = bool
  default     = false
}

# ============================================================================
# SonarQube Variables
# ============================================================================

variable "deploy_sonarqube" {
  description = "Deploy SonarQube to the cluster"
  type        = bool
  default     = false
}

variable "sonarqube_namespace" {
  description = "Kubernetes namespace for SonarQube"
  type        = string
  default     = "sonarqube"
}

variable "sonarqube_chart_version" {
  description = "SonarQube Helm chart version"
  type        = string
  default     = "2025.6.0"
}

variable "sonarqube_hostname" {
  description = "Hostname for SonarQube ingress"
  type        = string
  default     = ""
}

variable "sonarqube_enable_ingress" {
  description = "Enable ingress for SonarQube"
  type        = bool
  default     = true
}



variable "sonarqube_admin_username" {
  description = "SonarQube admin username"
  type        = string
  default     = "admin"
}

variable "sonarqube_monitoring_passcode" {
  description = "Monitoring passcode for SonarQube"
  type        = string
  default     = "sonarqube-monitoring"
  sensitive   = true
}

variable "sonarqube_cpu_request" {
  description = "CPU request for SonarQube"
  type        = string
  default     = "100m"
}

variable "sonarqube_memory_request" {
  description = "Memory request for SonarQube"
  type        = string
  default     = "512Mi"
}

variable "sonarqube_cpu_limit" {
  description = "CPU limit for SonarQube"
  type        = string
  default     = "1"
}

variable "sonarqube_memory_limit" {
  description = "Memory limit for SonarQube"
  type        = string
  default     = "2Gi"
}

variable "sonarqube_persistence_size" {
  description = "Persistence volume size for SonarQube"
  type        = string
  default     = "3Gi"
}

variable "sonarqube_postgresql_cpu_request" {
  description = "CPU request for SonarQube PostgreSQL"
  type        = string
  default     = "50m"
}

variable "sonarqube_postgresql_memory_request" {
  description = "Memory request for SonarQube PostgreSQL"
  type        = string
  default     = "128Mi"
}

variable "sonarqube_postgresql_cpu_limit" {
  description = "CPU limit for SonarQube PostgreSQL"
  type        = string
  default     = "200m"
}

variable "sonarqube_postgresql_memory_limit" {
  description = "Memory limit for SonarQube PostgreSQL"
  type        = string
  default     = "256Mi"
}

variable "sonarqube_postgresql_persistence_size" {
  description = "Persistence size for SonarQube PostgreSQL"
  type        = string
  default     = "2Gi"
}

variable "keycloak_opt_postgres_backup_enabled" {
  description = "Enable PostgreSQL backup CronJob for Keycloak"
  type        = bool
  default     = false
}

variable "sonarqube_postgres_backup_enabled" {
  description = "Enable PostgreSQL backup CronJob for SonarQube"
  type        = bool
  default     = false
}

variable "sonarqube_postgres_backup_schedule" {
  description = "Cron schedule for SonarQube PostgreSQL backup"
  type        = string
  default     = "0 3 * * *"
}