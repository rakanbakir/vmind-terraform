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