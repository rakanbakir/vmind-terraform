terraform {
  required_providers {
    portvmind = {
      source  = "vmindtech/portvmind"
      version = "~> 1.0.2"
    }
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 3.4.0"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.8.0"
    }
  }
}

provider "portvmind" {
  user_name        = var.user_name
  password         = var.password
  auth_url         = var.portvmind_auth_url
  endpoint         = var.endpoint
  user_domain_name = var.user_domain_name
  project_id       = var.project_id
}

provider "openstack" {
  auth_url         = var.auth_url
  user_name        = var.user_name
  password         = var.password
  user_domain_name = var.user_domain_name
  tenant_id        = var.project_id
}

provider "kubernetes" {
  config_path = "~/.kube/vke-cluster-dev-kubeconfig-fedora-safeBackup-0001.yaml"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/vke-cluster-dev-kubeconfig-fedora-safeBackup-0001.yaml"
  }
}

# Vault provider for policy and role configuration
provider "vault" {
  # Use ingress URL if available, otherwise localhost (for port-forward)
  address = var.vault_enable_ingress ? "https://${var.vault_hostname}" : "http://localhost:8200"

  # Token authentication - choose one of the following options:

  # Option 1: Use environment variable (recommended for security)
  # Set before running terraform: export VAULT_TOKEN="your_vault_root_token"

  # Option 2: Use terraform variable (uncomment the line below)
  token = var.vault_root_token != "" ? var.vault_root_token : null

  # Option 3: Hard-code token (NOT recommended for production)
  # token = "hvs.your_root_token_here"
}