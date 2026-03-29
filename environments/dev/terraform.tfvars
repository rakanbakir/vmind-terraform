# OpenStack Authentication
# Set these via environment variables when running terraform:
#   export TF_VAR_user_name=$OS_USERNAME
#   export TF_VAR_password=$OS_PASSWORD
#   export TF_VAR_auth_url=$OS_AUTH_URL
#   export TF_VAR_user_domain_name=$OS_USER_DOMAIN_NAME
# Or uncomment and populate below (not recommended for production):
# user_name           = ""
# password            = ""
# auth_url            = ""
# user_domain_name    = "Default"
user_name        = "182986116078 devops"
password         = "k)?qkD]U}@>6<P@P"
auth_url         = "https://tr-ist-01-apigw.portvmind.com/v3"
user_domain_name = "Default"
# Network Configuration
environment         = "dev"
public_subnet_cidr  = "10.0.1.0/24"
private_subnet_cidr = "10.0.10.0/24"
external_network    = "a35a0723-9600-4473-b29b-222b50e0fe10"
dns_nameservers     = ["1.1.1.1"]

# Cluster Module Variables (commented out - cluster is pre-existing, not managed by Terraform)
# keypair             = "devops-vmind-dev"
# master_flavor       = "fd9ee6ed-a56d-483e-98c9-1a05d634ffcb"
# node_flavor         = "g1.xlarge"
# k8s_image           = "ubuntu-20.04"
# demo_image_uuid     = "d4086da9-366a-4482-a93c-d18e065fcd8b"
# user_name           = "182986116078 devops"
# password            = "k)?qkD]U}@>6<P@P"
# auth_url            = "https://tr-ist-01-apigw.portvmind.com/v3"
# user_domain_name    = "Default"
project_name = "your-project-name"
# Kubernetes connection details from manual VKE cluster kubeconfig
k8s_host                   = "https://0003cbf1-9e6e-4368-b2e8-3e96beb0201f.vke.com.tr:6443"
k8s_client_certificate     = "LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSUJrekNDQVRpZ0F3SUJBZ0lJV1hNc0pwWTBuc2d3Q2dZSUtvWkl6ajBFQXdJd0pERWlNQ0FHQTFVRUF3d1oKY210bE1pMWpiR2xsYm5RdFkyRkFNVGMzTXpjME1Ua3dOekFlRncweU5qQXpNVGN4TURBMU1EZGFGdzB5TnpBegpNVGN4TURBMU1EZGFNREF4RnpBVkJnTlZCQW9URG5ONWMzUmxiVHB0WVhOMFpYSnpNUlV3RXdZRFZRUURFd3h6CmVYTjBaVzA2WVdSdGFXNHdXVEFUQmdjcWhrak9QUUlCQmdncWhrak9QUU1CQndOQ0FBUlhKOVV5SjBYUGpVSlYKOCt4TWU3SzlYaXZPOFluYjBiSkRBV01jVHExUExPRWpqbllsNE14RC8yVFhhTy95YUdQUlA1a2c0VU1KcXVRawo0VkNVTENaY28wZ3dRakFPQmdOVkhROEJBZjhFQkFNQ0JhQXdFd1lEVlIwbEJBd3dDZ1lJS3dZQkJRVUhBd0l3Ckh3WURWUjBqQkJnd0ZvQVVjQ2FMdlFQdFhvcVFJUi9OTU5VakRCN2kvamN3Q2dZSUtvWkl6ajBFQXdJRFNRQXcKUmdJaEFKNFBHbmh5bU56Ui9ZajZNa0hpazUzZDZla3I0U1ltWHNwbjRzTjZGRjVWQWlFQW9QYTJ4RnQwT3d5agpVL01aYVR1cTdyTGl5TTdybmxmZUpvOEdDbHZCbmRjPQotLS0tLUVORCBDRVJUSUZJQ0FURS0tLS0tCg=="
k8s_client_key             = "LS0tLS1CRUdJTiBFQyBQUklWQVRFIEtFWS0tLS0tCk1IY0NBUUVFSUswSGJqeGM3TnFOZkphcHd1cHhWVmQ4QWNnLzYzcmk1NzNsUlM3dFh5NTVvQW9HQ0NxR1NNNDkKQXdFSG9VUURRZ0FFVnlmVk1pZEZ6NDFDVmZQc1RIdXl2VjRyenZHSjI5R3lRd0ZqSEU2dFR5emhJNDUySmVETQpRLzlrMTJqdjhtaGowVCtaSU9GRENhcmtKT0ZRbEN3bVhBPT0KLS0tLS1FTkQgRUMgUFJJVkFURSBLRVktLS0tLQo="
k8s_cluster_ca_certificate = "LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSUJlakNDQVIrZ0F3SUJBZ0lCQURBS0JnZ3Foa2pPUFFRREFqQWtNU0l3SUFZRFZRUUREQmx5YTJVeUxYTmwKY25abGNpMWpZVUF4Tnpjek56UXhPVEEzTUI0WERUSTJNRE14TnpFd01EVXdOMW9YRFRNMk1ETXhOREV3TURVdwpOMW93SkRFaU1DQUdBMVVFQXd3WmNtdGxNaTF6WlhKMlpYSXRZMkZBTVRjM016YzBNVGt3TnpCWk1CTUdCeXFHClNNNDlBZ0VHQ0NxR1NNNDlBd0VIQTBJQUJOWkNPTXA4aGZsNFNmR1FtOGlyNmlvQ21pYjM2L0xFT3VwZWY3Vm0KU1ZEeE5QZTFMNGppazN0NHBaemMzcHY1RXprNkNYenB1aWU1VDRUazlSTzZSVmVqUWpCQU1BNEdBMVVkRHdFQgovd1FFQXdJQ3BEQVBCZ05WSFJNQkFmOEVCVEFEQVFIL01CMEdBMVVkRGdRV0JCVDhON1NOSzNoVjhnSkNTMzFNClc1WDJPTGROMmpBS0JnZ3Foa2pPUFFRREFnTkpBREJHQWlFQThsWERjUDV6R2Y4eklPcW1maWtzczVHNU5wbisKRVoyMDJLR2hEemlvWmpNQ0lRQ2ZTMTJwL1hXVHRXV1Z3M0Q1RmFqWVVrM0VhZ3JRYmxPNDNHc2JaNmlnN2c9PQotLS0tLUVORCBDRVJUSUZJQ0FURS0tLS0tCg=="

