# ============================================================================
# Vault Raft Snapshot Backup – OpenStack Swift
# ============================================================================
# Prerequisites (one-time, manual):
#   1. Create a Vault policy and a periodic token with snapshot permissions:
#        vault policy write vault-snapshot - <<EOF
#        path "sys/storage/raft/snapshot" { capabilities = ["read"] }
#        EOF
#        vault token create -policy=vault-snapshot -period=768h -display-name=vault-snapshot
#   2. Store the token in a Kubernetes secret in the vault namespace:
#        kubectl -n vault create secret generic vault-snapshot-token \
#          --from-literal=token=<TOKEN>
#   3. Ensure the ESO secret "openstack-swift-credentials" is synced to the
#      vault namespace (see environments/dev/helm/vault-services-secrets.tf).
# ============================================================================

resource "kubernetes_cron_job_v1" "vault_snapshot" {
  count = var.vault_backup_enabled ? 1 : 0

  metadata {
    name      = "vault-snapshot-backup"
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
        backoff_limit             = 2
        active_deadline_seconds   = 1800

        template {
          metadata {
            labels = {
              app         = "vault"
              component   = "snapshot"
              environment = var.environment
            }
          }

          spec {
            restart_policy = "OnFailure"

            container {
              name    = "vault-snapshot"
              image   = "hashicorp/vault:${var.vault_image_tag}"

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
                  --os-auth-url                    "$${OS_AUTH_URL}" \
                  --os-auth-type                   v3applicationcredential \
                  --os-application-credential-id   "$${OS_APPLICATION_CREDENTIAL_ID}" \
                  --os-application-credential-secret "$${OS_APPLICATION_CREDENTIAL_SECRET}" \
                  --insecure \
                  upload "$${SWIFT_CONTAINER}" "$${SNAPSHOT_PATH}" \
                  --object-name "$${SNAPSHOT_FILE}"

                echo ">>> Recent backups:"
                swift \
                  --os-auth-url                    "$${OS_AUTH_URL}" \
                  --os-auth-type                   v3applicationcredential \
                  --os-application-credential-id   "$${OS_APPLICATION_CREDENTIAL_ID}" \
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

              env {
                name = "VAULT_TOKEN"
                value_from {
                  secret_key_ref {
                    name = "vault-snapshot-token"
                    key  = "token"
                  }
                }
              }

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

  depends_on = [helm_release.vault]
}
