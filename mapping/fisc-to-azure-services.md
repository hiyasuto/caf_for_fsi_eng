# FISC Security Standards → Azure Services Mapping Table

> Azure service mapping for all 324 standard items from the FISC Security Standards (FISC安全対策基準) Guidebook, 13th Edition (March 2025)

## Legend

- 🆕 Standard newly established in the 13th Edition
- ✏️ Standard revised in the 13th Edition

---

## Control Standards (統制基準) (36 Items)

### 1. Internal Controls

#### (1) Policies and Plans

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| C-1 ✏️ | Establish regulations defining critical matters related to system security measures | Foundation | Azure Policy, Microsoft Defender for Cloud |
| C-1-1 🆕 | Establish basic policies for cybersecurity measures | Foundation | Microsoft Defender for Cloud, Microsoft Sentinel |
| C-1-2 🆕 | Establish regulations and business processes for cybersecurity measures | Foundation | Azure DevOps, Microsoft Purview |
| C-2 ✏️ | Develop plans for system planning, development, and operations from a medium-to-long-term perspective | Foundation | Azure CAF, Azure Migrate, Azure Advisor |
| C-3 ✏️ | Verify consistency of system development plans with medium-to-long-term system plans and obtain approval | Foundation | Azure DevOps Boards |

#### (2) Organizational Structure

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| C-4 ✏️ | Establish a security management structure | Foundation | Microsoft Entra ID, Microsoft Entra PIM |
| C-4-1 🆕 | Develop plans regarding management resources and personnel for cybersecurity management | Foundation | Microsoft Defender for Cloud (Secure Score) |
| C-4-2 🆕 | Monitor and provide checks on the cybersecurity management posture | Foundation | Microsoft Defender for Cloud, Microsoft Sentinel |
| C-5 | (Vacant) | — | — |
| C-5-1 🆕 | Appropriately manage information assets to identify cybersecurity risks | Foundation | Microsoft Purview, Defender for Cloud (Asset Inventory) |
| C-5-2 🆕 | Identify and assess cybersecurity risks and develop risk response plans | Foundation | Microsoft Defender Vulnerability Management |
| C-5-3 🆕 | Develop procedures for vulnerability management of hardware and software | Foundation | Azure Update Manager, Defender Vulnerability Management |
| C-5-4 🆕 | Conduct cybersecurity exercises and drills | Foundation | Attack Simulation Training, Azure Chaos Studio |
| C-5-5 🆕 | Provide cybersecurity education and training | Foundation | Microsoft Learn |
| C-6 | Establish a system management structure | Foundation | Azure Management Groups, Azure RBAC |
| C-7 ✏️ | Establish a data management structure | Foundation | Microsoft Purview |
| C-8 | Establish a network management structure | Foundation | Azure Network Watcher |
| C-9 | Establish a business organization | Foundation | Microsoft Entra ID |
| C-10 | Establish a security management organization | Foundation | Microsoft Defender for Cloud |
| C-11 ✏️ | Establish a crime prevention organization | Foundation | Azure Data Center Physical Security |
| C-12 ✏️ | Establish rules for various operations | Foundation | Azure Policy, Compliance Manager |
| C-13 ✏️ | Verify security compliance status | Foundation | Defender for Cloud (Regulatory Compliance) |
| C-14 | Develop plans for system operations | Foundation | Azure Monitor, Azure Automation |
| C-15 | Clarify system security requirements | Foundation | Azure Policy, Microsoft Defender for Cloud |
| C-16 | Provide information security education and training | Foundation | Microsoft Learn, Security Awareness Training |
| C-17 | Conduct personnel management | Foundation | Microsoft Entra ID Governance |
| C-18 | Clarify security-related matters when outsourcing operations | Foundation | Microsoft Service Trust Portal |
| C-19 ✏️ | Manage employee health | Foundation | — (Organizational Management) |

