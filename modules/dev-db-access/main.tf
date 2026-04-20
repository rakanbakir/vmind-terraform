# ============================================================================
# VKE Dev Team Database Access Module
# ============================================================================
# Provides scoped database access for developers on VKE clusters.
# Unlike AWS EKS (which uses IAM + aws-auth ConfigMap), VKE uses
# client certificate auth. This module creates:
#   - ServiceAccount for the developer
#   - Role with port-forward permissions (pods, services, pods/portforward)
#   - RoleBinding scoping the developer to a specific namespace
#   - A long-lived token Secret for generating kubeconfig
# ============================================================================

# --- ServiceAccount ---
resource "kubernetes_service_account" "dev_user" {
  metadata {
    name      = var.developer_username
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "purpose"                      = "dev-db-access"
      "developer"                    = var.developer_username
    }
  }
}

# --- Long-lived token for the ServiceAccount (K8s 1.24+) ---
resource "kubernetes_secret" "dev_user_token" {
  metadata {
    name      = "${var.developer_username}-token"
    namespace = var.namespace
    annotations = {
      "kubernetes.io/service-account.name" = kubernetes_service_account.dev_user.metadata[0].name
    }
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "purpose"                      = "dev-db-access"
    }
  }

  type = "kubernetes.io/service-account-token"

  depends_on = [kubernetes_service_account.dev_user]
}

# --- Role: port-forward only to DB pods ---
resource "kubernetes_role" "dev_db_port_forward" {
  metadata {
    name      = "${var.developer_username}-db-port-forward"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "purpose"                      = "dev-db-access"
    }
  }

  # List/get pods (needed to discover the DB pod name)
  rule {
    api_groups = [""]
    resources  = ["pods"]
    verbs      = ["get", "list", "watch"]
  }

  # List/get services (needed to identify DB service)
  rule {
    api_groups = [""]
    resources  = ["services"]
    verbs      = ["get", "list"]
  }

  # Port-forward to pods (the actual DB access mechanism)
  rule {
    api_groups = [""]
    resources  = ["pods/portforward"]
    verbs      = ["create"]
  }
}

# --- RoleBinding ---
resource "kubernetes_role_binding" "dev_db_port_forward" {
  metadata {
    name      = "${var.developer_username}-db-port-forward"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "purpose"                      = "dev-db-access"
    }
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role.dev_db_port_forward.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.dev_user.metadata[0].name
    namespace = var.namespace
  }
}
