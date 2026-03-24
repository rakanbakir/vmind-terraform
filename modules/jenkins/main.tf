# Jenkins Helm Release
resource "helm_release" "jenkins" {
  name             = "jenkins"
  repository       = var.jenkins_chart_repo
  chart            = "jenkins"
  version          = var.jenkins_chart_version
  namespace        = var.namespace
  create_namespace = true

  values = [
    file(var.values_file)
  ]

  wait          = true
  wait_for_jobs = true
  timeout       = 600
  force_update  = true

  depends_on = [kubernetes_namespace.jenkins_agents]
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

# Create Jenkins service account for agents
resource "kubernetes_service_account" "jenkins_agents" {
  metadata {
    name      = "jenkins-agents"
    namespace = kubernetes_namespace.jenkins_agents.metadata[0].name
  }
}

# Create necessary ClusterRole for Jenkins agents
resource "kubernetes_cluster_role" "jenkins_agents" {
  metadata {
    name = "jenkins-agents"
  }

  rule {
    api_groups = ["*"]
    resources  = ["*"]
    verbs      = ["*"]
  }
}

# Bind ClusterRole to ServiceAccount
resource "kubernetes_cluster_role_binding" "jenkins_agents" {
  metadata {
    name = "jenkins-agents"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.jenkins_agents.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.jenkins_agents.metadata[0].name
    namespace = kubernetes_namespace.jenkins_agents.metadata[0].name
  }
}
