# Azure Infrastructure Deployment Guide

## 1. Overview

This document describes the deployment and operational procedures for the Azure infrastructure project using Terraform.

The infrastructure is managed through two independent Terraform root configurations:

- Bootstrap infrastructure
- DEV workload infrastructure

Bootstrap must be provisioned before initializing a new DEV remote backend.

## 2. Prerequisites

| Requirement | Purpose |
|---|---|
| Azure Subscription | Azure resource provisioning |
| Microsoft Entra ID | Authentication and identity management |
| Azure CLI | Azure authentication and verification |
| Terraform CLI | Infrastructure provisioning |
| Git | Source code version control |
| GitHub | Remote repository management |
| Linux or WSL Ubuntu | Engineering workstation |
| SSH Key Pair | Optional Linux VM authentication |

The authenticated identity requires appropriate Azure resource management and role assignment permissions.

## 3. Clone the Repository

```bash
git clone https://github.com/kandygithub/azure-enterprise-landing-zone.git

cd azure-enterprise-landing-zone
```

Verify the required tools:

```bash
terraform version
az version
git --version
```

## 4. Azure Authentication

Authenticate using Azure CLI:

```bash
az login
```

List available subscriptions:

```bash
az account list -o table
```

Select the intended subscription:

```bash
az account set --subscription "<subscription-id>"
```

Verify the selected subscription:

```bash
az account show -o table
```

Configure the subscription ID for the AzureRM provider:

```bash
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
```

Always verify the selected subscription before running Terraform operations.

## 5. Terraform Deployment Sequence

```mermaid
flowchart TD
    A[Azure Authentication] --> B[Bootstrap Initialization]
    B --> C[Bootstrap Validation]
    C --> D[Bootstrap Plan]
    D --> E[Review and Apply]
    E --> F[Verify Backend Access]
    F --> G[DEV Initialization]
    G --> H[DEV Validation]
    H --> I[DEV Plan]
    I --> J[Review and Apply]
    J --> K[Infrastructure Verification]
```

## 6. Bootstrap Deployment

This section applies to a new backend deployment.

For an existing backend, use the original Bootstrap state and do not attempt to recreate resources from an empty local state.

Review bootstrap/terraform.tfvars and configure the required resource names.

Storage Account names must be globally unique.

Initialize Terraform:

```bash
terraform -chdir=bootstrap init
```

Validate the configuration:

```bash
terraform -chdir=bootstrap validate
```

Generate a deployment plan:

```bash
terraform -chdir=bootstrap plan -out=tfplan
```

Review the saved plan:

```bash
terraform -chdir=bootstrap show tfplan
```

Apply only after reviewing the expected infrastructure changes:

```bash
terraform -chdir=bootstrap apply tfplan
```

The Bootstrap configuration provisions the backend Resource Group, Storage Account, private blob container, RBAC role assignment and management lock.

Maintain a secure backup of the Bootstrap local state after deployment.

## 7. Backend Verification

Verify the Storage Account:

```bash
az storage account show \
  --name stkandytfstate001 \
  --resource-group rg-tfstate-centralindia \
  -o table
```

Verify authenticated container access:

```bash
az storage blob list \
  --account-name stkandytfstate001 \
  --container-name tfstate \
  --auth-mode login \
  -o table
```

Verify the management lock:

```bash
az lock list \
  --resource-group rg-tfstate-centralindia \
  --resource-name stkandytfstate001 \
  --resource-type Microsoft.Storage/storageAccounts \
  -o table
```

Allow sufficient time for Azure RBAC propagation if access is initially denied.

## 8. DEV Environment Deployment

Review the environment configuration:

- environments/dev/terraform.tfvars
- environments/dev/backend.tf
- environments/dev/providers.tf

Ensure the backend configuration references the correct Storage Account, container and state key.

Initialize the DEV environment:

```bash
terraform -chdir=environments/dev init
```

Validate the configuration:

```bash
terraform -chdir=environments/dev validate
```

Generate a deployment plan:

```bash
terraform -chdir=environments/dev plan -out=tfplan
```

Review the saved plan:

```bash
terraform -chdir=environments/dev show tfplan
```

Apply the reviewed plan:

```bash
terraform -chdir=environments/dev apply tfplan
```

For an existing deployment, Terraform should use the existing remote state rather than create a separate state file.

State migration is a separate operation documented in remote-state.md.

## 9. Optional Virtual Machine Deployment

The DEV environment controls Virtual Machine and Public IP deployment using the enable_vm variable.

The default learning configuration is:

```hcl
enable_vm = false
```

To deploy the optional Virtual Machine, update the variable:

```hcl
enable_vm = true
```

Ensure the required SSH public key exists:

```bash
ls -l ~/.ssh/id_ed25519.pub
```

Generate an SSH key pair only if the required key does not already exist:

```bash
ssh-keygen -t ed25519
```

Review the network security configuration before enabling public connectivity.

Run Terraform plan and review the expected Virtual Machine and Public IP resources before applying.

Virtual Machine deployment incurs Azure compute, disk and networking charges.

## 10. Post-Deployment Verification

Verify Terraform-managed resources:

```bash
terraform -chdir=environments/dev state list
```

Verify Azure resources:

```bash
az resource list \
  --resource-group rg-dev-centralindia \
  -o table
```

Verify Virtual Machines:

```bash
az vm list \
  --resource-group rg-dev-centralindia \
  -o table
```

Verify managed disks:

```bash
az disk list \
  --resource-group rg-dev-centralindia \
  -o table
```

Verify Public IP resources:

```bash
az network public-ip list \
  --resource-group rg-dev-centralindia \
  -o table
```

Confirm infrastructure consistency:

```bash
terraform -chdir=environments/dev plan
```

The expected result after a successful deployment with no further configuration changes is:

```text
No changes. Your infrastructure matches the configuration.
```

## 11. Standard Infrastructure Change Workflow

```mermaid
flowchart TD
    A[Modify Terraform Configuration] --> B[Terraform Format]
    B --> C[Terraform Validate]
    C --> D[Terraform Plan]
    D --> E{Plan Approved?}
    E -->|No| A
    E -->|Yes| F[Terraform Apply]
    F --> G[Azure Verification]
    G --> H[Git Review]
    H --> I[Commit and Push]
```

Format Terraform configuration:

```bash
terraform fmt -recursive
```

Validate and plan the affected Terraform root configuration.

Review all resource additions, modifications and deletions before applying.

## 12. Git Version Control

Review local changes:

```bash
git status
git --no-pager diff
```

Stage only the intended configuration files.

Review staged changes:

```bash
git --no-pager diff --cached
```

Commit and push reviewed changes.

Terraform state files, saved plans, private SSH keys and credentials must never be committed.

## 13. Operational Safety

- Verify the Azure subscription before deployment.
- Review Terraform plans before applying.
- Do not disable Terraform state locking.
- Do not delete the remote backend while it is in use.
- Do not remove the management lock without reviewing the impact.
- Do not initialize existing Bootstrap resources using an empty local state.
- Do not overwrite existing SSH keys.
- Do not use targeted Terraform operations as a standard deployment practice.
- Disable optional compute resources when they are not required.
- Store state backups and saved plans securely.

## 14. Current Deployment Status

The Bootstrap and DEV infrastructure have already been provisioned.

DEV Terraform state has been migrated successfully to Azure Blob Storage.

The optional Virtual Machine and Public IP are currently disabled.

This guide documents deployment procedures for future reference. Existing infrastructure does not require redeployment unless configuration changes are planned.

## End of Deployment Guide
