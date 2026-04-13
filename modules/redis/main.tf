# ============================================================================
# Module: redis
#
# Deploys the Bitnami Redis Helm chart into a dedicated namespace.
# Redis password is expected to be provided via an ESO-managed secret
# (redis-vault-credentials) backed by Vault — see vault-services-secrets.tf.
# ============================================================================

resource "kubernetes_namespace" "redis" {
  metadata {
    name = var.namespace
    labels = {
      "app.kubernetes.io/name"       = "redis"
      "app.kubernetes.io/instance"   = "redis"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

resource "helm_release" "redis" {
  name             = "redis"
  namespace        = var.namespace
  create_namespace = false
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "redis"
  version          = var.chart_version
  timeout          = 300
  wait             = true
  wait_for_jobs    = true

  values = [
    file(var.values_file),
    yamlencode({
      architecture = var.replica_count > 0 ? "replication" : "standalone"

      auth = {
        enabled                  = var.auth_enabled
        existingSecret           = var.existing_secret
        existingSecretPasswordKey = var.existing_secret_password_key
      }

      master = {
        persistence = {
          enabled      = var.persistence_enabled
          size         = var.persistence_size
          storageClass = var.storage_class
        }
        resources = {
          limits = {
            memory = var.memory_limit
            cpu    = var.cpu_limit
          }
          requests = {
            memory = var.memory_request
            cpu    = var.cpu_request
          }
        }
      }

      replica = {
        replicaCount = var.replica_count
        persistence = {
          enabled      = var.persistence_enabled
          size         = var.persistence_size
          storageClass = var.storage_class
        }
        resources = {
          limits = {
            memory = var.memory_limit
            cpu    = var.cpu_limit
          }
          requests = {
            memory = var.memory_request
            cpu    = var.cpu_request
          }
        }
      }

      metrics = {
        enabled = var.enable_metrics
        serviceMonitor = {
          enabled  = var.enable_servicemonitor
          interval = "30s"
          scrapeTimeout = "10s"
          additionalLabels = {
            release = "kube-prometheus-stack"
          }
        }
      }

      commonLabels = {
        environment = var.environment
      }
    })
  ]

  depends_on = [
    kubernetes_namespace.redis,
    var.prometheus_stack_dependency,
  ]
}
