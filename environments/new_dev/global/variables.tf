variable "auth_url" {
  type        = string
  description = "OpenStack auth URL (provide via: TF_VAR_auth_url=$OS_AUTH_URL or in tfvars)"
}
variable "portvmind_auth_url" {
  type        = string
  description = "Portvmind auth URL (provide via: TF_VAR_portvmind_auth_url or in tfvars)"
}
variable "user_name" {
  type        = string
  description = "Username for authentication (provide via: TF_VAR_user_name or in tfvars)"
}
variable "password" {
  type        = string
  description = "Password for authentication (provide via: TF_VAR_password or in tfvars)"
}
variable "user_domain_name" {
  type        = string
  description = "User domain name (provide via: TF_VAR_user_domain_name or in tfvars)"
}
variable "project_id" {
  type        = string
  description = "Project ID (provide via: TF_VAR_project_id or in tfvars)"
}
variable "endpoint" {
  type        = string
  description = "API endpoint for Portvmind"
}
variable "keypair_public_key_path" {
  type        = string
  description = "Path to the public key file for the keypair"
}
variable "public_subnet_cidr" {
  type        = string
  description = "CIDR block for the public subnet"
}
variable "node_flavor" {
  type        = string
  description = "Flavor ID for worker nodes"
}
variable "master_flavor" {
  type        = string
  description = "Flavor ID for master nodes"
}
variable "external_network" {
  type        = string
  description = "ID of the external network"
}
variable "environment" {
  type        = string
  description = "Environment name (e.g., dev, test, prod)"
}
variable "dns_nameservers" {
  type    = list(string)
  default = ["1.1.1.1"]
}
variable "private_subnet_cidr" {
  type        = string
  description = "CIDR block for the private subnet"
}
variable "public_subnet_gateway_ip" {
  type        = string
  description = "Gateway IP for the public subnet"
}
variable "private_subnet_gateway_ip" {
  type        = string
  description = "Gateway IP for the private subnet"
}
variable "kubernetes_version" {
  type        = string
  description = "Version of Kubernetes to deploy"
}
variable "cluster_api_access" {
  type        = string
  description = "API access type for the cluster (e.g., public, private)"
}
variable "worker_node_min_size" {
  type        = number
  description = "Minimum size of the worker node group"
}
variable "worker_node_max_size" {
  type        = number
  description = "Maximum size of the worker node group"
}
# variable "master_node_group_min_size" {
#   type        = number
#   description = "Minimum size of the master node group"
# }
# variable "master_node_group_max_size" {
#   type        = number
#   description = "Maximum size of the master node group"
# }
variable "worker_node_disk_size" {
  type        = number
  description = "Disk size in GB for worker nodes"
}
# variable "master_node_disk_size" {
#   type        = number
#   description = "Disk size in GB for master nodes"
# }
variable "allowed_cidrs" {
  type        = list(string)
  description = "List of CIDRs allowed to access the cluster"
}
