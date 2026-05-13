module "harbor_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "harbor-${var.environment}"
  vault_path          = "harbor/${var.environment}"
  target_namespace    = var.harbor_namespace
  target_secret_name  = "harbor-vault-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "HARBOR_ADMIN_PASSWORD", property = "HARBOR_ADMIN_PASSWORD" },
    { secret_key = "secretKey", property = "secretKey" },
    { secret_key = "POSTGRES_PASSWORD", property = "POSTGRES_PASSWORD" },
    { secret_key = "REDIS_PASSWORD", property = "REDIS_PASSWORD" },
  ]

  depends_on = [kubernetes_namespace.harbor, module.external_secrets_operator]
}

# Harbor Helm chart's internal PostgreSQL StatefulSet always mounts a secret named
# "harbor-database" via envFrom (hardcoded in the chart template), regardless of
# database.internal.existingSecret. Setting existingSecret stops the chart from
# auto-generating that secret, so we must create it explicitly via ESO.
module "harbor_database_vault" {
  source = "../../../modules/vault-service-secret"

  enabled                = var.deploy_external_secrets_operator
  service_name           = "harbor-database-${var.environment}"
  vault_path             = "harbor/${var.environment}"
  target_namespace       = var.harbor_namespace
  target_secret_name     = "harbor-database"
  eso_service_account    = "external-secrets-sa"
  eso_namespace          = var.external_secrets_operator_namespace
  creation_policy        = "Owner"
  helm_release_name      = "harbor"
  helm_release_namespace = var.harbor_namespace

  secret_keys = [
    { secret_key = "POSTGRES_PASSWORD", property = "POSTGRES_PASSWORD" },
  ]

  depends_on = [module.harbor_vault, kubernetes_namespace.harbor, module.external_secrets_operator]
}

# harbor-core secret is Helm-generated and contains POSTGRESQL_PASSWORD = "changeit".
# ESO uses Merge policy to patch only that key with the real Vault password,
# leaving Helm-managed keys (CSRF_KEY, tls.crt, tls.key, tokens) untouched.
module "harbor_core_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "harbor-core-${var.environment}"
  vault_path          = "harbor/${var.environment}"
  target_namespace    = var.harbor_namespace
  target_secret_name  = "harbor-core"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace
  creation_policy     = "Merge"
  refresh_interval    = "1m0s"

  secret_keys = [
    { secret_key = "POSTGRESQL_PASSWORD", property = "POSTGRES_PASSWORD" },
  ]

  depends_on = [module.harbor_vault, module.external_secrets_operator]
}

# harbor-exporter secret is Helm-generated and contains HARBOR_DATABASE_PASSWORD = "changeit".
# ESO uses Merge policy to patch only that key with the real Vault password.
module "harbor_exporter_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "harbor-exporter-${var.environment}"
  vault_path          = "harbor/${var.environment}"
  target_namespace    = var.harbor_namespace
  target_secret_name  = "harbor-exporter"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace
  creation_policy     = "Merge"
  refresh_interval    = "1m0s"

  secret_keys = [
    { secret_key = "HARBOR_DATABASE_PASSWORD", property = "POSTGRES_PASSWORD" },
  ]

  depends_on = [module.harbor_vault, module.external_secrets_operator]
}

# ── Harbor image pull secret ──────────────────────────────────────────────────
# imagePullSecrets are namespace-scoped — Kubernetes only reads them from the
# SAME namespace as the pod. Create one instance per namespace whose pods pull
# images from Harbor.
#
# Vault path: secret/data/harbor/<env>  keys required:
#   harbor_pull_username  → e.g. "admin" or a robot account
#   harbor_pull_password  → corresponding password / robot token
#
# Reference in a pod spec:
#   imagePullSecrets:
#     - name: harbor-pull-secret

locals {
  # Add every namespace whose pods pull images from Harbor.
  harbor_pull_secret_namespaces = toset([
    var.harbor_namespace,
    "academy-platform-prod",
    "strapi-prod",
  ])
}

module "harbor_pull_secret_vault" {
  for_each = var.deploy_external_secrets_operator ? local.harbor_pull_secret_namespaces : toset([])

  source = "../../../modules/vault-service-secret"

  enabled             = true
  service_name        = "harbor-pull-secret-${each.key}-${var.environment}"
  vault_path          = "harbor/${var.environment}"
  target_namespace    = each.key
  target_secret_name  = "harbor-pull-secret"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace
  creation_policy     = "Owner"
  secret_type         = "kubernetes.io/dockerconfigjson"

