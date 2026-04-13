variable "namespace" {
  description = "Kubernetes namespace for Redis"
  type        = string
  default     = "redis"
}

variable "values_file" {
  description = "Path to the Redis Helm values YAML file"
  type        = string
}

variable "chart_version" {
  description = "Bitnami Redis Helm chart version"
  type        = string
  default     = "23.1.3"
}

variable "environment" {
  description = "Environment name (e.g. dev, prod)"
  type        = string
}

# ── Auth ─────────────────────────────────────────────────────────────────────

variable "auth_enabled" {
  description = "Enable Redis authentication"
  type        = bool
  default     = true
}

variable "existing_secret" {
  description = "Name of the existing K8s secret containing the Redis password (created by ESO from Vault)"
  type        = string
  default     = "redis-vault-credentials"
}

variable "existing_secret_password_key" {
  description = "Key inside the existing secret that holds the Redis password"
  type        = string
  default     = "redis-password"
}

# ── Persistence ───────────────────────────────────────────────────────────────

variable "persistence_enabled" {
  description = "Enable Redis data persistence"
  type        = bool
  default     = true
}

variable "persistence_size" {
  description = "Size of the Redis persistent volume"
  type        = string
  default     = "8Gi"
}

variable "storage_class" {
  description = "Storage class for Redis persistent volumes"
  type        = string
  default     = "csi-cinder-sc-retain"
}

# ── Topology ──────────────────────────────────────────────────────────────────

variable "replica_count" {
  description = "Number of Redis replica pods (0 = standalone/master-only)"
  type        = number
  default     = 1
}

# ── Resources ─────────────────────────────────────────────────────────────────

variable "memory_limit" {
  description = "Redis container memory limit"
  type        = string
  default     = "256Mi"
}

variable "cpu_limit" {
  description = "Redis container CPU limit"
  type        = string
  default     = "250m"
}

variable "memory_request" {
  description = "Redis container memory request"
  type        = string
  default     = "128Mi"
}

variable "cpu_request" {
  description = "Redis container CPU request"
  type        = string
  default     = "100m"
}

# ── Monitoring ────────────────────────────────────────────────────────────────

variable "enable_metrics" {
  description = "Enable Prometheus metrics exporter sidecar"
  type        = bool
  default     = true
}

variable "enable_servicemonitor" {
  description = "Create a Prometheus ServiceMonitor for Redis metrics"
  type        = bool
  default     = false
}

variable "prometheus_stack_dependency" {
  description = "Helm release name used as the 'release' label on the ServiceMonitor (must match kube-prometheus-stack selector)"
  type        = any
  default     = null
}
