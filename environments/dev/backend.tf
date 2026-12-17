terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-centralindia"
    storage_account_name = "stkandytfstate001"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
    use_azuread_auth     = true
    use_cli              = true
  }
}
