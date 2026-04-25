terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "= 2.33.0" # Exact version
    }
    helm = {
      source  = "hashicorp/helm"
      version = "= 2.16.1" # Exact version
    }
    template = {
      source  = "hashicorp/template"
      version = "~> 2.2"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.8.0"
    }
  }
  required_version = ">= 1.13.0"
}

# Kubernetes provider using kubeconfig
provider "kubernetes" {
  config_path = "~/.kube/vke-cluster-dev-kubeconfig.yaml"
}

# Helm provider using kubeconfig
provider "helm" {
  kubernetes {
    config_path = "~/.kube/vke-cluster-dev-kubeconfig.yaml"
  }
}

# Vault provider — uses VAULT_TOKEN env var, or set vault_root_token tfvar
provider "vault" {
  address = "https://${var.vault_hostname}"
  token   = var.vault_root_token != "" ? var.vault_root_token : null
}