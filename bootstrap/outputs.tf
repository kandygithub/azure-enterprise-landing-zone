output "resource_group_name" {
  description = "Resource Group containing Terraform backend infrastructure"
  value       = module.resource_group.resource_group_name
}

output "storage_account_name" {
  description = "Storage Account used for Terraform remote state"
  value       = module.storage_account.storage_account_name
}

output "storage_account_id" {
  description = "Resource ID of the backend Storage Account"
  value       = module.storage_account.storage_account_id
}

output "container_name" {
  description = "Blob container used for Terraform state files"
  value       = azurerm_storage_container.tfstate.name
}

output "primary_blob_endpoint" {
  description = "Primary Blob endpoint of the backend Storage Account"
  value       = module.storage_account.primary_blob_endpoint
}
