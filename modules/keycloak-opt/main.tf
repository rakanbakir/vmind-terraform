# Keycloak-Opt Helm Release
resource "helm_release" "keycloak_opt" {
  name             = "keycloak-opt"
  repository       = "oci://registry-1.docker.io/cloudpirates"
  chart            = "keycloak"
  version          = var.keycloak_opt_chart_version
  namespace        = var.namespace
  create_namespace = true

  values = [
    templatefile(var.values_file, {
      admin_username           = var.admin_username
      admin_password           = var.admin_password
      hostname                 = var.hostname
      production_mode          = var.production_mode
      service_type             = var.service_type
      enable_ingress           = var.enable_ingress
      storage_class            = var.storage_class
      postgres_enabled         = var.postgres_enabled
      postgres_password        = var.postgres_password
      postgres_storage_size    = var.postgres_storage_size
      persistence_size         = var.persistence_size
      cpu_limit                = var.cpu_limit
      cpu_request              = var.cpu_request
      memory_limit             = var.memory_limit
      memory_request           = var.memory_request
      replicas                 = var.replicas
      enable_metrics           = var.enable_metrics
      enable_servicemonitor    = var.enable_servicemonitor
      environment              = var.environment
      cert_issuer               = var.cert_issuer
      irsa_role_arn            = ""
    })
  ]

  depends_on = []
}

# Keycloak-Opt ServiceMonitor (if Prometheus is enabled)
resource "kubernetes_manifest" "keycloak_opt_servicemonitor" {
  count = var.enable_servicemonitor ? 1 : 0

  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"
    metadata = {
      name      = "keycloak-opt-metrics"
      namespace = var.namespace
      labels = {
        release                       = "kube-prometheus-stack"
        "app.kubernetes.io/name"      = "keycloak-opt"
        "app.kubernetes.io/instance"  = "keycloak-opt"
        "app.kubernetes.io/component" = "metrics"
      }
    }
    spec = {
      selector = {
        matchLabels = {
          "app.kubernetes.io/name"     = "keycloak-opt"
          "app.kubernetes.io/instance" = "keycloak-opt"
        }
      }
      endpoints = [
        {
          port     = "http"
          path     = "/metrics"
          interval = "30s"
        }
      ]
      namespaceSelector = {
        matchNames = [var.namespace]
      }
    }
  }

  depends_on = [helm_release.keycloak_opt]
}

# ── Keycloak PostgreSQL Backup CronJob ────────────────────────────────────────
resource "kubernetes_manifest" "keycloak_postgres_backup_cronjob" {
  count = var.postgres_backup_enabled ? 1 : 0

  manifest = {
    apiVersion = "batch/v1"
    kind       = "CronJob"
    metadata = {
      name      = "keycloak-postgres-backup"
      namespace = var.namespace
    }
    spec = {
      schedule          = "0 2 * * *"
      concurrencyPolicy = "Forbid"
      jobTemplate = {
        spec = {
          backoffLimit            = 2
          activeDeadlineSeconds   = 1800
          template = {
            spec = {
              restartPolicy = "OnFailure"
              containers = [{
                name    = "postgres-backup"
                image   = "postgres:18"
                command = ["/bin/bash", "-c"]
                args = [<<-EOT
                  set -e
                  echo ">>> Installing dependencies..."
                  apt-get update -qq && apt-get install -y -qq python3 python3-pip gzip 2>/dev/null | tail -2
                  pip3 install --quiet --break-system-packages python-swiftclient python-keystoneclient

                  echo ">>> Running pg_dumpall..."
                  TIMESTAMP=$(date +%Y-%m-%d-%H-%M-%S)
                  BACKUP_FILE=keycloak-${var.environment}-$${TIMESTAMP}.sql.gz
                  pg_dumpall -h keycloak-opt-postgres -U keycloak --no-password \
                    2>/tmp/pg_dumpall.err | gzip > /tmp/$${BACKUP_FILE}
                  if [ $${PIPESTATUS[0]} -ne 0 ]; then
                    echo ">>> pg_dumpall FAILED:"
                    cat /tmp/pg_dumpall.err
                    exit 1
                  fi
                  echo ">>> Dump size: $(du -sh /tmp/$${BACKUP_FILE} | cut -f1)"

                  echo ">>> Uploading to Swift..."
                  swift \
                    --os-auth-url "$${OS_AUTH_URL}" \
                    --os-auth-type v3applicationcredential \
                    --os-application-credential-id "$${OS_APPLICATION_CREDENTIAL_ID}" \
                    --os-application-credential-secret "$${OS_APPLICATION_CREDENTIAL_SECRET}" \
                    --insecure \
                    upload "$${SWIFT_CONTAINER}" /tmp/$${BACKUP_FILE} \
                    --object-name $${BACKUP_FILE}
                  echo ">>> Done: $${BACKUP_FILE}"
                EOT
                ]
                env = [
                  { name = "PGPASSWORD", valueFrom = { secretKeyRef = { name = "keycloak-vault-credentials", key = "postgres_password" } } },
                  { name = "PGOPTIONS", value = "-c statement_timeout=0 -c lock_timeout=0" },
                  { name = "OS_AUTH_URL", valueFrom = { secretKeyRef = { name = "openstack-swift-credentials", key = "os_auth_url" } } },
                  { name = "OS_APPLICATION_CREDENTIAL_ID", valueFrom = { secretKeyRef = { name = "openstack-swift-credentials", key = "os_application_credential_id" } } },
                  { name = "OS_APPLICATION_CREDENTIAL_SECRET", valueFrom = { secretKeyRef = { name = "openstack-swift-credentials", key = "os_application_credential_secret" } } },
                  { name = "SWIFT_CONTAINER", valueFrom = { secretKeyRef = { name = "openstack-swift-credentials", key = "swift_container" } } },
                ]
                resources = {
                  requests = { cpu = "100m", memory = "256Mi" }
                  limits   = { cpu = "500m", memory = "512Mi" }
                }
              }]
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.keycloak_opt]
}
