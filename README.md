# Azure Cloud Adoption Framework for Financial Services Institutions (FSI) — FISC Compliance Edition

> Guidance for Azure Cloud Adoption Framework and Well-Architected Framework for Japanese Financial Services Institutions, based on the FISC Security Standards and Commentary (13th Edition)
<p align="center">
  <img width="524" height="163" alt="image" src="https://github.com/user-attachments/assets/ac4a7d04-f9a0-4b93-b1cc-929f238815bb" />
</p>


> [!CAUTION]
> This document was created by an individual and is currently under review. It does not guarantee completeness of compliance with FISC or Azure CAF/WAF. Please refer to the original FISC publications for official standards.

---

## Overview

This framework provides comprehensive guidance for implementing the requirements of the "Safety Standards for Computer Systems in Financial Institutions and Commentary (13th Edition, March 2025)" and the "Contingency Plan Development Handbook (5th Edition)," published by the Center for Financial Industry Information Systems (FISC), on Microsoft Azure cloud services.

Built on the Azure Cloud Adoption Framework (CAF) methodology and the five pillars of the Well-Architected Framework (WAF), it maps all 324 FISC standards items (36 Control Standards, 152 Practical Standards, 134 Facility Standards, and 2 Audit Standards) to Azure services.

## Target Audience

| Audience | Usage |
|------|---------|
| IT Departments and System Risk Management Divisions of Financial Services Institutions | As cloud design guidelines for FISC compliance |
| Executive Management, CIO/CISO | For cloud migration decision-making and risk assessment |
| System Integrators and Consultants | As reference material for Azure proposals to Financial Services Institutions |
| Architects and Engineers | For designing and implementing system-specific Landing Zones |

---

## 📘 Documentation

This framework documentation maps each domain of the FISC Security Standards (governance, security, reliability, operations, development, AI, etc.) to Azure services and design patterns. Reading sequentially from 01 provides a comprehensive understanding of FISC compliance.

### FISC × Azure Framework

| # | Document | Overview | Applicable FISC Standards |
|---|------------|------|------------|
| 01 | [Framework Overview](docs/01-overview.md) | Overall structure and integration of FISC × CAF × WAF | All |
| 02 | [IT Governance and Controls](docs/02-governance.md) | Executive roles, policy development, organizational structure | Control 1–28 |
| 03 | [Security](docs/03-security.md) | Authentication, encryption, network, cyber defense | Practical 1–19, Practical 25–30 |
| 04 | [Reliability and Business Continuity](docs/04-reliability.md) | DR, backup, contingency planning | Practical 39–45, Practical 71–73-1 |
| 05 | [Operations Management](docs/05-operations.md) | System operations, monitoring, change management | Practical 34–62 |
| 06 | [Secure Development](docs/06-development.md) | Development process, testing, quality management | Practical 75–101 |
| 07 | [Cloud Governance](docs/07-cloud-governance.md) | Cloud-specific risks, shared responsibility, outsourcing | Control 20–24, Control 28 |
| 08 | [AI Safety](docs/08-ai-safety.md) | AI/generative AI usage policies and risk management | Practical 150–153 |
| 09 | [Audit](docs/09-audit.md) | System audit and cybersecurity audit | Audit 1, Audit 1-1 |

### FISC Standards × Azure Service Mapping

| Document | Overview |
|------------|------|
| [FISC Standards → Azure Services Mapping](mapping/fisc-to-azure-services.md) | Mapping table of all 324 FISC standards items to Azure services |
| [FISC Practical Standards Mapping by System](mapping/fisc-workload-mapping.md) | Cross-reference mapping of FISC Practical Standards requirements and Azure implementations per Landing Zone |
| [Azure Policy × FISC Mapping](mapping/azure-policy-fisc-mapping.md) | Mapping of Azure Policy built-in policies to FISC standards and guardrail design |

### Differences from Standard Azure CAF/WAF

| Document | Overview |
|------------|------|
| [Differences from Standard Azure CAF/WAF](docs/diff-from-azure-caf.md) | Explanation of elements added or modified for FISC compliance beyond standard Azure CAF/WAF |

