variable "environment" {
  type        = string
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
  default     = "public_network_01"
  description = "External network name"
}

variable "dns_nameservers" {
  type        = list(string)
  description = "List of DNS nameservers for subnets"
  default     = ["8.8.8.8", "8.8.4.4"]
}