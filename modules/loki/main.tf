# ============================================================================
# Loki Module
# Deploys Loki log aggregation and Promtail log shipper
# ============================================================================

# ============================================================================
# Loki
# ============================================================================

resource "helm_release" "loki" {
  count = var.deploy_loki ? 1 : 0

  name             = "loki"
  repository       = "https://grafana.github.io/helm-charts"
  chart            = "loki"
  version          = var.loki_chart_version
  namespace        = var.loki_namespace
  create_namespace = true

  values = [
    templatefile(var.loki_values_file, {
      var_loki_storage_size   = var.loki_storage_size
      var_loki_storage_class  = var.loki_storage_class
      var_loki_cpu_request    = var.loki_cpu_request
      var_loki_cpu_limit      = var.loki_cpu_limit
      var_loki_memory_request = var.loki_memory_request
      var_loki_memory_limit   = var.loki_memory_limit
      coredns_resolver        = var.coredns_resolver
    })
  ]
}

# ============================================================================
# Promtail
# ============================================================================

resource "helm_release" "promtail" {
  count = var.deploy_promtail ? 1 : 0

  name             = "promtail"
  repository       = "https://grafana.github.io/helm-charts"
  chart            = "promtail"
  version          = var.promtail_chart_version
  namespace        = var.promtail_namespace
  create_namespace = false

  values = [
    file(var.promtail_values_file)
  ]

  depends_on = [helm_release.loki]
}

# ============================================================================
# Loki ServiceMonitor
# ============================================================================

resource "kubernetes_manifest" "loki_servicemonitor" {
  count = var.deploy_kube_prometheus_stack && var.deploy_loki ? 1 : 0

  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"

    metadata = {
      name      = "loki"
      namespace = var.loki_namespace
      labels = {
        release = "kube-prometheus-stack"
      }
    }

    spec = {
      selector = {
        matchLabels = {
          "app.kubernetes.io/name"      = "loki"
          "app.kubernetes.io/component" = "single-binary"
        }
      }

      endpoints = [{
        port     = "http-metrics"
        path     = "/metrics"
        interval = "30s"
      }]
    }
  }

  depends_on = [var.monitoring_dependency, helm_release.loki]
}

# ============================================================================
# Promtail ServiceMonitor
# ============================================================================

resource "kubernetes_manifest" "promtail_servicemonitor" {
  count = var.deploy_kube_prometheus_stack && var.deploy_promtail ? 1 : 0

  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"

    metadata = {
      name      = "promtail"
      namespace = var.promtail_namespace
      labels = {
        release = "kube-prometheus-stack"
      }
    }

    spec = {
      selector = {
        matchLabels = {
          "app.kubernetes.io/name" = "promtail"
        }
      }

      endpoints = [{
        port          = "http-metrics"
        path          = "/metrics"
        interval      = "30s"
        scrapeTimeout = "10s"
      }]
    }
  }

  depends_on = [var.monitoring_dependency, helm_release.promtail]
}
