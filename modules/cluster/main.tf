locals {
  name_prefix     = "vmind-${var.environment}"
  cluster_name    = "${local.name_prefix}-cluster"
  template_name   = "${local.name_prefix}-template"
  master_count    = var.environment == "dev" ? 1 : 3
  node_count      = var.environment == "dev" ? 2 : 5
}

# VKE Cluster Template
resource "openstack_containerinfra_clustertemplate_v1" "template" {
  name                = local.template_name
  coe                 = "kubernetes"
  image               = var.k8s_image
  flavor              = var.node_flavor
  master_flavor       = var.master_flavor
  external_network_id = var.external_network
  network_driver      = "calico"
  volume_driver       = "cinder"
  docker_volume_size  = 10
}

# VKE Cluster
resource "openstack_containerinfra_cluster_v1" "cluster" {
  name                = local.cluster_name
  cluster_template_id = openstack_containerinfra_clustertemplate_v1.template.id
  master_count        = local.master_count
  node_count          = local.node_count
  keypair             = var.keypair
}