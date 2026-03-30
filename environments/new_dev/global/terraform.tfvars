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

# user_name          = ""
# password           = ""
auth_url           = "https://tr-ist-01-apigw.portvmind.com/v3"
portvmind_auth_url = "https://tr-ist-01-apigw.portvmind.com"
endpoint           = "https://tr-ist-01-apigw.portvmind.com/vke/api/v1"
user_domain_name   = "Default"

# Network Configuration
environment         = "dev"
public_subnet_cidr  = "10.0.1.0/24"
private_subnet_cidr = "10.0.10.0/24"
external_network    = "a35a0723-9600-4473-b29b-222b50e0fe10"
dns_nameservers     = ["1.1.1.1"]
master_flavor       = "fd9ee6ed-a56d-483e-98c9-1a05d634ffcb" # g1.medium (2 vCPU, 4 GB)
node_flavor         = "27214b9a-5f54-43e6-9d2c-aba341a7d41a" # g1.xlarge (4 vCPU, 16 GB)

project_id                = "4cf69f440ea046e3a62fe41c6c0505a1"
allowed_cidrs             = ["0.0.0.0/0"]
public_subnet_gateway_ip  = "10.0.1.1"
private_subnet_gateway_ip = "10.0.10.1"
cluster_api_access        = "public"
keypair_public_key_path   = "~/.ssh/id_ed25519.pub"
kubernetes_version        = "v1.35.1+rke2r1"
worker_node_min_size      = 3
worker_node_max_size      = 4
worker_node_disk_size     = 90