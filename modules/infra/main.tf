locals {
  name_prefix          = "vmind-${var.environment}"
  network_name         = "${local.name_prefix}-network"
  router_name          = "${local.name_prefix}-router"
  public_subnet_name   = "${local.name_prefix}-public-subnet"
  private_subnet_name  = "${local.name_prefix}-private-subnet"
}

# VPC Network
resource "openstack_networking_network_v2" "vpc" {
  name   = local.network_name
  shared = false
}

# Router
resource "openstack_networking_router_v2" "router" {
  name                = local.router_name
  external_network_id = var.external_network
  # enable_snat         = true
}

# Public Subnet
resource "openstack_networking_subnet_v2" "public_subnet" {
  name            = local.public_subnet_name
  network_id      = openstack_networking_network_v2.vpc.id
  cidr            = var.public_subnet_cidr
  ip_version      = 4
  dns_nameservers = var.dns_nameservers
}

# Private Subnet
resource "openstack_networking_subnet_v2" "private_subnet" {
  name            = local.private_subnet_name
  network_id      = openstack_networking_network_v2.vpc.id
  cidr            = var.private_subnet_cidr
  ip_version      = 4
  dns_nameservers = var.dns_nameservers
}

# Router Interfaces
resource "openstack_networking_router_interface_v2" "public_interface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.public_subnet.id
}

resource "openstack_networking_router_interface_v2" "private_interface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.private_subnet.id
}