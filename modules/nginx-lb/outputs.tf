output "service_name" {
  value       = kubernetes_service.nginx_lb.metadata[0].name
  description = "Name of the created LoadBalancer service"
}

output "service_namespace" {
  value       = kubernetes_service.nginx_lb.metadata[0].namespace
  description = "Namespace of the LoadBalancer service"
}

output "load_balancer_ip" {
  value       = try(kubernetes_service.nginx_lb.status[0].load_balancer[0].ingress[0].ip, "pending")
  description = "External IP of the LoadBalancer (may be pending)"
}
