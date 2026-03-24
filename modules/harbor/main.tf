resource "helm_release" "harbor" {
  name             = "harbor"
  namespace        = var.namespace
  create_namespace = true
  chart            = "harbor"
  repository       = "https://helm.goharbor.io"
  version          = var.chart_version
  timeout          = 600
  wait             = true
  wait_for_jobs    = true
  
  values = [
    file(var.values_file)
  ]

  depends_on = [
    kubernetes_namespace.harbor
  ]

  lifecycle {
    ignore_changes = [
      values
    ]
  }
}

resource "kubernetes_namespace" "harbor" {
  metadata {
    name = var.namespace
    labels = {
      "app.kubernetes.io/name"       = "harbor"
      "app.kubernetes.io/instance"   = "harbor"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

# Service account for Harbor
resource "kubernetes_service_account" "harbor" {
  metadata {
    name      = "harbor"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name" = "harbor"
    }
  }

  depends_on = [kubernetes_namespace.harbor]
}

# Role for Harbor
resource "kubernetes_role" "harbor" {
  metadata {
    name      = "harbor"
    namespace = var.namespace
  }

  rule {
    api_groups = [""]
    resources  = ["secrets"]
    verbs      = ["get", "list", "watch", "create", "update", "patch", "delete"]
  }

  rule {
    api_groups = [""]
    resources  = ["pods"]
    verbs      = ["get", "list", "watch"]
  }

  depends_on = [kubernetes_namespace.harbor]
}

# Role binding for Harbor
resource "kubernetes_role_binding" "harbor" {
  metadata {
    name      = "harbor"
    namespace = var.namespace
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = "harbor"
  }

  subject {
    kind      = "ServiceAccount"
    name      = "harbor"
    namespace = var.namespace
  }

  depends_on = [kubernetes_role.harbor]
}
