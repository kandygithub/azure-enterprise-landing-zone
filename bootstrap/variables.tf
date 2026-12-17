variable "resource_group_name" {
  description = "Resource Group for Terraform backend infrastructure"
  type        = string
}

variable "location" {
  description = "Azure region for backend infrastructure"
  type        = string
}

variable "storage_account_name" {
  description = "Storage Account for Terraform remote state"
  type        = string
}

variable "container_name" {
  description = "Blob container for Terraform state files"
  type        = string
}
