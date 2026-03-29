resource "openstack_networking_network_v2" "vpc" {
  name           = "vpc-network-${var.environment}"
  admin_state_up = true
}

resource "openstack_networking_subnet_v2" "public_subnet" {
  name            = "public-subnet-${var.environment}"
  network_id      = openstack_networking_network_v2.vpc.id
  cidr            = var.public_subnet_cidr
  ip_version      = 4
  enable_dhcp     = true
  dns_nameservers = var.dns_nameservers
}



resource "openstack_networking_subnet_v2" "private_subnet" {
  name            = "private-subnet-${var.environment}"
  network_id      = openstack_networking_network_v2.vpc.id
  cidr            = var.private_subnet_cidr
  ip_version      = 4
  dns_nameservers = var.dns_nameservers
  enable_dhcp     = true
}

resource "openstack_networking_router_v2" "router" {
  name                = "vpc-router-${var.environment}"
  admin_state_up      = true
  external_network_id = var.external_network
}

resource "openstack_networking_router_interface_v2" "router_interface_1" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.public_subnet.id
}

resource "openstack_networking_router_interface_v2" "router_interface_2" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.private_subnet.id
}

resource "openstack_compute_keypair_v2" "vke" {
  name       = "vke-keypair-${var.environment}"
  public_key = file(var.keypair_public_key_path)
}

resource "portvmind_vke_cluster" "main" {
  name               = "vke-cluster-${var.environment}"
  kubernetes_version = var.kubernetes_version

  node_key_pair_name = openstack_compute_keypair_v2.vke.name
  cluster_api_access = var.cluster_api_access
  subnet_ids = [
    openstack_networking_subnet_v2.public_subnet.id,
    openstack_networking_subnet_v2.private_subnet.id,
  ]

  worker_node_group_min_size  = var.worker_node_min_size
  worker_node_group_max_size  = var.worker_node_max_size
  worker_instance_flavor_uuid = var.node_flavor
  master_instance_flavor_uuid = var.master_flavor
  worker_disk_size_gb         = var.worker_node_disk_size
  allowed_cidrs               = var.allowed_cidrs
}


