variable "enabled" {
  description = "Set to false to skip all resources in this module."
  type        = bool
  default     = true
}

variable "service_name" {
  description = "Short name used to name Vault policy, role, and K8s resources (e.g. 'grafana-dev')."
  type        = string
}

variable "vault_path" {
  description = "KV v2 path (without 'secret/data/' prefix) where secrets are stored (e.g. 'grafana/dev')."
  type        = string
}

variable "vault_policy_path" {
  description = "Vault path pattern used in the policy instead of vault_path. Supports wildcards (e.g. 'bitbucket/*'). Defaults to vault_path when empty."
  type        = string
  default     = ""
}

variable "target_namespace" {
  description = "Kubernetes namespace where the SecretStore and ExternalSecret are created."
  type        = string
}

variable "target_secret_name" {
  description = "Name of the K8s Secret that ESO will create in target_namespace."
  type        = string
}

variable "eso_service_account" {
  description = "Name of the ESO service account that authenticates to Vault."
  type        = string
  default     = "external-secrets-sa"
}

variable "eso_namespace" {
  description = "Namespace where ESO is deployed."
  type        = string
  default     = "external-secrets-system"
}

variable "vault_address" {
  description = "In-cluster Vault address."
  type        = string
  default     = "http://vault.vault.svc.cluster.local:8200"
}

variable "refresh_interval" {
  description = "How often ESO re-syncs the secret from Vault."
  type        = string
  default     = "1h0m0s"
}

variable "secret_keys" {
  description = "List of secret key mappings: secret_key = K8s key name, property = Vault field name."
  type = list(object({
    secret_key = string
    property   = string
  }))
}

variable "depends_on_resources" {
  description = "Pass-through list to order module creation after Vault/ESO helm releases."
  type        = list(any)
  default     = []
}

variable "creation_policy" {
  description = "ESO ExternalSecret creationPolicy: 'Owner' (default, ESO owns/recreates the secret) or 'Merge' (patch specific keys into an existing secret without taking ownership)."
  type        = string
  default     = "Owner"
}

variable "helm_release_name" {
  description = "When set, adds Helm adoption labels/annotations to the generated secret so Helm can adopt it during install. Set to the Helm release name (e.g. 'harbor')."
  type        = string
  default     = ""
}

variable "helm_release_namespace" {
  description = "Namespace of the Helm release. Required when helm_release_name is set."
  type        = string
  default     = ""
}

variable "secret_type" {
  description = "Kubernetes secret type written into the ESO ExternalSecret template (e.g. 'kubernetes.io/dockerconfigjson'). Defaults to empty string which ESO treats as Opaque."
  type        = string
  default     = ""
}

variable "template_data" {
  description = "Optional map of K8s secret key → Go-template expression. When provided the K8s secret keys are driven by this template (supports dockerconfigjson generation etc.) instead of being copied verbatim from spec.data. Template variables are the secretKey names fetched via spec.data."
  type        = map(string)
  default     = {}
}
