# Azure Infrastructure Security Architecture

## 1. Security Overview

This project implements security controls across Azure identity management, network infrastructure, storage, secret management, Terraform state and source code management.

The implementation follows enterprise-oriented security principles while maintaining a cost-conscious learning environment.

## 2. Security Architecture

```mermaid
flowchart TD
    A[Engineer] --> B[Azure CLI Authentication]
    B --> C[Microsoft Entra ID]
    C --> D[Azure RBAC]
    D --> E[Azure Resource Management]
    D --> F[Terraform State Container]
    D --> G[Azure Key Vault]

    subgraph Infrastructure Security
        E --> H[Network Security Group]
        E --> I[SSH Authentication]
        E --> J[Storage Management Lock]
    end

    subgraph Data Protection
        F --> K[Private Blob Container]
        F --> L[Blob Versioning]
        F --> M[Soft Delete]
        G --> N[Secret Management]
    end
```

## 3. Identity and Access Management

Microsoft Entra ID provides identity-based authentication for Azure resource management and Terraform remote state access.

The current implementation uses the authenticated Azure CLI identity.

### Implemented Role Assignments

| Resource | Azure RBAC Role | Scope |
|---|---|---|
| Terraform Backend | Storage Blob Data Contributor | State container |
| Azure Key Vault | Key Vault Secrets Officer | Key Vault |

Resource-specific role assignments reduce unnecessary access scope.

These role assignments do not replace the Azure management-plane permissions required to provision infrastructure.

### Current Limitations

- Role assignments reference the authenticated Azure CLI identity.
- Dedicated deployment identities are not yet configured.
- GitHub Actions OIDC authentication is planned.
- Production-grade separation of administrative responsibilities is not yet implemented.

## 4. Network Security

The DEV environment uses a dedicated Virtual Network and application subnet.

| Component | Configuration |
|---|---|
| Virtual Network | vnet-dev-centralindia |
| Address Space | 10.0.0.0/16 |
| Application Subnet | 10.0.1.0/24 |
| Network Security Group | nsg-dev-app |
| NSG Association | Application subnet |
| Public IP | Optional and currently disabled |
| Private Endpoint | Not implemented |

The Network Security Group provides subnet-level traffic filtering.

The optional Linux Virtual Machine uses SSH public key authentication.

The existing SSH inbound rule must be reviewed and restricted to trusted source addresses before enabling public connectivity.

Future network security enhancements include private endpoints, restricted inbound access, network segmentation and centralized network governance.

## 5. Azure Key Vault Security

Azure Key Vault is provisioned through a reusable Terraform module.

| Security Control | Configuration |
|---|---|
| Key Vault SKU | Standard |
| Authorization Model | Azure RBAC |
| Secret Management Role | Key Vault Secrets Officer |
| Soft Delete Retention | 7 days |
| Purge Protection | Disabled |
| Public Network Access | Enabled |
| Private Endpoint | Not implemented |

Key Vault provides a centralized service for managing sensitive information.

Secret creation and retrieval were successfully validated using a demonstration secret.

Application-level Key Vault integration has not yet been implemented.

Production environments should evaluate purge protection, private connectivity, dedicated workload identities, secret rotation and audit logging.

Actual secret values must not be stored in Terraform configuration or committed to GitHub.

## 6. Terraform Backend Security

The Terraform backend uses a dedicated Azure Storage Account and private blob container.

| Security Control | Implementation |
|---|---|
| Authentication | Microsoft Entra ID |
| Authorization | Container-level Azure RBAC |
| Container Access | Private |
| Shared Key Authentication | Disabled |
| Anonymous Blob Access | Disabled |
| Default Portal Authentication | Microsoft Entra ID |
| HTTPS Requirement | Enabled |
| Minimum TLS Version | TLS 1.2 |
| Blob Versioning | Enabled |
| Blob Soft Delete | 7 days |
| Container Soft Delete | 7 days |
| State Locking | Azure Blob Lease |
| Management Lock | CanNotDelete |
| Public Network Access | Enabled |

The backend configuration does not contain storage access keys or client secrets.

Public network connectivity remains enabled for the learning environment. Authenticated access is still required.

