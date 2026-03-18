output "cluster_name" {
  description = "VKE Cluster Name"
  value       = openstack_containerinfra_cluster_v1.cluster.name
}

output "cluster_api_endpoint" {
  description = "VKE Cluster API Endpoint"
  value       = openstack_containerinfra_cluster_v1.cluster.api_address
}