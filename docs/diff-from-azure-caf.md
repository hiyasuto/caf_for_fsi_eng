# Differences from Standard Azure CAF/WAF Guidance

## Overview

This repository is a framework that builds upon Microsoft's Azure Cloud Adoption Framework (CAF) and Well-Architected Framework (WAF), with extensions specific to financial institutions to comply with the FISC Security Guidelines and Commentary (13th Edition, March 2025). The standard Azure CAF provides cloud adoption methodologies (Strategy / Plan / Ready / Adopt / Govern / Manage), and Azure WAF provides five architectural pillars (Reliability, Security, Cost Optimization, Operational Excellence, Performance Efficiency), but neither specifically covers compliance with the FISC Security Guidelines. This repository bridges that gap.

---

## Relationship Between Standard Azure CAF/WAF and This Framework

```
Standard Azure CAF/WAF (Base)
├── Cloud Adoption Framework
│   ├── Strategy / Plan / Ready / Adopt / Govern / Manage
│   └── Azure Landing Zones (ALZ)
├── Well-Architected Framework
│   └── Reliability / Security / Cost / Operational Excellence / Performance
│
▼ Extensions by This Framework
│
FISC-Compliant Azure CAF for Financial Institutions (This Repository)
├── FISC 13th Edition Full 324-Control Mapping              [Added]
├── Financial Workload-Specific Landing Zones (17 Systems)  [Added]
├── FISC × Azure Policy Guardrails                          [Added]
├── Governance Baseline Bicep Templates                     [Added]
├── AI Safety Controls (Practical 150–153) Support          [Added]
└── Cyber Resilience Foundation                             [Added]
```

---

## Elements Added for FISC Compliance

### 1. FISC Control Mapping (Documentation)

Standard CAF/WAF does not include mapping to FISC controls. This repository adds the following.

| Added Content | Description |
|--------------|------|
| [Full 324 FISC Controls → Azure Service Mapping](../mapping/fisc-to-azure-services.md) | Maps all controls—36 Control standards, 152 Practical standards, 134 Facility standards, and 2 Audit standards—to Azure services |
| [FISC Practical Control Mapping by Workload](../mapping/fisc-workload-mapping.md) | Cross-reference mapping of FISC Practical control requirements and Azure implementations per landing zone |
| FISC × Azure Policy Mapping | Linkage between Azure Policy definitions and FISC control items |

### 2. Financial Workload-Specific Landing Zones

The standard Azure Landing Zones (ALZ) provides a general-purpose Hub-Spoke architecture but does not address requirements specific to financial systems. This repository adds 17 FSI-specific landing zones.

| Category | Target Systems |
|------|------------|
| **Core Banking** | Account Processing (Core Banking), Domestic Payments & Settlement, Lending, Market & Trading, External Connectivity (Zengin/SWIFT, etc.) |
| **Channel** | Internet Banking, Mobile Banking, ATM, API Banking (Open API) |
| **Information & Management** | Information Systems / DWH/BI, Risk Management, AML/KYC (Anti-Money Laundering) |
| **Security & Resilience** | Cyber Resilience |
| **Mainframe** | Mainframe Integration & Migration |
| **Innovation** | Generative AI / Agent Platform, Engineering Platform |

Each landing zone includes:
- **FISC Tier Classification** — System classification based on availability and security levels required by the controls
- **FISC Control References** — List of FISC control items applicable to the system
- **DR Design** — Disaster recovery design with explicit RTO/RPO
- **Closed Network Architecture** — Closed network configuration using Private Endpoint / VNet Integration

### 3. Governance Baseline IaC Templates

Standard ALZ Bicep modules exist but are not structured with FISC controls in mind. This repository adds the following.

| Added Element | Applicable FISC Control | Description |
|---------|--------------|------|
| FISC Tier-Based Management Group Hierarchy | Control 20 | Management group design aligned to Tier 1–Tier 3 |
| FISC Control-Aligned Azure Policy Assignments | Multiple Controls | Automated detection and remediation of FISC requirements via Azure Policy |
| 730-Day Log Retention | Practical 25 | Log Analytics / Storage retention settings compliant with statutory retention periods |
| Japan Region Restriction Policy | Control 20 | Azure Policy restricting data residency to within Japan |

### 4. AI Safety Controls (New in FISC 13th Edition)

