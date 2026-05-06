# ==============================================================================
# Prod Environment - Jenkins Jobs Variables
# ==============================================================================

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

# ==============================================================================
# Jenkins Configuration
# ==============================================================================

variable "jenkins_admin_username" {
  description = "Jenkins admin username"
  type        = string
  default     = "admin"
}

variable "jenkins_url" {
  description = "Jenkins server internal URL"
  type        = string
  default     = "http://jenkins.jenkins.svc.cluster.local:8080"
}

variable "create_jenkins_job" {
  description = "Whether to create/update Jenkins jobs"
  type        = bool
  default     = true
}

# ==============================================================================
# Vault Configuration
# ==============================================================================

variable "vault_hostname" {
  description = "Vault hostname (e.g. vault-prod.workspace.icsdev.net)"
  type        = string
  default     = "vault-prod.workspace.icsdev.net"
}

variable "vault_root_token" {
  description = "Vault root/service token. Leave empty to use VAULT_TOKEN env var."
  type        = string
  sensitive   = true
  default     = ""
}

# ==============================================================================
# Git Configuration
# ==============================================================================

variable "git_branch_suffix" {
  description = "Branch suffix appended to PROD (e.g. 'vmind' → branch 'PROD-vmind'). Leave empty for plain 'PROD'."
  type        = string
  default     = "vmind"
}

variable "be_academy_git_url" {
  description = "Bitbucket repository URL for BE Academy Platform"
  type        = string
  default     = "https://bitbucket.org/icsjo/be_academy_platform.git"
}

variable "fe_academy_git_url" {
  description = "Bitbucket repository URL for FE Academy Platform"
  type        = string
  default     = "https://bitbucket.org/icsjo/fe-academy.git"
}

variable "landing_page_git_url" {
  description = "Bitbucket repository URL for Landing Page"
  type        = string
  default     = "https://bitbucket.org/icsjo/landing_page_academy_platform.git"
}

variable "strapi_git_url" {
  description = "Bitbucket repository URL for Strapi CMS"
  type        = string
  default     = "https://bitbucket.org/icsjo/strapi.git"
}

# ==============================================================================
# Deployment Namespaces
# ==============================================================================

variable "be_academy_prod_namespace" {
  description = "Kubernetes namespace for BE Academy prod deployment"
  type        = string
  default     = "academy-platform-prod"
}

variable "fe_academy_prod_namespace" {
  description = "Kubernetes namespace for FE Academy prod deployment"
  type        = string
  default     = "academy-platform-prod"
}

variable "landing_page_prod_namespace" {
  description = "Kubernetes namespace for Landing Page prod deployment"
  type        = string
  default     = "academy-platform-prod"
}

variable "strapi_prod_namespace" {
  description = "Kubernetes namespace for Strapi prod deployment"
  type        = string
  default     = "strapi-prod"
}

# ==============================================================================
# FE Academy Environment URLs (injected as Jenkins job parameters)
# ==============================================================================

variable "fe_academy_prod_app_url" {
  description = "Backend API URL for FE Academy prod"
  type        = string
  default     = "https://be-academy-prod.workspace.icsdev.net"
}

variable "fe_academy_prod_file_url" {
  description = "MinIO/S3 assets URL for FE Academy prod"
  type        = string
  default     = "https://minio-prod.workspace.icsdev.net/icsjo-prod-fe-academy-assets"
}

variable "fe_academy_prod_keycloak_url" {
  description = "Keycloak URL for FE Academy prod"
  type        = string
  default     = "https://keycloak-prod.workspace.icsdev.net"
}

variable "fe_academy_prod_keycloak_realm" {
  description = "Keycloak realm for FE Academy prod"
  type        = string
  default     = "academy-prod"
}

variable "fe_academy_prod_keycloak_client_id" {
  description = "Keycloak client ID for FE Academy prod"
  type        = string
  default     = "frontend-app"
}

variable "fe_academy_prod_redirect_uri" {
  description = "OAuth redirect URI for FE Academy prod"
  type        = string
  default     = "https://fe-academy-prod.workspace.icsdev.net/auth/callback"
}
