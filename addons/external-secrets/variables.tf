variable "helm_config" {
  description = "Helm provider config for Metrics Server"
  type        = any
  default     = {}
}

variable "eks_cluster_name" {
  type    = string
  default = ""
}

variable "account_id" {
  description = "Account ID of AWS Account"
  type        = string
}

variable "addon_context" {
  description = "Input configuration for the addon"
  type = object({
    aws_caller_identity_account_id = string
    aws_caller_identity_arn        = string
    aws_eks_cluster_endpoint       = string
    aws_partition_id               = string
    aws_region_name                = string
    eks_cluster_id                 = string
    eks_oidc_issuer_url            = string
    eks_oidc_provider_arn          = string
    tags                           = map(string)
  })
}

variable "external_secrets_extra_configs" {
  description = "Override attributes of helm_release terraform resource"
  type        = any
  default     = {}
}

variable "iampolicy_json_content" {
  description = "Custom IAM Policy for External-Secrets IRSA"
  type        = string
  default     = null
}

variable "external_secrets_manifests" {
  description = "File paths of the SecretStore and ExternalSecret manifests to apply"
  type = object({
    external_secrets_secret_store_file_path = list(string)
    external_secrets_file_path              = list(string)
  })
  default = {
    external_secrets_secret_store_file_path = []
    external_secrets_file_path              = []
  }
}