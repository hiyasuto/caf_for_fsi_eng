# 02 — IT Governance & Controls

> FISC Control Standards (統1–統28) → Azure Governance / Microsoft Entra ID / Azure Policy

## Overview

The FISC Control Standards are standards for IT governance and IT management that executives and managers of Financial Services Institutions (FSI) should fulfill. On Azure, these control requirements are implemented using Azure Policy, Microsoft Entra ID, Microsoft Defender for Cloud, Azure Management Groups, and other services.

## 1. Policies & Plans (C-1 to C-3)

### C-1: Development of Regulations for Security Measures

**FISC Requirement**: Develop regulations that define important matters related to system security measures.

**Azure Implementation**:
| Measure | Azure Service | Description |
|------|-------------|------|
| Security policy definition | Azure Policy | Manage organization-wide security policies as code |
| Compliance assessment | Microsoft Defender for Cloud | Visualize compliance status through regulatory compliance dashboard |
| Hierarchical policy management | Management Groups | Apply and inherit policies along organizational hierarchy |

### C-1-1: Development of Cybersecurity Basic Policies (Newly Added in 13th Edition)

**FISC Requirement**: Develop basic policies for cybersecurity measures.

**Azure Implementation**:
- **Microsoft Defender for Cloud** — Quantitatively evaluate basic policies through Cloud Security Posture Management (CSPM)
- **Microsoft Sentinel** — Integrated monitoring platform for cybersecurity
- **Azure Policy (Regulatory Compliance)** — Compliance initiatives for the financial industry

### C-1-2: Development of Cybersecurity Regulations and Business Processes (Newly Added in 13th Edition)

**FISC Requirement**: Develop regulations and business processes for cybersecurity measures.

**Azure Implementation**:
- **Azure DevOps / GitHub** — Version control and change process management for security regulations
- **Microsoft Purview** — Centralized management of data governance and classification policies

### C-2: Development of Medium- to Long-Term System Plans

**FISC Requirement**: Develop plans for system planning, development, and operations from a medium- to long-term perspective.

**Azure Implementation**:
- **Azure Cloud Adoption Framework (CAF)** — Develop cloud migration plans based on the Strategy and Plan phases
- **Azure Migrate** — Assessment of existing systems and migration planning
- **Azure Advisor** — Recommendations for cost optimization and performance

### C-3: Consistency Verification and Approval of System Development Plans

**FISC Requirement**: Verify consistency of system development plans with medium- to long-term system plans and obtain approval.

**Azure Implementation**:
- **Azure DevOps Boards** — Development plan formulation, progress management, and approval workflows
- **Azure Policy (Governance)** — Guardrail settings for development environments

## 2. Organizational Structure (C-4 to C-19)

### C-4: Development of Security Management Structure

**FISC Requirement**: Develop a security management structure.

**Azure Implementation**:
| Measure | Azure Service | Description |
|------|-------------|------|
| Identity & access management | Microsoft Entra ID | Role-Based Access Control (RBAC) |
| Privileged access management | Microsoft Entra PIM | Just-In-Time (JIT) privileged access |
| Security posture assessment | Microsoft Defender for Cloud | Posture assessment through Secure Score |

### C-4-1: Cybersecurity Management Resources and Human Resource Planning (Newly Added in 13th Edition)

**FISC Requirement**: Develop plans for management resources and human resources to manage cybersecurity.

**Azure Implementation**:
- **Microsoft Defender for Cloud (Secure Score)** — Investment decision-making through quantitative security posture assessment
- **Microsoft Learn** — Learning content for cybersecurity workforce development
- **Microsoft Entra ID Governance** — Access rights lifecycle management

### C-4-2: Monitoring and Oversight of Cybersecurity Management Posture (Newly Added in 13th Edition)

**FISC Requirement**: Monitor and provide oversight of cybersecurity management posture.

**Azure Implementation**:
- **Microsoft Defender for Cloud** — Continuous monitoring of security posture
- **Microsoft Sentinel** — Detection, investigation, and response to security incidents
- **Azure Monitor / Azure Activity Log** — Audit logs of management operations

### C-5-1 to C-5-5: Cybersecurity Risk Management (Newly Added in 13th Edition)

| FISC Standard | Requirement | Azure Implementation |
|---------|------|----------|
| C-5-1 | Appropriate management of information assets | Microsoft Purview (Data Catalog & Classification), Microsoft Defender for Cloud (Asset Inventory) |
| C-5-2 | Risk identification, assessment, and response planning | Microsoft Defender for Cloud (Vulnerability Assessment), Microsoft Defender Threat Intelligence |
| C-5-3 | Vulnerability management procedures | Microsoft Defender Vulnerability Management, Azure Update Manager |
| C-5-4 | Exercises and drills | Microsoft Sentinel (Simulation), Attack Simulation Training |
| C-5-5 | Education and training | Microsoft Learn Security, Security Awareness Training |

### C-6 to C-19: Other Organizational Structure