The standard WAF Security pillar does not address FISC-specific AI/generative AI controls. This repository adds the following under [AI Safety Controls](08-ai-safety.md).

| Added Element | Applicable FISC Control |
|---------|--------------|
| Azure Implementation Guidance for Practical 150–153 | Practical 150, Practical 151, Practical 152, Practical 153 |
| FISC-Compliant Design for Azure AI Foundry / Agent Service | Practical 150–153 |
| Azure AI Content Safety / Microsoft Defender for AI Integration | Practical 151, Practical 152 |

### 5. Cyber Resilience Foundation

Standard CAF includes DR guidance but does not provide designs specific to FISC controls or Financial Services Agency (FSA) guidelines. This repository adds the following.

- **FSA Operational Resilience Guidelines Compliance** — Identification of critical business operations and setting of acceptable downtime
- **Evidence Preservation Design for Cyber Incidents** — Immutable logs, forensic snapshots
- **Isolated Forensic Environment** — Isolated subscription design for incident investigation
- **Ransomware Protection via Immutable Backup** — Leveraging Azure Backup immutable storage

### 6. Mainframe Integration & Migration

Standard CAF includes general migration guidance but does not address challenges specific to financial institution mainframes. This repository adds the following.

- **COBOL/PL-I/JCL Asset Refactoring Strategy** — Phased migration approach
- **Mainframe Integration Architecture** — Hybrid integration via API Gateway pattern
- **Code to Doc / Doc to Code with GitHub Copilot** — Supporting legacy code comprehension and migration

### 7. Japan-Specific Requirements

Standard CAF/WAF is designed for a global audience and does not cover requirements specific to Japan's financial regulatory framework. This repository adds the following.

- **External Connectivity** — Connection design for financial networks such as Zengin-Net, SWIFT, and CAFIS
- **Economic Security Promotion Act Compliance** — Addressing obligations as a designated critical infrastructure operator
- **Contingency Planning** — Design aligned with the FISC Contingency Plan Development Guide (5th Edition)

---

## Coexistence with Azure Landing Zones (ALZ)

This repository is designed to **coexist with** the standard Azure Landing Zones, **not replace** them.

```
┌─────────────────────────────────────────┐
│  Standard ALZ Bicep/Terraform Modules   │  ← Used as the foundation
│  (Hub-Spoke, Management Group, Policy)  │
├─────────────────────────────────────────┤
│  FSI Overlay by This Repository         │  ← Layered on top
│  ├── FISC Tier-Based Mgmt Group Ext.    │
│  ├── FSI-Specific Azure Policy Add-ons  │
│  ├── 17 Workload-Specific LZ Designs    │
│  └── FISC Control Mapping Documentation │
└─────────────────────────────────────────┘
```

- The standard **ALZ** Bicep/Terraform modules can be used as-is for the foundation layer
- This repository adds FSI-specific overlays (Policy, landing zone designs, FISC mappings)
- The Management Group hierarchy extends the standard ALZ hierarchy by incorporating FISC Tier classifications

---

## Reference Resources

| Resource | Link |
|---------|-------|
| Azure Cloud Adoption Framework | [learn.microsoft.com/azure/cloud-adoption-framework/](https://learn.microsoft.com/azure/cloud-adoption-framework/) |
| Azure Well-Architected Framework | [learn.microsoft.com/azure/well-architected/](https://learn.microsoft.com/azure/well-architected/) |
| Azure Landing Zones (ALZ) | [learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/) |
| ALZ Bicep Modules (GitHub) | [github.com/Azure/ALZ-Bicep](https://github.com/Azure/ALZ-Bicep) |
| FISC (Center for Financial Industry Information Systems) | [fisc.or.jp](https://www.fisc.or.jp/) |

---

## Next Steps

Please refer to the main documents in this repository in the following order.

1. [README.md](../README.md) — Repository overview and structure
2. [Framework Overview](01-overview.md) — Integrated FISC × CAF × WAF framework
3. [FISC Controls → Azure Service Mapping](../mapping/fisc-to-azure-services.md) — Mapping table for all 324 controls
4. [FISC Practical Control Mapping by Workload](../mapping/fisc-workload-mapping.md) — Application requirements per landing zone

---

*This document is based on the FISC Security Guidelines and Commentary, 13th Edition (March 2025).*
