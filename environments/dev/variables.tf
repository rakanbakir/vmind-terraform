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

variable "keypair" {
  type        = string
  description = "SSH keypair name"
}

variable "master_flavor" {
  type        = string
  description = "Master node flavor ID"
}

variable "node_flavor" {
  type        = string
  description = "Worker node flavor ID"
}

variable "k8s_image" {
  type        = string
  description = "Kubernetes image name or ID"
}

variable "demo_image_uuid" {
  type        = string
  description = "UUID of the image for demo instance"
}

variable "user_name" {
  type        = string
  description = "OpenStack user name"
}

variable "password" {
  type        = string
  description = "OpenStack password"
  sensitive   = true
}

variable "auth_url" {
  type        = string
  description = "OpenStack auth URL"
}

variable "user_domain_name" {
  type        = string
  default     = "Default"
  description = "OpenStack user domain name"
}

variable "project_name" {
  type        = string
  description = "OpenStack tenant/project name"
}