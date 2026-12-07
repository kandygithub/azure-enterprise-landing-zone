variable "resource_group_name" {
  description = "Name of the Resource Group for DEV environment"
  type        = string
}

variable "location" {
  description = "Azure region for DEV environment"
  type        = string
}
variable "vnet_name" {
  description = "Virtual Network name for DEV"
  type        = string
}

variable "address_space" {
  description = "Address space for DEV Virtual Network"
  type        = list(string)
}
variable "subnet_name" {
  description = "Subnet name for DEV"
  type        = string
}

variable "subnet_address_prefixes" {
  description = "Address prefixes for the DEV subnet"
  type        = list(string)
}
variable "nsg_name" {
  description = "Name of the Network Security Group"
  type        = string
}
variable "nic_name" {
  description = "Name of the Network Interface"
  type        = string
}
variable "vm_name" {
  description = "Name of the Linux Virtual Machine"
  type        = string
}

variable "vm_size" {
  description = "Size of the Linux Virtual Machine"
  type        = string
}

variable "admin_username" {
  description = "Administrator username for the Linux Virtual Machine"
  type        = string
}
variable "public_ip_name" {
  description = "Name of the Public IP"
  type        = string
}
variable "storage_account_name" {
  description = "Name of the Azure Storage Account"
  type        = string
}
variable "enable_vm" {
  description = "Controls whether the VM and its Public IP are created"
  type        = bool
  default     = false
}
variable "key_vault_name" {
  description = "Name of the Azure Key Vault"
  type        = string
}
