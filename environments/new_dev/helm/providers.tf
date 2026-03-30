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
  config_path = "~/.kube/vke-cluster-dev-kubeconfig.yaml"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/vke-cluster-dev-kubeconfig.yaml"
  }
}