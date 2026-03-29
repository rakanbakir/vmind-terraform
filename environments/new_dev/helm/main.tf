data "terraform_remote_state" "global" {
  backend = "local"
  config = {
    path = "../global/terraform.tfstate"
  }
}

locals {
  cluster_name = data.terraform_remote_state.global.outputs.cluster_name
  common_tags = {
    Environment = var.environment
    Project     = "vmind"
    ManagedBy   = "terraform"
  }
}

module "cert_manager" {
  source               = "../../../modules/cert-manager"
  namespace            = "cert-manager"
  values_file          = "../../../helm_values/cert-manager-values.yaml"
  cert_manager_version = var.cert_manager_version
  acme_email           = var.acme_email
  environment          = var.environment
}

# Nginx LoadBalancer for ingress
module "nginx_lb" {
  source = "../../../modules/nginx-lb"

  namespace     = "kube-system"
  service_name  = "rke2-ingress-nginx-controller-lb"
  instance_name = "rke2-ingress-nginx"
  helm_chart    = "rke2-ingress-nginx"
}

# Monitoring stack module (Prometheus + Grafana + AlertManager)
module "monitoring" {
  source                    = "../../../modules/monitoring"
  namespace                 = "monitoring"
  values_file               = "../../../helm_values/kube-prometheus-stack.yaml"
  environment               = var.environment
  cluster_name              = local.cluster_name
  grafana_hostname          = var.grafana_hostname
  prometheus_storage_size   = var.prometheus_storage_size
  alertmanager_storage_size = var.alertmanager_storage_size
  grafana_storage_size      = var.grafana_storage_size
  storage_class             = var.storage_class
  ingress_class             = "nginx"
  cert_issuer               = var.cert_issuer
  default_timezone          = var.default_timezone
}

# ArgoCD module for GitOps deployments
module "argocd" {
  source         = "../../../modules/argocd"
  namespace      = var.argocd_namespace
  values_file    = "../../../helm_values/argocd-values.yaml"
  argocd_version = var.argocd_chart_version
}