variable "namespace" {
  type        = string
  description = "Kubernetes namespace for Keycloak-Opt"
  default     = "keycloak-opt"
}

variable "values_file" {
  type        = string
  description = "Path to values.yaml for Keycloak-Opt Helm chart"
  default     = "../../helm_values/keycloak-opt.yaml"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, prod, etc.)"
  default     = "dev"
}

variable "keycloak_opt_chart_version" {
  type        = string
  description = "Version of Keycloak-Opt Helm chart"
  default     = "0.1.0"
}

variable "admin_username" {
  type        = string
  description = "Keycloak admin username"
  default     = "admin"
}

variable "admin_password" {
  type        = string
  description = "Keycloak admin password"
  sensitive   = true
}

variable "production_mode" {
  type        = bool
  description = "Enable production mode"
  default     = false
}

variable "service_type" {
  type        = string
  description = "Kubernetes service type"
  default     = "ClusterIP"
}

variable "enable_ingress" {
  type        = bool
  description = "Enable Ingress"
  default     = true
}

variable "hostname" {
  type        = string
  description = "Hostname for Keycloak"
}

variable "cpu_limit" {
  type        = string
  description = "CPU limit for Keycloak pods"
  default     = "1000m"
}

variable "cpu_request" {
  type        = string
  description = "CPU request for Keycloak pods"
  default     = "500m"
}

variable "memory_limit" {
  type        = string
  description = "Memory limit for Keycloak pods"
  default     = "1Gi"
}

variable "memory_request" {
  type        = string
  description = "Memory request for Keycloak pods"
  default     = "512Mi"
}

variable "replicas" {
  type        = number
  description = "Number of Keycloak replicas"
  default     = 1
}

variable "storage_class" {
  type        = string
  description = "Storage class for Keycloak persistence"
  default     = "standard"
}

variable "postgres_enabled" {
  type        = bool
  description = "Enable PostgreSQL"
  default     = true
}

variable "postgres_password" {
  type        = string
  description = "PostgreSQL password"
  sensitive   = true
  default     = ""
}

variable "postgres_storage_size" {
  type        = string
  description = "PostgreSQL storage size"
  default     = "10Gi"
}

variable "persistence_size" {
  type        = string
  description = "Keycloak persistence storage size"
  default     = "10Gi"
}

variable "enable_metrics" {
  type        = bool
  description = "Enable metrics endpoint"
  default     = true
}

variable "enable_servicemonitor" {
  type        = bool
  description = "Enable ServiceMonitor for Prometheus"
  default     = false
}

variable "postgres_backup_enabled" {
  type        = bool
  description = "Enable PostgreSQL backup CronJob"
  default     = false
}

variable "postgres_backup_swift_container" {
  type        = string
  description = "OpenStack Swift container name for backups"
  default     = ""
}
