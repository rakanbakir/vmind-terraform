locals {
  name_prefix     = "vmind-${var.environment}"
  cluster_name    = "${local.name_prefix}-cluster"
  template_name   = "${local.name_prefix}-template"
}

# VKE Cluster Template
# resource "openstack_containerinfra_clustertemplate_v1" "template" {
#   name                = local.template_name
#   coe                 = "kubernetes"
#   image               = var.k8s_image
#   flavor              = var.node_flavor
#   master_flavor       = var.master_flavor
#   external_network_id = var.external_network
#   network_driver      = "calico"
#   volume_driver       = "cinder"
#   docker_volume_size  = 10
# }

# VKE Cluster
resource "openstack_containerinfra_cluster_v1" "cluster" {
  name                = local.cluster_name
  cluster_template_id = openstack_containerinfra_clustertemplate_v1.template.id
  # master_count        = var.master_count
  # node_count          = var.node_count
  keypair             = var.keypair
}