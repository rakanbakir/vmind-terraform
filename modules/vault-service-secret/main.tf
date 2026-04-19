# ============================================================================
# Module: vault-service-secret
#
# Creates per-service Vault integration:
#   vault_policy                       → grants read on secret/data/<vault_policy_path|vault_path>
#   vault_kubernetes_auth_backend_role → binds ESO SA to the policy
#   ClusterSecretStore                 → ESO connection config (cluster-scoped)
#   ExternalSecret                     → pulls Vault keys → K8s Secret
#
# vault_path        → used by ExternalSecret remoteRef (exact path, e.g. "grafana/dev")
# vault_policy_path → used by Vault policy; supports wildcards (e.g. "grafana/*").
#                     Defaults to vault_path when not set.
#
# Usage:
#   module "grafana_vault" {
#     source             = "./modules/vault-service-secret"
#     service_name       = "grafana-dev"
#     vault_path         = "grafana/dev"
#     vault_policy_path  = "grafana/*"   # optional — omit to scope policy to vault_path only
#     target_namespace   = "monitoring"
#     target_secret_name = "grafana-vault-credentials"
#     secret_keys = [
#       { secret_key = "admin-user",     property = "admin_user"     },
#       { secret_key = "admin-password", property = "admin_password" },
#     ]
#   }
# ============================================================================

# ── Vault Policy ──────────────────────────────────────────────────────────────
resource "vault_policy" "this" {
  count = var.enabled ? 1 : 0

  name = var.service_name
  policy = <<-EOT
    path "secret/data/${var.vault_policy_path != "" ? var.vault_policy_path : var.vault_path}" {
      capabilities = ["read"]
    }
    path "secret/metadata/${var.vault_policy_path != "" ? var.vault_policy_path : var.vault_path}" {
      capabilities = ["read", "list"]
    }
  EOT
}

# ── Vault Kubernetes Auth Role ────────────────────────────────────────────────
resource "vault_kubernetes_auth_backend_role" "this" {
  count = var.enabled ? 1 : 0

  backend                          = "kubernetes"
  role_name                        = var.service_name
  bound_service_account_names      = [var.eso_service_account]
  bound_service_account_namespaces = [var.eso_namespace]
  token_policies                   = [vault_policy.this[0].name]
  token_ttl                        = 3600

  depends_on = [vault_policy.this]
}

# ── ESO ClusterSecretStore (cluster-scoped, per service) ─────────────────────
resource "kubernetes_manifest" "secret_store" {
  count = var.enabled ? 1 : 0

  field_manager {
    force_conflicts = true
  }

  manifest = {
    apiVersion = "external-secrets.io/v1"
    kind       = "ClusterSecretStore"
    metadata = {
      name = "${var.service_name}-vault-store"
    }
    spec = {
      provider = {
        vault = {
          server  = var.vault_address
          path    = "secret"
          version = "v2"
          auth = {
            kubernetes = {
              mountPath = "kubernetes"
              role      = var.service_name
              serviceAccountRef = {
                name      = var.eso_service_account
                namespace = var.eso_namespace
              }
            }
          }
        }
      }
    }
  }

  depends_on = [vault_kubernetes_auth_backend_role.this]
}

# ── ESO ExternalSecret ────────────────────────────────────────────────────────
resource "kubernetes_manifest" "external_secret" {
  count = var.enabled ? 1 : 0

  field_manager {
    force_conflicts = true
  }

  # kubernetes_manifest has a known provider bug with CRD fields that ESO sets
  # at runtime (template.data, template.type): it generates UnknownVal during
  # plan causing "Provider produced invalid plan". The fix is to omit those keys
  # from the manifest entirely (using merge()) when they have no value, rather
  # than setting them to null. Absent keys are not tracked as computed unknowns.

  manifest = {
    apiVersion = "external-secrets.io/v1"
    kind       = "ExternalSecret"
    metadata = {
      name      = "${var.service_name}-external-secret"
      namespace = var.target_namespace
    }
    spec = {
      refreshInterval = var.refresh_interval
      secretStoreRef = {
        name = "${var.service_name}-vault-store"
        kind = "ClusterSecretStore"
      }
      target = {
        name           = var.target_secret_name
        creationPolicy = var.creation_policy
        template = merge(
          {
            engineVersion = "v2"
            mergePolicy   = "Replace"
          },
          var.secret_type != "" ? { type = var.secret_type } : {},
          length(var.template_data) > 0 ? { data = var.template_data } : {},
          var.helm_release_name != "" ? {
            metadata = {
              labels = {
                "app.kubernetes.io/managed-by" = "Helm"
              }
              annotations = {
                "meta.helm.sh/release-name"      = var.helm_release_name
                "meta.helm.sh/release-namespace" = var.helm_release_namespace
              }
            }
          } : {}
        )
      }
      data = [
        for k in var.secret_keys : {
          secretKey = k.secret_key
          remoteRef = {
            key      = var.vault_path
            property = k.property
          }
        }
      ]
    }
  }

  depends_on = [kubernetes_manifest.secret_store]
}
