resource "azurerm_management_lock" "tfstate" {
  name       = "lock-tfstate-storage"
  scope      = module.storage_account.storage_account_id
  lock_level = "CanNotDelete"
  notes      = "Protect Terraform remote state storage from accidental deletion."
}
