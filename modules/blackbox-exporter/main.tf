# ============================================================================
# Blackbox Exporter Module
# Deploys Prometheus Blackbox Exporter for endpoint/SSL probing
# ============================================================================

resource "helm_release" "blackbox_exporter" {
  count = var.deploy_blackbox_exporter ? 1 : 0

  name             = "prometheus-blackbox-exporter"
  repository       = "oci://ghcr.io/prometheus-community/charts"
  chart            = "prometheus-blackbox-exporter"
  version          = var.blackbox_exporter_chart_version
  namespace        = var.namespace
  create_namespace = true

  values = [
    file("${path.module}/../../helm_values/blackbox-exporter.yaml")
  ]

  depends_on = [var.prometheus_stack_dependency]
}
