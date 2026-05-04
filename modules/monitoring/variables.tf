variable "namespace" {
  description = "Kubernetes namespace for kube-prometheus-stack"
  type        = string
  default     = "monitoring"
}

variable "values_file" {
  description = "Path to Helm values file for kube-prometheus-stack"
  type        = string
  default     = "../../helm_values/kube-prometheus-stack.yaml"
}

variable "kube_prometheus_stack_version" {
  description = "Helm chart version for kube-prometheus-stack"
  type        = string
  default     = "80.10.0"
}

variable "prometheus_operator_version" {
  description = "Prometheus Operator image tag (app version of kube-prometheus-stack chart)"
  type        = string
  default     = "v0.87.1"
}

variable "environment" {
  description = "Environment name (dev, prod, etc)"
  type        = string
}

variable "cluster_name" {
  description = "Kubernetes cluster name"
  type        = string
}

variable "grafana_hostname" {
  description = "Grafana ingress hostname"
  type        = string
}

variable "cert_issuer" {
  description = "Cert-manager cluster issuer name for ingress annotations"
  type        = string
}

variable "prometheus_storage_size" {
  description = "Prometheus storage size"
  type        = string
  default     = "50Gi"
}

variable "alertmanager_storage_size" {
  description = "AlertManager storage size"
  type        = string
  default     = "10Gi"
}

variable "grafana_storage_size" {
  description = "Grafana storage size"
  type        = string
  default     = "10Gi"
}

variable "storage_class" {
  description = "Storage class name (e.g., cinder)"
  type        = string
  default     = "cinder"
}

variable "ingress_class" {
  description = "Ingress class name"
  type        = string
  default     = "nginx"
}

variable "default_timezone" {
  description = "Grafana default timezone"
  type        = string
  default     = "UTC"
}

# ============================================================================
# Dashboard feature flags
# ============================================================================

variable "deploy_opencost" {
  description = "Create OpenCost Grafana dashboard ConfigMaps"
  type        = bool
  default     = false
}

variable "deploy_blackbox_exporter" {
  description = "Create Blackbox Exporter Grafana dashboard ConfigMap"
  type        = bool
  default     = false
}

variable "blackbox_exporter_dependency" {
  description = "Dependency on the blackbox-exporter Helm release (ensures CRDs exist before dashboard)"
  type        = any
  default     = null
}

# ============================================================================
# Grafana Users
# ============================================================================

variable "grafana_viewer_cronjob_schedule" {
  description = "Cron schedule for the Grafana viewer-user reconciliation CronJob (e.g. '0 */6 * * *' = every 6 hours)"
  type        = string
  default     = "0 */6 * * *"
}

variable "grafana_users" {
  description = "Map of Grafana users to create. Each entry: { password, email (optional), role }"
  type = map(object({
    password = string
    email    = optional(string)
    role     = string
  }))
  default   = {}
  sensitive = true
}

# ============================================================================
# Prometheus MSTeams
# ============================================================================

variable "deploy_prometheus_msteams" {
  description = "Deploy Prometheus MSTeams integration for alert notifications"
  type        = bool
  default     = false
}

variable "prometheus_msteams_chart_version" {
  description = "Prometheus MSTeams Helm chart version"
  type        = string
  default     = "1.3.6"
}

variable "prometheus_msteams_namespace" {
  description = "Namespace for Prometheus MSTeams"
  type        = string
  default     = "monitoring"
}

variable "prometheus_msteams_webhook_url" {
  description = "Microsoft Teams webhook URL for Prometheus alert notifications"
  type        = string
  default     = ""
  sensitive   = true
}