---

## 🏗️ Landing Zones

A collection of reference architectures detailing specific architecture designs, service configurations, and FISC standards compliance for each major Financial Services Institution system on Azure. Each document can be referenced independently and is designed as a Spoke on a Hub-Spoke network.

> [Azure Landing Zone Reference Architecture for FSI](landing-zone/reference-architecture.md) — Overall architecture, Hub-Spoke network, FISC compliance policies

### Core Banking Systems

| System | Document |
|---------|------------|
| Core Banking (Account Processing) | [Architecture: Core Banking (Account Processing)](landing-zone/core-banking.md) |
| Payment and Settlement | [Architecture: Payment and Settlement](landing-zone/payment-settlement.md) |
| Lending | [Architecture: Lending](landing-zone/lending.md) |
| Capital Markets and Trading | [Architecture: Capital Markets and Trading](landing-zone/market-trading.md) |
| External Connectivity (Zengin/SWIFT, etc.) | [Architecture: External Connectivity (Zengin/SWIFT, etc.)](landing-zone/external-connectivity.md) |

### Channel Systems

| System | Document |
|---------|------------|
| Internet Banking | [Architecture: Internet Banking](landing-zone/internet-banking.md) |
| Mobile Banking | [Architecture: Mobile Banking](landing-zone/mobile-banking.md) |
| ATM | [Architecture: ATM](landing-zone/atm.md) |
| API Banking (Open API) | [Architecture: API Banking (Open API)](landing-zone/api-banking.md) |

### Information and Management Systems

| System | Document |
|---------|------------|
| Information Systems / DWH/BI | [Architecture: Information Systems / DWH/BI](landing-zone/dwh-bi.md) |
| Risk Management | [Architecture: Risk Management](landing-zone/risk-management.md) |
| AML/KYC (Anti-Money Laundering) | [Architecture: AML/KYC (Anti-Money Laundering)](landing-zone/aml-kyc.md) |

### Security and Resilience Infrastructure

| System | Document |
|---------|------------|
| Cyber Resilience | [Architecture: Cyber Resilience](landing-zone/cyber-resilience.md) |

### Mainframe Integration and Migration

| System | Document |
|---------|------------|
| Mainframe Integration and Migration | [Architecture: Mainframe Integration and Migration](landing-zone/mainframe-integration.md) |

### Hybrid Configuration

| System | Document |
|---------|------------|
| Hybrid Configuration (Azure Local/Arc) | [Architecture: Hybrid Configuration](landing-zone/hybrid.md) |

### Innovation and Development Platform

| System | Document |
|---------|------------|
| Generative AI / Agent Platform | [Architecture: Generative AI / Agent Platform](landing-zone/ai-platform.md) |
| Engineering Platform | [Architecture: Engineering Platform](landing-zone/engineering-platform.md) |

---

## 🛡️ Governance Baseline (IaC)

Bicep templates for deploying an FISC-compliant Azure governance baseline. Automatically configures Management Group hierarchy, Azure Policy (FISC guardrails), Microsoft Defender for Cloud, and centralized logging infrastructure.

| Component | Description |
|--------------|------|
| [Governance Baseline Deployment Guide](governance/README.md) | Prerequisites, deployment steps, and verification procedures |
| [Management Group Hierarchy](governance/modules/management-groups.bicep) | Management group structure by FISC Tier |
| [Azure Policy Assignments](governance/modules/policy-assignments.bicep) | MCSB + FISC compliance policy assignments |
| [Defender for Cloud](governance/modules/defender.bicep) | Full plan enablement and security contacts |
| [Centralized Logging](governance/modules/log-analytics.bicep) | 730-day retention, Sentinel, Private Link |
| [Audit Storage](governance/modules/audit-storage.bicep) | WORM policy and immutable storage |

---

## FISC Standards and Azure WAF Mapping Structure

<p align="center">
  <img width="383" alt="FISC Standards and Azure WAF Mapping Structure" src="images/fisc-azure-waf-structure.jpg" />
</p>

---

