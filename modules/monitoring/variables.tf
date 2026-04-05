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
  default     = "61.2.0"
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

variable "cert_issuer" {
  description = "Cert-manager cluster issuer name"
  type        = string
}

variable "default_timezone" {
  description = "Grafana default timezone"
  type        = string
  default     = "UTC"
}

variable "grafana_admin_password" {
  description = "Grafana admin password — managed by Vault at secret/grafana/<env> → admin_password"
  type        = string
  sensitive   = true
  default     = ""
}