#### (3) External Controls

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| C-20 ✏️ | Clarify the purpose and scope of outsourcing and establish vendor selection procedures | Foundation | Azure Certifications (SOC, ISO, etc.) |
| C-21 ✏️ | Establish contracts regarding security measures with outsourcing vendors | Foundation | Microsoft Product Terms, DPA |
| C-22 | Manage sub-contracting by outsourcing vendors | Foundation | Microsoft Sub-processor List |
| C-23 ✏️ | Establish management structures for outsourcing and verify execution status | Foundation | Azure Service Health, Azure Monitor |
| C-24 ✏️ | Implement security measures considering risks specific to cloud services | Foundation | Shared Responsibility Model, Azure Policy, Private Link |
| C-25 | Implement security measures for collaboration with FinTech companies | Foundation | Azure API Management, Microsoft Entra External ID |
| C-26 | Verify the security of services provided by FinTech companies | Foundation | Microsoft Defender for Cloud Apps |
| C-27 | Protect users in relationships with FinTech companies | Foundation | Azure Front Door (WAF) |
| C-28 🆕 | Manage cybersecurity risks considering the supply chain | Foundation | GitHub Advanced Security, Defender for Cloud CSPM |

---

## Practical Standards (実務基準) (152 Items)

### Technical Security Measures (P-1 to P-19)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-1 ✏️ | Protection of PINs, passwords, etc. | Foundation | Microsoft Entra ID (MFA, Passwordless, FIDO2) |
| P-2 | Prevention of PIN eavesdropping | Foundation | TLS 1.2+, Microsoft Entra ID (Token-based Authentication), Azure Payment HSM |
| P-3 ✏️ | Prevention of stored data leakage | Foundation | Azure Storage Encryption, TDE + CMK, Microsoft Purview DLP, Confidential Computing |
| P-4 ✏️ | Prevention of transmitted data leakage | Foundation | TLS 1.2+, ExpressRoute (MACsec), Private Link |
| P-5 | Prevention of data destruction and tampering | Foundation | Immutable Storage (WORM), SQL MI Ledger Tables, Azure Confidential Ledger |
| P-6 | Prevention of unauthorized program use | Foundation | Azure RBAC, Defender for Cloud (Adaptive Application Controls), Pod Security Standards |
| P-7 | Prevention of program tampering | Foundation | GitHub (Signed Commits, Branch Protection), Container Image Signing (Notation), Defender for Cloud FIM |
| P-8 ✏️ | Identity verification functionality | Foundation | Microsoft Entra ID, MFA, ID Protection (Risk-based Authentication) |
| P-9 ✏️ | Prevention of unauthorized ID use | Foundation | Microsoft Entra ID Protection (Anomalous Sign-in Detection), Conditional Access |
| P-10 ✏️ | Access history management | Foundation | Azure Monitor, Microsoft Sentinel, Log Analytics (1+ year retention) |
| P-11 | Access management for output documents | Foundation | Microsoft Purview Information Protection, IRM |
| P-12 | Protection of residual data | Foundation | Azure Disk Encryption, Confidential Computing, NIST 800-88 Compliant Erasure |
| P-13 ✏️ | Protection of cryptographic keys | Foundation | Azure Key Vault Managed HSM (FIPS 140-2 L3), Payment HSM |
| P-14 ✏️ | Prevention of unauthorized intrusion from external networks | Foundation | Azure Firewall Premium (IDS/IPS), WAF, DDoS Protection |
| P-14-1 🆕 | Detection and monitoring of cyberattack indicators | Foundation | Microsoft Sentinel, Defender XDR, Network Watcher |
| P-14-2 🆕 | Vulnerability assessment and penetration testing | Foundation | Defender Vulnerability Management, Defender for Containers |
| P-15 ✏️ | Minimization of connected devices | Foundation | Azure Private Link, Azure Bastion, NSG |
| P-16 ✏️ | Monitoring of unauthorized access | Foundation | Microsoft Sentinel, Defender for Cloud, Azure Monitor |
| P-17 ✏️ | Detection of abnormal transaction patterns | Foundation | Microsoft Sentinel, Azure Stream Analytics |
| P-18 ✏️ | Monitoring of exceptional transactions | Foundation | Microsoft Sentinel (Custom Analytics Rules), Stream Analytics |
| P-19 ✏️ | Unauthorized access response and recovery measures | Foundation | Microsoft Sentinel SOAR (Logic Apps Playbooks), ASR |

