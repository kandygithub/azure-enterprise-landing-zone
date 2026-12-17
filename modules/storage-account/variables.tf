variable "storage_account_name" {
  description = "Name of the Azure Storage Account"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "location" {
  description = "Azure region where the Storage Account will be created"
  type        = string
}

variable "account_tier" {
  description = "Performance tier of the Storage Account"
  type        = string
  default     = "Standard"
}

variable "account_replication_type" {
  description = "Replication type for the Storage Account"
  type        = string
  default     = "LRS"
}

variable "allow_nested_items_to_be_public" {
  description = "Allow containers and blobs to be configured for public access"
  type        = bool
  default     = true
}

variable "versioning_enabled" {
  description = "Enable blob versioning"
  type        = bool
  default     = false
}

variable "blob_soft_delete_retention_days" {
  description = "Number of days to retain deleted blobs"
  type        = number
  default     = 0
}

variable "container_soft_delete_retention_days" {
  description = "Number of days to retain deleted containers"
  type        = number
  default     = 0
}

variable "shared_access_key_enabled" {
  description = "Allow authentication using Storage Account access keys"
  type        = bool
  default     = true
}

variable "default_to_oauth_authentication" {
  description = "Default to Microsoft Entra ID authentication in Azure portal"
  type        = bool
  default     = false
}
