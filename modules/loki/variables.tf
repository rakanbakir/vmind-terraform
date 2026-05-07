variable "monitoring_dependency" {
  description = "Monitoring stack dependency for ServiceMonitor ordering"
  type        = any
  default     = null
}

# ============================================================================
# Loki Configuration
# ============================================================================

variable "deploy_loki" {
  description = "Deploy Loki log aggregation system"
  type        = bool
  default     = false
}

variable "loki_chart_version" {
  description = "Loki Helm chart version"
  type        = string
  default     = "6.18.0"
}

variable "loki_namespace" {
  description = "Namespace for Loki"
  type        = string
  default     = "loki"
}

variable "loki_values_file" {
  description = "Path to the Loki Helm values file (templatefile)"
  type        = string
}

variable "loki_storage_size" {
  description = "Storage size for Loki persistent volume"
  type        = string
  default     = "50Gi"
}

variable "loki_storage_class" {
  description = "Storage class for Loki persistent volume"
  type        = string
  default     = "csi-cinder-sc-retain"
}

variable "loki_cpu_request" {
  description = "CPU request for Loki"
  type        = string
  default     = "200m"
}

variable "loki_cpu_limit" {
  description = "CPU limit for Loki"
  type        = string
  default     = "500m"
}

variable "loki_memory_request" {
  description = "Memory request for Loki"
  type        = string
  default     = "256Mi"
}

variable "loki_memory_limit" {
  description = "Memory limit for Loki"
  type        = string
  default     = "512Mi"
}

variable "coredns_resolver" {
  description = "CoreDNS service ClusterIP used by the Loki gateway nginx resolver. Varies by distribution: MicroK8s=10.152.183.10, k3s/RKE2=10.43.0.10, EKS=172.20.0.10"
  type        = string
  default     = "10.152.183.10"
}

# ============================================================================
# Promtail Configuration
# ============================================================================

variable "deploy_promtail" {
  description = "Deploy Promtail log shipping agent for Loki"
  type        = bool
  default     = false
}

variable "promtail_chart_version" {
  description = "Promtail Helm chart version"
  type        = string
  default     = "6.16.6"
}

variable "promtail_namespace" {
  description = "Namespace for Promtail (should match loki_namespace)"
  type        = string
  default     = "loki"
}

variable "promtail_values_file" {
  description = "Path to the Promtail Helm values file"
  type        = string
}

# ============================================================================
# ServiceMonitor Feature Flag
# ============================================================================

variable "deploy_kube_prometheus_stack" {
  description = "Whether kube-prometheus-stack is deployed (enables ServiceMonitors)"
  type        = bool
  default     = false
}
