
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
