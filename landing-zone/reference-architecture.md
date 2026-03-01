# Azure Landing Zone Reference Architecture for FSI

> Azure Landing Zone Design Guidance Compliant with FISC Security Standards

## Overview

This document presents a reference architecture for an Azure Landing Zone designed for Financial Services Institutions (FSI), based on the Azure Cloud Adoption Framework Landing Zone concept and compliant with FISC Security Standards.

## Landing Zone List by System

Individual Landing Zone design guidance is provided according to the characteristics of each financial system.

### Core Systems

| System | Document |
|---------|------------|
| Core Banking | [Architecture: Core Banking](core-banking.md) |
| FX/Settlement | [Architecture: FX/Settlement](payment-settlement.md) |
| Lending | [Architecture: Lending](lending.md) |
| Markets/Trading | [Architecture: Markets/Trading](market-trading.md) |
| External Connectivity (Zengin/SWIFT, etc.) | [Architecture: External Connectivity (Zengin/SWIFT, etc.)](external-connectivity.md) |

### Channel Systems

| System | Document |
|---------|------------|
| Internet Banking | [Architecture: Internet Banking](internet-banking.md) |
| Mobile Banking | [Architecture: Mobile Banking](mobile-banking.md) |
| ATM | [Architecture: ATM](atm.md) |
| API Banking (Open API) | [Architecture: API Banking (Open API)](api-banking.md) |

### Information/Management Systems

| System | Document |
|---------|------------|
| Information/DWH/BI | [Architecture: Information/DWH/BI](dwh-bi.md) |
| Risk Management | [Architecture: Risk Management](risk-management.md) |
| AML/KYC (Anti-Money Laundering) | [Architecture: AML/KYC (Anti-Money Laundering)](aml-kyc.md) |

### Security/Resilience Infrastructure

| System | Document |
|---------|------------|
| Cyber Resilience | [Architecture: Cyber Resilience](cyber-resilience.md) |

### Mainframe Integration/Migration

| System | Document |
|---------|------------|
| Mainframe Integration/Migration | [Architecture: Mainframe Integration/Migration](mainframe-integration.md) |

### Hybrid Configuration

| System | Document |
|---------|------------|
| Hybrid Configuration (Azure Local/Arc) | [Architecture: Hybrid Configuration](hybrid.md) |

### Innovation/Development Infrastructure

| System | Document |
|---------|------------|
| Generative AI/Agent Platform | [Architecture: Generative AI/Agent Platform](ai-platform.md) |
| Development Platform (Engineering Platform) | [Architecture: Development Platform (Engineering Platform)](engineering-platform.md) |

## Overall Architecture

```
┌──────────────────────────────────────────────────────────────────────────┐
│                      Azure Tenant (FSI, etc.)                            │
│                                                                          │
│  ┌────────────────────────────────────────────────────────────────────┐  │
│  │               Tenant Root Management Group                          │  │
│  │                   (FISC Common Policy Applied)                      │  │
│  │                                                                    │  │
│  │  ┌──────────────────────┐  ┌────────────────────────────────────┐ │  │
│  │  │ Platform              │  │  Landing Zones                     │ │  │
│  │  │                      │  │                                    │ │  │
│  │  │ ┌──────────────────┐ │  │ ┌────────────┐ ┌────────────────┐│ │  │
│  │  │ │ID Management      │ │  │ │Core Systems │ │Channel Systems  ││ │  │
│  │  │ │・Entra ID         │ │  │ │・Core Banking│ │・IB            ││ │  │
│  │  │ │・Entra PIM        │ │  │ │・FX/Settle- │ │・MB            ││ │  │
│  │  │ │・Key Vault        │ │  │ │  ment       │ │・ATM           ││ │  │
│  │  │ │・Managed HSM      │ │  │ │・Lending    │ │・API Banking   ││ │  │
│  │  │ └──────────────────┘ │  │ │・Markets    │ └────────────────┘│ │  │
│  │  │ ┌──────────────────┐ │  │ │・External   │ ┌────────────────┐│ │  │
│  │  │ │Connectivity       │ │  │ │  Connect.   │ │Info/Management  ││ │  │
│  │  │ │・Hub VNet         │ │  │ └────────────┘ │・DWH/BI        ││ │  │
│  │  │ │・ExpressRoute     │ │  │ ┌────────────┐ │・Risk Mgmt     ││ │  │
│  │  │ │・Azure Firewall   │ │  │ │Cross-cutting│ │・AML/KYC       ││ │  │
│  │  │ │・DNS              │ │  │ │・Cyber      │ └────────────────┘│ │  │
│  │  │ └──────────────────┘ │  │ │  Resilience │ ┌────────────────┐│ │  │
│  │  │ ┌──────────────────┐ │  │ │・Dev Platform│ │Innovation       ││ │  │
│  │  │ │Mgmt/Monitoring    │ │  │ └────────────┘ │・AI/GenAI       ││ │  │
│  │  │ │・Log Analytics    │ │  │ ┌────────────┐ │  Platform       ││ │  │
│  │  │ │・Sentinel         │ │  │ │Mainframe   │ └────────────────┘│ │  │
│  │  │ │・Defender         │ │  │ │Integration/│                    │ │  │
│  │  │ │・Azure Monitor    │ │  │ │Migration   │                    │ │  │
│  │  │ └──────────────────┘ │  │ └────────────┘                    │ │  │
│  │  └──────────────────────┘  └────────────────────────────────────┘ │  │
│  └────────────────────────────────────────────────────────────────────┘  │
│                                                                          │
│  ┌────────────────────────────────────────────────────────────────────┐  │
│  │ On-Premises Connectivity                                            │  │
│  │ ・ExpressRoute (Dedicated Line)                                     │  │
│  │ ・Site-to-Site VPN (Backup)                                         │  │
│  │ ・Mainframe Integration (CDC / MQ / HULFT)                          │  │
│  └────────────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────────┘
```

