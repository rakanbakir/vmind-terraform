resource "kubernetes_service" "nginx_lb" {
  metadata {
    name      = var.service_name
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/component"  = "controller"
      "app.kubernetes.io/instance"   = var.instance_name
      "app.kubernetes.io/managed-by" = "Helm"
      "app.kubernetes.io/name"       = var.instance_name
      "app.kubernetes.io/part-of"    = var.instance_name
      "helm.sh/chart"                = var.helm_chart
    }
  }

  spec {
    type                        = "LoadBalancer"
    allocate_load_balancer_node_ports = true
    external_traffic_policy    = "Cluster"
    internal_traffic_policy    = "Cluster"

    port {
      name            = "http"
      app_protocol    = "http"
      port            = 80
      target_port     = "http"
      protocol        = "TCP"
    }

    port {
      name            = "https"
      app_protocol    = "https"
      port            = 443
      target_port     = "https"
      protocol        = "TCP"
    }

    selector = {
      "app.kubernetes.io/component" = "controller"
      "app.kubernetes.io/instance"  = var.instance_name
      "app.kubernetes.io/name"      = var.instance_name
    }
  }
}

resource "kubernetes_manifest" "nginx_ingress_metrics_config" {
  count = var.enable_metrics ? 1 : 0

  manifest = {
    apiVersion = "helm.cattle.io/v1"
    kind       = "HelmChartConfig"
    metadata = {
      name      = "rke2-ingress-nginx"
      namespace = "kube-system"
    }
    spec = {
      valuesContent = yamlencode({
        controller = {
          metrics = {
            enabled = true
            service = {
              annotations = {
                "prometheus.io/scrape" = "true"
                "prometheus.io/port"   = "10254"
              }
            }
          }
        }
      })
    }
  }
}
