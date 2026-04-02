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

  secret_keys = [
    { secret_key = "admin.password", property = "admin_password" },
    { secret_key = "server.secretkey", property = "server_secret_key" },
    { secret_key = "webhook.github.secret", property = "webhook_secret" },
    { secret_key = "webhook.gitlab.secret", property = "webhook_secret" },
    { secret_key = "webhook.bitbucket.secret", property = "webhook_secret" },
    { secret_key = "webhook.bitbucketserver.secret", property = "webhook_secret" },
    { secret_key = "webhook.bitbucket.uuid", property = "bitbucket_uuid" },
  ]

  depends_on = [module.argocd]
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
    { secret_key = "jenkins-viewer-password", property = "viewer_password" },
    { secret_key = "datadog-api-key", property = "datadog_api_key" },
    { secret_key = "jira-webhook-secret", property = "jira_webhook_secret" },
    { secret_key = "HARBOR_ADMIN_PASSWORD", property = "harbor_admin_password" },
  ]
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
    { secret_key = "admin_password", property = "admin_password" },
    { secret_key = "postgres_password", property = "postgres_password" },
  ]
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
}

# module "redis_vault" {
#   source = "../../../modules/vault-service-secret"

#   enabled             = var.deploy_external_secrets_operator
#   service_name        = "redis-${var.environment}"
#   vault_path          = "redis/${var.environment}"
#   target_namespace    = "redis"
#   target_secret_name  = "redis-vault-credentials"
#   eso_service_account = "external-secrets-sa"
#   eso_namespace       = var.external_secrets_operator_namespace

#   secret_keys = [
#     { secret_key = "redis-password", property = "password" },
#   ]
# }

# ── Bitbucket credentials → argocd namespace (helm-appofapps repo) ───────────
module "bitbucket_argocd_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "bitbucket-argocd-${var.environment}"
  vault_path          = "bitbucket/${var.environment}"
  target_namespace    = "argocd"
  target_secret_name  = "bitbucket-repo-secret"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "username", property = "username" },
    { secret_key = "password", property = "password" },
    { secret_key = "type", property = "type" },
    { secret_key = "url", property = "url" },
  ]

  depends_on = [module.argocd]
}

# ── Bitbucket credentials → argocd namespace (magic-ai repo) ─────────────────
module "bitbucket_magic_ai_argocd_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "bitbucket-magic-ai-argocd-${var.environment}"
  vault_path          = "bitbucket-magic-ai/${var.environment}"
  target_namespace    = "argocd"
  target_secret_name  = "magic-ai-repo-secret"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "username", property = "username" },
    { secret_key = "password", property = "password" },
    { secret_key = "type", property = "type" },
    { secret_key = "url", property = "url" },
  ]

  depends_on = [module.argocd]
}

# ── Bitbucket credentials → argocd namespace (be-academy repo) ───────────────
module "bitbucket_be_academy_argocd_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "bitbucket-be-academy-argocd-${var.environment}"
  vault_path          = "bitbucket-be-academy/${var.environment}"
  target_namespace    = "argocd"
  target_secret_name  = "be-academy-repo-secret"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "username", property = "username" },
    { secret_key = "password", property = "password" },
    { secret_key = "type", property = "type" },
    { secret_key = "url", property = "url" },
  ]

  depends_on = [module.argocd]
}

# ── Bitbucket credentials → argocd namespace (fe-academy repo) ───────────────
module "bitbucket_fe_academy_argocd_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "bitbucket-fe-academy-argocd-${var.environment}"
  vault_path          = "bitbucket-fe-academy/${var.environment}"
  target_namespace    = "argocd"
  target_secret_name  = "fe-academy-repo-secret"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "username", property = "username" },
    { secret_key = "password", property = "password" },
    { secret_key = "type", property = "type" },
    { secret_key = "url", property = "url" },
  ]

  depends_on = [module.argocd]
}

# ── Bitbucket credentials → argocd namespace (strapi repo) ───────────────────
module "bitbucket_strapi_argocd_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "bitbucket-strapi-argocd-${var.environment}"
  vault_path          = "bitbucket-strapi/${var.environment}"
  target_namespace    = "argocd"
  target_secret_name  = "strapi-repo-secret"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "username", property = "username" },
    { secret_key = "password", property = "password" },
    { secret_key = "type", property = "type" },
    { secret_key = "url", property = "url" },
  ]

  depends_on = [module.argocd]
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

  depends_on = [module.minio]
}

# ── Bitbucket credentials → argocd namespace (helm-appofapps repo) ─────────────
module "bitbucket_helmappofapps_argocd_vault" {
  source = "../../../modules/vault-service-secret"

  enabled             = var.deploy_external_secrets_operator
  service_name        = "bitbucket-helmappofapps-argocd-${var.environment}"
  vault_path          = "bitbucket-helmappofapps/${var.environment}"
  target_namespace    = "argocd"
  target_secret_name  = "bitbucket-repo-secret"
  eso_service_account = "external-secrets-sa"
  eso_namespace       = var.external_secrets_operator_namespace

  secret_keys = [
    { secret_key = "username", property = "username" },
    { secret_key = "password", property = "password" },
    { secret_key = "type", property = "type" },
    { secret_key = "url", property = "url" },
  ]

  depends_on = [module.argocd]
}
