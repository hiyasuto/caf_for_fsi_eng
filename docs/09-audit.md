# 09 — Audit

> FISC Audit Standards (Audit-1, Audit-1-1) → Azure Audit & Compliance

## Overview

The FISC Audit Standards require the implementation of audits for Financial Services Institutions' (FSI) systems. On Azure, a continuous audit framework is established by leveraging built-in audit capabilities, compliance tools, and third-party audit reports.

## 1. Audit Standard 1 (監1): System Audit Implementation

**FISC Requirement**: Conduct system audits.

### Azure Approach

| Measure | Azure Service | Description |
|---------|---------------|-------------|
| Compliance Assessment | Microsoft Defender for Cloud (Regulatory Compliance) | Continuous assessment of compliance with various regulatory standards |
| Secure Score | Microsoft Defender for Cloud | Quantitative scoring of security posture |
| Configuration Audit | Azure Policy (Audit Effect) | Auditing resource configuration compliance against standards |
| Activity Logs | Azure Activity Log | Audit trail of all management operations |
| Resource Change Tracking | Azure Resource Graph / Change Analysis | Tracking history of resource configuration changes |
| Well-Architected Assessment | Azure Well-Architected Review | Architecture review of workloads |

### Continuous Compliance Auditing

```
┌──────────────────────────────────────────────────┐
│         Continuous Compliance Auditing            │
│                                                  │
│  ┌──────────┐   ┌──────────────┐   ┌──────────┐ │
│  │ Azure     │   │ Microsoft    │   │ Azure    │ │
│  │ Policy    │──▶│ Defender for │──▶│ Monitor  │ │
│  │ (Define)  │   │ Cloud        │   │ (Report) │ │
│  │           │   │ (Assess)     │   │          │ │
│  └──────────┘   └──────────────┘   └──────────┘ │
│       │               │                │        │
│       ▼               ▼                ▼        │
│  Guardrails      Secure Score       Dashboard    │
│  (Deny/Audit)    Compliance %       Alert        │
│                  Recommendations    Notification  │
└──────────────────────────────────────────────────┘
```

## 2. Audit Standard 1-1 (監1-1): Cyber Security Internal Audit (Newly Established in 13th Edition)

**FISC Requirement**: Conduct internal audits focused on cyber security.

### Azure Approach

| Measure | Azure Service | Description |
|---------|---------------|-------------|
| Security Posture | Microsoft Defender for Cloud CSPM | Cloud Security Posture Management |
| Attack Path Analysis | Microsoft Defender for Cloud (Attack Path Analysis) | Visualization of potential attack paths |
| Identity Audit | Microsoft Entra Access Reviews | Periodic review of access permissions |
| Log Audit | Microsoft Sentinel (Hunting Queries) | Proactive investigation of security events |
| Vulnerability Assessment | Microsoft Defender Vulnerability Management | Vulnerability reporting across all assets |
| Network Audit | Azure Network Watcher | Verification of network configuration and connectivity |

## 3. Audit Reports

### Third-Party Audit Reports Provided by Microsoft

| Report | Source | Description |
|--------|--------|-------------|
| SOC 1/2/3 Reports | Microsoft Service Trust Portal | Independent auditor's report on Azure controls |
| ISO 27001 Certificate | Microsoft Service Trust Portal | Information security management certification |
| PCI DSS Attestation | Microsoft Service Trust Portal | Payment card data security attestation |
| Penetration Test Results | Microsoft Service Trust Portal | Third-party penetration test results of Azure infrastructure |
| ISMAP Registration | ISMAP Portal | Security evaluation for government information systems |

### Customer's Own Audits

| Audit Area | Azure Tool | Recommended Frequency |
|------------|------------|----------------------|
| Access Permission Review | Microsoft Entra Access Reviews | Quarterly |
| Security Posture Assessment | Defender for Cloud Secure Score | Monthly |
| Compliance Assessment | Defender for Cloud Regulatory Compliance | Monthly |
| Log Analysis and Anomaly Detection | Microsoft Sentinel | Continuous |
| Configuration Change Audit | Azure Activity Log / Change Analysis | Continuous |
| Vulnerability Assessment | Microsoft Defender Vulnerability Management | Monthly |
| DR Drill Results | Azure Site Recovery Test Failover | Annually or more |

## Reference Links

- [Microsoft Defender for Cloud — Regulatory Compliance](https://learn.microsoft.com/azure/defender-for-cloud/regulatory-compliance-dashboard)
- [Microsoft Service Trust Portal](https://servicetrust.microsoft.com/)
- [Azure Policy — Compliance](https://learn.microsoft.com/azure/governance/policy/how-to/get-compliance-data)
- [Microsoft Entra Access Reviews](https://learn.microsoft.com/entra/id-governance/access-reviews-overview)


---

## Next Steps

| # | Next Document | Overview |
|---|---------------|----------|
| → | [FSI Landing Zone Reference Architecture](../landing-zone/reference-architecture.md) | Overall architecture and Hub-Spoke design |
| → | [FISC Standards to Azure Services Mapping](../mapping/fisc-to-azure-services.md) | Azure service mapping for all 324 FISC standards |
| → | [FISC Practical Standards Mapping by Workload](../mapping/fisc-workload-mapping.md) | FISC standards application requirements for each Landing Zone |