## FISC 13th Edition Key Revisions (March 2025)

| # | Revision Item | Overview |
|---|---------|------|
| 1 | **Compliance with the Economic Security Promotion Act** | Obligations as a designated critical infrastructure operator |
| 2 | **Operational Resilience** | Compliance with FSA (Financial Services Agency) guidelines |
| 3 | **Cybersecurity Guidelines** | FSA guidelines published October 2024 |
| 4 | **AI Safety** | New risk management standards for generative AI usage (Practical 150–153) |
| 5 | **Supply Chain Security** | New Control Standard 28 established |

---

## Azure Financial Services Institutions — Published Case Studies (Announced by Microsoft)

Case studies of Azure adoption by Financial Services Institutions officially published by Microsoft.

### 🇯🇵 Domestic (Japan) Case Studies

| Company | Overview | Link |
|--------|------|--------|
| Yamanashi Chuo Bank | Bank-wide deployment of Azure OpenAI Service to drive operational efficiency and insight-driven sales through generative AI | [Customer Story](https://www.microsoft.com/ja-jp/customers/story/24415-yamanashi-chuo-bank-azure-openai) |
| BIPROGY (BankVision) | Built Japan's first Azure-based core banking system (adopted by 12 banks) | [Customer Story](https://www.microsoft.com/ja-jp/customers/story/22503-biprogy-azure) |
| Sumitomo Mitsui Financial Group | First major Japanese bank to sign a multi-year strategic cloud partnership with Microsoft | [Microsoft News](https://news.microsoft.com/apac/2022/10/28/how-smbc-group-became-a-leader-in-transformation-and-digital-perseverance/) |
| Dai-ichi Life Holdings | Signed a strategic global partnership with Microsoft, designating Azure as its preferred cloud platform | [Microsoft News](https://news.microsoft.com/ja-jp/2024/08/23/240823-dai-ichi-life-holdings-x-microsoft-global-strategic-partnership-to-accelerate-digital-innovation/) |

### 🌍 International Case Studies

| Company | Country/Region | Overview | Link |
|--------|---------|------|--------|
| Discovery Bank | South Africa | AI-driven personalized financial services with Azure + Databricks, 500% ROI | [Customer Story](https://www.microsoft.com/en/customers/story/23562-discovery-bank-azure) |
| Ally Financial | United States | Automated manual customer service tasks with Azure OpenAI Service | [Customer Story](https://www.microsoft.com/en/customers/story/1715820133841482699-ally-azure-banking-en-united-states) |
| Banco Bradesco | Brazil | Built a multi-agent generative AI platform on Microsoft Foundry with 83% resolution rate | [Customer Story](https://www.microsoft.com/en/customers/story/25660-banco-bradesco-sa-azure-ai-foundry/) |
| Capitec Bank | South Africa | Improved employee productivity with M365 Copilot + Azure OpenAI (saving over 1 hour per week) | [Customer Story](https://www.microsoft.com/en/customers/story/19093-capitec-bank-azure-open-ai-service) |

> For the latest case studies, visit [Microsoft Customer Stories](https://www.microsoft.com/en-us/customers/) and [Azure Customer Stories](https://azure.microsoft.com/en-us/resources/customer-stories/).

---

## Related Resources

| Resource | Link |
|---------|-------|
| Azure Cloud Adoption Framework | [learn.microsoft.com](https://learn.microsoft.com/azure/cloud-adoption-framework/) |
| Azure Well-Architected Framework | [learn.microsoft.com](https://learn.microsoft.com/azure/well-architected/) |
| Microsoft for Financial Services | [learn.microsoft.com](https://learn.microsoft.com/industry/financial-services/) |
| Azure Compliance Certifications | [learn.microsoft.com](https://learn.microsoft.com/azure/compliance/) |
| FISC (Center for Financial Industry Information Systems) | [fisc.or.jp](https://www.fisc.or.jp/) |

---

*This framework is based on the FISC Security Standards and Commentary, 13th Edition (March 2025) and the Contingency Plan Development Handbook, 5th Edition (March 2025).*