  template_data = {
    ".dockerconfigjson" = "{\"auths\":{\"${var.harbor_hostname}\":{\"username\":\"{{ .harbor_pull_username }}\",\"password\":\"{{ .harbor_pull_password }}\",\"auth\":\"{{ printf \"%s:%s\" .harbor_pull_username .harbor_pull_password | b64enc }}\"}}}"
  }

  secret_keys = [
    { secret_key = "harbor_pull_username", property = "harbor_pull_username" },
    { secret_key = "harbor_pull_password", property = "harbor_pull_password" },
  ]

  depends_on = [module.harbor_vault, kubernetes_namespace.harbor]
}

# The ArgoCD Helm chart auto-creates argocd-repo-bitbucket-helm-appofapps with
# only url+type (no credentials). ESO merges the Bitbucket username/password into
# it so ArgoCD can authenticate to the helm-appofapps repository.
module "argocd_helmrepo_credentials_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "argocd-helmrepo-credentials-${var.environment}"
  vault_path          = "bitbucket/${var.environment}"
  target_namespace    = "argocd"
  target_secret_name  = "argocd-repo-bitbucket-helm-appofapps"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace
  creation_policy     = "Merge"

  secret_keys = [
    { secret_key = "username", property = "username" },
    { secret_key = "password", property = "password" },
  ]

  depends_on = [module.argocd, module.external_secrets_operator]
}

module "argocd_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "argocd-${var.environment}"
  vault_path          = "argocd/${var.environment}"
  target_namespace    = "argocd"
  target_secret_name  = "argocd-secret"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace
  # Helm creates argocd-secret with its own ownership metadata.
  # Using Merge prevents ESO from taking ownership and triggering the
  # "invalid ownership metadata" error on subsequent helm installs/upgrades.
  creation_policy     = "Merge"

  secret_keys = [
    { secret_key = "admin.password", property = "admin_password" },
    { secret_key = "server.secretkey", property = "server_secret_key" },
    { secret_key = "webhook.github.secret", property = "webhook_secret" },
    { secret_key = "webhook.gitlab.secret", property = "webhook_secret" },
    { secret_key = "webhook.bitbucket.secret", property = "webhook_secret" },
    { secret_key = "webhook.bitbucketserver.secret", property = "webhook_secret" },
    { secret_key = "webhook.bitbucket.uuid", property = "bitbucket_uuid" },
  ]

  depends_on = [module.argocd, module.external_secrets_operator]
}

module "jenkins_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "jenkins-${var.environment}"
  vault_path          = "jenkins/${var.environment}"
  target_namespace    = var.jenkins_namespace
  target_secret_name  = "jenkins-vault-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "jenkins-admin-user", property = "admin_user" },
    { secret_key = "jenkins-admin-password", property = "admin_password" },
    { secret_key = "jenkins-ahmad-password", property = "ahmad_password" },
    { secret_key = "jenkins-viewer-password", property = "viewer_password" },
    { secret_key = "datadog-api-key", property = "datadog_api_key" },
    { secret_key = "jira-webhook-secret", property = "jira_webhook_secret" },
    { secret_key = "HARBOR_ADMIN_PASSWORD", property = "harbor_admin_password" },
  ]

  depends_on = [module.external_secrets_operator]
}

module "keycloak_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "keycloak-${var.environment}"
  vault_path          = "keycloak/${var.environment}"
  target_namespace    = var.keycloak_opt_namespace
  target_secret_name  = "keycloak-vault-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "admin_password",   property = "admin_password" },
    { secret_key = "postgres-password", property = "postgres_password" },
  ]

  depends_on = [module.external_secrets_operator]
}

module "grafana_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "grafana-${var.environment}"
  vault_path          = "grafana/${var.environment}"
  target_namespace    = "monitoring"
  target_secret_name  = "grafana-vault-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "admin-user", property = "admin_user" },
    { secret_key = "admin-password", property = "admin_password" },
    { secret_key = "viewer-password", property = "viewer_password" },
    { secret_key = "mohammad-password", property = "mohammad_password" },
  ]

  depends_on = [module.external_secrets_operator]
}

module "redis_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator && var.redis_enable_deployment
  service_name        = "redis-${var.environment}"
  vault_path          = "redis/${var.environment}"
  target_namespace    = var.redis_namespace
  target_secret_name  = "redis-vault-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  # Vault field: password → K8s key: redis-password (matches Bitnami chart existingSecretPasswordKey)
  secret_keys = [
    { secret_key = "redis-password", property = "password" },
  ]

  depends_on = [module.external_secrets_operator]
}

