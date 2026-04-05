# ==============================================================================
# Development Environment - MySQL RDS Variables
# ==============================================================================

# Import variables from parent environment
variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-central-1"
}

# ==============================================================================
# Jenkins Configuration Variables
# ==============================================================================

variable "jenkins_admin_username" {
  description = "Jenkins admin username"
  type        = string
  default     = "admin"
}

variable "jenkins_admin_password" {
  description = "Jenkins admin password"
  type        = string
  sensitive   = true
  default     = "admin123!"
}

variable "jenkins_url" {
  description = "Jenkins server URL"
  type        = string
  default     = "http://jenkins:8080"
}

# ==============================================================================
# Vault Configuration Variables
# ==============================================================================

variable "vault_hostname" {
  description = "Vault hostname (e.g. vault-dev.workspace.icsdev.net)"
  type        = string
  default     = "vault-dev.workspace.icsdev.net"
}

variable "vault_root_token" {
  description = "Vault root/service token. Leave empty to use VAULT_TOKEN env var."
  type        = string
  sensitive   = true
  default     = ""
}
# ==============================================================================

variable "magic_ai_dev_db_password" {
  description = "Magic AI development database password"
  type        = string
  sensitive   = true
}

# ==============================================================================
# Feature Flags
# ==============================================================================

variable "deploy_jenkins_server" {
  description = "Whether to deploy Jenkins server"
  type        = bool
  default     = false
}

variable "create_jenkins_job" {
  description = "Whether to create the Jenkins job"
  type        = bool
  default     = true
}