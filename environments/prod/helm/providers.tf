terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12.0"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.8.0"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/contabo-kubeconfig.yaml"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/contabo-kubeconfig.yaml"
  }
}

# Vault provider for policy and role configuration
provider "vault" {
  # Adjust as needed for prod
  address = var.vault_enable_ingress ? "https://${var.vault_hostname}" : "http://localhost:8200"
  token   = var.vault_root_token != "" ? var.vault_root_token : null
}