## Network Design (Hub-Spoke)

### Hub VNet (Platform Connectivity)

```
Hub VNet (10.0.0.0/16)
├── GatewaySubnet (10.0.0.0/24)
│   ├── ExpressRoute Gateway
│   └── VPN Gateway (Backup)
├── AzureFirewallSubnet (10.0.1.0/24)
│   └── Azure Firewall Premium
├── AzureBastionSubnet (10.0.2.0/24)
│   └── Azure Bastion
├── DNS Subnet (10.0.3.0/24)
│   └── Azure Private DNS Resolver
└── Management Subnet (10.0.4.0/24)
    └── Management VM (as needed)
```

### Spoke VNet CIDR Allocation List

The following CIDR blocks are allocated to each Landing Zone.

| System | VNet CIDR | Purpose |
|---------|----------|------|
| Core Banking (Production) | 10.1.0.0/16 | Core Banking |
| Core Banking (DR) | 10.2.0.0/16 | DR Environment |
| FX/Settlement (Production) | 10.3.0.0/16 | FX/Settlement Processing |
| FX/Settlement (DR) | 10.4.0.0/16 | DR Environment |
| SWIFT Dedicated | 10.5.0.0/16 | SWIFT CSP Compliant |
| Lending (Production) | 10.6.0.0/16 | Lending Operations |
| Lending (DR) | 10.7.0.0/16 | DR Environment |
| Markets (Production) | 10.8.0.0/16 | Trading |
| Markets (DR) | 10.9.0.0/16 | DR Environment |
| External Connectivity (Production) | 10.10.0.0/16 | Zengin, etc. |
| External Connectivity (DR) | 10.11.0.0/16 | DR Environment |
| SWIFT External Connectivity Dedicated | 10.12.0.0/16 | SWIFT CSP Compliant |
| IB (Production) | 10.14.0.0/16 | Internet Banking |
| IB (DR) | 10.15.0.0/16 | DR Environment |
| DWH/BI (Production) | 10.16.0.0/16 | Information Systems |
| DWH/BI (DR) | 10.17.0.0/16 | DR Environment |
| AML/KYC (Production) | 10.18.0.0/16 | Anti-Money Laundering |
| AML/KYC (DR) | 10.19.0.0/16 | DR Environment |
| AI Platform (Production) | 10.20.0.0/16 | Generative AI/Agents |
| AI Platform (DR) | 10.21.0.0/16 | DR Environment |
| Mobile (Production) | 10.22.0.0/16 | Mobile Banking |
| Mobile (DR) | 10.23.0.0/16 | DR Environment |
| Risk Management (Production) | 10.24.0.0/16 | Risk Management |
| Risk Management (DR) | 10.25.0.0/16 | DR Environment |
| ATM (Production) | 10.26.0.0/16 | ATM Systems |
| ATM (DR) | 10.27.0.0/16 | DR Environment |
| Development Platform (Production) | 10.28.0.0/16 | Engineering Platform |
| Development Platform (DR) | 10.29.0.0/16 | DR Environment |
| API Banking (Production) | 10.30.0.0/16 | Open API |
| API Banking (DR) | 10.31.0.0/16 | DR Environment |
| Cyber Resilience (Data Bunker) | 10.32.0.0/16 | Isolated Backup |
| Cyber Resilience (Restore) | 10.33.0.0/16 | Recovery Environment |
| Cyber Resilience (Forensic) | 10.34.0.0/16 | Forensics |
| Mainframe Integration (Production) | 10.35.0.0/16 | MF Integration |
| Mainframe Integration (DR) | 10.36.0.0/16 | DR Environment |
| Hybrid Configuration (Azure Side) | 10.37.0.0/16 | Azure Local Integration |
| Hybrid Configuration (DR) | 10.38.0.0/16 | DR Environment |

