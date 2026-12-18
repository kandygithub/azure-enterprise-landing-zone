# Azure Infrastructure Cost Optimization

## 1. Overview

This project follows a cost-conscious infrastructure design while implementing enterprise-oriented Azure and Terraform capabilities.

The primary objective is to retain foundational infrastructure for continuous learning while minimizing unnecessary resource consumption.

## 2. Cost Optimization Strategy

The project implements the following strategies:

- Optional Virtual Machine deployment.
- Optional Public IP deployment.
- Standard LRS Storage Accounts.
- Standard Azure Key Vault.
- Reusable infrastructure modules.
- Infrastructure verification before ending learning sessions.
- Terraform plan review before resource provisioning.
- Independent backend and workload infrastructure lifecycles.

## 3. Current Resource Cost Classification

| Azure Resource | Deployment Status | Cost Consideration |
|---|---|---|
| Resource Groups | Provisioned | No direct resource charge |
| Virtual Network | Provisioned | No base VNet charge |
| Application Subnet | Provisioned | No direct resource charge |
| Network Security Group | Provisioned | No base NSG charge |
| Network Interface | Provisioned | No base NIC charge |
| Linux Virtual Machine | Disabled | Compute charges when deployed |
| Managed OS Disk | Not provisioned | Storage charges when provisioned |
| Public IP | Disabled | Charges when provisioned |
| Workload Storage Account | Provisioned | Usage-based charges |
| Backend Storage Account | Provisioned | Usage-based charges |
| Azure Key Vault | Provisioned | Usage-based charges |
| Azure RBAC | Configured | No direct role assignment charge |
| Azure Management Lock | Configured | No direct lock charge |

Actual Azure charges depend on regional pricing, subscription terms, resource usage, transactions and associated services.

## 4. Optional Compute Architecture

The DEV environment controls Virtual Machine and Public IP provisioning using the enable_vm variable.

```hcl
enable_vm = false
```

When disabled, the foundational networking, storage and Key Vault resources remain available.

```mermaid
flowchart TD
    A[Terraform Configuration] --> B{enable_vm}
    B -->|true| C[Deploy Virtual Machine]
    B -->|true| D[Deploy Public IP]
    B -->|false| E[Retain Foundation Only]
    E --> F[Virtual Network and Subnet]
    E --> G[NSG and NIC]
    E --> H[Storage and Key Vault]
```

This approach avoids maintaining unnecessary compute resources between learning sessions.

## 5. Virtual Machine Cost Management

| Parameter | Configuration |
|---|---|
| VM Size | Standard_D2s_v3 |
| Operating System | Ubuntu 22.04 LTS |
| OS Disk Type | Standard_LRS |
| Deployment Control | enable_vm |
| Current Status | Disabled |

Virtual Machine resources should be deployed only when required for learning or infrastructure validation.

### VM Lifecycle and Billing

| VM State | Compute Charges | Other Potential Charges |
|---|---|---|
| Running | Applicable | Disk, Public IP and networking |
| Stopped but allocated | Applicable | Disk and Public IP |
| Stopped and deallocated | No VM compute charge | Disk and Public IP |
| Deleted | No VM compute charge | Any retained billable resources |

Deleting a Virtual Machine does not necessarily delete every associated resource.

Terraform plans and Azure resource inventories must be reviewed to confirm that unnecessary disks and Public IP resources have been removed.

## 6. Storage Cost Optimization

Both workload and backend Storage Accounts use the Standard performance tier and LRS replication.

| Storage Account | Purpose | Replication |
|---|---|---|
| stkandydev001 | Workload storage | LRS |
| stkandytfstate001 | Terraform remote state | LRS |

Storage charges may include:

- Stored data capacity.
- Read and write transactions.
- Data transfer.
- Retained blob versions.
- Soft-deleted data.

Backend blob versioning and soft delete are intentionally enabled to improve state protection.

These protection mechanisms may increase storage consumption over time.

Backend security and recovery capabilities should not be disabled solely to reduce minimal storage expenses.

## 7. Key Vault Cost Optimization

The project uses Azure Key Vault Standard.

Key Vault charges depend on operations and the types of secrets, keys or certificates being managed.

The current implementation uses a demonstration secret for learning and validation.

Premium capabilities should be introduced only when justified by workload and security requirements.

## 8. Terraform Backend Cost Considerations

The dedicated backend Storage Account is retained continuously because the DEV environment depends on its remote state.

The backend should not be deleted between learning sessions.

The Azure management lock protects the backend from accidental management-plane deletion.

Blob versioning, soft delete and state transactions may contribute to storage charges.

Backend availability and state integrity take priority over unnecessary cost reduction.

## 9. Cost Verification Commands

Verify Virtual Machines:

```bash
az vm list -o table
```

Verify managed disks in DEV:

```bash
az disk list \
  --resource-group rg-dev-centralindia \
  -o table
```

Verify Public IP resources:

```bash
az network public-ip list -o table
```

Verify DEV resource inventory:

```bash
az resource list \
  --resource-group rg-dev-centralindia \
  -o table
```

Verify backend resource inventory:

```bash
az resource list \
  --resource-group rg-tfstate-centralindia \
  -o table
```

These commands inspect deployed resources and do not modify Azure infrastructure.

Resource inventory verification does not replace actual billing analysis.

## 10. Azure Cost Management

Azure Cost Management provides visibility into subscription expenditure and resource consumption.

Recommended capabilities include:

- Cost Analysis.
- Monthly budget configuration.
- Budget threshold alerts.
- Resource-level cost analysis.
- Cost forecasting.
- Cost allocation using resource tags.

Azure budgets provide spending notifications but do not automatically stop resource consumption.

Budget configuration and automated cost alerts are planned for future implementation.

## 11. End-of-Session Checklist

Before ending an infrastructure learning session:

- Confirm the intended Azure subscription.
- Verify whether optional compute resources are required.
- Review Terraform plans before removing resources.
- Confirm that unnecessary Virtual Machines are removed.
- Check for retained managed disks.
- Check for unnecessary Public IP resources.
- Preserve the Terraform backend infrastructure.
- Maintain secure state backups.
- Commit and push reviewed Terraform configuration.
- Review Azure Cost Management periodically.

## 12. Current Cost Optimization Status

| Capability | Status |
|---|---|
| Optional VM deployment | Implemented |
| Optional Public IP deployment | Implemented |
| Standard LRS Storage Accounts | Implemented |
| Standard Key Vault | Implemented |
| Resource inventory verification | Implemented |
| Azure Budget alerts | Planned |
| Resource tagging strategy | Planned |
| Automated cost reporting | Planned |
| Environment-specific cost allocation | Planned |
| Storage lifecycle management | Planned |

## 13. Future Cost Optimization Roadmap

Future improvements will include resource tagging, Azure budgets, cost alerts, environment-specific resource sizing and automated cost reporting.

Monitoring services, private endpoints and additional networking components will be evaluated for their cost impact before deployment.

## 14. Current Cost Summary

The optional Virtual Machine and Public IP are disabled.

Previous resource inventory verification confirmed that no Virtual Machines or Public IP resources were present in the selected subscription and no managed disks were present in the DEV Resource Group.

The retained Storage Accounts and Azure Key Vault may incur usage-based charges.

Actual subscription expenditure must be verified through Azure Cost Management.

The current architecture minimizes unnecessary compute expenditure while retaining the infrastructure required for continued learning.

## End of Cost Optimization Documentation
