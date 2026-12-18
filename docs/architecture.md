# Azure Infrastructure Architecture

## 1. Architecture Overview

This project implements a modular Azure infrastructure foundation using Terraform, following infrastructure reusability, separation of responsibilities, security and cost optimization principles.

The architecture consists of two independent Terraform root configurations:

- Bootstrap infrastructure
- DEV workload infrastructure

## 2. High-Level Architecture

```mermaid
flowchart TD
    A[Engineer - WSL Ubuntu] --> B[Azure CLI]
    A --> C[GitHub Repository]
    B --> D[Microsoft Entra ID]
    C --> E[Terraform Configuration]
    E --> F[Bootstrap Root Module]
    E --> G[DEV Root Module]

    subgraph Backend Infrastructure
        F --> H[Backend Resource Group]
        H --> I[Backend Storage Account]
        I --> J[Private Blob Container]
        J --> K[DEV Terraform State]
        I --- L[CanNotDelete Lock]
    end

    subgraph Workload Infrastructure
        G --> M[DEV Resource Group]
        M --> N[Virtual Network]
        N --> O[Application Subnet]
        O --> P[Network Interface]
        Q[Network Security Group] --- O
        P -.-> R[Optional Linux VM]
        S[Optional Public IP] -.-> P
        M --> T[Workload Storage Account]
        M --> U[Azure Key Vault]
    end

    G -->|Remote State| K
    D -->|Authentication| F
    D -->|Authentication| G
```

## 3. Infrastructure Separation

| Component | Bootstrap | DEV |
|---|---|---|
| Terraform root | bootstrap/ | environments/dev/ |
| Resource Group | rg-tfstate-centralindia | rg-dev-centralindia |
| Azure Region | Central India | Central India |
| State Management | Local | Azure Blob Storage |
| Responsibility | Backend infrastructure | Workload infrastructure |
| Lifecycle | Independent | Independent |

The backend infrastructure is separated from workload infrastructure to reduce lifecycle dependencies and prevent workload deletion from directly removing its own state backend.

## 4. Network Architecture

### Network Configuration

| Component | Configuration |
|---|---|
| Virtual Network | vnet-dev-centralindia |
| VNet Address Space | 10.0.0.0/16 |
| Application Subnet | subnet-dev-app |
| Subnet Address Range | 10.0.1.0/24 |
| Network Security Group | nsg-dev-app |
| Network Interface | nic-dev-app |
| Private IP Allocation | Dynamic |
| Public IP | Optional |

### Network Topology

```mermaid
flowchart TD
    subgraph VNet["Virtual Network - 10.0.0.0/16"]
        subgraph Subnet["Application Subnet - 10.0.1.0/24"]
            NIC[Network Interface]
            VM[Optional Linux VM]
            NIC -.-> VM
        end
        NSG[Network Security Group] --- Subnet
    end

    PIP[Optional Public IP] -.-> NIC
```

The Network Security Group is associated with the application subnet.

The Network Interface remains provisioned when the optional Virtual Machine is disabled.

## 5. Compute Architecture

Linux Virtual Machine deployment is controlled through a Terraform variable.

| Parameter | Configuration |
|---|---|
| Operating System | Ubuntu 22.04 LTS |
| VM Size | Standard_D2s_v3 |
| Authentication | SSH public key |
| OS Disk | Standard_LRS |
| Deployment Control | enable_vm |
| Current Deployment | Disabled |

When enable_vm is false, Terraform does not provision the Virtual Machine or Public IP.

This approach reduces compute-related expenses while retaining foundational networking resources.

## 6. Storage Architecture

The architecture maintains separate Storage Accounts for workload data and Terraform state.

| Feature | Workload Storage | Backend Storage |
|---|---|---|
| Purpose | Application storage | Terraform state |
| Performance Tier | Standard | Standard |
| Replication | LRS | LRS |
| Blob Versioning | Disabled | Enabled |
| Blob Soft Delete | Disabled | 7 days |
| Container Soft Delete | Disabled | 7 days |
| Shared Key Authentication | Enabled | Disabled |
| Anonymous Access Configuration | Permitted by account setting | Disabled |
| Management Lock | Not configured | CanNotDelete |

The reusable Storage Account module supports configurable security and data protection settings.

## 7. Identity and Access Management

Microsoft Entra ID provides authentication for Azure infrastructure management and Terraform backend access.

| Resource | Role | Scope |
|---|---|---|
| Terraform Backend | Storage Blob Data Contributor | State container |
| Azure Key Vault | Key Vault Secrets Officer | Key Vault |

The current implementation assigns these roles to the authenticated Azure CLI identity.

Dedicated workload and CI/CD identities are planned for future implementation.

## 8. Terraform Module Architecture

| Module | Responsibility |
|---|---|
| resource-group | Resource organization |
| network | Virtual Network provisioning |
| subnet | Network segmentation |
| nsg | Network security |
| network-interface | Network connectivity |
| public-ip | Optional public connectivity |
| linux-vm | Compute provisioning |
| storage-account | Storage provisioning |
| key-vault | Secret management |

Each reusable module contains resource definitions, input variables and output values.

Root configurations consume these modules and provide environment-specific configuration.

Terraform resource references establish dependencies between infrastructure components.

## 9. Architectural Decisions

| Decision | Rationale |
|---|---|
| Independent Bootstrap configuration | Separate backend and workload lifecycles |
| Reusable Terraform modules | Reduce duplication and improve maintainability |
| Azure Blob remote state | Centralized state management |
| Microsoft Entra ID authentication | Avoid backend storage access keys |
| Container-level RBAC | Restrict backend data access scope |
| Blob versioning and soft delete | Improve state recovery capabilities |
| Azure Management Lock | Protect against accidental management-plane deletion |
| Optional compute deployment | Reduce learning environment costs |
| Git version control | Maintain infrastructure change history |

## 10. Current Limitations

The current architecture is an enterprise-oriented learning foundation, not a complete production-ready Azure Landing Zone.

The following capabilities remain planned:

- Multi-environment isolation
- Hub-and-spoke networking
- Private endpoint connectivity
- Centralized monitoring and logging
- Azure Policy and governance
- Dedicated CI/CD identities
- GitHub Actions with OIDC authentication
- Bootstrap state management improvements
- Production-grade network security

The backend currently permits public network connectivity with authenticated access. Its management lock does not protect individual blobs from data-plane deletion.

## 11. Future Architecture Direction

The project will progressively introduce environment isolation, centralized governance, monitoring, automated deployment pipelines and stronger identity-based security controls.

Future enhancements will be implemented incrementally with Terraform validation, infrastructure verification and Git version control.
