variable "namespace" {
  description = "Kubernetes namespace for Jenkins"
  type        = string
  default     = "jenkins"
}

variable "values_file" {
  description = "Path to Helm values file for Jenkins"
  type        = string
  default     = "../../helm_values/jenkins.yaml"
}

variable "jenkins_chart_version" {
  description = "Helm chart version for Jenkins"
  type        = string
  default     = "4.3.29"
}

variable "jenkins_chart_repo" {
  description = "Helm chart repository URL"
  type        = string
  default     = "https://charts.jenkins.io"
}

variable "environment" {
  description = "Environment name (dev or prod)"
  type        = string
  default     = "dev"
}

variable "jenkins_service_type" {
  description = "Jenkins service type (ClusterIP, NodePort, LoadBalancer)"
  type        = string
  default     = "ClusterIP"
}

variable "jenkins_enable_ingress" {
  description = "Enable ingress for Jenkins"
  type        = bool
  default     = true
}

variable "jenkins_hostname" {
  description = "Jenkins hostname for ingress"
  type        = string
}

variable "jenkins_admin_username" {
  description = "Jenkins admin username"
  type        = string
  default     = "admin"
  sensitive   = true
}

variable "jenkins_admin_password" {
  description = "Jenkins admin password"
  type        = string
  sensitive   = true
}

variable "jenkins_cpu_limit" {
  description = "Jenkins CPU limit"
  type        = string
  default     = "2000m"
}

variable "jenkins_cpu_request" {
  description = "Jenkins CPU request"
  type        = string
  default     = "1000m"
}

variable "jenkins_memory_limit" {
  description = "Jenkins memory limit"
  type        = string
  default     = "2Gi"
}

variable "jenkins_memory_request" {
  description = "Jenkins memory request"
  type        = string
  default     = "1Gi"
}

variable "jenkins_replicas" {
  description = "Number of Jenkins replicas"
  type        = number
  default     = 1
}

variable "storage_class" {
  description = "Storage class for Jenkins data persistence"
  type        = string
  default     = "standard"
}

variable "storage_size" {
  description = "Storage size for Jenkins data"
  type        = string
  default     = "10Gi"
}

variable "cert_issuer" {
  description = "Cert-manager issuer name"
  type        = string
  default     = "http-01-dev"
}

variable "ingress_class" {
  description = "Ingress class name"
  type        = string
  default     = "nginx"
}
