resource "helm_release" "minio" {
  name             = "minio"
  namespace        = var.namespace
  create_namespace = true
  repository       = "oci://registry-1.docker.io/cloudpirates"
  chart            = "minio"
  version          = var.chart_version
  timeout          = 300
  wait             = true
  wait_for_jobs    = true

  values = [
    file(var.values_file),
    yamlencode({
      auth = {
        rootUser     = var.root_user
        rootPassword = var.root_password
      }
    })
  ]

  depends_on = [
    kubernetes_namespace.minio
  ]
}

resource "kubernetes_namespace" "minio" {
  metadata {
    name = var.namespace
    labels = {
      "app.kubernetes.io/name"       = "minio"
      "app.kubernetes.io/instance"   = "minio"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}
