provider "openstack" {
  user_name        = local.user_name
  password         = local.password
  auth_url         = local.auth_url
  user_domain_name = local.user_domain_name
}

provider "kubernetes" {
  config_path = "../../../vke-dev-cluster.yaml"
}

provider "helm" {
  kubernetes {
    config_path = "../../../vke-dev-cluster.yaml"
  }
}