variable "environment" {
  type        = string
  default     = "dev"
  description = "Environment: dev or prod"
}

variable "public_subnet_cidr" {
  type        = string
  description = "CIDR for the public subnet"
}

variable "private_subnet_cidr" {
  type        = string
  description = "CIDR for the private subnet"
}

variable "external_network" {
  type        = string
  description = "External network name"
}

variable "dns_nameservers" {
  type        = list(string)
  description = "List of DNS nameservers"
}

variable "k8s_host" {
  type        = string
  description = "Kubernetes API server host"
}

variable "k8s_client_certificate" {
  type        = string
  description = "Client certificate data"
}

variable "k8s_client_key" {
  type        = string
  description = "Client key data"
}

variable "k8s_cluster_ca_certificate" {
  type        = string
  description = "Cluster CA certificate data"
}

# Cluster Module Variables (commented out - cluster is pre-existing, not managed by Terraform)
# variable "keypair" {
#   type        = string
#   description = "SSH keypair name"
# }
#
# variable "master_flavor" {
#   type        = string
#   description = "Master node flavor ID"
# }
#
# variable "node_flavor" {
#   type        = string
#   description = "Worker node flavor ID"
# }
#
# variable "k8s_image" {
#   type        = string
#   description = "Kubernetes image name or ID"
# }
#
# variable "demo_image_uuid" {
#   type        = string
#   description = "UUID of the image for demo instance"
# }
#
variable "user_name" {
  type        = string
  description = "OpenStack user name (provide via: TF_VAR_user_name=$OS_USERNAME or in tfvars)"
}

variable "password" {
  type        = string
  description = "OpenStack password (provide via: TF_VAR_password=$OS_PASSWORD or in tfvars)"
  sensitive   = true
}

variable "auth_url" {
  type        = string
  description = "OpenStack auth URL (provide via: TF_VAR_auth_url=$OS_AUTH_URL or in tfvars)"
}

variable "user_domain_name" {
  type        = string
  default     = "Default"
  description = "OpenStack user domain name (provide via: TF_VAR_user_domain_name=$OS_USER_DOMAIN_NAME or in tfvars)"
}

variable "project_name" {
  type        = string
  description = "OpenStack tenant/project name"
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

variable "cert_issuer" {
  type        = string
  description = "Cert-manager cluster issuer name"
}

variable "default_timezone" {
  type        = string
  description = "Grafana default timezone"
  default     = "UTC"
}

variable "storage_class" {
  type        = string
  description = "Kubernetes storage class for PersistentVolumes (e.g., gp3 for AWS EBS, cinder for OpenStack)"
  default     = "gp3"
}

# Cert-Manager Variables
variable "cert_manager_version" {
  type        = string
  description = "Cert-manager Helm chart version"
  default     = "v1.14.4"
}

variable "acme_email" {
  type        = string
  description = "Email address for ACME certificate registration with Let's Encrypt"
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
  description = "Keycloak admin password"
  sensitive   = true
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
  description = "PostgreSQL password for Keycloak"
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
  default     = "0.27.0"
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
  description = "Jenkins admin password"
  sensitive   = true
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
  description = "Harbor admin password"
  sensitive   = true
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
#   type        = number
#   description = "Number of worker nodes in the cluster"
#   default     = 3
# }

# variable "master_count" {
#   type        = number
#   description = "Number of master nodes in the cluster"
#   default     = 1
# }