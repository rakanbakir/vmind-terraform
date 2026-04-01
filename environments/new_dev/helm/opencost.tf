module "opencost" {
  source = "../../../modules/opencost"

  cluster_name = local.cluster_name
  environment  = var.environment
  common_tags  = local.common_tags

  deploy_opencost         = var.deploy_opencost
  opencost_chart_version  = var.opencost_chart_version
  opencost_namespace      = var.opencost_namespace
  opencost_enable_ingress = var.opencost_enable_ingress
  opencost_hostname       = var.opencost_hostname

  # Removed AWS-specific arguments for VKE compatibility
}

# OpenCost Dashboard ConfigMaps for Grafana
# ============================================================================

resource "kubernetes_config_map" "grafana_opencost_dashboards" {

  metadata {
    name      = "opencost-dashboards"
    namespace = "monitoring"
    labels = {
      grafana_dashboard = "1"
    }
    annotations = {
      grafana_folder = "OpenCost"
    }
  }

  data = {
    "opencost-overview.json"  = file("${path.module}/../../../dashboards/opencost-overview.json")
    "opencost-namespace.json" = file("${path.module}/../../../dashboards/opencost-namespace.json")
  }

  depends_on = [module.monitoring]
}

