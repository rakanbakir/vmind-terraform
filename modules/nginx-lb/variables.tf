variable "namespace" {
  type        = string
  default     = "kube-system"
  description = "Namespace where the service will be created"
}

variable "service_name" {
  type        = string
  default     = "rke2-ingress-nginx-controller-lb"
  description = "Name of the LoadBalancer service"
}

variable "instance_name" {
  type        = string
  default     = "rke2-ingress-nginx"
  description = "Instance name for label selectors"
}

variable "helm_chart" {
  type        = string
  default     = "rke2-ingress-nginx"
  description = "Helm chart name for labels"
}

variable "enable_metrics" {
  type        = bool
  default     = true
  description = "Enable metrics for nginx ingress controller"
}

variable "enable_service_monitor" {
  type        = bool
  default     = true
  description = "Create a Prometheus ServiceMonitor to scrape rke2-ingress-nginx-controller-metrics"
}

variable "prometheus_stack_dependency" {
  default     = null
  description = "Dependency on kube-prometheus-stack (ensures ServiceMonitor CRD exists before creation)"
}
