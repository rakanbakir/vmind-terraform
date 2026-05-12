# Kube-Prometheus-Stack installation using Helm
resource "helm_release" "kube_prometheus_stack" {
  name             = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = var.kube_prometheus_stack_version
  namespace        = var.namespace
  create_namespace = true

  # Merge file values with Terraform-interpolated overrides
  values = [
    file(var.values_file),
    yamlencode({
      crds = {
        upgradeJob = {
          enabled = true
        }
      }
      prometheusOperator = {
        image = {
          tag = var.prometheus_operator_version
        }
      }
      prometheus = {
        prometheusSpec = {
          externalLabels = {
            cluster = var.cluster_name
          }
          storageSpec = {
            volumeClaimTemplate = {
              spec = {
                storageClassName = var.storage_class
                resources = {
                  requests = {
                    storage = var.prometheus_storage_size
                  }
                }
              }
            }
          }
        }
      }
      alertmanager = {
        alertmanagerSpec = {
          storage = {
            volumeClaimTemplate = {
              spec = {
                storageClassName = var.storage_class
                resources = {
                  requests = {
                    storage = var.alertmanager_storage_size
                  }
                }
              }
            }
          }
        }
      }
      grafana = {
        grafana = {
          ini = {
            server = {
              root_url = "https://${var.grafana_hostname}"
            }
            rendering = {
              callback_url = "https://${var.grafana_hostname}"
            }
          }
        }
        ingress = {
          enabled        = true
          ingressClassName = var.ingress_class
          hosts = [var.grafana_hostname]
          tls = [{
            secretName = "grafana-tls"
            hosts      = [var.grafana_hostname]
          }]
          annotations = {
            "cert-manager.io/cluster-issuer" = var.cert_issuer
            "nginx.ingress.kubernetes.io/force-ssl-redirect" = "true"
            "nginx.ingress.kubernetes.io/ssl-redirect" = "true"
          }
        }
        persistence = {
          enabled          = true
          type             = "pvc"
          storageClassName = var.storage_class
          accessModes      = ["ReadWriteOnce"]
          size             = var.grafana_storage_size
          finalizers       = ["kubernetes.io/pvc-protection"]
        }
        defaultDashboardsTimezone = var.default_timezone
      }
    })
  ]
}

# ============================================================================
# Grafana Dashboard ConfigMaps
# ============================================================================