| FISC Standard | Requirement | Azure Implementation |
|---------|------|----------|
| C-6 | System management structure | Azure Management Groups, Azure RBAC |
| C-7 | Data management structure | Microsoft Purview, Azure Data Catalog |
| C-8 | Network management structure | Azure Network Watcher, Azure Firewall Manager |
| C-9 | Business organization development | Microsoft Entra ID (Organizational structure modeling) |
| C-10 | Security management organization development | Microsoft Defender for Cloud (Security team dashboard) |
| C-11 | Physical security organization development | Physical security (Managed by Azure data centers) |
| C-12 | Development of business rules | Azure Policy, Compliance Manager |
| C-13 | Security compliance verification | Microsoft Defender for Cloud (Regulatory Compliance) |
| C-14 | System operations planning | Azure Monitor, Azure Automation, Azure Advisor |
| C-15 | Clarification of security requirements | Azure Policy, Microsoft Defender for Cloud |
| C-16 | Information security education and training | Microsoft Learn, Security Awareness Training |
| C-17 | Personnel management | Microsoft Entra ID Governance (Lifecycle management) |
| C-18 | Security in outsourced operations | Microsoft Service Trust Portal, Azure SLA |
| C-19 | Employee health management | — (Organizational management matter, outside Azure service scope) |

## 3. Outsourcing Management (C-20 to C-23)

### C-20: Outsourcing Purpose, Scope, and Selection Procedures

**FISC Requirement**: When outsourcing, clarify the purpose, scope, and procedures for selecting outsourcing partners in advance.

**Azure Implementation**:
- **Azure Certifications**: Third-party certifications including SOC 1/2/3, ISO 27001/27017/27018, PCI DSS, etc.
- **Microsoft Service Trust Portal** — Access to Azure compliance reports and audit reports
- **Azure SLA**: SLA for each service (99.9% to 99.999%)

### C-21: Contracts Including Security Measures

**FISC Requirement**: Execute contracts with outsourcing partners that include security-related provisions.

**Azure Implementation**:
- **Microsoft Product Terms / DPA** — Data protection obligations clarified through Data Processing Agreement (DPA)
- **Azure Data Residency Guarantee** — Data residency guarantee in Japan regions (East Japan / West Japan)

### C-22: Sub-outsourcing Management
**FISC Requirement**: Manage sub-outsourcing by outsourcing partners.
**Azure Implementation**:
- **Microsoft Subprocessor List** — Published list of subprocessors used by Microsoft
- **Microsoft DPA (Data Processing Agreement)** — Equivalent data protection obligations imposed on subprocessors
- **Microsoft Service Trust Portal** — Verification of subprocessor audit information

### C-23: Outsourcing Management Structure and Performance Verification

**FISC Requirement**: Develop an outsourcing management structure and verify the performance of outsourced operations.

**Azure Implementation**:
- **Azure Service Health** — Service health monitoring
- **Azure Monitor** — SLA achievement monitoring and reporting
- **Microsoft Defender for Cloud** — Continuous security posture assessment

## 4. FinTech Integration Management (C-25 to C-27)

### C-25: Security Measures for FinTech Integration
**FISC Requirement**: Implement security measures when integrating with FinTech companies.
**Azure Implementation**:
- **Azure API Management** — Secure API integration with FinTech companies via API gateway
- **Microsoft Entra External ID** — Identity management and authentication for external business partners
- **Azure Front Door WAF** — Protection of API endpoints

### C-26: Safety Verification of FinTech Services
**FISC Requirement**: Verify the safety of services provided by FinTech companies.
**Azure Implementation**:
- **Microsoft Defender for Cloud Apps** — Risk assessment and monitoring of third-party SaaS
- **Azure Policy** — Definition of compliance requirements for connected services

### C-27: User Protection in FinTech Relationships
**FISC Requirement**: Implement user protection measures in FinTech integration.
**Azure Implementation**:
- **Azure Front Door WAF** — Protection of customer-facing endpoints
- **Azure API Management** — Prevention of API abuse through rate limiting and authentication
- **Microsoft Sentinel** — Detection of anomalous transactions via FinTech integration

> **Note**: C-24 (Cloud service-specific risk measures) and C-28 (Supply chain security) are described in detail in [07. Cloud Governance](07-cloud-governance.md).

## Reference Links

- [Azure Cloud Adoption Framework — Govern](https://learn.microsoft.com/azure/cloud-adoption-framework/govern/)
- [Azure Policy Overview](https://learn.microsoft.com/azure/governance/policy/overview)
- [Microsoft Entra ID](https://learn.microsoft.com/entra/identity/)
- [Microsoft Defender for Cloud](https://learn.microsoft.com/azure/defender-for-cloud/)
- [Microsoft Service Trust Portal](https://servicetrust.microsoft.com/)


---

## Next Steps

| # | Next Document | Overview |
|---|----------------|------|
| → | [03. Security](03-security.md) | Technical implementation of authentication, encryption, network, and cyber defense |
| → | [07. Cloud Governance](07-cloud-governance.md) | Cloud-specific risks, responsibility demarcation, and Azure Policy guardrails |
| → | [FISC Practical Standards Mapping by Workload](../mapping/fisc-workload-mapping.md) | FISC standard application requirements for each Landing Zone |
