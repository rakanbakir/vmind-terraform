# ============================================================================
# SonarQube Module — VKE (VMind Kubernetes Engine)
# ============================================================================
# Migrated from AWS EKS module. Key differences:
#   - No IRSA (AWS IAM Roles for Service Accounts) — VKE uses SA tokens
#   - No AWS ALB — uses nginx ingress with cert-manager
#   - No S3 backup CronJob — removed (can be added later with MinIO)
#   - Storage via OpenStack Cinder instead of EBS CSI
#   - Credentials managed via Vault + ESO instead of plain tfvars
# ============================================================================

resource "kubernetes_namespace" "sonarqube" {
  count = var.deploy_sonarqube && !var.skip_namespace_creation ? 1 : 0

  metadata {
    name = var.namespace
    labels = {
      "app.kubernetes.io/name"       = "sonarqube"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

resource "helm_release" "sonarqube" {
  count = var.deploy_sonarqube ? 1 : 0

  name             = "sonarqube"
  repository       = "https://SonarSource.github.io/helm-chart-sonarqube"
  chart            = "sonarqube"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = false
  timeout          = 600
  wait             = true
  wait_for_jobs    = true

  values = [
    templatefile(var.values_file, {
      monitoring_passcode         = var.monitoring_passcode
      hostname                    = var.hostname
      admin_username              = var.admin_username
      enable_ingress              = var.enable_ingress
      cpu_request                 = var.cpu_request
      memory_request              = var.memory_request
      cpu_limit                   = var.cpu_limit
      memory_limit                = var.memory_limit
      postgresql_cpu_request      = var.postgresql_cpu_request
      postgresql_memory_request   = var.postgresql_memory_request
      postgresql_cpu_limit        = var.postgresql_cpu_limit
      postgresql_memory_limit     = var.postgresql_memory_limit
      postgresql_persistence_size = var.postgresql_persistence_size
      persistence_size            = var.persistence_size
      storage_class               = var.storage_class
      cert_issuer                 = var.cert_issuer
    })
  ]

  depends_on = [kubernetes_namespace.sonarqube]
}