# Monitoring Stack Configuration
grafana_hostname          = "grafana-dev.workspace.icsdev.net"
prometheus_storage_size   = "50Gi"
alertmanager_storage_size = "10Gi"
grafana_storage_size      = "10Gi"
cert_issuer               = "http-01-dev"
default_timezone          = "UTC"
storage_class             = "csi-cinder-sc-retain" # OpenStack Cinder storage class with Retain policy (safer)

# Certificate Manager Configuration
acme_email = "rakan.bakir@ics.jo" # Email for ACME registration (Let's Encrypt)

# External Secrets Operator Configuration
deploy_external_secrets_operator        = true
external_secrets_operator_namespace     = "external-secrets-system"
external_secrets_operator_chart_version = "0.20.3"
cert_manager_version                    = "v1.14.4"

# Keycloak-Opt Configuration
keycloak_opt_namespace             = "keycloak-opt"
keycloak_opt_chart_version         = "0.1.0"
keycloak_opt_admin_username        = "admin"
keycloak_opt_admin_password        = "changeme-keycloak" # Change this securely in production
keycloak_opt_production_mode       = false
keycloak_opt_service_type          = "ClusterIP"
keycloak_opt_enable_ingress        = true
keycloak_opt_hostname              = "keycloak-dev.workspace.icsdev.net"
keycloak_opt_cpu_limit             = "1000m"
keycloak_opt_cpu_request           = "500m"
keycloak_opt_memory_limit          = "1Gi"
keycloak_opt_memory_request        = "512Mi"
keycloak_opt_replicas              = 1
keycloak_opt_postgres_enabled      = true
keycloak_opt_postgres_password     = "changeme-postgres" # Change this securely in production
keycloak_opt_postgres_storage_size = "10Gi"
keycloak_opt_persistence_size      = "10Gi"
keycloak_opt_enable_metrics        = true
keycloak_opt_enable_servicemonitor = false

# Vault Configuration
vault_namespace             = "vault"
vault_chart_version         = "0.31.0"
vault_enable_ui             = true
vault_storage_size          = "10Gi"
vault_cpu_limit             = "1000m"
vault_cpu_request           = "500m"
vault_memory_limit          = "1Gi"
vault_memory_request        = "512Mi"
vault_ha_replicas           = 1 # Set to 3 or more for HA in production
vault_service_type          = "ClusterIP"
vault_enable_servicemonitor = false
vault_storage_class         = "csi-cinder-sc-retain" # OpenStack Cinder storage class with Retain policy (safer)
vault_enable_ingress        = true
vault_hostname              = "vault-dev.workspace.icsdev.net"

# Jenkins Configuration
jenkins_namespace         = "jenkins"
jenkins_chart_version     = "5.8.101"
jenkins_enable_deployment = true
jenkins_service_type      = "ClusterIP"
jenkins_enable_ingress    = true
jenkins_hostname          = "jenkins-dev.workspace.icsdev.net"
jenkins_admin_username    = "admin"
jenkins_admin_password    = "changeme-jenkins" # Change this securely in production
jenkins_cpu_limit         = "2000m"
jenkins_cpu_request       = "1000m"
jenkins_memory_limit      = "2Gi"
jenkins_memory_request    = "1Gi"
jenkins_storage_size      = "20Gi"

# ArgoCD Configuration
argocd_namespace         = "argocd"
argocd_enable_deployment = true
argocd_hostname          = "argocd-dev.workspace.icsdev.net"
argocd_admin_password    = "changeme-argocd" # Change this securely in production
argocd_chart_version     = "7.3.4"

# Harbor Container Registry Configuration
harbor_namespace         = "harbor"
harbor_enable_deployment = true
harbor_chart_version     = "1.15.0"
harbor_hostname          = "registry-dev.workspace.icsdev.net"
harbor_admin_password    = "changeme-harbor" # Change this securely in production
harbor_storage_size      = "10Gi"
harbor_enable_ingress    = true

# node_count                = 3
# master_count              = 3