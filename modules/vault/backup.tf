# ============================================================================
# Vault Raft Snapshot Backup – OpenStack Swift
# ============================================================================
# Prerequisites (one-time, manual):
#   1. Enable Kubernetes auth in Vault (if not already enabled):
#        vault auth enable kubernetes
#        vault write auth/kubernetes/config \
#          kubernetes_host="https://kubernetes.default.svc.cluster.local:443"
#
#   2. Create a Vault policy for snapshot read:
#        vault policy write vault-snapshot - <<EOF
#        path "sys/storage/raft/snapshot" { capabilities = ["read"] }
#        EOF
#
#   3. Create a Vault Kubernetes auth role binding the SA to the policy:
#        vault write auth/kubernetes/role/vault-snapshot \
#          bound_service_account_names=vault-snapshot-sa \
#          bound_service_account_namespaces=vault \
#          policies=vault-snapshot \
#          ttl=1h
#
#   4. Ensure the ESO secret "openstack-swift-credentials" is synced to the
#      vault namespace (see environments/dev/helm/vault-services-secrets.tf).
#
# No static token or K8s secret needed — the pod authenticates dynamically
# using its own ServiceAccount JWT via Vault's Kubernetes auth method.
# ============================================================================

# ── ServiceAccount for the snapshot pod ──────────────────────────────────────
resource "kubernetes_service_account" "vault_snapshot_sa" {
  count = var.vault_backup_enabled ? 1 : 0

  metadata {
    name      = "vault-snapshot-sa"
    namespace = var.namespace
    labels = {
      app         = "vault"
      component   = "snapshot"
      environment = var.environment
    }
  }

  depends_on = [helm_release.vault]
}

# ── CronJob ───────────────────────────────────────────────────────────────────
resource "kubernetes_cron_job_v1" "vault_snapshot" {
  count = var.vault_backup_enabled ? 1 : 0

  metadata {
    name      = "vault-snapshot"
    namespace = var.namespace
    labels = {
      app         = "vault"
      component   = "snapshot"
      environment = var.environment
    }
  }

  spec {
    schedule                      = var.vault_backup_schedule
    concurrency_policy            = "Forbid"
    successful_jobs_history_limit = 3
    failed_jobs_history_limit     = 3

    job_template {
      metadata {
        labels = {
          app         = "vault"
          component   = "snapshot"
          environment = var.environment
        }
      }

      spec {
        backoff_limit           = 2
        active_deadline_seconds = 3600

        template {
          metadata {
            labels = {
              app         = "vault"
              component   = "snapshot"
              environment = var.environment
            }
          }

          spec {
            service_account_name = kubernetes_service_account.vault_snapshot_sa[0].metadata[0].name
            restart_policy       = "OnFailure"

            container {
              name  = "vault-snapshot"
              image = "hashicorp/vault:${var.vault_image_tag}"

              resources {
                requests = {
                  cpu    = "100m"
                  memory = "256Mi"
                }
                limits = {
                  cpu    = "500m"
                  memory = "512Mi"
                }
              }

              command = ["/bin/sh", "-c"]
              args = [<<-EOT
                set -e

                # ── Timezone ──────────────────────────────────────────────────
                export TZ=Asia/Amman

                echo ">>> Installing dependencies..."
                apk add --no-cache python3 py3-pip 2>/dev/null
                pip3 install --quiet --break-system-packages \
                  python-swiftclient python-keystoneclient

                # ── Authenticate to Vault via Kubernetes auth ─────────────────
                echo ">>> Authenticating with Vault (Kubernetes auth)..."
                VAULT_TOKEN=$(vault write -field=token auth/kubernetes/login \
                  role="vault-snapshot" \
                  jwt="$(cat /var/run/secrets/kubernetes.io/serviceaccount/token)")

                if [ -z "$${VAULT_TOKEN}" ]; then
                  echo "ERROR: Failed to obtain Vault token"
                  exit 1
                fi
                export VAULT_TOKEN
                echo ">>> Vault token obtained successfully."

                # ── Create snapshot ───────────────────────────────────────────
                echo ">>> Checking Vault connectivity..."
                if ! vault status > /dev/null 2>&1; then
                  echo "ERROR: Cannot reach Vault at $${VAULT_ADDR}"
                  exit 1
                fi

                TIMESTAMP=$(date +%Y-%m-%d-%H-%M-%S)
                SNAPSHOT_FILE="vault-snapshot-${var.environment}-$${TIMESTAMP}.snap"
                SNAPSHOT_PATH="/tmp/$${SNAPSHOT_FILE}"

                echo ">>> Taking Raft snapshot: $${SNAPSHOT_FILE}"
                vault operator raft snapshot save "$${SNAPSHOT_PATH}"
                echo ">>> Snapshot size: $(du -sh "$${SNAPSHOT_PATH}" | cut -f1)"

                # ── Upload to OpenStack Swift ──────────────────────────────────
                echo ">>> Uploading to Swift container: $${SWIFT_CONTAINER}"
                swift \
                  --os-auth-url                      "$${OS_AUTH_URL}" \
                  --os-auth-type                     v3applicationcredential \
                  --os-application-credential-id     "$${OS_APPLICATION_CREDENTIAL_ID}" \
                  --os-application-credential-secret "$${OS_APPLICATION_CREDENTIAL_SECRET}" \
                  --insecure \
                  upload "$${SWIFT_CONTAINER}" "$${SNAPSHOT_PATH}" \
                  --object-name "$${SNAPSHOT_FILE}"

                echo ">>> Recent backups:"
                swift \
                  --os-auth-url                      "$${OS_AUTH_URL}" \
                  --os-auth-type                     v3applicationcredential \
                  --os-application-credential-id     "$${OS_APPLICATION_CREDENTIAL_ID}" \
                  --os-application-credential-secret "$${OS_APPLICATION_CREDENTIAL_SECRET}" \
                  --insecure \
                  list "$${SWIFT_CONTAINER}" | grep "vault-snapshot" | tail -10 || true

                rm -f "$${SNAPSHOT_PATH}"
                echo ">>> Vault snapshot backup completed successfully."
              EOT
              ]

              env {
                name  = "VAULT_ADDR"
                value = "http://vault.${var.namespace}.svc.cluster.local:8200"
              }

              # No VAULT_TOKEN env — token is obtained dynamically via Kubernetes auth

              env {
                name = "OS_AUTH_URL"
                value_from {
                  secret_key_ref {
                    name = "openstack-swift-credentials"
                    key  = "os_auth_url"
                  }
                }
              }

              env {
                name = "OS_APPLICATION_CREDENTIAL_ID"
                value_from {
                  secret_key_ref {
                    name = "openstack-swift-credentials"
                    key  = "os_application_credential_id"
                  }
                }
              }

              env {
                name = "OS_APPLICATION_CREDENTIAL_SECRET"
                value_from {
                  secret_key_ref {
                    name = "openstack-swift-credentials"
                    key  = "os_application_credential_secret"
                  }
                }
              }

              env {
                name = "SWIFT_CONTAINER"
                value_from {
                  secret_key_ref {
                    name = "openstack-swift-credentials"
                    key  = "swift_container"
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_service_account.vault_snapshot_sa,
    helm_release.vault,
  ]
}
