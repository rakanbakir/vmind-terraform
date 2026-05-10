variable "namespace" {
  description = "Kubernetes namespace for Harbor"
  type        = string
  default     = "harbor"
}

variable "values_file" {
  description = "Path to Harbor Helm values file"
  type        = string
}

variable "chart_version" {
  description = "Harbor Helm chart version"
  type        = string
  default     = "1.15.0"
}

variable "harbor_hostname" {
  description = "Harbor registry hostname"
  type        = string
  default     = "registry-dev.workspace.icsdev.net"
}

variable "admin_password" {
  description = "Harbor admin password"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
  default     = "dev"
}

variable "storage_class" {
  description = "Storage class for Harbor persistence"
  type        = string
  default     = "csi-cinder-sc-retain"
}

variable "storage_size" {
  description = "Storage size for Harbor registry"
  type        = string
  default     = "20Gi"
}

variable "cert_issuer" {
  description = "Certificate issuer for TLS"
  type        = string
}

variable "enable_ingress" {
  description = "Enable ingress for Harbor"
  type        = bool
  default     = true
}

variable "ingress_class" {
  description = "Ingress class name"
  type        = string
  default     = "nginx"
}

variable "registry_storage_size" {
  description = "Registry storage size for images"
  type        = string
  default     = "10Gi"
}

variable "database_storage_size" {
  description = "Database storage size"
  type        = string
  default     = "5Gi"
}

variable "redis_storage_size" {
  description = "Redis storage size"
  type        = string
  default     = "2Gi"
}

variable "cpu_request" {
  description = "CPU request for Harbor core"
  type        = string
  default     = "30m"
}

variable "cpu_limit" {
  description = "CPU limit for Harbor core"
  type        = string
  default     = "500m"
}

variable "memory_request" {
  description = "Memory request for Harbor core"
  type        = string
  default     = "112Mi"
}

variable "memory_limit" {
  description = "Memory limit for Harbor core"
  type        = string
  default     = "256Mi"
}

variable "skip_namespace_creation" {
  description = "Set to true when the namespace is pre-created externally (e.g. by root module to allow ESO secrets before Helm install)"
  type        = bool
  default     = false
}