### Spoke VNet Subnet Configuration Example (Core Banking)

```
Spoke VNet - Core Banking (10.1.0.0/16)
├── App Subnet (10.1.1.0/24)
│   └── App Service Environment v3 / AKS
├── DB Subnet (10.1.2.0/24)
│   └── Azure SQL MI / Cosmos DB
├── Integration Subnet (10.1.3.0/24)
│   └── API Management, Service Bus
└── Private Endpoint Subnet (10.1.4.0/24)
    └── Key Vault, Storage PE
```

## FISC-Compliant Security Design

### Network Security

| Layer | Azure Service | FISC Compliance |
|---------|-------------|---------|
| Perimeter Defense | Azure Firewall Premium | P-14: Unauthorized Intrusion Prevention |
| Web Defense | Azure WAF (Front Door) | P-14: Unauthorized Intrusion Prevention |
| DDoS Defense | Azure DDoS Protection | P-14: Unauthorized Intrusion Prevention |
| Segmentation | NSG + ASG | P-15: Connected Device Minimization |
| Private Connectivity | Private Link / Private Endpoint | P-15: Connected Device Minimization |
| DNS | Azure Private DNS Zone | P-15: Connected Device Minimization |

### Identity & Access Management

| Measure | Azure Service | FISC Compliance |
|------|-------------|---------|
| Unified Authentication | Microsoft Entra ID | P-8: Identity Verification |
| MFA | Microsoft Entra MFA | P-1: Password Protection |
| Privileged Access Management | Microsoft Entra PIM | P-25: Access Rights Management |
| Conditional Access | Conditional Access | P-9: ID Misuse Prevention |
| Zero Trust | Zero Trust Architecture | C-4: Security Management |

### Data Protection

| Measure | Azure Service | FISC Compliance |
|------|-------------|---------|
| Encryption at Rest | TDE / Azure Disk Encryption | P-3: Stored Data Protection |
| Encryption in Transit | TLS 1.2+ / IPsec / MACsec | P-4: Transmitted Data Protection |
| Key Management | Azure Key Vault Managed HSM (FIPS 140-2 L3) | P-13: Encryption Key Protection |
| Payment Key Management | Azure Payment HSM | P-13: Encryption Key Protection |
| Confidential Computing | Azure Confidential Computing (DCsv3/ACI Secure Enclaves) | P-3: Stored Data Protection |
| Data Tamper Prevention | Immutable Storage (WORM) / SQL Ledger Tables | P-5: Data Tamper Prevention |
| Data Classification | Microsoft Purview | C-7: Data Management |

### Monitoring & Detection

| Measure | Azure Service | FISC Compliance |
|------|-------------|---------|
| SIEM | Microsoft Sentinel | P-14-1: Cyber Attack Detection |
| CSPM | Defender for Cloud | C-13: Security Compliance Verification |
| EDR | Defender for Endpoint | P-16: Unauthorized Access Monitoring |
| NDR | Network Watcher + Flow Logs | P-16: Unauthorized Access Monitoring |
| AI Protection | Defender for AI | P-152: AI Safety Measures |
| Log Management | Log Analytics Workspace | P-10: Access History Management |

## Availability & DR Design

### Region Configuration

```
┌──────────────────────┐     ┌──────────────────────┐
│    Japan East Region    │     │    Japan West Region    │
│    (Primary)            │     │    (DR)                 │
│                        │     │                       │
│  ┌──────────────────┐ │     │ ┌──────────────────┐  │
│  │ Availability Zone 1│ │     │ │ ASR Replica       │  │
│  │ Availability Zone 2│ │ ──▶ │ │ GRS Backup        │  │
│  │ Availability Zone 3│ │     │ │ SQL Geo-Rep       │  │
│  └──────────────────┘ │     │ └──────────────────┘  │
│                        │     │                       │
│  RTO: Minutes (AZ FO)   │     │  RTO: 1-4 hours (DR)  │
│  RPO: 0 (Synchronous)   │     │  RPO: 5 min - 1 hour  │
└──────────────────────┘     └──────────────────────┘
```

### Configuration Patterns by Criticality