### Access Management (P-20 to P-30)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-20 ✏️ | Operating system access control | Foundation | Microsoft Entra ID, Azure RBAC, Conditional Access |
| P-21 ✏️ | Database access control | Foundation | Azure SQL (Row-Level / Column-Level Security), Always Encrypted |
| P-22 | Network access control | Foundation | NSG, Azure Firewall, Private Endpoint |
| P-23 ✏️ | Program resource access control | Foundation | Azure RBAC, GitHub (Repository Permissions), ACR Access Control |
| P-24 ✏️ | Centralized access control management | Foundation | Microsoft Entra ID (Unified Identity Platform), Azure Lighthouse |
| P-25 ✏️ | Clarification of access permissions | Foundation | Azure RBAC, Microsoft Entra PIM |
| P-26 ✏️ | Password protection | Foundation | Microsoft Entra ID (Password Protection), Azure Key Vault, Managed Identity |
| P-27 ✏️ | Granting and reviewing access permissions | Foundation | Microsoft Entra Access Reviews, Entitlement Management |
| P-28 ✏️ | Data file transfer and management | Foundation | Azure Storage (SFTP/FTPS), SAS Tokens, Purview |
| P-29 | External storage of magnetic tapes, etc. | Foundation | Azure Blob Storage (GRS, Archive Tier), Immutable Storage (WORM) |
| P-30 ✏️ | Cryptographic key operations management | Foundation | Azure Key Vault (Automated Key Rotation), Managed HSM |

### External Connection Management (P-31 to P-38)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-31 ✏️ | Security policy for external network connections | Foundation | Azure Policy, Azure Firewall, Network Security Architecture |
| P-32 | Authentication for external network connections | Foundation | Microsoft Entra ID (External ID Federation), Certificate Authentication, MTLS |
| P-33 ✏️ | Encryption for external network connections | Foundation | ExpressRoute (MACsec), VPN Gateway (IPsec/IKE), TLS 1.2+ |
| P-34 ✏️ | Operations management of external connections | Foundation | Azure ExpressRoute, VPN Gateway, Network Watcher |
| P-35 | Network configuration management | Foundation | Azure Network Watcher, Azure Activity Log, Bicep/Terraform |
| P-36 ✏️ | Operation request and approval procedures | Foundation | Microsoft Entra PIM, Azure DevOps (Approval Gates) |
| P-37 ✏️ | Operation recording and verification | Foundation | Azure Activity Log, Azure Monitor, Microsoft Sentinel |
| P-38 | Management of privileged operations | Foundation | Microsoft Entra PIM (JIT), Break-Glass Accounts, Dual-control Operations |

### Backup (P-39 to P-45)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-39 ✏️ | Data file backup | Foundation | Azure Backup (Zone/Geo Redundant), Immutable Vault |
| P-40 | System file backup | Foundation | Azure VM Images (Shared Image Gallery), IaC (Bicep/Terraform) |
| P-41 ✏️ | Program file backup | Foundation | GitHub/Azure DevOps, ACR Geo-replication |
| P-42 | Critical document management | Foundation | SharePoint Online, Microsoft Purview Information Protection |
| P-43 ✏️ | Backup data storage management | Foundation | Azure Backup (GRS), Immutable Vault, Resource Guard (MUA) |
| P-44 | Backup restore testing | Foundation | Azure Backup Restore Tests, Azure Chaos Studio |
| P-45 ✏️ | Document backup | Foundation | SharePoint Online, Azure Blob Storage (GRS) |

