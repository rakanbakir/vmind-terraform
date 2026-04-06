# Kube-Prometheus-Stack installation using Helm
resource "helm_release" "kube_prometheus_stack" {
  name             = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = var.kube_prometheus_stack_version
  namespace        = var.namespace
  create_namespace = true

  # Merge file values with Terraform-interpolated overrides
  values = [
    file(var.values_file),
    yamlencode({
      prometheus = {
        prometheusSpec = {
          externalLabels = {
            cluster = var.cluster_name
          }
          storageSpec = {
            volumeClaimTemplate = {
              spec = {
                storageClassName = var.storage_class
                resources = {
                  requests = {
                    storage = var.prometheus_storage_size
                  }
                }
              }
            }
          }
        }
      }
      alertmanager = {
        alertmanagerSpec = {
          storage = {
            volumeClaimTemplate = {
              spec = {
                storageClassName = var.storage_class
                resources = {
                  requests = {
                    storage = var.alertmanager_storage_size
                  }
                }
              }
            }
          }
        }
      }
      grafana = {
        grafana = {
          ini = {
            server = {
              root_url = "https://${var.grafana_hostname}"
            }
            rendering = {
              callback_url = "https://${var.grafana_hostname}"
            }
          }
        }
        ingress = {
          enabled        = true
          ingressClassName = var.ingress_class
          hosts = [var.grafana_hostname]
          tls = [{
            secretName = "grafana-tls"
            hosts      = [var.grafana_hostname]
          }]
          annotations = {
            "cert-manager.io/cluster-issuer" = var.cert_issuer
            "nginx.ingress.kubernetes.io/force-ssl-redirect" = "true"
            "nginx.ingress.kubernetes.io/ssl-redirect" = "true"
          }
        }
        persistence = {
          enabled          = true
          type             = "pvc"
          storageClassName = var.storage_class
          accessModes      = ["ReadWriteOnce"]
          size             = var.grafana_storage_size
          finalizers       = ["kubernetes.io/pvc-protection"]
        }
        defaultDashboardsTimezone = var.default_timezone
      }
    })
  ]
}

# ============================================================================
# Grafana Dashboard ConfigMaps
# ============================================================================

resource "kubernetes_config_map" "grafana_loki_dashboards" {
  metadata {
    name      = "loki-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Loki" }
  }
  data = {
    "loki.json"          = file("${path.module}/../../dashboards/loki.json")
    "loki-logs-app.json" = file("${path.module}/../../dashboards/loki-logs-app.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_ssl_dashboard" {
  metadata {
    name      = "ssl-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "SSL" }
  }
  data = {
    "dashboard-ssl-checker.json" = file("${path.module}/../../dashboards/dashboard-ssl-checker.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_kubernetes_dashboards" {
  metadata {
    name      = "kubernetes-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Kubernetes" }
  }
  data = {
    "kubernetes-eks-cluster.json" = file("${path.module}/../../dashboards/kubernetes-eks-cluster.json")
    "K8S-dashboard.json"          = file("${path.module}/../../dashboards/K8S-dashboard.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_jenkins_dashboards" {
  metadata {
    name      = "jenkins-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Jenkins" }
  }
  data = {
    "jenkins-performance-overview-9964.json"  = file("${path.module}/../../dashboards/jenkins-performance-overview-9964.json")
    "jenkins-enterprise-dora-dashboard.json" = file("${path.module}/../../dashboards/jenkins-enterprise-dora-dashboard.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_opentelemetry_dashboards" {
  metadata {
    name      = "opentelemetry-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "OpenTelemetry" }
  }
  data = {
    "opentelemetry-collector.json" = file("${path.module}/../../dashboards/opentelemetry-collector.json")
    "tempo-overview.json"          = file("${path.module}/../../dashboards/tempo-overview.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_pyroscope_dashboards" {
  metadata {
    name      = "pyroscope-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Pyroscope" }
  }
  data = {
    "pyroscope-overview.json" = file("${path.module}/../../dashboards/pyroscope-overview.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_opencost_dashboards" {
  metadata {
    name      = "opencost-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "OpenCost" }
  }
  data = {
    "opencost-overview.json"  = file("${path.module}/../../dashboards/opencost-overview.json")
    "opencost-namespace.json" = file("${path.module}/../../dashboards/opencost-namespace.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_blackbox_dashboards" {
  metadata {
    name      = "blackbox-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Blackbox" }
  }
  data = {
    "certificados.json" = file("${path.module}/../../dashboards/certificados.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_applications_dashboards" {
  metadata {
    name      = "applications-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Applications" }
  }
  data = {
    "php-laravel-observability.json" = file("${path.module}/../../dashboards/php-laravel-observability.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_alerts_dashboards" {
  metadata {
    name      = "alerts-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Alerts" }
  }
  data = {
    "alerts.json" = file("${path.module}/../../dashboards/alerts.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_hpa_dashboards" {
  metadata {
    name      = "hpa-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "HPA" }
  }
  data = {
    "hpa.json" = file("${path.module}/../../dashboards/hps.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_nginx_ingress_dashboards" {
  metadata {
    name      = "nginx-ingress-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "nginx-ingress" }
  }
  data = {
    "nginx-ingress-controller.json" = file("${path.module}/../../dashboards/nginx-ingress-controller.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_cert_manager_dashboards" {
  metadata {
    name      = "cert-manager-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "cert-manager" }
  }
  data = {
    "cert-manager-Kubernetes.json" = file("${path.module}/../../dashboards/cert-manager-Kubernetes.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

