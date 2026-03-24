variable "environment" {
  type        = string
  description = "Environment: dev or prod"
}

variable "external_network" {
  type        = string
  default     = "public_network_01"
  description = "External network name"
}

variable "keypair" {
  type        = string
  default     = "YOUR_KEYPAIR"
  description = "SSH keypair name"
}

variable "master_flavor" {
  type        = string
  default     = "fd9ee6ed-a56d-483e-98c9-1a05d634ffcb"
  description = "Master node flavor ID"
}

variable "node_flavor" {
  type        = string
  default     = "fd9ee6ed-a56d-483e-98c9-1a05d634ffcb"
  description = "Worker node flavor ID"
}

variable "k8s_image" {
  type        = string
  default     = "ubuntu-20.04"
  description = "Kubernetes image name or ID"
}

# variable "node_count" {
#   type        = number
#   description = "Number of worker nodes"
# }

# variable "master_count" {
#   type        = number
#   description = "Number of master nodes"
# }