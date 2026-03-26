# Namespace for External Secrets Operator
resource "kubernetes_namespace" "external_secrets_system" {
  metadata {
    name = var.namespace
    labels = {
      name = var.namespace
    }
  }
}

# External Secrets Operator Service Account
resource "kubernetes_service_account" "external_secrets_sa" {
  metadata {
    name      = "external-secrets-sa"
    namespace = var.namespace
    labels = merge(var.common_tags, {
      "app.kubernetes.io/name"       = "external-secrets"
      "app.kubernetes.io/instance"   = "external-secrets-operator"
      "app.kubernetes.io/version"    = var.chart_version
      "app.kubernetes.io/managed-by" = "terraform"
    })
  }
  automount_service_account_token = true

  depends_on = [kubernetes_namespace.external_secrets_system]
}

# External Secrets Operator Helm Release
resource "helm_release" "external_secrets_operator" {
  name             = "external-secrets-operator"
  repository       = "https://charts.external-secrets.io"
  chart            = "external-secrets"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = false

  values = [templatefile(var.helm_values_path, {
    environment       = var.environment
    cluster_name      = var.cluster_name
    deploy_monitoring = var.deploy_monitoring
    eso_namespace     = var.namespace
  })]

  wait            = false
  timeout         = 300
  force_update    = true
  cleanup_on_fail = true

  depends_on = [kubernetes_service_account.external_secrets_sa]
}