### Hardware and Software Management (P-46 to P-55)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-46 | Communication line management | Foundation | Azure ExpressRoute Monitoring, VPN Gateway Monitoring |
| P-47 | Communication equipment management | Foundation | Azure Network Watcher, Azure Arc, Resource Health |
| P-48 ✏️ | Hardware and software management | Foundation | Azure Resource Graph, Azure Arc, Azure Update Manager |
| P-49 | Software installation and change management | Foundation | Azure Update Manager, Azure Automation DSC, Azure DevOps |
| P-50 | Software inventory | Foundation | Defender for Cloud (Software Inventory), Azure Resource Graph |
| P-51 ✏️ | Equipment maintenance | Foundation | Azure Service Health, Azure Advisor, Resource Health |
| P-52 | Media management | Foundation | Azure Managed Disks, Blob Storage, Microsoft Purview |
| P-53 ✏️ | Computer-related facility management | Foundation | Azure Monitor, Azure Dashboards, Azure Workbooks |
| P-54 | Power supply equipment management | Foundation | Azure DC Management (UPS / Emergency Generators / Redundant Power), ISO 27001 Certified |
| P-55 | Air conditioning equipment management | Foundation | Azure DC Management (Redundant Cooling Systems / Temperature and Humidity Control), ISO 27001 Certified |

### Entry/Exit Management (P-56 to P-57)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-56 ✏️ | Facility entry qualifications and key management | Foundation | Azure DC Physical Security (Biometric Authentication, Mantrap), Azure Dedicated Host |
| P-57 ✏️ | Data center entry/exit management | Foundation | Azure DC (ISO 27001, SOC 1/2/3 Certified), Service Trust Portal |

### Operations Management and Monitoring (P-58 to P-70)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-58 | Recording and reporting of operational status | Foundation | Azure Activity Log, Azure Monitor Workbooks |
| P-59 ✏️ | Recording and reporting of incidents | Foundation | Azure Service Health (RCA), Microsoft Sentinel Incidents |
| P-60 | Verification of processing results | Foundation | Azure Monitor, Application Insights, Azure Data Factory Data Quality |
| P-61 | Management of output results | Foundation | Microsoft Purview Information Protection, Azure Blob Storage |
| P-62 | Management of input/output information | Foundation | Azure API Management (Logging), Application Insights |
| P-63 ✏️ | Regular security inspections | Foundation | Defender for Cloud (Secure Score), Azure Policy Compliance |
| P-64 | Computer virus countermeasures | Foundation | Microsoft Defender for Endpoint, Defender for Cloud, Defender for Containers |
| P-65 | Malicious program countermeasures | Foundation | Microsoft Defender for Endpoint, Adaptive Application Controls |
| P-66 ✏️ | Software vulnerability countermeasures | Foundation | Azure Update Manager, Defender Vulnerability Management, Dependabot |
| P-67 | Management of information security events | Foundation | Microsoft Sentinel, Defender XDR, Azure Monitor Alerts |
| P-68 ✏️ | Incident response | Foundation | Microsoft Sentinel SOAR, Logic Apps Playbooks |
| P-69 | Evaluation of security management status | Foundation | Defender for Cloud (Regulatory Compliance), Azure Policy |
| P-70 ✏️ | Remediation of security measures | Foundation | Defender for Cloud Recommendations, Azure Advisor |

### Incident and Disaster Response (P-71 to P-74)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-71 ✏️ | Incident and disaster recovery procedures | Foundation | Azure Site Recovery, Availability Zones, Failover Group |
| P-72 | Incident recovery testing | Foundation | Azure Site Recovery Test Failover, Azure Chaos Studio |
| P-73 ✏️ | Contingency plan development | Foundation | ASR, Azure Backup, Azure Chaos Studio |
| P-73-1 🆕 | Incident response plan assuming cyberattacks | Foundation | Microsoft Sentinel (SOAR), Cyber Resilience LZ |
| P-74 ✏️ | Business Continuity Plan (BCP) development | Foundation | Azure Availability Zones, Region Pairs, Azure Front Door |

