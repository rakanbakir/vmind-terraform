variable "argocd_hostname" {
  type        = string
  description = "ArgoCD hostname for URL configuration"
}

variable "argocd_version" {
  type        = string
  default     = "7.3.11"
  description = "Version of ArgoCD Helm chart"
}

variable "namespace" {
  type        = string
  default     = "argocd"
  description = "Namespace to install ArgoCD"
}

variable "values_file" {
  type        = string
  description = "Path to the values file"
}

variable "enable_argocd_monitoring" {
  description = "Enable ArgoCD metrics services and Prometheus ServiceMonitors"
  type        = bool
  default     = false
}

variable "prometheus_stack_dependency" {
  description = "Dependency on kube-prometheus-stack Helm release (to ensure CRDs exist before ServiceMonitors)"
  type        = any
  default     = null
}

variable "cert_issuer" {
  description = "Certificate issuer for TLS"
  type        = string
}