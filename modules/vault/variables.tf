variable "namespace" {
  type        = string
  description = "Kubernetes namespace for Vault"
  default     = "vault"
}

variable "values_file" {
  type        = string
  description = "Path to values.yaml for Vault Helm chart"
  default     = "../../helm_values/vault.yaml"
}

variable "vault_chart_version" {
  type        = string
  description = "Version of Vault Helm chart"
  default     = "0.31.0"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, prod, etc.)"
  default     = "dev"
}

variable "cluster_name" {
  type        = string
  description = "Kubernetes cluster name"
  default     = "vke-dev"
}

variable "vault_image_tag" {
  type        = string
  description = "Vault image tag"
  default     = "1.20.4"
}

variable "vault_auto_unseal_enabled" {
  type        = bool
  description = "Enable AWS KMS auto-unseal"
  default     = false
}

variable "vault_iam_role_arn" {
  type        = string
  description = "IAM role ARN for Vault IRSA"
  default     = ""
}

variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "enable_ui" {
  type        = bool
  description = "Enable Vault UI"
  default     = true
}

variable "storage_size" {
  type        = string
  description = "Storage size for Vault data"
  default     = "10Gi"
}

variable "storage_class" {
  type        = string
  description = "Storage class for Vault persistence"
  default     = "csi-cinder-sc-retain"
}

variable "cpu_limit" {
  type        = string
  description = "CPU limit for Vault pods"
  default     = "1000m"
}

variable "cpu_request" {
  type        = string
  description = "CPU request for Vault pods"
  default     = "500m"
}

variable "memory_limit" {
  type        = string
  description = "Memory limit for Vault pods"
  default     = "1Gi"
}

variable "memory_request" {
  type        = string
  description = "Memory request for Vault pods"
  default     = "512Mi"
}

variable "ha_replicas" {
  type        = number
  description = "Number of Vault replicas for HA"
  default     = 1
}

variable "service_type" {
  type        = string
  description = "Kubernetes service type"
  default     = "ClusterIP"
}

variable "enable_servicemonitor" {
  type        = bool
  description = "Enable ServiceMonitor for Prometheus"
  default     = false
}

variable "vault_audit_enabled" {
  type        = bool
  description = "Enable audit logging"
  default     = true
}

variable "vault_ha_enabled" {
  type        = bool
  description = "Enable HA mode"
  default     = false
}

# ============================================================================
# Vault Backup Variables
# ============================================================================
variable "vault_backup_enabled" {
  type        = bool
  description = "Enable Vault Raft snapshot CronJob that uploads to OpenStack Swift"
  default     = false
}

variable "vault_backup_schedule" {
  type        = string
  description = "Cron schedule for the snapshot backup job (default: daily at 03:00 Jordan time)"
  default     = "0 3 * * *"
}

variable "vault_enable_ingress" {
  type        = bool
  description = "Enable Ingress for Vault"
  default     = false
}

variable "vault_hostname" {
  type        = string
  description = "Hostname for Vault"
  default     = ""
}

variable "vault_kms_key_id" {
  type        = string
  description = "AWS KMS key ID for auto-unseal"
  default     = ""
}
