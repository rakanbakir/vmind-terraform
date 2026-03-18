provider "openstack" {
  user_name        = var.user_name
  password         = var.password
  auth_url         = var.auth_url
  user_domain_name = var.user_domain_name
}

provider "kubernetes" {
  config_path = "../../vke-dev-cluster.yaml"
}

provider "helm" {
  kubernetes {
    config_path = "../../vke-dev-cluster.yaml"
  }
}