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
    templatefile(var.values_file, {
      var_minio_hostname         = var.minio_hostname
      var_minio_console_hostname = var.minio_console_hostname
      cert_issuer                = var.cert_issuer
      var_minio_cpu_request      = var.cpu_request
      var_minio_cpu_limit        = var.cpu_limit
      var_minio_memory_request   = var.memory_request
      var_minio_memory_limit     = var.memory_limit
    }),
    yamlencode({
      persistence = {
        storageClass = var.storage_class
      }
      config = {
        extraEnvVars = [
          {
            name  = "MINIO_BROWSER_REDIRECT_URL"
            value = "https://${var.minio_console_hostname}"
          }
        ]
      }
      ingress = {
        className = "nginx"
      }
      consoleIngress = {
        className = "nginx"
      }
    })
  ]

  set_sensitive {
    name  = "auth.rootUser"
    value = var.root_user
  }

  set_sensitive {
    name  = "auth.rootPassword"
    value = var.root_password
  }

  set {
    name  = "ingress.hosts[0].host"
    value = var.minio_hostname
  }

  set {
    name  = "ingress.tls[0].hosts[0]"
    value = var.minio_hostname
  }

  set {
    name  = "consoleIngress.hosts[0].host"
    value = var.minio_console_hostname
  }

  set {
    name  = "consoleIngress.tls[0].hosts[0]"
    value = var.minio_console_hostname
  }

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
