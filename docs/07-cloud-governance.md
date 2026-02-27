# 07 — Cloud Governance

> FISC Control Standards (C-20 to C-24, C-28) → Azure Cloud Governance / Shared Responsibility

## Overview

This section addresses the FISC Control Standards related to outsourcing management and cloud service usage, implementing them through Azure's cloud governance capabilities and the shared responsibility model. Managing cloud-specific risks is a top priority when Financial Services Institutions (FSI) adopt Azure.

## 1. Control Standard 24 (統24): Security Measures Specific to Cloud Services

**FISC Requirement**: When using cloud services, implement security measures that take into account risks specific to cloud services.

### Shared Responsibility Model

In Azure, the scope of responsibility varies between Microsoft and the customer depending on the service model:

```
                    IaaS        PaaS        SaaS
──────────────────────────────────────────────────
Application         Customer    Customer    MS/Customer
Network Controls    Customer    MS/Customer Microsoft
OS                  Customer    Microsoft   Microsoft
Physical Host       Microsoft   Microsoft   Microsoft
Physical Network    Microsoft   Microsoft   Microsoft
Physical Datacenter Microsoft   Microsoft   Microsoft
──────────────────────────────────────────────────
```

### Azure Response to FISC Requirements

| FISC Perspective | Risk | Azure Approach |
|------------------|------|----------------|
| Data Residency | Risk of data being stored outside the country | Explicit data residency designation in Japan regions (East Japan / West Japan) |
| Data Isolation | Risk of data commingling with other tenants | Logical tenant isolation, Confidential Computing, Dedicated Host |
| Availability | Risk of cloud service outages | SLA guarantees (99.9%–99.999%), Availability Zones, multi-region |
| Audit Authority | Difficulty auditing cloud environments | Microsoft Service Trust Portal, SOC reports, ISO certifications |
| Data Erasure | Risk of residual data upon service termination | Erasure guarantees through Microsoft DPA (Data Processing Agreement), cryptographic key deletion |
| Vendor Lock-in | Risk of dependency on a specific cloud | Use of open standard technologies, portability through IaC |
| Legal Regulations | Risk of foreign legal regulations applying | Compliance with Japanese laws, Microsoft transparency reports |

### Data Residency

Data residency management is particularly important for FSI:

| Requirement | Azure Feature | Description |
|-------------|---------------|-------------|
| Region Designation | Azure Japan Regions | Data storage in East Japan (Tokyo) and West Japan (Osaka) |
| Data Boundary | EU Data Boundary (reference) | Prevention of data egress outside region |
| Encryption Control | Customer-Managed Keys (CMK) | Customer manages encryption keys and controls data access |
| Confidential Processing | Azure Confidential Computing | Data encrypted even during processing (TEE) |

## 2. Outsourcing Management (C-20 to C-23)

### Approach to Outsourcing in Azure Usage

| FISC Standard | Requirement | Azure Approach |
|---------------|-------------|----------------|
| C-20 | Vendor selection procedures | Verification of Azure certifications and accreditations (SOC, ISO, PCI DSS, etc.) |
| C-21 | Contracts regarding security measures | Microsoft Product Terms, DPA, SLA |
| C-23 | Confirmation of outsourced work execution status | Azure Service Health, Azure Monitor, Service Trust Portal |

### Azure Third-Party Certifications and Accreditations

| Certification / Standard | Description |
|--------------------------|-------------|
| ISO/IEC 27001 | Information Security Management |
| ISO/IEC 27017 | Cloud Security |
| ISO/IEC 27018 | Protection of Personal Information in the Cloud |
| SOC 1 Type II | Internal Controls over Financial Reporting |
| SOC 2 Type II | Security, Availability, Processing Integrity, Confidentiality, and Privacy |
| PCI DSS Level 1 | Payment Card Industry Data Security Standard |
| CSA STAR | Cloud Security Alliance |
| ISMAP | Security Evaluation System for Government Information Systems |

## 3. Supply Chain Security (C-28)

### Control Standard 28 (統28): Cyber Security Risk Management Considering Supply Chain (Newly Established in 13th Edition)

**FISC Requirement**: Appropriately manage cyber security risks considering the supply chain.

| Measure | Azure Service | Description |
|---------|---------------|-------------|
| Supply Chain Visibility | Microsoft Defender for Cloud (CSPM) | Supply chain risk assessment in cloud environments |
| Software Supply Chain | GitHub Advanced Security | Dependency vulnerability detection, SBOM generation |
| Vendor Security | Microsoft Secure Score | Security posture assessment across the entire supply chain |
| Zero Trust | Microsoft Entra ID + Conditional Access | Zero Trust verification of supply chain connections |

## 4. Azure Management Group Design (for FSI)

```
Tenant Root Group
├── Financial Services Institutions (Management Group)
│   ├── Platform (Management Group)
│   │   ├── Identity Management (Subscription)
│   │   │   └── Microsoft Entra ID, Key Vault
│   │   ├── Connectivity (Subscription)
│   │   │   └── Hub VNet, ExpressRoute, Firewall
│   │   └── Management (Subscription)
│   │       └── Log Analytics, Sentinel, Automation
│   ├── Landing Zone (Management Group)
│   │   ├── Core Banking (Management Group)
│   │   │   ├── Account Processing (Subscription)
│   │   │   └── Foreign Exchange (Subscription)
│   │   ├── Information Systems (Management Group)
│   │   │   ├── CRM (Subscription)
│   │   │   └── DWH (Subscription)
│   │   └── Channel Systems (Management Group)
│   │       ├── Internet Banking (Subscription)
│   │       └── Mobile Banking (Subscription)
│   └── Sandbox (Management Group)
│       └── Development / Testing (Subscription)
└── (FISC-compliant Azure Policy applied at each level)
```

## 5. FISC-Compliant Guardrails with Azure Policy

### Recommended Policy Examples

| Policy | FISC Standard | Effect |
|--------|---------------|--------|
| Restrict allowed regions (Japan only) | C-24 (Data Residency) | Deny |
| Enforce storage encryption | P-3 | Deny |
| Enforce TLS 1.2 or higher | P-4 | Deny |
| Restrict public IPs | P-15 | Deny |
| Restrict network access | P-14 | Audit/Deny |
| Enable diagnostic logs | P-10, P-16 | DeployIfNotExists |
| Enforce Key Vault usage | P-13, P-30 | Audit |
| Require tags (classification information) | C-7 | Deny |
| Managed disk encryption | P-3 | Audit |
| Enable SQL Database auditing | P-10 | DeployIfNotExists |

## Reference Links

- [Azure Cloud Adoption Framework — Landing Zone](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/)
- [Azure Policy](https://learn.microsoft.com/azure/governance/policy/)
- [Azure Management Groups](https://learn.microsoft.com/azure/governance/management-groups/)
- [Microsoft Service Trust Portal](https://servicetrust.microsoft.com/)
- [Azure Japan Regions](https://azure.microsoft.com/explore/global-infrastructure/geographies/)
- [Azure Compliance Certifications](https://learn.microsoft.com/azure/compliance/)


---

## Next Steps

| # | Next Document | Overview |
|---|---------------|----------|
| → | [08. AI Safety](08-ai-safety.md) | AI / Generative AI usage policy and risk management |
| → | [FSI Landing Zone Reference Architecture](../landing-zone/reference-architecture.md) | Overall architecture and Hub-Spoke design |
| → | [FISC Standards to Azure Services Mapping](../mapping/fisc-to-azure-services.md) | Azure service mapping for all 324 FISC standards |