### Development and Change Management (P-75 to P-101)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-75 ✏️ | System development and change procedures | Foundation | Azure DevOps, GitHub, Bicep/Terraform |
| P-76 ✏️ | Test environment setup | Foundation | Azure Dev/Test, Azure Load Testing, App Service Slots |
| P-77 | Test plan development | Foundation | Azure DevOps Test Plans, GitHub Actions |
| P-78 | Unit testing and integration testing | Foundation | GitHub Actions (CI), Azure Dev/Test Environments |
| P-79 | System testing | Foundation | Azure Dev/Test Environments, Azure Load Testing |
| P-80 | Acceptance testing | Foundation | Azure App Service Slots, Azure DevOps Test Plans |
| P-81 | Regression testing | Foundation | GitHub Actions (Automated Regression Tests), Azure Load Testing |
| P-82 | Test result verification | Foundation | Azure DevOps Test Plans (Review and Approval Workflows) |
| P-83 ✏️ | Separation of test and production environments | Foundation | Azure Subscription Isolation, Azure Policy Guardrails |
| P-84 | Test data management | Foundation | Azure SQL Dynamic Data Masking, Test Data Generation Tools |
| P-85 | Production migration procedure development | Foundation | GitHub Actions (Blue-Green / Canary Deployment), Azure Pipelines |
| P-86 | Post-production migration verification | Foundation | Azure Monitor, Application Insights (Health Checks) |
| P-87 | Rollback procedure development | Foundation | App Service Slot Swap, AKS Rollback, IaC |
| P-88 | Emergency change management | Foundation | Microsoft Entra PIM (Emergency Access), Azure DevOps Emergency Change Workflows |
| P-89 ✏️ | Incorporating security functions | Foundation | GitHub Advanced Security, CodeQL, Microsoft Security DevOps |
| P-90 ✏️ | Ensuring software quality at design phase | Foundation | Azure DevOps Boards, Pull Request Reviews, SonarQube |
| P-91 | Design document management | Foundation | Azure DevOps Wiki, SharePoint (Version Control) |
| P-92 | Development standard development | Foundation | GitHub Repository Templates, CODEOWNERS |
| P-93 | Source code management | Foundation | GitHub (Signed Commits, Branch Protection, CODEOWNERS) |
| P-94 ✏️ | Quality assurance during package adoption | Foundation | Dependabot, GitHub Advisory, Azure Artifacts, SBOM |
| P-95 | Operational testing | Foundation | Azure Chaos Studio (Fault Injection Tests) |
| P-96 | Performance criteria setting | Foundation | Azure Monitor (SLI/SLO), Application Insights |
| P-97 | Quality metrics management | Foundation | SonarQube, Azure DevOps (Quality Gates, Code Coverage) |
| P-98 | Defect management | Foundation | GitHub Issues, Azure DevOps Boards |
| P-99 | Release management | Foundation | GitHub Releases, Azure Pipelines |
| P-100 | Change impact analysis | Foundation | Azure Monitor Change Analysis |
| P-101 ✏️ | Load monitoring and control | Foundation | Azure Monitor, Application Insights, Autoscale |

