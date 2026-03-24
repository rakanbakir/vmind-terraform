# Vault Helm Release
resource "helm_release" "vault" {
  name             = "vault"
  repository       = "https://helm.releases.hashicorp.com"
  chart            = "vault"
  version          = var.vault_chart_version
  namespace        = var.namespace
  create_namespace = true

  values = [
    templatefile(var.values_file, {
      environment                  = var.environment
      cluster_name                 = var.cluster_name
      vault_chart_version          = var.vault_chart_version
      vault_image_tag              = var.vault_image_tag
      vault_auto_unseal_enabled    = var.vault_auto_unseal_enabled
      vault_iam_role_arn           = var.vault_iam_role_arn
      aws_region                   = var.aws_region
      vault_memory_request         = var.memory_request
      vault_cpu_request            = var.cpu_request
      vault_memory_limit           = var.memory_limit
      vault_cpu_limit              = var.cpu_limit
      vault_ui_enabled             = var.enable_ui
      vault_service_type           = var.service_type
      vault_storage_size           = var.storage_size
      vault_storage_class          = var.storage_class
      vault_audit_enabled          = var.vault_audit_enabled
      vault_ha_enabled             = var.vault_ha_enabled
      vault_replicas               = var.ha_replicas
      vault_enable_ingress         = var.vault_enable_ingress
      vault_hostname               = var.vault_hostname
      vault_kms_key_id             = var.vault_kms_key_id
    })
  ]

  depends_on = []
}

# Vault ServiceMonitor (if Prometheus is enabled)
resource "kubernetes_manifest" "vault_servicemonitor" {
  count = var.enable_servicemonitor ? 1 : 0

  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"
    metadata = {
      name      = "vault-metrics"
      namespace = var.namespace
      labels = {
        release                       = "kube-prometheus-stack"
        "app.kubernetes.io/name"      = "vault"
        "app.kubernetes.io/instance"  = "vault"
        "app.kubernetes.io/component" = "metrics"
      }
    }
    spec = {
      selector = {
        matchLabels = {
          "app.kubernetes.io/name"     = "vault"
          "app.kubernetes.io/instance" = "vault"
        }
      }
      endpoints = [
        {
          port     = "metrics"
          path     = "/v1/sys/metrics"
          interval = "30s"
          scheme   = "http"
        }
      ]
      namespaceSelector = {
        matchNames = [var.namespace]
      }
    }
  }

  depends_on = [helm_release.vault]
}
