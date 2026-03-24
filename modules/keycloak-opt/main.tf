# Keycloak-Opt Helm Release
resource "helm_release" "keycloak_opt" {
  name             = "keycloak-opt"
  repository       = "oci://registry-1.docker.io/cloudpirates"
  chart            = "keycloak"
  version          = var.keycloak_opt_chart_version
  namespace        = var.namespace
  create_namespace = true

  values = [
    templatefile(var.values_file, {
      admin_username           = var.admin_username
      admin_password           = var.admin_password
      hostname                 = var.hostname
      production_mode          = var.production_mode
      service_type             = var.service_type
      enable_ingress           = var.enable_ingress
      storage_class            = var.storage_class
      postgres_enabled         = var.postgres_enabled
      postgres_password        = var.postgres_password
      postgres_storage_size    = var.postgres_storage_size
      persistence_size         = var.persistence_size
      cpu_limit                = var.cpu_limit
      cpu_request              = var.cpu_request
      memory_limit             = var.memory_limit
      memory_request           = var.memory_request
      replicas                 = var.replicas
      enable_metrics           = var.enable_metrics
      enable_servicemonitor    = var.enable_servicemonitor
      environment              = var.environment
      irsa_role_arn            = ""
    })
  ]

  depends_on = []
}

# Keycloak-Opt ServiceMonitor (if Prometheus is enabled)
resource "kubernetes_manifest" "keycloak_opt_servicemonitor" {
  count = var.enable_servicemonitor ? 1 : 0

  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"
    metadata = {
      name      = "keycloak-opt-metrics"
      namespace = var.namespace
      labels = {
        release                       = "kube-prometheus-stack"
        "app.kubernetes.io/name"      = "keycloak-opt"
        "app.kubernetes.io/instance"  = "keycloak-opt"
        "app.kubernetes.io/component" = "metrics"
      }
    }
    spec = {
      selector = {
        matchLabels = {
          "app.kubernetes.io/name"     = "keycloak-opt"
          "app.kubernetes.io/instance" = "keycloak-opt"
        }
      }
      endpoints = [
        {
          port     = "http"
          path     = "/metrics"
          interval = "30s"
        }
      ]
      namespaceSelector = {
        matchNames = [var.namespace]
      }
    }
  }

  depends_on = [helm_release.keycloak_opt]
}
