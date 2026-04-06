# Persistent Volume Claim for Jenkins (managed by Terraform, not Helm)
# This ensures the PVC survives Helm release upgrades/recreations
resource "kubernetes_persistent_volume_claim" "jenkins" {
  metadata {
    name      = "jenkins"
    namespace = var.namespace
  }

  spec {
    access_modes       = ["ReadWriteOnce"]
    storage_class_name = var.storage_class

    resources {
      requests = {
        storage = var.storage_size
      }
    }
  }

  wait_until_bound = false

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [
    kubernetes_namespace.jenkins
  ]
}

# Jenkins Helm Release
resource "helm_release" "jenkins" {
  name             = "jenkins"
  repository       = var.jenkins_chart_repo
  chart            = "jenkins"
  version          = var.jenkins_chart_version
  namespace        = var.namespace
  create_namespace = true

  values = [
    templatefile(var.values_file, {
      var_jenkins_service_type    = var.jenkins_service_type
      var_jenkins_enable_ingress  = var.jenkins_enable_ingress
      var_jenkins_hostname        = var.jenkins_hostname
      var_environment             = var.environment
      var_jenkins_namespace       = var.namespace
      var_jenkins_cpu_limit       = var.jenkins_cpu_limit
      var_jenkins_cpu_request     = var.jenkins_cpu_request
      var_jenkins_memory_limit    = var.jenkins_memory_limit
      var_jenkins_memory_request  = var.jenkins_memory_request
      var_jenkins_storage_size    = var.storage_size
      var_jenkins_storage_class   = var.storage_class
      var_enable_jenkins_viewer   = var.enable_jenkins_viewer
      var_jenkins_site_name       = var.jenkins_site_name
      var_jenkins_webhook_url     = var.jenkins_webhook_url
      var_redis_password          = var.redis_password
    })
  ]

  wait          = true
  wait_for_jobs = true
  timeout       = 600
  force_update  = true

  depends_on = [
    kubernetes_namespace.jenkins_agents,
    kubernetes_secret.jenkins_vault_credentials,
    kubernetes_secret.jenkins_agent_token,
    # kubernetes_secret.bitbucket_credentials,  # managed by ESO (bitbucket_jenkins_vault)
    kubernetes_secret.aws_credentials,
    kubernetes_persistent_volume_claim.jenkins
  ]
}

# Create jenkins-agents namespace for build agents
resource "kubernetes_namespace" "jenkins_agents" {
  metadata {
    name = "jenkins-agents"
    labels = {
      "name" = "jenkins-agents"
    }
  }
}

# Create Jenkins service account for agents in jenkins-agents namespace
resource "kubernetes_service_account" "jenkins_agents_namespace" {
  metadata {
    name      = "jenkins-agent"
    namespace = kubernetes_namespace.jenkins_agents.metadata[0].name
  }
}

# Create Role for Jenkins agents in jenkins-agents namespace
resource "kubernetes_role" "jenkins_agents_namespace" {
  metadata {
    name      = "jenkins-agents-role"
    namespace = kubernetes_namespace.jenkins_agents.metadata[0].name
  }

  rule {
    api_groups = [""]
    resources  = ["pods", "pods/log", "pods/exec"]
    verbs      = ["get", "list", "watch", "create", "delete", "patch", "update"]
  }
}

# Bind Role to ServiceAccount in jenkins-agents namespace
resource "kubernetes_role_binding" "jenkins_agents_namespace" {
  metadata {
    name      = "jenkins-agents-role-binding"
    namespace = kubernetes_namespace.jenkins_agents.metadata[0].name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role.jenkins_agents_namespace.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.jenkins_agents_namespace.metadata[0].name
    namespace = kubernetes_namespace.jenkins_agents.metadata[0].name
  }
}

# Create ClusterRole for Jenkins master to access jenkins-agents namespace
resource "kubernetes_cluster_role" "jenkins_master_cross_namespace" {
  metadata {
    name = "jenkins-master-cross-namespace"
  }

  rule {
    api_groups = [""]
    resources  = ["pods", "pods/log", "pods/exec", "events"]
    verbs      = ["get", "list", "watch", "create", "delete", "patch", "update"]
  }

  rule {
    api_groups = [""]
    resources  = ["persistentvolumeclaims"]
    verbs      = ["get", "list", "watch", "create", "delete", "deletecollection", "patch", "update"]
  }
}

