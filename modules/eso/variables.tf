variable "cluster_name" {
  description = "Name of the cluster"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for external-secrets-operator"
  type        = string
  default     = "external-secrets-system"
}

variable "chart_version" {
  description = "Helm chart version for external-secrets-operator"
  type        = string
  default     = "0.20.3"
}

variable "deploy_monitoring" {
  description = "Enable ServiceMonitor for Prometheus integration"
  type        = bool
  default     = true
}

variable "environment" {
  description = "Environment name (dev or prod)"
  type        = string
  default     = "dev"
}

variable "common_tags" {
  description = "Common tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "helm_values_path" {
  description = "Path to Helm values file for external-secrets-operator"
  type        = string
}

variable "deploy_external_secrets_operator" {
  description = "Whether to deploy external-secrets-operator"
  type        = bool
  default     = true
}