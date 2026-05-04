# ArgoCD installation using Helm
resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_version
  namespace        = var.namespace
  create_namespace = true

  values = [templatefile(var.values_file, { 
    var_argocd_hostname = var.argocd_hostname
    cert_issuer         = var.cert_issuer
  })]

  set {
    name  = "server.ingress.hostname"
    value = var.argocd_hostname
  }

  set {
    name  = "configs.cm.url"
    value = "https://${var.argocd_hostname}"
  }
}

# ============================================================================
# ArgoCD Metrics Services
# ============================================================================

resource "kubernetes_service" "argocd_application_controller_metrics" {
  count = var.enable_argocd_monitoring ? 1 : 0

  metadata {
    name      = "argocd-application-controller-metrics"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name" = "argocd-application-controller"
    }
  }

  spec {
    selector = {
      "app.kubernetes.io/name" = "argocd-application-controller"
    }

    port {
      name        = "metrics"
      port        = 8082
      target_port = 8082
      protocol    = "TCP"
    }

    type = "ClusterIP"
  }

  depends_on = [helm_release.argocd]
}

resource "kubernetes_service" "argocd_repo_server_metrics" {
  count = var.enable_argocd_monitoring ? 1 : 0

  metadata {
    name      = "argocd-repo-server-metrics"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name" = "argocd-repo-server"
    }
  }

  spec {
    selector = {
      "app.kubernetes.io/name" = "argocd-repo-server"
    }

    port {
      name        = "metrics"
      port        = 8084
      target_port = 8084
      protocol    = "TCP"
    }

    type = "ClusterIP"
  }

  depends_on = [helm_release.argocd]
}

resource "kubernetes_service" "argocd_server_metrics" {
  count = var.enable_argocd_monitoring ? 1 : 0

  metadata {
    name      = "argocd-server-metrics"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name" = "argocd-server"
    }
  }

  spec {
    selector = {
      "app.kubernetes.io/name" = "argocd-server"
    }

    port {
      name        = "metrics"
      port        = 8083
      target_port = 8083
      protocol    = "TCP"
    }

    type = "ClusterIP"
  }

  depends_on = [helm_release.argocd]
}

# ============================================================================
# ArgoCD ServiceMonitors
# ============================================================================

resource "kubernetes_manifest" "argocd_server_servicemonitor" {
  count = var.enable_argocd_monitoring ? 1 : 0

  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"

    metadata = {
      name      = "argocd-server"
      namespace = var.namespace
      labels = {
        release = "kube-prometheus-stack"
      }
    }

    spec = {
      selector = {
        matchLabels = {
          "app.kubernetes.io/name" = "argocd-server"
        }
      }

      endpoints = [{
        port     = "metrics"
        path     = "/metrics"
        interval = "30s"
      }]
    }
  }

  depends_on = [var.prometheus_stack_dependency, kubernetes_service.argocd_server_metrics]
}

resource "kubernetes_manifest" "argocd_application_controller_servicemonitor" {
  count = var.enable_argocd_monitoring ? 1 : 0

  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"

    metadata = {
      name      = "argocd-application-controller"
      namespace = var.namespace
      labels = {
        release = "kube-prometheus-stack"
      }
    }

    spec = {
      selector = {
        matchLabels = {
          "app.kubernetes.io/name" = "argocd-application-controller"
        }
      }

      endpoints = [{
        port     = "metrics"
        path     = "/metrics"
        interval = "30s"
      }]
    }
  }

  depends_on = [var.prometheus_stack_dependency, kubernetes_service.argocd_application_controller_metrics]
}

resource "kubernetes_manifest" "argocd_repo_server_servicemonitor" {
  count = var.enable_argocd_monitoring ? 1 : 0

  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"

    metadata = {
      name      = "argocd-repo-server"
      namespace = var.namespace
      labels = {
        release = "kube-prometheus-stack"
      }
    }

    spec = {
      selector = {
        matchLabels = {
          "app.kubernetes.io/name" = "argocd-repo-server"
        }
      }

      endpoints = [{
        port     = "metrics"
        path     = "/metrics"
        interval = "30s"
      }]
    }
  }

  depends_on = [var.prometheus_stack_dependency, kubernetes_service.argocd_repo_server_metrics]
}