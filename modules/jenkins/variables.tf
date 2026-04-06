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

variable "enable_jenkins_viewer" {
  description = "Enable Jenkins viewer user with read-only permissions"
  type        = bool
  default     = false
}

variable "jenkins_site_name" {
  description = "Jira site name for integration"
  type        = string
  default     = ""
}

variable "jenkins_webhook_url" {
  description = "Jira webhook URL for integration"
  type        = string
  default     = ""
}

variable "redis_password" {
  description = "Redis password for Jenkins jobs"
  type        = string
  default     = ""
  sensitive   = true
}

# Secret variables for Jenkins credentials
variable "jenkins_viewer_password" {
  description = "Password for Jenkins viewer user"
  type        = string
  default     = "viewer123"
  sensitive   = true
}

variable "jira_webhook_secret" {
  description = "Jira webhook secret token"
  type        = string
  default     = "placeholder"
  sensitive   = true
}

variable "datadog_api_key" {
  description = "Datadog API key for monitoring"
  type        = string
  default     = "placeholder"
  sensitive   = true
}

variable "jenkins_agent_token" {
  description = "Token for Jenkins agent authentication"
  type        = string
  default     = "agent-token-placeholder"
  sensitive   = true
}

variable "bitbucket_username" {
  description = "Bitbucket username for repository access"
  type        = string
  default     = "placeholder"
}

variable "bitbucket_password" {
  description = "Bitbucket password/token for repository access"
  type        = string
  default     = "placeholder"
  sensitive   = true
}

variable "enable_servicemonitor" {
  description = "Enable Prometheus ServiceMonitor for Jenkins metrics scraping"
  type        = bool
  default     = false
}

variable "prometheus_stack_dependency" {
  description = "Dependency on kube-prometheus-stack (ensures ServiceMonitor CRD exists before creation)"
  type        = any
  default     = null
}

variable "aws_access_key_id" {
  description = "AWS access key ID"
  type        = string
  default     = "placeholder"
  sensitive   = true
}

variable "aws_secret_access_key" {
  description = "AWS secret access key"
  type        = string
  default     = "placeholder"
  sensitive   = true
}
