variable "namespace" {
  description = "Kubernetes namespace for MinIO"
  type        = string
  default     = "minio"
}

variable "values_file" {
  description = "Path to MinIO Helm values file"
  type        = string
}

variable "chart_version" {
  description = "MinIO Helm chart version"
  type        = string
  default     = "0.11.0"
}

variable "root_user" {
  description = "MinIO root username"
  type        = string
  default     = "admin"
}

variable "root_password" {
  description = "MinIO root password"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
  default     = "dev"
}

variable "storage_class" {
  description = "Storage class for MinIO persistence"
  type        = string
  default     = "csi-cinder-sc-retain"
}

variable "storage_size" {
  description = "Storage size for MinIO persistence"
  type        = string
  default     = "10Gi"
}

variable "enable_ingress" {
  description = "Enable ingress for MinIO API"
  type        = bool
  default     = false
}

variable "enable_console_ingress" {
  description = "Enable ingress for MinIO Console"
  type        = bool
  default     = false
}

variable "minio_hostname" {
  description = "MinIO API ingress hostname"
  type        = string
  default     = ""
}

variable "minio_console_hostname" {
  description = "MinIO Console ingress hostname"
  type        = string
  default     = ""
}

variable "ingress_class" {
  description = "Ingress class name"
  type        = string
  default     = "nginx"
}

variable "cert_issuer" {
  description = "Certificate issuer for TLS"
  type        = string
  default     = ""
}

variable "cpu_request" {
  description = "CPU request for MinIO"
  type        = string
  default     = "250m"
}

variable "cpu_limit" {
  description = "CPU limit for MinIO"
  type        = string
  default     = "500m"
}

variable "memory_request" {
  description = "Memory request for MinIO"
  type        = string
  default     = "512Mi"
}

variable "memory_limit" {
  description = "Memory limit for MinIO"
  type        = string
  default     = "1Gi"
}

variable "default_buckets" {
  description = "Comma-separated list of buckets to create at installation"
  type        = string
  default     = ""
}

variable "enable_deployment" {
  description = "Enable MinIO deployment"
  type        = bool
  default     = true
}