| Criticality | Configuration | RTO | RPO | Primary Services |
|-------|------|-----|-----|------------|
| Tier 1 (High External Impact) | Active-Active Multi-Region | < 5 min | ≈ 0 | Azure Front Door + AZ + SQL Auto-FO |
| Tier 2 (Core Systems) | Active-Passive Multi-Region | < 1 hour | < 15 min | ASR + SQL Geo-Rep |
| Tier 3 (Critical Business) | Single Region + AZ | < 15 min | < 5 min | AZ + Azure Backup (GRS) |
| Tier 4 (General) | Single Region | < 4 hours | < 1 hour | Azure Backup |

### DR Testing & Validation

| Measure | Azure Service | FISC Compliance |
|------|-------------|---------|
| Fault Injection Testing | Azure Chaos Studio | P-72: Recovery Testing |
| Failover Testing | ASR Test Failover | P-72: Recovery Testing |
| Backup Restore Testing | Azure Backup Restore Validation | P-44: Restore Testing |
| Cyber Attack Simulation Drills | Microsoft Sentinel + Chaos Studio | P-73-1: Incident Response Planning |

## Azure Policy (FISC-Compliant Policy List)

### Mandatory Policies

```
# Region restriction (Japan only)
allowedLocations: ["japaneast", "japanwest"]

# Storage encryption required
storageAccountEncryption: "Deny if not encrypted"

# TLS 1.2 or higher
minimumTlsVersion: "1.2"

# Public IP restriction
denyPublicIp: "Deny"

# Enable diagnostic logs
enableDiagnosticLogs: "DeployIfNotExists"

# Enable Key Vault soft delete
keyVaultSoftDelete: "Deny if not enabled"

# Enable SQL database auditing
sqlAuditing: "DeployIfNotExists"

# Network access restriction
denyPublicNetworkAccess: "Deny"
```

> **Reference**: It is recommended to add FISC-specific requirements (region restrictions, encryption enforcement, etc.) on top of the built-in Azure Policy initiatives [Microsoft Cloud Security Benchmark](https://learn.microsoft.com/azure/governance/policy/samples/microsoft-cloud-security-benchmark) and [Azure Landing Zone Policies](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/enterprise-scale/dine-guidance).

## Implementation Steps

```
Phase 1: Foundation Build
  ├── Management Group / Subscription Design
  ├── Azure Policy (FISC-Compliant) Application
  ├── Microsoft Entra ID Configuration
  └── Hub VNet / ExpressRoute Build

Phase 2: Security Foundation
  ├── Enable Microsoft Defender for Cloud
  ├── Deploy Microsoft Sentinel
  ├── Build Key Vault
  └── Build Log Infrastructure (Log Analytics)

Phase 3: Workload Deployment
  ├── Deploy Spoke VNets
  ├── Build Application Landing Zones
  ├── Configure DR/Backup
  └── Configure Monitoring/Alerts

Phase 4: Operational Optimization
  ├── Improve Secure Score
  ├── Periodic Compliance Assessments
  ├── Conduct DR Drills
  └── Conduct Well-Architected Review
```

## Reference Links

### Azure Landing Zone
- [Azure Landing Zone](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/)
- [Azure Landing Zone Design Areas](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/design-areas)
- [Azure Landing Zone Policies](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/enterprise-scale/dine-guidance)

### Security & Compliance
- [Microsoft for Financial Services](https://learn.microsoft.com/industry/financial-services/)
- [Microsoft Cloud Security Benchmark](https://learn.microsoft.com/azure/governance/policy/samples/microsoft-cloud-security-benchmark)
- [Azure Confidential Computing](https://learn.microsoft.com/azure/confidential-computing/overview)
- [Azure Chaos Studio](https://learn.microsoft.com/azure/chaos-studio/chaos-studio-overview)

### Infrastructure
- [Azure Regions (Japan)](https://azure.microsoft.com/explore/global-infrastructure/geographies/)
- [Azure Availability Zones](https://learn.microsoft.com/azure/reliability/availability-zones-overview)
- [Azure ExpressRoute](https://learn.microsoft.com/azure/expressroute/)

### This Framework
- [FISC × Azure Framework Documentation](../docs/01-overview.md)
- [FISC Standards → Azure Services Mapping](../mapping/fisc-to-azure-services.md)
- [FISC Practical Standards Mapping by Workload](../mapping/fisc-workload-mapping.md)

---

## Next Steps

| Next Document | Overview |
|----------------|------|
| [Framework Overview](../docs/01-overview.md) | Overall picture of the FISC × CAF × WAF integrated framework |
| [Core Banking](core-banking.md) | Design guidance for the highest-criticality core system Landing Zone |
| [Cyber Resilience](cyber-resilience.md) | Cross-cutting security and resilience infrastructure |
