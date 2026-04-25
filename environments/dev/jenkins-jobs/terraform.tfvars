# Jenkins Development Environment Variables

# Magic AI Configuration
magic_ai_dev_db_password    = "eSZ0#X[N>1trq!G4H5:b()1KM!9!"
magic_ai_dev_redis_password = "dev-redis-password"

# Jenkins Server Configuration
deploy_jenkins_server = false # Jenkins is deployed in main infrastructure
create_jenkins_job    = true

# Jenkins Credentials
jenkons_admin_username = "admin"
# jenkins_admin_password = ""  # managed by Vault at secret/jenkins/dev → admin_password
jenkons_url            = "http://jenkins.jenkins.svc.cluster.local:8080"

# Vault Configuration
# vault_hostname defaults to "vault-dev.workspace.icsdev.net" (set in variables.tf)
# vault_root_token = ""  # or use: export VAULT_TOKEN=<token>

# Environment settings
environment = "dev"