# Bind ClusterRole to Jenkins master service account for cross-namespace access
resource "kubernetes_cluster_role_binding" "jenkins_master_cross_namespace" {
  metadata {
    name = "jenkins-master-cross-namespace"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.jenkins_master_cross_namespace.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = "jenkins"
    namespace = var.namespace
  }
}

# Create Role for Jenkins master to access jenkins namespace
resource "kubernetes_role" "jenkins_master_agents" {
  metadata {
    name      = "jenkins-master-agents"
    namespace = var.namespace
  }

  rule {
    api_groups = [""]
    resources  = ["pods", "pods/log", "pods/exec"]
    verbs      = ["get", "list", "watch", "create", "delete", "patch", "update"]
  }
}

# Bind Role to Jenkins master service account
resource "kubernetes_role_binding" "jenkins_master_agents" {
  metadata {
    name      = "jenkins-master-agents"
    namespace = var.namespace
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role.jenkins_master_agents.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = "jenkins"
    namespace = var.namespace
  }
}

# Jenkins Vault Credentials Secret (must be created BEFORE helm release)
resource "kubernetes_secret" "jenkins_vault_credentials" {
  metadata {
    name      = "jenkins-vault-credentials"
    namespace = var.namespace
  }

  data = {
    "jenkins-admin-user"      = var.jenkins_admin_username
    "jenkins-admin-password"  = var.jenkins_admin_password
    "jenkins-viewer-password" = var.jenkins_viewer_password
    "jira-webhook-secret"     = var.jira_webhook_secret
    "datadog-api-key"         = var.datadog_api_key
  }

  type = "Opaque"
}

# Jenkins Agent Token Secret
resource "kubernetes_secret" "jenkins_agent_token" {
  metadata {
    name      = "jenkins-agent-token"
    namespace = var.namespace
  }

  data = {
    "token" = var.jenkins_agent_token
  }

  type = "Opaque"
}

# Bitbucket Credentials Secret — managed by ESO (bitbucket_jenkins_vault module)
# resource "kubernetes_secret" "bitbucket_credentials" {
#   metadata {
#     name      = "bitbucket-credentials"
#     namespace = var.namespace
#   }
#
#   data = {
#     "username" = var.bitbucket_username
#     "password" = var.bitbucket_password
#   }
#
#   type = "Opaque"
# }

# AWS Credentials Secret
resource "kubernetes_secret" "aws_credentials" {
  metadata {
    name      = "aws-credentials"
    namespace = var.namespace
  }

  data = {
    "access-key-id"     = var.aws_access_key_id
    "secret-access-key" = var.aws_secret_access_key
  }

  type = "Opaque"
}

# Create jenkins namespace for Jenkins resources
resource "kubernetes_namespace" "jenkins" {
  metadata {
    name = "jenkins"
    labels = {
      "name" = "jenkins"
    }
  }
}

# ============================================================================
# Jenkins ServiceMonitor
# ============================================================================

resource "kubernetes_manifest" "jenkins_servicemonitor" {
  count = var.enable_servicemonitor ? 1 : 0

  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"
    metadata = {
      name      = "jenkins"
      namespace = var.namespace
      labels = {
        release = "kube-prometheus-stack"
      }
    }
    spec = {
      selector = {
        matchLabels = {
          "app.kubernetes.io/component" = "jenkins-controller"
          "app.kubernetes.io/name"      = "jenkins"
        }
      }
      endpoints = [{
        port          = "http"
        path          = "/prometheus"
        interval      = "30s"
        scrapeTimeout = "10s"
        basicAuth = {
          username = {
            name = "jenkins-vault-credentials"
            key  = "jenkins-admin-user"
          }
          password = {
            name = "jenkins-vault-credentials"
            key  = "jenkins-admin-password"
          }
        }
      }]
    }
  }

  depends_on = [var.prometheus_stack_dependency, helm_release.jenkins]
}
