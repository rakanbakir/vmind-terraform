variable "cluster_name" {
  description = "Cluster name"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "deploy_opencost" {
  description = "Deploy OpenCost for Kubernetes cost monitoring"
  type        = bool
  default     = false
}

variable "opencost_chart_version" {
  description = "OpenCost Helm chart version"
  type        = string
  default     = "1.36.0"
}

variable "opencost_namespace" {
  description = "Namespace for OpenCost"
  type        = string
  default     = "opencost"
}

variable "opencost_enable_ingress" {
  description = "Enable ingress for OpenCost"
  type        = bool
  default     = false
}

variable "opencost_hostname" {
  description = "Hostname for OpenCost ingress"
  type        = string
  default     = ""
}

variable "opencost_memory_request" {
  description = "Memory request for OpenCost"
  type        = string
  default     = "100Mi"
}

variable "opencost_memory_limit" {
  description = "Memory limit for OpenCost"
  type        = string
  default     = "100Mi"
}

variable "opencost_cpu_request" {
  description = "CPU request for OpenCost"
  type        = string
  default     = "10m"
}

variable "opencost_cpu_limit" {
  description = "CPU limit for OpenCost"
  type        = string
  default     = "100m"
}

variable "region" {
  description = "Region (optional, not used for VKE)"
  type        = string
  default     = ""
}