resource "kubernetes_config_map" "grafana_loki_dashboards" {
  metadata {
    name      = "loki-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Loki" }
  }
  data = {
    "loki.json"          = file("${path.module}/../../dashboards/loki.json")
    "loki-logs-app.json" = file("${path.module}/../../dashboards/loki-logs-app.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_ssl_dashboard" {
  metadata {
    name      = "ssl-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "SSL" }
  }
  data = {
    "dashboard-ssl-checker.json" = file("${path.module}/../../dashboards/dashboard-ssl-checker.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_kubernetes_dashboards" {
  metadata {
    name      = "kubernetes-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Kubernetes" }
  }
  data = {
    "kubernetes-eks-cluster.json" = file("${path.module}/../../dashboards/kubernetes-eks-cluster.json")
    "K8S-dashboard.json"          = file("${path.module}/../../dashboards/K8S-dashboard.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_jenkins_dashboards" {
  metadata {
    name      = "jenkins-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Jenkins" }
  }
  data = {
    "jenkins-performance-overview-9964.json"  = file("${path.module}/../../dashboards/jenkins-performance-overview-9964.json")
    "jenkins-enterprise-dora-dashboard.json" = file("${path.module}/../../dashboards/jenkins-enterprise-dora-dashboard.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_opencost_dashboards" {
  count = var.deploy_opencost ? 1 : 0

  metadata {
    name      = "opencost-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "OpenCost" }
  }
  data = {
    "opencost-overview.json"  = file("${path.module}/../../dashboards/opencost-overview.json")
    "opencost-namespace.json" = file("${path.module}/../../dashboards/opencost-namespace.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_blackbox_dashboards" {
  count = var.deploy_blackbox_exporter ? 1 : 0

  metadata {
    name      = "blackbox-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Blackbox" }
  }
  data = {
    "certificados.json" = file("${path.module}/../../dashboards/certificados.json")
  }
  depends_on = [helm_release.kube_prometheus_stack, var.blackbox_exporter_dependency]
}

resource "kubernetes_config_map" "grafana_applications_dashboards" {
  metadata {
    name      = "applications-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Applications" }
  }
  data = {
    "php-laravel-observability.json" = file("${path.module}/../../dashboards/php-laravel-observability.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_alerts_dashboards" {
  metadata {
    name      = "alerts-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "Alerts" }
  }
  data = {
    "alerts.json" = file("${path.module}/../../dashboards/alerts.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_hpa_dashboards" {
  metadata {
    name      = "hpa-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "HPA" }
  }
  data = {
    "hpa.json" = file("${path.module}/../../dashboards/hps.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_nginx_ingress_dashboards" {
  metadata {
    name      = "nginx-ingress-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "nginx-ingress" }
  }
  data = {
    "nginx-ingress-controller.json" = file("${path.module}/../../dashboards/nginx-ingress-controller.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

resource "kubernetes_config_map" "grafana_cert_manager_dashboards" {
  metadata {
    name      = "cert-manager-dashboards"
    namespace = var.namespace
    labels    = { grafana_dashboard = "1" }
    annotations = { grafana_folder = "cert-manager" }
  }
  data = {
    "cert-manager-Kubernetes.json" = file("${path.module}/../../dashboards/cert-manager-Kubernetes.json")
  }
  depends_on = [helm_release.kube_prometheus_stack]
}

# ============================================================================
# Prometheus MSTeams
# ============================================================================

resource "helm_release" "prometheus_msteams" {
  count = var.deploy_prometheus_msteams ? 1 : 0

  name             = "prometheus-msteams"
  repository       = "https://prometheus-msteams.github.io/prometheus-msteams"
  chart            = "prometheus-msteams"
  version          = var.prometheus_msteams_chart_version
  namespace        = var.prometheus_msteams_namespace
  create_namespace = true

  values = [
    templatefile("${path.module}/../../helm_values/prometheus-msteams.yaml", {
      teamsWebhookUrl = var.prometheus_msteams_webhook_url
    })
  ]

  depends_on = [helm_release.kube_prometheus_stack]
}

# ============================================================================
# Grafana User Creation Job
# ============================================================================

resource "kubernetes_job" "grafana_create_users" {
  count = length(var.grafana_users) > 0 ? 1 : 0

  metadata {
    name      = "grafana-create-users"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name"       = "grafana-create-users"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  spec {
    template {
      metadata {
        name = "grafana-create-users"
      }

      spec {
        container {
          name    = "create-users"
          image   = "curlimages/curl:8.9.1"
          command = ["/bin/sh", "-c"]
          args = [<<-EOF
#!/bin/sh
set -e

GRAFANA_URL="http://kube-prometheus-stack-grafana.${var.namespace}.svc.cluster.local:80"

echo "Waiting for Grafana to be ready..."
until curl -s -f "$GRAFANA_URL/api/health"; do
  echo "Grafana not ready, waiting..."
  sleep 10
done
echo "Grafana is ready!"

create_user() {
  local username=$1
  local password=$2
  local email=$3
  local role=$4

  echo "Processing user: $username (Role: $role)"

  CHECK_RESPONSE=$(curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" \
    "$GRAFANA_URL/api/users/lookup?loginOrEmail=$username")

  if echo "$CHECK_RESPONSE" | grep -q '"id"'; then
    echo "User '$username' already exists, updating password..."
    USER_ID=$(echo "$CHECK_RESPONSE" | grep -o '"id":[0-9]*' | cut -d':' -f2)
    curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" -X PUT \
      "$GRAFANA_URL/api/admin/users/$USER_ID/password" \
      -H "Content-Type: application/json" \
      -d "{\"password\":\"$password\"}"
    echo "Password updated for '$username'"
  else
    echo "Creating user '$username'..."
    CREATE_RESPONSE=$(curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" -X POST \
      "$GRAFANA_URL/api/admin/users" \
      -H "Content-Type: application/json" \
      -d "{\"name\":\"$username\",\"email\":\"$email\",\"login\":\"$username\",\"password\":\"$password\"}")
    USER_ID=$(echo "$CREATE_RESPONSE" | grep -o '"id":[0-9]*' | cut -d':' -f2)
    if [ -z "$USER_ID" ]; then
      echo "Warning: Failed to create user '$username': $CREATE_RESPONSE"
      return 1
    fi
    echo "User '$username' created with ID: $USER_ID"
  fi

  ORG_CHECK=$(curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" "$GRAFANA_URL/api/org/users")
  if echo "$ORG_CHECK" | grep -q "\"login\":\"$username\""; then
    curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" -X PATCH \
      "$GRAFANA_URL/api/org/users/$USER_ID" \
      -H "Content-Type: application/json" \
      -d "{\"role\":\"$role\"}"
  else
    curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" -X POST \
      "$GRAFANA_URL/api/org/users" \
      -H "Content-Type: application/json" \
      -d "{\"loginOrEmail\":\"$username\",\"role\":\"$role\"}"
  fi
  echo "User '$username' configured with role '$role'!"
}

echo "$GRAFANA_USERS_JSON" | while IFS='|' read -r username pass_env_key email role; do
  [ -z "$username" ] && continue
  password=$(eval echo "\$$pass_env_key")
  create_user "$username" "$password" "$email" "$role" || true
done

echo "Grafana user creation completed!"
EOF
          ]

          env {
            name = "GRAFANA_ADMIN_PASSWORD"
            value_from {
              secret_key_ref {
                name = "grafana-vault-credentials"
                key  = "admin-password"
              }
            }
          }

          dynamic "env" {
            for_each = var.grafana_users
            iterator = user_env
            content {
              name = "GRAFANA_USER_PASSWORD_${upper(user_env.key)}"
              value_from {
                secret_key_ref {
                  name = "grafana-vault-credentials"
                  key  = "${user_env.key}-password"
                }
              }
            }
          }

          env {
            name  = "GRAFANA_USERS_JSON"
            value = join("\n", [for username, user in var.grafana_users : "${username}|GRAFANA_USER_PASSWORD_${upper(username)}|${coalesce(user.email, "${username}@grafana.local")}|${user.role}"])
          }
        }

        restart_policy = "Never"
      }
    }

    backoff_limit = 3
  }

  depends_on = [helm_release.kube_prometheus_stack]
}
# ============================================================================
# Grafana Viewer User – Reconciliation CronJob
# ============================================================================
# Runs on a configurable schedule to ensure the "viewer" user always exists
# in the vmind Grafana instance with the Viewer role.
# Password is read from the same 'grafana-vault-credentials' secret used by
# the one-shot job above.

resource "kubernetes_cron_job_v1" "grafana_viewer_user" {
  count = contains(keys(var.grafana_users), "viewer") ? 1 : 0

  metadata {
    name      = "grafana-ensure-viewer-user"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name"       = "grafana-ensure-viewer-user"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  spec {
    schedule                      = var.grafana_viewer_cronjob_schedule
    concurrency_policy            = "Forbid"
    successful_jobs_history_limit = 3
    failed_jobs_history_limit     = 3

    job_template {
      metadata {
        labels = {
          "app.kubernetes.io/name" = "grafana-ensure-viewer-user"
        }
      }

      spec {
        backoff_limit = 2

        template {
          metadata {}

          spec {
            restart_policy = "OnFailure"

            container {
              name    = "ensure-viewer"
              image   = "curlimages/curl:8.9.1"
              command = ["/bin/sh", "-c"]
              args = [<<-EOF
#!/bin/sh
set -e

GRAFANA_URL="http://kube-prometheus-stack-grafana.${var.namespace}.svc.cluster.local:80"
USERNAME="viewer"
EMAIL="viewer@grafana.local"
ROLE="Viewer"

echo "=== Grafana viewer-user reconciliation ==="
echo "Waiting for Grafana to be ready..."
RETRIES=0
until curl -s -f "$GRAFANA_URL/api/health" > /dev/null 2>&1; do
  RETRIES=$((RETRIES + 1))
  if [ "$RETRIES" -ge 18 ]; then
    echo "ERROR: Grafana not ready after 3 minutes, aborting."
    exit 1
  fi
  echo "  Not ready yet (attempt $RETRIES), retrying in 10s..."
  sleep 10
done
echo "Grafana is ready."

# Look up existing user
CHECK=$(curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" \
  "$GRAFANA_URL/api/users/lookup?loginOrEmail=$USERNAME")

if echo "$CHECK" | grep -q '"id"'; then
  USER_ID=$(echo "$CHECK" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)
  echo "User '$USERNAME' already exists (id=$USER_ID). Syncing password..."
  curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" -X PUT \
    "$GRAFANA_URL/api/admin/users/$USER_ID/password" \
    -H "Content-Type: application/json" \
    -d "{\"password\":\"$GRAFANA_VIEWER_PASSWORD\"}"
  echo "Password synced."
else
  echo "User '$USERNAME' not found. Creating..."
  RESP=$(curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" -X POST \
    "$GRAFANA_URL/api/admin/users" \
    -H "Content-Type: application/json" \
    -d "{\"name\":\"$USERNAME\",\"email\":\"$EMAIL\",\"login\":\"$USERNAME\",\"password\":\"$GRAFANA_VIEWER_PASSWORD\"}")
  echo "Create response: $RESP"
  USER_ID=$(echo "$RESP" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)
  if [ -z "$USER_ID" ]; then
    echo "ERROR: Failed to create user '$USERNAME'."
    exit 1
  fi
  echo "User '$USERNAME' created with id=$USER_ID."
fi

# Ensure correct org role
ORG_USERS=$(curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" "$GRAFANA_URL/api/org/users")
if echo "$ORG_USERS" | grep -q "\"login\":\"$USERNAME\""; then
  echo "Patching org role to '$ROLE'..."
  curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" -X PATCH \
    "$GRAFANA_URL/api/org/users/$USER_ID" \
    -H "Content-Type: application/json" \
    -d "{\"role\":\"$ROLE\"}"
else
  echo "Adding user to org with role '$ROLE'..."
  curl -s -u "admin:$GRAFANA_ADMIN_PASSWORD" -X POST \
    "$GRAFANA_URL/api/org/users" \
    -H "Content-Type: application/json" \
    -d "{\"loginOrEmail\":\"$USERNAME\",\"role\":\"$ROLE\"}"
fi

echo "=== Done: viewer user is healthy. ==="
EOF
              ]

              env {
                name = "GRAFANA_ADMIN_PASSWORD"
                value_from {
                  secret_key_ref {
                    name = "grafana-vault-credentials"
                    key  = "admin-password"
                  }
                }
              }

              env {
                name = "GRAFANA_VIEWER_PASSWORD"
                value_from {
                  secret_key_ref {
                    name = "grafana-vault-credentials"
                    key  = "viewer-password"
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.kube_prometheus_stack]
}