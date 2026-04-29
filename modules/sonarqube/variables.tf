# ============================================================================
# Feature Flags
# ============================================================================

variable "deploy_sonarqube" {
  description = "Deploy SonarQube to the cluster"
  type        = bool
  default     = false
}

variable "skip_namespace_creation" {
  description = "Skip namespace creation (if already created externally)"
  type        = bool
  default     = false
}

# ============================================================================
# Helm Release
# ============================================================================

variable "namespace" {
  description = "Kubernetes namespace for SonarQube"
  type        = string
  default     = "sonarqube"
}

variable "values_file" {
  description = "Path to SonarQube Helm values file"
  type        = string
}

variable "chart_version" {
  description = "SonarQube Helm chart version"
  type        = string
  default     = "2025.6.0"
}

variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
}

# ============================================================================
# Helm Values Template Variables
# ============================================================================

variable "hostname" {
  description = "Hostname for SonarQube ingress"
  type        = string
}

variable "enable_ingress" {
  description = "Enable ingress for SonarQube"
  type        = bool
  default     = true
}

variable "cert_issuer" {
  description = "cert-manager ClusterIssuer name for TLS"
  type        = string
  default     = "http-01-dev"
}

variable "admin_username" {
  description = "SonarQube admin username"
  type        = string
  default     = "admin"
}

variable "monitoring_passcode" {
  description = "Monitoring passcode for SonarQube"
  type        = string
  default     = "sonarqube-monitoring"
  sensitive   = true
}

variable "storage_class" {
  description = "Storage class for persistence volumes"
  type        = string
  default     = "csi-cinder-sc-retain"
}

# ============================================================================
# Resource Sizing
# ============================================================================

variable "cpu_request" {
  description = "CPU request for SonarQube"
  type        = string
  default     = "100m"
}

variable "memory_request" {
  description = "Memory request for SonarQube"
  type        = string
  default     = "512Mi"
}

variable "cpu_limit" {
  description = "CPU limit for SonarQube"
  type        = string
  default     = "1"
}

variable "memory_limit" {
  description = "Memory limit for SonarQube"
  type        = string
  default     = "2Gi"
}

variable "persistence_size" {
  description = "Persistence volume size for SonarQube"
  type        = string
  default     = "3Gi"
}

# ============================================================================
# Embedded PostgreSQL
# ============================================================================

variable "postgresql_cpu_request" {
  description = "CPU request for SonarQube PostgreSQL"
  type        = string
  default     = "50m"
}

variable "postgresql_memory_request" {
  description = "Memory request for SonarQube PostgreSQL"
  type        = string
  default     = "128Mi"
}

variable "postgresql_cpu_limit" {
  description = "CPU limit for SonarQube PostgreSQL"
  type        = string
  default     = "200m"
}

variable "postgresql_memory_limit" {
  description = "Memory limit for SonarQube PostgreSQL"
  type        = string
  default     = "256Mi"
}

variable "postgresql_persistence_size" {
  description = "Persistence size for SonarQube PostgreSQL"
  type        = string
  default     = "2Gi"
}

variable "postgres_backup_enabled" {
  description = "Enable PostgreSQL backup CronJob for SonarQube"
  type        = bool
  default     = false
}

variable "postgres_backup_schedule" {
  description = "Cron schedule for SonarQube PostgreSQL backup"
  type        = string
  default     = "0 3 * * *"
}
