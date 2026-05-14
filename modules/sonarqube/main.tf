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

resource "kubernetes_manifest" "sonarqube_postgres_backup_cronjob" {
  count = var.postgres_backup_enabled ? 1 : 0

  manifest = {
    apiVersion = "batch/v1"
    kind       = "CronJob"
    metadata = {
      name      = "sonarqube-postgres-backup"
      namespace = var.namespace
    }
    spec = {
      schedule          = var.postgres_backup_schedule
      concurrencyPolicy = "Forbid"
      failedJobsHistoryLimit  = 3
      jobTemplate = {
        spec = {
          backoffLimit          = 2
          activeDeadlineSeconds = 1800
          template = {
            spec = {
              restartPolicy = "OnFailure"
              containers = [{
                name    = "postgres-backup"
                image   = "python:3.11-slim"
                command = ["/bin/bash", "-c"]
                args = [<<-EOT
                  set -e
                  echo ">>> Installing dependencies..."
                  apt-get update -qq && apt-get install -y -qq postgresql-client gzip 2>/dev/null | tail -2
                  pip install --quiet python-swiftclient python-keystoneclient

                  echo ">>> Running pg_dumpall on sonarqube-postgresql..."
                  TIMESTAMP=$(date +%Y-%m-%d-%H-%M-%S)
                  BACKUP_FILE=sonarqube-${var.environment}-$${TIMESTAMP}.sql.gz
                  pg_dumpall -h sonarqube-postgresql -U postgres --no-password \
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
                  { name = "PGPASSWORD", valueFrom = { secretKeyRef = { name = "sonarqube-postgresql", key = "postgresql-postgres-password" } } },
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

  depends_on = [helm_release.sonarqube]
}
