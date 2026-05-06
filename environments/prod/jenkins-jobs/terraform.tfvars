# ==============================================================================
# Jenkins Jobs — Prod Environment Variables
# ==============================================================================

environment = "prod"

# Vault — vault_root_token is read from VAULT_TOKEN env var at runtime:
#   export VAULT_TOKEN=<root-or-service-token>
vault_hostname = "vault-prod.workspace.icsdev.net"

# Jenkins internal service URL inside the prod cluster
jenkins_url            = "http://jenkins.jenkins.svc.cluster.local:8080"
jenkins_admin_username = "admin"

# Git branch suffix: results in branch "PROD-vmind"
# Change to "" to use plain "PROD"
git_branch_suffix = "vmind"

# Git repository URLs
be_academy_git_url   = "https://bitbucket.org/icsjo/be_academy_platform.git"
fe_academy_git_url   = "https://bitbucket.org/icsjo/fe-academy.git"
landing_page_git_url = "https://bitbucket.org/icsjo/landing_page_academy_platform.git"
strapi_git_url       = "https://bitbucket.org/icsjo/strapi.git"

# Kubernetes namespaces
be_academy_prod_namespace   = "academy-platform-prod"
fe_academy_prod_namespace   = "academy-platform-prod"
landing_page_prod_namespace = "academy-platform-prod"
strapi_prod_namespace       = "strapi-prod"

# FE Academy prod environment build parameters
fe_academy_prod_app_url            = "https://be-academy-prod.workspace.icsdev.net"
fe_academy_prod_file_url           = "https://minio-prod.workspace.icsdev.net/icsjo-prod-fe-academy-assets"
fe_academy_prod_keycloak_url       = "https://keycloak-prod.workspace.icsdev.net"
fe_academy_prod_keycloak_realm     = "academy-prod"
fe_academy_prod_keycloak_client_id = "frontend-app"
fe_academy_prod_redirect_uri       = "https://fe-academy-prod.workspace.icsdev.net/auth/callback"
