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