# ── Bitbucket credentials → argocd namespace (ArgoCD repo secrets) ───────────
# ArgoCD repo secrets (helm-appofapps, magic-ai, be-academy, fe-academy, strapi) are
# generated by the helm-appofapps chart as ExternalSecret resources (repositories.yaml),
# referencing the ClusterSecretStore created by this module ("argocd-bitbucket-vault-store").
module "argocd_bitbucket_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "argocd-bitbucket"
  vault_path          = "bitbucket/${var.environment}"
  vault_policy_path   = "bitbucket/*"
  target_namespace    = var.argocd_namespace
  target_secret_name  = "argocd-bitbucket-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "username", property = "username" },
    { secret_key = "password", property = "password" },
  ]

  depends_on = [module.external_secrets_operator]
}

# ── Bitbucket credentials → jenkins namespace ─────────────────────────────────
module "bitbucket_jenkins_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "bitbucket-jenkins-${var.environment}"
  vault_path          = "bitbucket/${var.environment}"
  target_namespace    = var.jenkins_namespace
  target_secret_name  = "bitbucket-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "username", property = "username" },
    { secret_key = "password", property = "password" },
  ]

  depends_on = [module.external_secrets_operator]
}


# ── MinIO credentials → keycloak-opt namespace (init-theme container) ───────────
module "minio_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "minio-${var.environment}"
  vault_path          = "minio/${var.environment}"
  target_namespace    = var.keycloak_opt_namespace
  target_secret_name  = "minio-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "access-key", property = "access_key" },
    { secret_key = "secret-key", property = "root_password" },
  ]

  depends_on = [module.minio, module.external_secrets_operator]
}

# ── MinIO credentials → minio namespace (Helm chart auth) ────────────────────
# Vault path: secret/data/minio/${environment}  keys: access_key, root_password
# Chart reads: auth.existingSecret=minio-vault-credentials, keys user + password
module "minio_app_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator && var.minio_enable_deployment
  service_name        = "minio-app-${var.environment}"
  vault_path          = "minio/${var.environment}"
  target_namespace    = var.minio_namespace
  target_secret_name  = "minio-vault-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "user",     property = "access_key" },
    { secret_key = "password", property = "root_password" },
  ]

  depends_on = [module.external_secrets_operator]
}

# ── be-academy Swift backup credentials → academy-platform-<env> namespace ────────
# All keys (Swift creds + pgpassword) live in secret/swift-backup.
# pgpassword is stored as plain-text there — NOT the encrypted DB_PASSWORD from be-academy/app.
#
#  Vault key layout (all under secret/swift-backup):
#    os_auth_url                      – shared across all environments
#    os_application_credential_id     – shared across all environments
#    os_application_credential_secret – shared across all environments
#    swift_container_dev              – icsjo-dev-academy-postgress-backup
#    swift_container_demo             – icsjo-demo-academy-postgress-backup

# locals {
#   # Map of academy environments → their Vault property names for container
#   academy_swift_envs = {
#     "dev"  = { namespace = "academy-platform-dev",  container_property = "swift_container_dev"  }
#     "demo" = { namespace = "academy-platform-demo", container_property = "swift_container_demo" }
#   }
# }

# module "academy_swift_backup_vault" {
#   for_each = var.deploy_external_secrets_operator ? local.academy_swift_envs : {}

#   source = "../../../modules/vault-service-secret"

#   enabled             = true
#   service_name        = "academy-swift-backup-${each.key}"
#   vault_path          = "swift-backup"
#   target_namespace    = each.value.namespace
#   target_secret_name  = "openstack-swift-credentials"
#   eso_service_account = "external-secrets-sa"
#   eso_namespace       = var.external_secrets_operator_namespace

#   secret_keys = [
#     { secret_key = "os_auth_url",                      property = "os_auth_url" },
#     { secret_key = "os_application_credential_id",     property = "os_application_credential_id" },
#     { secret_key = "os_application_credential_secret", property = "os_application_credential_secret" },
#     { secret_key = "swift_container",                  property = each.value.container_property },
#   ]
# }


# # ── Keycloak Swift backup credentials → keycloak-opt namespace ─────────────────
# # Reuses the same Swift creds (secret/swift-backup) + pgpassword from secret/keycloak/<env>
# module "keycloak_swift_backup_vault" {
#   source = "../../../modules/vault-service-secret"

#   enabled             = var.deploy_external_secrets_operator
#   service_name        = "keycloak-swift-backup-${var.environment}"
#   vault_path          = "swift-backup"
#   target_namespace    = var.keycloak_opt_namespace
#   target_secret_name  = "openstack-swift-credentials"
#   eso_service_account = "external-secrets-sa"
#   eso_namespace       = var.external_secrets_operator_namespace

#   secret_keys = [
#     { secret_key = "os_auth_url",                      property = "os_auth_url" },
#     { secret_key = "os_application_credential_id",     property = "os_application_credential_id" },
#     { secret_key = "os_application_credential_secret", property = "os_application_credential_secret" },
#     { secret_key = "swift_container",                  property = "swift_container_keycloak" },
#   ]
# }

