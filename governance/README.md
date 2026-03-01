# FISC-Compliant Azure Governance Baseline

## Overview

This repository provides IaC (Infrastructure as Code) templates for an Azure governance baseline compliant with the **FISC Security Guidelines (13th Edition)**. It offers a foundation for Japanese financial institutions to securely use Azure cloud services.

### Features Provided by the Governance Baseline

| Component | Description | Corresponding FISC Standard |
|---|---|---|
| Management Group Hierarchy | Resource management hierarchy for financial institutions | Control 20, Control 21 |
| Azure Policy | Automated enforcement of security and compliance policies | Practical 1, Practical 7, Practical 13, Practical 25, Practical 39, Practical 150, Control 20 |
| Microsoft Defender for Cloud | Threat detection and security posture management | Practical 7, Practical 14, Practical 25, Control 20 |
| Log Analytics | Central log management platform (730-day retention) | Practical 25, Practical 26 |
| Diagnostic Settings | Activity log forwarding and WORM archiving | Practical 25, Practical 26 |

## Management Group Hierarchy

```
Tenant Root Group
└── fsi-root (Financial Institution Root)
    ├── fsi-platform (Platform)
    │   ├── fsi-connectivity (Networking)
    │   ├── fsi-identity (Identity Management)
    │   └── fsi-management (Management)
    ├── fsi-workloads (Workloads)
    │   ├── fsi-tier1 (Tier1: Core Banking & Payment Systems)
    │   ├── fsi-tier2 (Tier2: Channel & Information Systems)
    │   └── fsi-tier3 (Tier3: Development & Testing)
    └── fsi-sandbox (Sandbox)
```

### Hierarchy Design Principles

- **Tier1 (Core Banking & Payment Systems)**: Most stringent policies applied. Production core banking systems
- **Tier2 (Channel & Information Systems)**: Channel systems such as internet banking, information systems
- **Tier3 (Development & Testing)**: Development and test environments. Use of production data is restricted
- **Sandbox**: For technology evaluation. Completely isolated from production

## Prerequisites

### Required Tools

| Tool | Version | Purpose |
|---|---|---|
| Azure CLI | 2.60 or later | Azure resource management |
| Bicep CLI | 0.28 or later | Template build and deployment |

### Required Permissions

- `Owner` or `Management Group Contributor` role on the **Tenant Root Group**
- `Owner` role on the **Management Subscription**
- `Global Administrator` or `Security Administrator` role in Azure AD (required for Defender for Cloud configuration)

### Installing and Signing In to Azure CLI

```bash
# Install Azure CLI (Windows)
winget install Microsoft.AzureCLI

# Sign in
az login

# Verify Tenant ID
az account show --query tenantId -o tsv

# Elevate access for management group operations (if access to tenant root is required)
az rest --method post --url "https://management.azure.com/providers/Microsoft.Authorization/elevateAccess?api-version=2016-07-01"
```

## Deployment Steps

### 1. Edit the Parameter File

Edit `parameters/production.bicepparam` according to your environment.

```bash
# Be sure to set the following values:
# - tenantRootGroupId: ID of the Tenant Root Group
# - managementSubscriptionId: ID of the management subscription
# - securityContactEmail: Security contact email address
# - securityContactPhone: Security contact phone number
# - archiveStorageAccountName: Storage account name for audit log archiving
```

To verify the Tenant Root Group ID:

```bash
az account management-group list --query "[?displayName=='Tenant Root Group'].name" -o tsv
```

### 2. Validate the Template

Run template validation before deployment.

```bash
# Verify Bicep build
az bicep build --file main.bicep

# What-if (deployment preview)
az deployment mg create \
  --management-group-id <Tenant-Root-Group-ID> \
  --location japaneast \
  --template-file main.bicep \
  --parameters parameters/production.bicepparam \
  --what-if
```

### 3. Execute the Deployment

