variable "prometheus_stack_dependency" {
  description = "Prometheus stack dependency to ensure ordering"
  type        = any
  default     = null
}

variable "namespace" {
  description = "Namespace where kube-prometheus-stack is deployed (blackbox deploys here)"
  type        = string
  default     = "monitoring"
}

variable "deploy_blackbox_exporter" {
  description = "Deploy Prometheus Blackbox Exporter for endpoint probing"
  type        = bool
  default     = false
}

variable "blackbox_exporter_chart_version" {
  description = "Prometheus Blackbox Exporter Helm chart version"
  type        = string
  default     = "11.8.0"
}
