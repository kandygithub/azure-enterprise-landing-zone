# Terraform Remote State Architecture

## 1. Overview

Terraform state maintains the relationship between Terraform configuration and deployed infrastructure.

This project uses Azure Blob Storage as the remote backend for the DEV environment, enabling centralized state management, identity-based authentication and automatic state locking.

## 2. Why Remote State?

| Local State | Remote State |
|---|---|
| Stored on the local machine | Stored in centralized Azure Blob Storage |
| Limited team collaboration | Supports shared state access |
| Local filesystem locking | Azure Blob lease-based locking |
| Manual backup management | Blob versioning and soft delete |
| Local filesystem permissions | Microsoft Entra ID and Azure RBAC |

Remote state reduces dependency on individual engineering workstations and provides a foundation for collaborative infrastructure management and CI/CD automation.

## 3. Backend Architecture

```mermaid
flowchart TD
    A[Terraform CLI] --> B[Microsoft Entra ID]
    B --> C[Azure RBAC]
    C --> D[Private Blob Container]
    E[Backend Storage Account] --> D
    D --> F[DEV Terraform State]
    F --- G[Blob Lease - State Locking]
    F --- H[Blob Versioning]
    D --- I[Soft Delete]
    E --- J[CanNotDelete Management Lock]
```

## 4. Backend Configuration

| Parameter | Configuration |
|---|---|
| Resource Group | rg-tfstate-centralindia |
| Azure Region | Central India |
| Storage Account | stkandytfstate001 |
| Container | tfstate |
| State Key | dev.terraform.tfstate |
| Performance Tier | Standard |
| Replication | LRS |
| Authentication | Microsoft Entra ID |
| Authorization | Azure RBAC |
| Container Access | Private |

The backend infrastructure is managed independently through the bootstrap Terraform root configuration.

## 5. Bootstrap Infrastructure

The bootstrap configuration provisions and manages:

- Dedicated Resource Group
- Azure Storage Account
- Private blob container
- Container-level RBAC role assignment
- Azure Management Lock

Bootstrap currently maintains its own local Terraform state.

The DEV environment consumes the backend infrastructure without managing its lifecycle.

## 6. Terraform Backend Configuration

The DEV backend is configured in environments/dev/backend.tf.

```hcl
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
```

Backend configuration is evaluated during Terraform initialization and does not support normal Terraform input variable references.

No storage access keys or client secrets are embedded in the backend configuration.

## 7. Authentication and Authorization

The current implementation uses Azure CLI authentication with Microsoft Entra ID.

The authenticated identity is assigned the Storage Blob Data Contributor role at the state container scope.

| Security Control | Configuration |
|---|---|
| Authentication | Microsoft Entra ID |
| RBAC Role | Storage Blob Data Contributor |
| RBAC Scope | State container |
| Shared Key Authentication | Disabled |
| Anonymous Blob Access | Disabled |
| Default Portal Authentication | Microsoft Entra ID |
| Public Network Connectivity | Enabled |

Dedicated CI/CD identities and OIDC authentication are planned for future implementation.

## 8. State Migration

The DEV environment was initially deployed using local Terraform state.

The following migration process was completed:

1. Provision the dedicated backend infrastructure.
2. Configure Microsoft Entra ID authentication and container-level RBAC.
3. Verify access to the private blob container.
4. Create a secure backup of the existing local state.
5. Verify the integrity of the state backup.
6. Configure the AzureRM remote backend.
7. Initialize Terraform with state migration.
8. Verify the migrated state blob.
9. Compare the Terraform state resource inventory.
10. Run Terraform plan to confirm infrastructure consistency.

The migration command was:

```bash
terraform -chdir=environments/dev init -migrate-state
```

The existing state was successfully migrated without recreating or modifying the DEV infrastructure.

This migration command is documented for reference and should not be executed repeatedly during normal Terraform operations.

## 9. State Locking

The AzureRM backend uses Azure Blob leases to implement Terraform state locking.

When a Terraform operation requires a state lock, Terraform acquires the blob lease and releases it after the operation completes.

This prevents concurrent Terraform operations from modifying the same state simultaneously.

State lock acquisition and release were successfully observed during Terraform plan execution.

State locking should not be disabled during normal infrastructure operations.

## 10. State Protection and Recovery

| Protection Mechanism | Purpose |
|---|---|
| Blob Versioning | Retain previous versions of state |
| Blob Soft Delete | Retain deleted blobs for 7 days |
| Container Soft Delete | Retain deleted containers for 7 days |
| CanNotDelete Management Lock | Prevent accidental management-plane deletion |
| Secure Local Backup | Provide an additional recovery option |

The management lock protects the Storage Account from accidental management-plane deletion but does not prevent individual blob deletions.

State recovery should be performed only after stopping concurrent Terraform operations, identifying the correct state version and reviewing the recovery impact.

Restoring an older state version does not automatically restore Azure infrastructure.

A complete state recovery exercise has not yet been performed.

## 11. Terraform State Lock vs Azure Management Lock

| Feature | Terraform State Lock | Azure Management Lock |
|---|---|---|
| Mechanism | Azure Blob Lease | Azure Resource Manager |
| Purpose | Prevent concurrent state operations | Prevent accidental resource deletion |
| Scope | State blob | Backend Storage Account |
| Lifecycle | Temporary | Persistent |
| Activation | Automatic | Terraform-managed |

Both mechanisms address different operational risks.

## 12. Operational Verification

Verify remote state blob availability:

```bash
az storage blob list \
  --account-name stkandytfstate001 \
  --container-name tfstate \
  --auth-mode login \
  --query "[].{Name:name,Size:properties.contentLength,LeaseStatus:properties.lease.status}" \
  -o table
```

Verify Terraform-managed resources:

```bash
terraform -chdir=environments/dev state list
```

Verify DEV infrastructure consistency:

```bash
terraform -chdir=environments/dev plan
```

Verify Bootstrap infrastructure consistency:

```bash
terraform -chdir=bootstrap plan
```

Both Terraform root configurations returned no changes during post-implementation verification.

## 13. Git Security

The repository excludes Terraform state files, saved plans and locally initialized provider directories.

Terraform state and saved plan files may contain sensitive infrastructure information and must not be committed to GitHub.

Provider dependency lock files are committed to maintain consistent provider selections.

## 14. Operational Guidelines

- Do not delete the backend while workload environments depend on it.
- Do not manually modify Terraform state without a reviewed recovery procedure.
- Do not disable state locking during normal operations.
- Do not commit state files or saved Terraform plans.
- Maintain secure backups of the Bootstrap local state.
- Review Terraform plans before applying infrastructure changes.
- Avoid removing the backend management lock without an approved reason.

## 15. Future Enhancements

- Bootstrap state management improvements
- Independent state files for DEV, SIT and PROD
- Environment-specific access controls
- Dedicated CI/CD identities
- GitHub Actions with OIDC authentication
- Private endpoint connectivity
- State recovery testing
- Automated monitoring and auditing

The current implementation provides a secure learning foundation for Terraform remote state management, with further production-grade improvements planned.