### Direct Channel and ATM Specific Standards (P-102 to P-121)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-102 ✏️ | Internet service security policy | Foundation | Azure Policy, Azure Front Door WAF, DDoS Protection |
| P-103 | Internet service authentication | Foundation | Microsoft Entra ID (MFA, Passkeys, FIDO2) |
| P-104 ✏️ | Internet service encryption | Foundation | TLS 1.3, Azure Front Door (HTTPS Enforcement) |
| P-105 | Internet service session management | Foundation | Microsoft Entra ID (Session Policies), Azure Cache for Redis |
| P-106 ✏️ | Internet service log management | Foundation | Azure Monitor, Application Insights, Microsoft Sentinel |
| P-107 | Card management methods | Foundation | Azure Key Vault, Azure Payment HSM (Master Key Storage) |
| P-108 | Card transaction crime awareness | Foundation | IoT Hub (D2C Messages), ATM Screen Display |
| P-109 | IC card adoption promotion | Foundation | Azure Payment HSM (ARQC/ARPC Verification) |
| P-110 ✏️ | Card transaction monitoring | Foundation | Azure Stream Analytics, Microsoft Sentinel |
| P-111 | (Vacant/Reserved) | — | — |
| P-112 ✏️ | Prevention of unauthorized use | Foundation | Entra ID (MFA, Risk-based Authentication), Bot Protection |
| P-113 | Means for confirming usage status | Foundation | Application Insights, Login/Transaction History |
| P-114 | (Vacant/Reserved) | — | — |
| P-115 ✏️ | Clarification of customer response methods | Foundation | Azure Bot Service, Azure Communication Services |
| P-116 | (Vacant/Reserved) | — | — |
| P-117 ✏️ | Identity verification for online account opening | Foundation | Azure AI Document Intelligence, Face API (eKYC) |
| P-118 | (Vacant/Reserved) | — | — |
| P-119 | ATM corner operations management | Foundation | Azure Payment HSM (PIN Verification/Translation), AKS Transaction Authorization |
| P-120 ✏️ | Prevention of unauthorized withdrawals, etc. | Foundation | Stream Analytics (MATCH_RECOGNIZE), Automatic Blocking |
| P-121 | ATM corner crime prevention system | Foundation | IoT Hub (Surveillance Camera Integration), Anomaly Detection Events |

### AI Safety Measures (P-150 to P-153)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| P-150 🆕 | Policy development and structure establishment for AI use | Foundation | Azure Policy, Azure AI Content Safety, Responsible AI Dashboard |
| P-151 🆕 | Appropriate operations management of AI | Foundation | Microsoft Foundry, Azure Machine Learning (Model Registry) |
| P-152 🆕 | Safety measures for AI | Foundation | Azure AI Content Safety (Prompt Shields), Defender for AI |
| P-153 🆕 | Education and awareness regarding AI use | Foundation | Microsoft Learn |

> **Note**: In the Practical Standards (実務基準) numbering system, P-111, P-114, P-116, P-118, P-122 through P-149, etc. are vacant or reserved numbers in the FISC 13th Edition. The above covers all actually defined standard items.

---

## Facility Standards (設備基準) (134 Items) — Cloud Response

The Facility Standards (設備基準) primarily relate to physical data centers, branch offices, etc. When using Azure, the following approach applies:

| Category | FISC Facility Standard | Azure Response |
|-----|-------------|----------|
| Data Center Location | F-1: Avoid areas prone to disasters or incidents | Azure Japan Regions are designed considering geographic risks |
| Building Structure | F-2 to F-14: Earthquake resistance, fire protection, flood protection, etc. | Covered by Microsoft data centers (SOC 2/ISO 27001 Certified) |
| Intrusion Prevention | F-15 to F-16: Prevention of unauthorized intrusion | Multi-layer physical security at Azure DCs |
| Power Supply Equipment | F-20 to F-40: Power, air conditioning, UPS | Redundant power and cooling systems at Azure DCs |
| Communication Equipment | F-50 to F-70: Communication lines and equipment | Azure Network Infrastructure |
| Branch Offices | F-80 to F-100: Branch office security measures | Customer Responsibility (On-premises Facilities) |
| ATM | F-110 to F-138: ATM-related | Customer Responsibility (On-premises Facilities) |

> **Note**: When using Azure, data center-related Facility Standards (equivalent to F-1 through F-70) are fulfilled under Microsoft's responsibility through third-party certifications (SOC 2 Type II, ISO 27001, etc.). Facility Standards relating to customer premises such as branch offices and ATMs remain within the customer's responsibility.

---

## Audit Standards (監査基準) (2 Items)

| Standard ID | Standard Sub-item | Category | Primary Azure Services |
|---------|----------|------|-----------------|
| A-1 | Conducting system audits | Foundation | Defender for Cloud, Azure Policy, Service Trust Portal |
| A-1-1 🆕 | Internal audit targeting cybersecurity | Foundation | Defender for Cloud CSPM, Microsoft Sentinel |
