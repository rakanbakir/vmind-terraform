# output "Instance_IP" {
#   value = openstack_networking_floatingip_v2.myip.address
# }

output "Username" {
  value = "ubuntu"
}

# output "Cluster_Name" {
#   value = module.cluster.cluster_name
# }

# output "Cluster_API_Endpoint" {
#   value = module.cluster.cluster_api_endpoint
# }

output "Network_ID" {
  value = module.infra.network_id
}

output "Router_ID" {
  value = module.infra.router_id
}

output "Public_Subnet_ID" {
  value = module.infra.public_subnet_id
}

output "Private_Subnet_ID" {
  value = module.infra.private_subnet_id
}

output "Nginx_LoadBalancer_IP" {
  value       = module.nginx_lb.load_balancer_ip
  description = "External IP of nginx LoadBalancer (may be pending)"
}

output "Nginx_LoadBalancer_Service" {
  value       = "${module.nginx_lb.service_name} in ${module.nginx_lb.service_namespace}"
  description = "Nginx LoadBalancer service info"
}

output "Monitoring_Namespace" {
  value       = module.monitoring.kube_prometheus_stack_namespace
  description = "Namespace where monitoring stack is deployed"
}

output "Monitoring_Status" {
  value       = module.monitoring.kube_prometheus_stack_status
  description = "Status of kube-prometheus-stack Helm release"
}

output "Monitoring_Chart_Version" {
  value       = module.monitoring.kube_prometheus_stack_version
  description = "Version of kube-prometheus-stack Helm chart deployed"
}