```bash
# Deploy at management group scope
az deployment mg create \
  --management-group-id <Tenant-Root-Group-ID> \
  --location japaneast \
  --name "fisc-governance-baseline-$(date +%Y%m%d%H%M%S)" \
  --template-file main.bicep \
  --parameters parameters/production.bicepparam
```

### 4. Post-Deployment Verification

#### Verify Management Group Hierarchy

```bash
az account management-group list --query "[?starts_with(name, 'fsi-')]" -o table
```

#### Verify Policy Assignments

```bash
# List policies assigned to the root management group
az policy assignment list \
  --scope "/providers/Microsoft.Management/managementGroups/fsi-root" \
  -o table
```

#### Verify Defender for Cloud

```bash
# Check enabled plans
az security pricing list -o table
```

#### Verify Log Analytics Workspace

```bash
# Check workspace settings
az monitor log-analytics workspace show \
  --resource-group rg-fsi-management-prod \
  --workspace-name law-fsi-central-prod \
  -o table
```

#### Verify Diagnostic Settings

```bash
# Subscription-level diagnostic settings
az monitor diagnostic-settings subscription list -o table
```

## FISC Security Guidelines Compliance Mapping

### Practical Standards (Practical)

| FISC Standard | Standard Name | Implementation in This Template |
|---|---|---|
| Practical 1 | Access Control | MFA enforcement via MCSB, RBAC enforcement |
| Practical 7 | Network Security | NSG enforcement, storage network restrictions, Private Link |
| Practical 13 | Encryption | CMK encryption, SQL TDE, storage encryption |
| Practical 14 | Anti-Malware Measures | Defender for Servers/Containers/Storage |
| Practical 25 | Log Management | Log Analytics (730-day retention), activity log forwarding |
| Practical 26 | Log Tamper Prevention | WORM storage (immutable Blob) |
| Practical 39 | Backup | Azure Backup policy enforcement |
| Practical 150 | AI Governance | Network restrictions for Azure AI services |

### Control Standards (Control)

| FISC Standard | Standard Name | Implementation in This Template |
|---|---|---|
| Control 20 | Cloud Governance | Management group hierarchy, allowed region restrictions, MCSB |
| Control 21 | Cloud Management Structure | Separation of responsibilities via management groups |

## File Structure

```
governance/
├── README.md                          # This document
├── main.bicep                         # Main orchestration
├── bicepconfig.json                   # Bicep linter configuration
├── modules/
│   ├── management-groups.bicep        # Management group hierarchy
│   ├── policy-assignments.bicep       # Azure Policy assignments
│   ├── defender.bicep                 # Microsoft Defender for Cloud
│   ├── log-analytics.bicep            # Central Log Analytics
│   ├── diagnostics.bicep              # Diagnostic settings and audit archiving
│   └── resource-group.bicep           # Resource group (helper)
└── parameters/
    └── production.bicepparam          # Production environment parameters
```

## Important Notes

- This template is deployed at the **management group scope**. Execute with an account that has sufficient permissions
- Be sure to replace all placeholders (`<...>`) in the parameter file with actual values
- Initial deployment may take several minutes for management group creation
- Defender for Cloud plan enablement must be executed for each target subscription
- Once the immutability policy on a storage account is locked, it cannot be removed. Thoroughly test in a validation environment before applying to production

## References

- [FISC Security Guidelines (13th Edition)](https://www.fisc.or.jp/)
- [Microsoft Cloud Adoption Framework for Azure](https://learn.microsoft.com/azure/cloud-adoption-framework/)
- [Azure Landing Zones](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/)
- [Microsoft Cloud Security Benchmark](https://learn.microsoft.com/security/benchmark/azure/overview)
- [Microsoft Defender for Cloud](https://learn.microsoft.com/azure/defender-for-cloud/)
- [Azure Policy Built-in Definitions](https://learn.microsoft.com/azure/governance/policy/samples/built-in-policies)
