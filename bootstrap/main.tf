module "resource_group" {
  source = "../modules/resource-group"

  resource_group_name = var.resource_group_name
  location            = var.location
}

module "storage_account" {
  source = "../modules/storage-account"

  storage_account_name     = var.storage_account_name
  resource_group_name      = module.resource_group.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  allow_nested_items_to_be_public      = false
  versioning_enabled                   = true
  blob_soft_delete_retention_days      = 7
  container_soft_delete_retention_days = 7

  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
}

resource "azurerm_storage_container" "tfstate" {
  name                  = var.container_name
  storage_account_id    = module.storage_account.storage_account_id
  container_access_type = "private"
}
