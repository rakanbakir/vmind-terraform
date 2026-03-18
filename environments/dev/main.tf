module "infra" {
  source              = "../../modules/infra"
  environment         = var.environment
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  external_network    = var.external_network
  dns_nameservers     = var.dns_nameservers
}

# Nginx LoadBalancer for ingress
module "nginx_lb" {
  source = "../../modules/nginx-lb"
  
  namespace      = "kube-system"
  service_name   = "rke2-ingress-nginx-controller-lb"
  instance_name  = "rke2-ingress-nginx"
  helm_chart     = "rke2-ingress-nginx"
}

# ArgoCD module
module "argocd" {
  source      = "../../modules/argocd"
  namespace   = "argocd"
  values_file = "../../helm_values/argocd-values.yaml"
}
