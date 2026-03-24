variable "environment" {
  type        = string
  default     = "dev"
  description = "Environment: dev or prod"
}

variable "public_subnet_cidr" {
  type        = string
  description = "CIDR for the public subnet"
}

variable "private_subnet_cidr" {
  type        = string
  description = "CIDR for the private subnet"
}

variable "external_network" {
  type        = string
  description = "External network name"
}

variable "dns_nameservers" {
  type        = list(string)
  description = "List of DNS nameservers"
}

variable "k8s_host" {
  type        = string
  description = "Kubernetes API server host"
}

variable "k8s_client_certificate" {
  type        = string
  description = "Client certificate data"
}

variable "k8s_client_key" {
  type        = string
  description = "Client key data"
}

variable "k8s_cluster_ca_certificate" {
  type        = string
  description = "Cluster CA certificate data"
}

# Cluster Module Variables (commented out - cluster is pre-existing, not managed by Terraform)
# variable "keypair" {
#   type        = string
#   description = "SSH keypair name"
# }
#
# variable "master_flavor" {
#   type        = string
#   description = "Master node flavor ID"
# }
#
# variable "node_flavor" {
#   type        = string
#   description = "Worker node flavor ID"
# }
#
# variable "k8s_image" {
#   type        = string
#   description = "Kubernetes image name or ID"
# }
#
# variable "demo_image_uuid" {
#   type        = string
#   description = "UUID of the image for demo instance"
# }
#
variable "user_name" {
  type        = string
  description = "OpenStack user name (provide via: TF_VAR_user_name=$OS_USERNAME or in tfvars)"
}

variable "password" {
  type        = string
  description = "OpenStack password (provide via: TF_VAR_password=$OS_PASSWORD or in tfvars)"
  sensitive   = true
}

variable "auth_url" {
  type        = string
  description = "OpenStack auth URL (provide via: TF_VAR_auth_url=$OS_AUTH_URL or in tfvars)"
}

variable "user_domain_name" {
  type        = string
  default     = "Default"
  description = "OpenStack user domain name (provide via: TF_VAR_user_domain_name=$OS_USER_DOMAIN_NAME or in tfvars)"
}

variable "project_name" {
  type        = string
  description = "OpenStack tenant/project name"
}

# Monitoring Stack Variables
variable "grafana_hostname" {
  type        = string
  description = "Grafana ingress hostname"
}

variable "prometheus_storage_size" {
  type        = string
  description = "Prometheus storage size"
  default     = "50Gi"
}

variable "alertmanager_storage_size" {
  type        = string
  description = "AlertManager storage size"
  default     = "10Gi"
}

variable "grafana_storage_size" {
  type        = string
  description = "Grafana storage size"
  default     = "10Gi"
}

variable "cert_issuer" {
  type        = string
  description = "Cert-manager cluster issuer name"
}

variable "default_timezone" {
  type        = string
  description = "Grafana default timezone"
  default     = "UTC"
}

variable "storage_class" {
  type        = string
  description = "Kubernetes storage class for PersistentVolumes (e.g., gp3 for AWS EBS, cinder for OpenStack)"
  default     = "gp3"
}

# Cert-Manager Variables
variable "cert_manager_version" {
  type        = string
  description = "Cert-manager Helm chart version"
  default     = "v1.14.4"
}

variable "acme_email" {
  type        = string
  description = "Email address for ACME certificate registration with Let's Encrypt"
}
#   type        = number
#   description = "Number of worker nodes in the cluster"
#   default     = 3
# }

# variable "master_count" {
#   type        = number
#   description = "Number of master nodes in the cluster"
#   default     = 1
# }