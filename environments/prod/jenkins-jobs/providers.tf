terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "= 2.33.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "= 2.16.1"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.8.0"
    }
  }
  required_version = ">= 1.13.0"
}

provider "kubernetes" {
  config_path = "~/.kube/contabo-kubeconfig.yaml"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/contabo-kubeconfig.yaml"
  }
}

# Vault provider — uses VAULT_TOKEN env var, or set vault_root_token tfvar
provider "vault" {
  address = "https://${var.vault_hostname}"
  token   = var.vault_root_token != "" ? var.vault_root_token : null
}
