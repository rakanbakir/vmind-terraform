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

