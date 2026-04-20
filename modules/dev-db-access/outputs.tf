output "service_account_name" {
  description = "The ServiceAccount name created for the developer"
  value       = kubernetes_service_account.dev_user.metadata[0].name
}

output "token_secret_name" {
  description = "The name of the Secret containing the ServiceAccount token"
  value       = kubernetes_secret.dev_user_token.metadata[0].name
}

output "role_name" {
  description = "The Role name granting port-forward access"
  value       = kubernetes_role.dev_db_port_forward.metadata[0].name
}

output "namespace" {
  description = "The namespace the developer has access to"
  value       = var.namespace
}

output "developer_access_instructions" {
  description = "Instructions for the developer to connect to the database"
  value       = <<-EOT
    ============================================================
    Developer DB Access: ${var.developer_username}
    Namespace: ${var.namespace}
    ============================================================

    1. Get your token:
       export KUBECONFIG=~/.kube/vke-cluster-dev-kubeconfig.yaml
       kubectl get secret ${var.developer_username}-token -n ${var.namespace} -o jsonpath='{.data.token}' | base64 -d

    2. Generate your kubeconfig (run this as admin):
       See output 'kubeconfig_setup_command'

    3. Port-forward to PostgreSQL:
       kubectl port-forward -n ${var.namespace} svc/postgres 5432:5432

    4. Connect with your DB client:
       psql -h 127.0.0.1 -p 5432 -U <db_user> -d <db_name>
    ============================================================
  EOT
}