Default portal authentication is a user experience setting and is not an independent security enforcement mechanism.

## 7. Workload Storage Security

The workload Storage Account is managed separately from the Terraform backend.

The reusable Storage Account module supports configurable security settings.

However, the workload Storage Account currently retains less restrictive settings than the backend.

| Security Control | Workload Storage |
|---|---|
| Shared Key Authentication | Enabled |
| Anonymous Access Configuration | Permitted by account setting |
| Blob Versioning | Disabled |
| Blob Soft Delete | Disabled |
| Container Soft Delete | Disabled |
| Management Lock | Not configured |

Permitting anonymous access configuration does not automatically make individual containers public.

Workload storage hardening remains a future improvement.

## 8. Infrastructure Deletion Protection

The backend Storage Account is protected using an Azure CanNotDelete management lock.

The lock is managed through the Bootstrap Terraform configuration.

| Attribute | Configuration |
|---|---|
| Lock Name | lock-tfstate-storage |
| Lock Level | CanNotDelete |
| Scope | Backend Storage Account |
| Purpose | Prevent accidental management-plane deletion |

The management lock does not prevent individual blob deletions through the storage data plane.

Authorized operations can remove the management lock.

The lock must not be considered a replacement for RBAC, state backups or recovery procedures.

## 9. Terraform State Security

Terraform state may contain sensitive infrastructure attributes, credentials and resource metadata.

The following security practices are implemented:

- Centralized DEV remote state.
- Microsoft Entra ID backend authentication.
- Private state container.
- Container-level RBAC.
- Automatic state locking.
- Blob versioning and soft delete.
- Secure local state backups.
- Exclusion of Terraform state from Git.

Bootstrap currently maintains local state, which must be securely backed up and protected from unauthorized access.

Terraform state files and saved plans must be treated as sensitive artifacts.

## 10. Git and Source Code Security

The repository excludes sensitive Terraform-generated files through .gitignore.

| File or Directory | Git Policy |
|---|---|
| Terraform state files | Excluded |
| Terraform state backups | Excluded |
| Terraform saved plans | Excluded |
| .terraform directories | Excluded |
| Terraform crash logs | Excluded |
| Provider dependency lock files | Committed |
| Terraform configuration | Committed |
| Project documentation | Committed |

Private SSH keys, Azure credentials, access tokens and secret values must never be committed.

Changes should be reviewed before staging, committing and pushing.

The repository is public. Resource names, network ranges and other infrastructure metadata included in the configuration are visible publicly.

Automated secret scanning and additional GitHub repository protection controls remain future improvements.

## 11. Security Implementation Status

| Security Capability | Status |
|---|---|
| Microsoft Entra ID authentication | Implemented |
| Container-level backend RBAC | Implemented |
| Key Vault RBAC | Implemented |
| Network Security Group | Implemented |
| SSH public key authentication | Implemented |
| Backend shared key restriction | Implemented |
| Backend anonymous access restriction | Implemented |
| Backend state locking | Implemented |
| Backend deletion protection | Implemented |
| Blob versioning and soft delete | Implemented for backend |
| Workload storage hardening | Planned |
| Key Vault purge protection | Planned |
| Private endpoint connectivity | Planned |
| Dedicated CI/CD identities | Planned |
| OIDC authentication | Planned |
| Centralized security monitoring | Planned |
| Azure Policy and governance | Planned |

## 12. Operational Security Guidelines

- Follow least-privilege access principles.
- Review Terraform plans before applying infrastructure changes.
- Restrict public network exposure.
- Protect local and remote Terraform state.
- Never share private SSH keys or Azure credentials.
- Avoid disabling state locking.
- Review access assignments periodically.
- Protect the backend infrastructure from accidental deletion.
- Disable optional compute resources when not required.
- Review security settings before deploying production workloads.

## 13. Future Security Roadmap

The project will progressively introduce dedicated deployment identities, GitHub Actions OIDC authentication, private endpoints, stronger workload storage security, centralized monitoring and Azure governance controls.

The current implementation is an enterprise-oriented learning foundation and should not be considered a fully secured production landing zone.

## End of Security Documentation