# ── Strapi Swift backup credentials → strapi-dev namespace ────────────────────
# module "strapi_swift_backup_vault" {
#   source = "../../../modules/vault-service-secret"

#   enabled             = var.deploy_external_secrets_operator
#   service_name        = "strapi-swift-backup-${var.environment}"
#   vault_path          = "swift-backup"
#   target_namespace    = "strapi-dev"
#   target_secret_name  = "openstack-swift-credentials"
#   eso_service_account = "external-secrets-sa"
#   eso_namespace       = var.external_secrets_operator_namespace

#   secret_keys = [
#     { secret_key = "os_auth_url",                      property = "os_auth_url" },
#     { secret_key = "os_application_credential_id",     property = "os_application_credential_id" },
#     { secret_key = "os_application_credential_secret", property = "os_application_credential_secret" },
#     { secret_key = "swift_container",                  property = "swift_container_strapi" },
#   ]
# }

# ── SonarQube Swift backup credentials → sonarqube namespace ─────────────────
module "sonarqube_swift_backup_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator && var.deploy_sonarqube
  service_name        = "sonarqube-swift-backup-${var.environment}"
  vault_path          = "swift-backup"
  target_namespace    = var.sonarqube_namespace
  target_secret_name  = "openstack-swift-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "os_auth_url", property = "os_auth_url" },
    { secret_key = "os_application_credential_id", property = "os_application_credential_id" },
    { secret_key = "os_application_credential_secret", property = "os_application_credential_secret" },
    { secret_key = "swift_container", property = "swift_container_sonarqube" },
  ]

  depends_on = [kubernetes_namespace.sonarqube, module.external_secrets_operator]
}

# ── Strapi credentials from Vault ─────────────────────────────────────────────
# Vault path: secret/data/strapi/prod  Required keys:
#   APP_KEYS                           – session middleware keys (comma-separated base64 values)
#   API_TOKEN_SALT                     – salt for API token generation
#   ADMIN_JWT_SECRET                   – JWT secret for admin panel
#   TRANSFER_TOKEN_SALT                – salt for transfer token generation
#   JWT_SECRET                         – JWT secret for API
#   DATABASE_USERNAME                  – MySQL username
#   DATABASE_PASSWORD                  – MySQL password
#   STRAPI_ADMIN_CLIENT_PREVIEW_SECRET – preview secret
#
# NOTE: The strapi Helm chart owns the ClusterSecretStore (strapi-prod-vault-store)
# and ExternalSecret resources. This module provisions the Vault policy + auth role
# so ESO can authenticate. On a fresh cluster, apply this module before deploying
# the Helm chart via ArgoCD.
# module "strapi_vault" {
#   source = "../../../modules/vault-service-secret"

#   enabled             = var.deploy_external_secrets_operator
#   service_name        = "strapi-prod"
#   vault_path          = "strapi/prod"
#   target_namespace    = "strapi-prod"
#   target_secret_name  = "strapi-prod-vault-secrets"
#   eso_service_account = "external-secrets-sa"
#   eso_namespace       = var.external_secrets_operator_namespace

#   secret_keys = [
#     { secret_key = "APP_KEYS",                           property = "APP_KEYS" },
#     { secret_key = "API_TOKEN_SALT",                     property = "API_TOKEN_SALT" },
#     { secret_key = "ADMIN_JWT_SECRET",                   property = "ADMIN_JWT_SECRET" },
#     { secret_key = "TRANSFER_TOKEN_SALT",                property = "TRANSFER_TOKEN_SALT" },
#     { secret_key = "JWT_SECRET",                         property = "JWT_SECRET" },
#     { secret_key = "DATABASE_USERNAME",                  property = "DATABASE_USERNAME" },
#     { secret_key = "DATABASE_PASSWORD",                  property = "DATABASE_PASSWORD" },
#     { secret_key = "STRAPI_ADMIN_CLIENT_PREVIEW_SECRET", property = "STRAPI_ADMIN_CLIENT_PREVIEW_SECRET" },
#   ]

#   depends_on = [module.external_secrets_operator]
# }

# ── SonarQube credentials from Vault ───────────────────────────────────────────
module "sonarqube_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator && var.deploy_sonarqube
  service_name        = "sonarqube-${var.environment}"
  vault_path          = "sonarqube/${var.environment}"
  target_namespace    = var.sonarqube_namespace
  target_secret_name  = "sonarqube-vault-credentials"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "SONARQUBE_ADMIN_PASSWORD", property = "SONARQUBE_ADMIN_PASSWORD" },
  ]

  depends_on = [kubernetes_namespace.sonarqube, module.external_secrets_operator]
}


