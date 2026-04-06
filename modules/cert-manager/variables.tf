variable "namespace" {
  description = "Kubernetes namespace for cert-manager"
  type        = string
  default     = "cert-manager"
}

variable "values_file" {
  description = "Path to Helm values file for cert-manager"
  type        = string
  default     = "../../helm_values/cert-manager-values.yaml"
}

variable "cert_manager_version" {
  description = "Helm chart version for cert-manager"
  type        = string
  default     = "v1.14.4"
}

variable "acme_email" {
  description = "Email address for ACME certificate registration"
  type        = string
}

variable "environment" {
  description = "Environment name (dev or prod)"
  type        = string
  default     = "dev"
}

variable "ingress_class" {
  description = "Ingress class name for the ACME HTTP-01 solver"
  type        = string
  default     = "nginx"
}

variable "enable_servicemonitor" {
  description = "Enable Prometheus ServiceMonitor for cert-manager metrics scraping"
  type        = bool
  default     = false
}
