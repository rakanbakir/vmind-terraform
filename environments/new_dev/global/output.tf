output "cluster_id" {
  value = portvmind_vke_cluster.main.id
}

output "cluster_status" {
  value = portvmind_vke_cluster.main.status
}

output "kubeconfig" {
  value     = portvmind_vke_cluster.main.kubeconfig
  sensitive = true
}

output "cluster_name" {
  value       = portvmind_vke_cluster.main.name
  description = "The name of the VKE cluster."
}