# Azure Enterprise Landing Zone

## Project Overview

A modular Azure infrastructure project built using Terraform, demonstrating enterprise-oriented cloud infrastructure design, Infrastructure as Code (IaC), security, remote state management and cost optimization.

This project serves as a hands-on Azure Platform Engineering and DevOps learning initiative, with an incremental approach towards enterprise-grade cloud architecture.

## Technology Stack

- Microsoft Azure
- Terraform
- AzureRM Provider
- Azure CLI
- Microsoft Entra ID
- Git and GitHub
- Linux / WSL Ubuntu

## Architecture

The project separates backend infrastructure from workload infrastructure to maintain independent Terraform state and resource lifecycles.

```mermaid
flowchart TD
    A[Engineer - WSL and Azure CLI] --> B[GitHub Repository]
    B --> C[Terraform Configuration]

    C --> D[Bootstrap]
    C --> E[DEV Environment]

    subgraph Backend Infrastructure
        D --> F[Backend Resource Group]
        F --> G[Storage Account]
        G --> H[Private Blob Container]
        H --> I[DEV Terraform State]
        G --- J[CanNotDelete Management Lock]
    end

    subgraph DEV Infrastructure
        E --> K[DEV Resource Group]
        K --> L[Virtual Network]
        L --> M[Subnet]
        M --> N[Network Interface]
        O[Network Security Group] --- M
        N -.-> P[Optional Linux VM]
        Q[Optional Public IP] -.-> N
        K --> R[Storage Account]
        K --> S[Key Vault]
    end

    E -->|Remote State| I
```

## Repository Structure

```text
azure-enterprise-landing-zone/
├── bootstrap/
├── environments/
│   └── dev/
├── modules/
│   ├── resource-group/
│   ├── network/
│   ├── subnet/
│   ├── nsg/
│   ├── network-interface/
│   ├── public-ip/
│   ├── linux-vm/
│   ├── storage-account/
│   └── key-vault/
├── docs/
├── .gitignore
├── README.md
├── CHANGELOG.md
└── LICENSE
```

## Reusable Terraform Modules

| Module | Purpose |
|---|---|
| resource-group | Azure resource lifecycle organization |
| network | Virtual Network provisioning |
| subnet | Network segmentation |
| nsg | Network traffic security |
| network-interface | Virtual machine network connectivity |
| public-ip | Optional public connectivity |
| linux-vm | Linux compute provisioning |
| storage-account | Configurable Azure Storage provisioning |
| key-vault | Secure secret management |

## Terraform Remote State

A dedicated Azure Storage Account is provisioned through an independent Bootstrap configuration.

Implemented features:

- Azure Blob Storage remote backend
- Microsoft Entra ID authentication
- Container-level RBAC
- Private blob container
- Automatic Terraform state locking
- Blob versioning
- Seven-day blob and container soft delete
- Disabled shared key authentication
- Disabled anonymous blob access
- CanNotDelete management lock

The DEV environment uses remote state, while Bootstrap currently maintains independent local state.

## Security

- Role-based access control
- Microsoft Entra ID authentication
- Azure Key Vault integration
- Network Security Group association
- Backend resource deletion protection
- Terraform state and saved plan exclusions from Git
- SSH public key authentication for Linux virtual machines

## Cost Optimization

Virtual Machine and Public IP deployment are controlled through the `enable_vm` Terraform variable.

Compute resources can be disabled when not required for hands-on learning, while retaining the foundational infrastructure.

Storage Account and Key Vault usage may incur charges.

## Current Implementation Status

| Component | Status |
|---|---|
| Reusable Terraform modules | Completed |
| DEV infrastructure | Completed |
| Azure Key Vault and RBAC | Completed |
| Remote state migration | Completed |
| Backend security hardening | Completed |
| Backend deletion protection | Completed |
| Architecture documentation | In progress |
| Multi-environment architecture | Planned |
| Monitoring and observability | Planned |
| GitHub Actions CI/CD | Planned |
| OIDC authentication | Planned |

## Current Limitations

This repository represents an evolving learning implementation rather than a complete production-ready Azure Landing Zone.

Current limitations include:

- Bootstrap state is maintained locally.
- Backend public network connectivity remains enabled.
- RBAC assignments reference the current authenticated identity.
- Dedicated CI/CD identities are not yet implemented.
- Centralized governance, monitoring and multi-environment architecture are planned.
- Terraform-managed deletion locks can be removed by authorized operations.

## Technical Documentation

Detailed technical documentation is available in the following guides:

| Document | Description |
|---|---|
| [Architecture](docs/architecture.md) | Infrastructure design, network topology and architectural decisions |
| [Remote State](docs/remote-state.md) | Terraform backend, authentication, state locking and recovery |
| [Deployment Guide](docs/deployment-guide.md) | Prerequisites, deployment procedures and operational verification |
| [Security](docs/security.md) | Identity management, network security, data protection and security roadmap |
| [Cost Optimization](docs/cost-optimization.md) | Resource cost management, optional compute and operational guidelines |

## Author
Kandeepan Bharathidasan

Cloud and DevOps | Azure Platform Engineering | Infrastructure as Code
