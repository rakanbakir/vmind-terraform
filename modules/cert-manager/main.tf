# Cert-Manager Helm Release
resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = var.cert_manager_version
  namespace        = var.namespace
  create_namespace = true

  set {
    name  = "installCRDs"
    value = "true"
  }

  set {
    name  = "prometheus.enabled"
    value = "true"
  }

  set {
    name  = "prometheus.servicemonitor.enabled"
    value = tostring(var.enable_servicemonitor)
  }

  set {
    name  = "prometheus.servicemonitor.labels.release"
    value = "kube-prometheus-stack"
  }

  values = [file(var.values_file)]

  wait          = true
  wait_for_jobs = true
  timeout       = 600
  force_update  = true
}
