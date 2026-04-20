variable "developer_username" {
  description = "Username for the developer (used for ServiceAccount, Role, etc.)"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace where database pods reside"
  type        = string
}
