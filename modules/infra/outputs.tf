output "network_id" {
  description = "VPC Network ID"
  value       = openstack_networking_network_v2.vpc.id
}

output "router_id" {
  description = "Router ID"
  value       = openstack_networking_router_v2.router.id
}

output "public_subnet_id" {
  description = "Public Subnet ID"
  value       = openstack_networking_subnet_v2.public_subnet.id
}

output "private_subnet_id" {
  description = "Private Subnet ID"
  value       = openstack_networking_subnet_v2.private_subnet.id
}