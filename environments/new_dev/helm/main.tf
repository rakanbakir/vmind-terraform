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

# Harbor module for container image registry
module "harbor" {
  source          = "../../../modules/harbor"
  count           = var.harbor_enable_deployment ? 1 : 0
  namespace       = var.harbor_namespace
  values_file     = "../../../helm_values/harbor.yaml"
  chart_version   = var.harbor_chart_version
  harbor_hostname = var.harbor_hostname
  admin_password  = var.harbor_admin_password
  environment     = var.environment
  storage_class   = var.storage_class
  storage_size    = var.harbor_storage_size
  cert_issuer     = var.cert_issuer
  enable_ingress  = var.harbor_enable_ingress
  ingress_class   = "nginx"
}

# Jenkins module for CI/CD
module "jenkins" {
  source                 = "../../../modules/jenkins"
  count                  = var.jenkins_enable_deployment ? 1 : 0
  namespace              = var.jenkins_namespace
  values_file            = "../../../helm_values/jenkins.yaml"
  jenkins_chart_version  = var.jenkins_chart_version
  jenkins_service_type   = var.jenkins_service_type
  jenkins_enable_ingress = var.jenkins_enable_ingress
  jenkins_hostname       = var.jenkins_hostname
  jenkins_admin_username = var.jenkins_admin_username
  jenkins_admin_password = var.jenkins_admin_password
  jenkins_cpu_limit      = var.jenkins_cpu_limit
  jenkins_cpu_request    = var.jenkins_cpu_request
  jenkins_memory_limit   = var.jenkins_memory_limit
  jenkins_memory_request = var.jenkins_memory_request
  storage_class          = var.storage_class
  storage_size           = var.jenkins_storage_size
  cert_issuer            = var.cert_issuer
  ingress_class          = "nginx"
  environment            = var.environment
  enable_jenkins_viewer  = var.jenkins_enable_viewer
  jenkins_site_name      = var.jenkins_site_name
  jenkins_webhook_url    = var.jenkins_webhook_url
  redis_password         = var.jenkins_redis_password
}