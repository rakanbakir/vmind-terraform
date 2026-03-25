# ============================================================================
# Jenkins Academy Platform Module - Variables
# ============================================================================

# ============================================================================
# Environment Configuration
# ============================================================================
variable "environment" {
  description = "Environment name (e.g., dev, prod, staging)"
  type        = string
  default     = "dev"
}

# ============================================================================
# ECR Repository Configuration
# ============================================================================
variable "ecr_repository_name" {
  description = "Name of the ECR repository"
  type        = string
  default     = "be-academy-app"
}

variable "create_ecr_repository" {
  description = "Whether to create the ECR repository if it doesn't exist"
  type        = bool
  default     = true
}

variable "enable_repository_policy" {
  description = "Whether to create repository policy"
  type        = bool
  default     = false
}

variable "allowed_principal_arns" {
  description = "List of IAM principal ARNs allowed to access the ECR repository"
  type        = list(string)
  default     = []
}

variable "enable_lifecycle_policy" {
  description = "Whether to create lifecycle policy"
  type        = bool
  default     = true
}

variable "keep_last_images" {
  description = "Number of images to keep in ECR repository"
  type        = number
  default     = 30
}

# ============================================================================
# Jenkins IAM Configuration
# ============================================================================
variable "create_jenkins_iam_policy" {
  description = "Whether to create IAM policy for Jenkins ECR access"
  type        = bool
  default     = true
}

variable "jenkins_iam_policy_name_prefix" {
  description = "Prefix for Jenkins IAM policy names"
  type        = string
  default     = "jenkins"
}

# ============================================================================
# Jenkins Pipeline Configuration
# ============================================================================
variable "trigger_jenkins_build" {
  description = "Whether to trigger Jenkins build after resource creation"
  type        = bool
  default     = false
}

variable "jenkins_url" {
  description = "Jenkins server URL"
  type        = string
  default     = ""
}

variable "jenkins_username" {
  description = "Jenkins username for API access"
  type        = string
  default     = ""
}

variable "jenkins_api_token" {
  description = "Jenkins API token"
  type        = string
  default     = ""
  sensitive   = true
}

variable "create_jenkins_job" {
  description = "Whether to create Jenkins job via Terraform"
  type        = bool
  default     = false
}

variable "jenkins_job_name" {
  description = "Name of the Jenkins job to create"
  type        = string
  default     = "magic-ai-dev-pipeline"
}

variable "git_repository_url" {
  description = "Git repository URL for the Jenkins job"
  type        = string
  default     = "https://bitbucket.org/icsjo/magic-ai.git"
}

variable "git_branch" {
  description = "Git branch to build"
  type        = string
  default     = "main"
}

variable "jenkinsfile_path" {
  description = "Path to Jenkinsfile in the repository"
  type        = string
  default     = "JenkinsfileDEV"
}

variable "environment_choices" {
  description = "List of available environments for the Jenkins job"
  type        = list(string)
  default     = ["dev", "prod"]
}

variable "force_deploy" {
  description = "Whether to force deployment in Jenkins"
  type        = bool
  default     = false
}

# ============================================================================
# Helm Deployment Configuration
# ============================================================================
variable "deploy_via_helm" {
  description = "Whether to deploy via Helm (alternative to ArgoCD)"
  type        = bool
  default     = false
}

variable "helm_release_name" {
  description = "Helm release name"
  type        = string
  default     = "magic-ai"
}

variable "helm_chart_repository" {
  description = "Helm chart repository URL"
  type        = string
  default     = "https://bitbucket.org/icsjo/magic-ai.git"
}

variable "helm_chart_name" {
  description = "Helm chart name"
  type        = string
  default     = "helm-chart"
}

variable "helm_chart_version" {
  description = "Helm chart version"
  type        = string
  default     = "HEAD"
}

variable "values_file_path" {
  description = "Path to Helm values file (relative to environment directory)"
  type        = string
  default     = ""
}

variable "kubernetes_namespace" {
  description = "Kubernetes namespace for deployment"
  type        = string
  default     = "test"
}

variable "create_namespace" {
  description = "Whether to create Kubernetes namespace"
  type        = bool
  default     = false
}

variable "wait_for_deployment" {
  description = "Whether to wait for deployment to complete"
  type        = bool
  default     = true
}

variable "deployment_timeout" {
  description = "Deployment timeout in seconds"
  type        = number
  default     = 600
}

variable "ecr_repository_url" {
  description = "ECR repository URL (overrides auto-generated URL)"
  type        = string
  default     = ""
}

variable "image_tag" {
  description = "Docker image tag to deploy"
  type        = string
  default     = "latest"
}

variable "replica_count" {
  description = "Number of replicas"
  type        = number
  default     = 1
}

# ============================================================================
# Database Configuration
# ============================================================================
variable "database_host" {
  description = "Database host"
  type        = string
  default     = ""
}

variable "database_port" {
  description = "Database port"
  type        = number
  default     = 3306
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = "magicai"
}

variable "database_username" {
  description = "Database username"
  type        = string
  default     = ""
  sensitive   = true
}

variable "database_password" {
  description = "Database password"
  type        = string
  default     = ""
  sensitive   = true
}

# ============================================================================
# Redis Configuration
# ============================================================================
variable "redis_host" {
  description = "Redis host"
  type        = string
  default     = ""
}

variable "redis_port" {
  description = "Redis port"
  type        = number
  default     = 6379
}

variable "redis_password" {
  description = "Redis password"
  type        = string
  default     = ""
  sensitive   = true
}

# ============================================================================
# Ingress Configuration
# ============================================================================
variable "enable_ingress" {
  description = "Whether to enable ingress"
  type        = bool
  default     = false
}

variable "ingress_host" {
  description = "Ingress host"
  type        = string
  default     = ""
}

variable "ingress_certificate_arn" {
  description = "ACM certificate ARN for ingress HTTPS"
  type        = string
  default     = ""
}

variable "ingress_class" {
  description = "Ingress class"
  type        = string
  default     = "alb"
}

# ============================================================================
# Resource Configuration
# ============================================================================
variable "cpu_request" {
  description = "CPU request"
  type        = string
  default     = "500m"
}

variable "memory_request" {
  description = "Memory request"
  type        = string
  default     = "512Mi"
}

variable "cpu_limit" {
  description = "CPU limit"
  type        = string
  default     = "1000m"
}

variable "memory_limit" {
  description = "Memory limit"
  type        = string
  default     = "1Gi"
}

# ============================================================================
# Additional Helm Values
# ============================================================================
variable "additional_helm_values" {
  description = "Additional Helm values as key-value pairs"
  type        = map(string)
  default     = {}
}



# ============================================================================
# Common Configuration
# ============================================================================
variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}