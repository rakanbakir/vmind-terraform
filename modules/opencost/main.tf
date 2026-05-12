# ============================================================================
# OpenCost Module for VKE
# ============================================================================

# ============================================================================
# Namespace
# ============================================================================
resource "kubernetes_namespace" "opencost" {
  metadata {
    name = var.opencost_namespace

    labels = {
      name = var.opencost_namespace
    }
  }
}

# ============================================================================
# Service Account
# ============================================================================
resource "kubernetes_service_account" "opencost" {
  metadata {
    name      = "opencost"
    namespace = var.opencost_namespace

    labels = {
      "app.kubernetes.io/name" = "opencost"
    }
  }
  depends_on = [kubernetes_namespace.opencost]
}

# ============================================================================
# Helm Release
# ============================================================================
resource "helm_release" "opencost" {
  name             = "opencost"
  repository       = "https://opencost.github.io/opencost-helm-chart"
  chart            = "opencost"
  version          = var.opencost_chart_version
  namespace        = var.opencost_namespace
  create_namespace = true

  values = [
    templatefile("${path.root}/../../../helm_values/opencost.yaml", {
      cluster_name   = var.cluster_name
      region         = var.region
      namespace      = var.opencost_namespace
      enable_ingress = var.opencost_enable_ingress
      hostname       = var.opencost_hostname
      environment    = var.environment
      memory_request = var.opencost_memory_request
      memory_limit   = var.opencost_memory_limit
      cpu_request    = var.opencost_cpu_request
      cpu_limit      = var.opencost_cpu_limit
    })
  ]

  depends_on = [kubernetes_namespace.opencost, kubernetes_service_account.opencost]
}

# ============================================================================
# Ingress for OpenCost UI
# ============================================================================
resource "kubernetes_ingress_v1" "opencost" {
  count = var.opencost_enable_ingress ? 1 : 0

  metadata {
    name      = "opencost"
    namespace = var.opencost_namespace

    annotations = {
      "cert-manager.io/cluster-issuer"                 = "http-01-dev"
      "nginx.ingress.kubernetes.io/force-ssl-redirect" = "true"
      "nginx.ingress.kubernetes.io/ssl-redirect"       = "true"
    }
  }

  spec {
    ingress_class_name = "nginx"

    rule {
      host = var.opencost_hostname

      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = "opencost"
              port {
                number = 9090
              }
            }
          }
        }
      }
    }

    tls {
      secret_name = "opencost-tls"
      hosts       = [var.opencost_hostname]
    }
  }

  depends_on = [helm_release.opencost]
}
