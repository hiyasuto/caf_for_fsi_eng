# FISC Practical Standards Mapping by Workload

> Cross-reference mapping of Practical Standards (実務基準) from the FISC Security Standards (FISC安全対策基準) Guidebook, 13th Edition to Azure implementations for each Landing Zone (workload)

> [!CAUTION]
> This document was created by an individual and is under review. It does not guarantee completeness in compliance with FISC standards. Please refer to the original FISC publication for official standard content.

---

## Table of Contents

1. [Overview](#概要)
2. [Workload Classification and FISC Externality](#ワークロード分類と-fisc-外部性)
3. [Applicable Standards Summary Matrix](#適用基準サマリーマトリクス)
4. [Core Banking Systems](#基幹系システム)
   - [Account Processing (Core Banking)](#勘定系コアバンキング)
   - [Foreign Exchange and Settlement](#為替決済系)
   - [Lending](#融資系)
   - [Market and Trading](#市場系トレーディング)
   - [External Connectivity](#対外接続系)
5. [Channel Systems](#チャネル系システム)
   - [Internet Banking](#インターネットバンキング)
   - [Mobile Banking](#モバイルバンキング)
   - [ATM Systems](#atm系)
   - [API Banking (Open API)](#apiバンキングオープンapi)
6. [Information and Management Systems](#情報管理系システム)
   - [Information Systems / DWH/BI](#情報系dwhbi)
   - [Risk Management](#リスク管理系)
   - [AML/KYC](#amlkyc)
7. [Infrastructure and Cross-cutting Systems](#基盤横断系システム)
   - [Generative AI / Agent Platform](#生成aiエージェント基盤)
   - [Development Platform (Engineering Platform)](#開発基盤engineering-platform)
   - [Cyber Resilience](#サイバーレジリエンス)
   - [Mainframe Integration and Migration](#メインフレーム連携移行)
8. [Common Application Patterns](#共通適用パターン)

---

## Overview

This document complements the [FISC Standards → Azure Services Mapping (Full Version)](fisc-to-azure-services.md) by mapping FISC Practical Standards (実務基準) application requirements and Azure implementations specific to each workload (Landing Zone).

**Key Features of This Document**:
- Clarifies which FISC Practical Standards apply to each workload, explicitly showing **in-scope / out-of-scope** items
- Documents specific Azure service implementations for each standard
- Provides a cross-workload matrix comparing the application level of each standard (◎ Required / ○ Recommended / △ Conditional / — Not Applicable)

---

## Workload Classification and FISC Externality

The FISC Security Standards (FISC安全対策基準) define the level of security measures to apply based on a system's "externality" — the extent of impact beyond the institution itself in the event of a failure.

| Category | Workload | FISC Externality | Tier | Standards Application Level |
|------|------------|-----------|------|-------------|
| Core | Account Processing (Core Banking) | **Significant externality** | Tier 1 | All standards (Foundation + Supplementary) apply |
| Core | Foreign Exchange and Settlement | **Significant externality** | Tier 1 | All standards (Foundation + Supplementary) apply |
| Core | External Connectivity (Zengin/SWIFT, etc.) | **Significant externality** | Tier 1 | All standards (Foundation + Supplementary) apply |
| Core | Market and Trading | **Significant externality** (securities) / Externality present (bank market division) | Tier 1–2 | All standards (Foundation + Supplementary) apply |
| Core | Lending | Sensitivity present | Tier 2 | Foundation + most Supplementary |
| Channel | Internet Banking | Externality present | Tier 2 | Foundation + Channel-specific standards |
| Channel | Mobile Banking | Externality present | Tier 2 | Foundation + Channel-specific standards |
| Channel | ATM Systems | Externality present | Tier 2 | Foundation + ATM-specific standards |
| Channel | API Banking | Sensitivity present (update APIs at Tier 1 level) | Tier 2 | Foundation + External connectivity-specific standards |
| Information/Management | Information Systems / DWH/BI | Limited externality | Tier 3 | Foundation + Data governance focus |
| Information/Management | Risk Management | Limited externality | Tier 2–3 | Foundation + Regulatory reporting focus |
| Information/Management | AML/KYC | Sensitivity present | Tier 2 | Foundation + Personal information protection focus |
| Infrastructure | Generative AI / Agent Platform | Depends on use case | Tier 2–3 | Foundation + AI-specific standards (P-150 to P-153) |
| Infrastructure | Development Platform | None (significant indirect impact) | Tier 3–4 | Foundation + Development-specific standards |
| Infrastructure | Cyber Resilience | Cross-cutting infrastructure | Tier 1 | All standards (applied cross-functionally) |
| Infrastructure | Mainframe Integration and Migration | Depends on connected system | Depends on connected system | Complies with connected system's standards level |

---

## Applicable Standards Summary Matrix

◎ = Required (all items strictly applied), ○ = Recommended (major items applied), △ = Conditional (only when applicable), — = Not Applicable

### Technical Security Measures (P-1 to P-19)

| Standard | Overview | Account | FX/Settle | Lending | Market | External | IB | MB | ATM | API | DWH | Risk | AML | AI | Dev | Cyber | MF |
|------|------|-------|------|------|------|------|----|----|-----|-----|-----|------|-----|----|----|-------|-----|
| P-1 | PIN/Password protection | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ◎ | ○ | ○ | ◎ | ◎ |
| P-2 | PIN security management | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ◎ | ○ | ○ | ◎ | ◎ |
| P-3 | Stored data leakage prevention | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ◎ | ○ | ○ | ◎ | ◎ |
| P-4 | Transmitted data leakage prevention | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |
| P-5 | Data destruction/tampering prevention | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |
| P-6 | Unauthorized program use prevention | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |
| P-7 | Program tampering prevention | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ◎ | ◎ | ◎ |
| P-8 | Identity verification | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ◎ | ○ | ○ | ◎ | ◎ |
| P-9 | Unauthorized ID use prevention | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ◎ | ○ | ○ | ◎ | ◎ |
| P-10 | Access history management | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ◎ | ○ | ○ | ◎ | ◎ |
| P-13 | Cryptographic key protection | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |
| P-14 | External network intrusion prevention | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |
| P-14-1 | Cyberattack detection/monitoring | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |
| P-14-2 | Vulnerability assessment/penetration testing | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ◎ | ○ | △ | ○ | ○ | ○ | ◎ | ○ |
| P-15 | Connected device minimization | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |
| P-16 | Unauthorized access monitoring | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |
| P-17 | Abnormal transaction detection | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | — | — | ◎ | — | — | ○ | △ |
| P-18 | Exceptional transaction monitoring | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | — | — | ◎ | — | — | ○ | △ |
| P-19 | Unauthorized access response/recovery | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |

### Operations Management (P-25 to P-62)

| Standard | Overview | Account | FX/Settle | Lending | Market | External | IB | MB | ATM | API | DWH | Risk | AML | AI | Dev | Cyber | MF |
|------|------|-------|------|------|------|------|----|----|-----|-----|-----|------|-----|----|----|-------|-----|
| P-25 | Access permission clarification | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ◎ | ○ | ◎ | ◎ | ◎ |
| P-26 | Password protection | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ◎ | ○ | ◎ | ◎ | ◎ |
| P-27 | Access permission grant/review | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ◎ | ○ | ◎ | ◎ | ◎ |
| P-28 | Data file transfer/management | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ◎ | ○ | ◎ | ○ | ○ | ◎ | ◎ |
| P-30 | Cryptographic key operations | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |
| P-34 | External connection operations | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | △ | △ | △ | △ | △ | ◎ | ◎ |
| P-36 | Operation request/approval | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |
| P-39 | Data backup | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ◎ | ◎ | ◎ |
| P-41 | Program backup | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ◎ | ◎ | ◎ |
| P-45 | Document backup | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ◎ | ○ |

### Incident and Disaster Response (P-71 to P-73-1)

| Standard | Overview | Account | FX/Settle | Lending | Market | External | IB | MB | ATM | API | DWH | Risk | AML | AI | Dev | Cyber | MF |
|------|------|-------|------|------|------|------|----|----|-----|-----|-----|------|-----|----|----|-------|-----|
| P-71 | Incident/disaster recovery procedures | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | △ | △ | ◎ | ◎ |
| P-73 | Contingency plan | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ◎ | ○ | △ | △ | ◎ | ◎ |
| P-73-1 | Cyberattack incident response | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ◎ | ○ | ○ | ○ | ○ | ○ | ◎ | ◎ |

### Workload-Specific Standards

| Standard | Overview | Applicable Workloads |
|------|------|----------------|
| P-107 to P-110 | Card management and transaction monitoring | ATM |
| P-112 | Prevention of unauthorized use | IB, MB, API |
| P-113 | Means for confirming usage status | IB, MB |
| P-115 | Clarification of customer response methods | IB, MB |
| P-117 | Identity verification for online account opening | IB, MB |
| P-119 to P-121 | ATM corner operations and crime prevention | ATM |
| P-150 | AI use policy development and structure establishment | AI, AML/KYC, Lending, DWH, Cyber |
| P-151 | AI operations management | AI, AML/KYC, Lending, DWH |
| P-152 | AI safety measures | AI, AML/KYC, Lending, DWH |
| P-153 | AI education and awareness | AI, AML/KYC, Lending, DWH |
| F-113 to F-138 | ATM facility standards | ATM |

---

## Core Banking Systems

### Account Processing (Core Banking)

> 📎 Landing Zone: [Account Processing (Core Banking)](../landing-zone/core-banking.md)

**Scope**: Deposits (savings, time deposits, foreign currency deposits), ledger management for foreign exchange transactions, balance management, interest calculation, account transfers

#### Technical Security Measures

| Standard | Requirement | Azure Implementation | Application Level |
|------|------|-----------|----------|
| P-1 | PIN/Password protection | Microsoft Entra ID (MFA / Passwordless / FIDO2) | ◎ |
| P-2 | PIN security management | Azure Key Vault Managed HSM (FIPS 140-2 L3) | ◎ |
| P-3 | Stored data leakage prevention | TDE + CMK (Azure SQL MI), Storage Encryption, Confidential Computing (DCsv3), Always Encrypted with Secure Enclaves | ◎ |
| P-4 | Transmitted data leakage prevention | TLS 1.2+, ExpressRoute (MACsec), Private Link | ◎ |
| P-5 | Data destruction/tampering prevention | SQL MI Ledger Tables, Azure Confidential Ledger (External Digest Storage), Immutable Storage (WORM) | ◎ |
| P-6 | Unauthorized program use prevention | Azure RBAC, Microsoft Defender for Cloud, Pod Security Standards (AKS) | ◎ |
| P-7 | Program tampering prevention | GitHub (Signed Commits / Branch Protection / CODEOWNERS), Container Image Signing (Notation) | ◎ |
| P-8 | Identity verification | Microsoft Entra ID Protection (Risk-based Authentication), Conditional Access | ◎ |
| P-9 | Unauthorized ID use prevention | Entra ID Protection (Anomalous Sign-in Detection), Account Lockout | ◎ |
| P-10 | Access history management | Azure Monitor + Microsoft Sentinel (Centralized Operations Logging), Log Analytics Workspace (1+ year retention) | ◎ |
| P-13 | Cryptographic key protection | Azure Key Vault Managed HSM (FIPS 140-2 Level 3), Automated Key Rotation | ◎ |
| P-14 | Intrusion prevention | Azure Firewall Premium (IDS/IPS + TLS Inspection), Azure Front Door WAF, DDoS Protection Standard | ◎ |
| P-14-1 | Cyberattack detection | Microsoft Sentinel + Defender XDR (Correlation Analysis), Defender for Containers | ◎ |
| P-14-2 | Vulnerability assessment | Defender Vulnerability Management, Regular Penetration Testing | ◎ |
| P-15 | Connected device minimization | Private Endpoint (All Services), NSG / Azure Firewall Allowlists | ◎ |
| P-16 | Unauthorized access monitoring | Microsoft Sentinel (Custom Detection Rules + Automation Playbooks) | ◎ |
| P-17 | Abnormal transaction detection | Microsoft Sentinel + Azure Stream Analytics (Real-time Anomaly Detection) | ◎ |
| P-18 | Exceptional transaction monitoring | Microsoft Sentinel (Custom Analytics Rules), Threshold-based + ML-based Detection | ◎ |
| P-19 | Unauthorized access response/recovery | Sentinel SOAR (Logic Apps Playbooks), Incident Response Automation | ◎ |

#### Operations Management and Backup

| Standard | Requirement | Azure Implementation | Application Level |
|------|------|-----------|----------|
| P-25 | Access permission clarification | Azure RBAC + Entra PIM (Just-In-Time Access), Dual-control Operations | ◎ |
| P-27 | Access permission grant/review | Entra ID Access Reviews (Quarterly Review) | ◎ |
| P-30 | Cryptographic key operations | Key Vault Managed HSM, Automated Key Rotation, HSM Backup | ◎ |
| P-34 | External connection operations | ExpressRoute Dual-circuit Redundancy, Azure Firewall Traffic Inspection | ◎ |
| P-36 | Operation approval | Entra PIM + Break-Glass Accounts, Change Approval Workflow | ◎ |
| P-39 | Data backup | Azure Backup (Zone Redundant) + Geo Redundant (Paired Region), RPO < 5 min, 180+ day retention | ◎ |
| P-41 | Program backup | GitHub (Geo-Replicated) + ACR Geo-Replication | ◎ |
| P-45 | Document backup | Azure Blob Storage (GRS) + Immutable Storage | ◎ |

#### Incident and Disaster Response

| Standard | Requirement | Azure Implementation | Application Level |
|------|------|-----------|----------|
| P-71 | Recovery procedures | Multi-AZ (Zone Redundant) + Multi-Region Failover Group, RTO < 30 min, RPO ≈ 0 (Synchronous Replication) | ◎ |
| P-73 | Contingency plan | Azure Chaos Studio Fault Injection Testing, Biannual DR Drills, Traffic Manager Automatic Failover | ◎ |
| P-73-1 | Cyberattack response plan | Sentinel SOAR + Cyber Resilience LZ Integration (Automated Isolation and Recovery) | ◎ |

---

### Foreign Exchange and Settlement

> 📎 Landing Zone: [Foreign Exchange and Settlement](../landing-zone/payment-settlement.md)

**Scope**: Domestic exchange (Zengin Net), foreign exchange (SWIFT), account transfers, instant settlement, daily/monthly batch processing

#### Technical Security Measures (Differences/Additions from Account Processing)

| Standard | Requirement | Azure Implementation (FX/Settlement-specific) | Application Level |
|------|------|----------------------|----------|
| P-4 | Transmitted data protection | **Azure Payment HSM (Thales payShield 10K)** for message encryption and signing (PCI PTS HSM v3 compliant) | ◎ |
| P-5 | Tampering prevention | Service Bus session feature for **order guarantee and deduplication**, Ledger Tables | ◎ |
| P-13 | Cryptographic key protection | **Azure Payment HSM** (Payment cryptographic processing: PIN translation, card verification, message MAC generation) + Key Vault Managed HSM | ◎ |
| P-17 | Abnormal transaction detection | Message volume and pattern anomaly detection (Stream Analytics MATCH_RECOGNIZE) | ◎ |

#### FX/Settlement-Specific Additional Requirements

| Requirement | Azure Implementation |
|------|-----------|
| SWIFT CSP-CSCF compliance | Azure Policy (SWIFT CSP-CSCF v2022 Built-in Initiative) |
| ISO 20022 message support | Logic Apps Standard (SWIFT Connector) for MT→MX conversion |
| Zengin message processing | AKS + Event Hubs Zengin format processing pipeline |
| Message archiving | Blob Storage RA-GRS + WORM Policy (Statutory retention period compliance) |

---

### Lending

> 📎 Landing Zone: [Lending](../landing-zone/lending.md)

**Scope**: Loan review and execution, collateral management, repayment management, scoring (AI/ML), credit information inquiry

#### Lending-Specific FISC Response

| Standard | Requirement | Azure Implementation (Lending-specific) | Application Level |
|------|------|----------------------|----------|
| C-7 | Information asset classification management | Microsoft Purview sensitivity labels (Automatic classification of personal credit information) | ◎ |
| P-3 | Stored data protection | **Always Encrypted + CMK** (Encryption of personal credit information), Dynamic Data Masking | ◎ |
| P-25 | Access permission management | Azure SQL **Row-Level Security (RLS) / Column-Level Security (CLS)** | ◎ |
| P-10 | Access history management | Azure SQL Auditing + Immutable Storage (Complete logging of personal information access) | ◎ |
| P-150 | AI use policy development | Azure ML Responsible AI Dashboard (Fairness, Explainability, Error Analysis) | △ When using AI |
| P-151 | AI operations management | Azure ML Model Registry (Version Management), Model Drift Monitoring | △ When using AI |
| P-152 | AI safety measures | Azure AI Content Safety, Model Bias Detection, Explainable AI (SHAP/LIME) | △ When using AI |
| P-153 | AI education and awareness | Develop AI usage guidelines, Provide explainability reports to customers | △ When using AI |

#### Lending-Specific Additional Requirements

| Requirement | Azure Implementation |
|------|-----------|
| Personal credit information anonymization | Microsoft Purview DLP + Data Masking |
| Contract document storage | Azure Blob Storage ZRS + WORM Policy (Statutory retention period compliance) |
| eKYC and identity verification | Azure AI Document Intelligence (OCR) + Face API |
| Scoring inference | Azure ML Managed Online Endpoint (Availability Zone) |

---

### Market and Trading

> 📎 Landing Zone: [Market and Trading](../landing-zone/market-trading.md)

**Scope**: Front office (OMS/EMS), middle office (risk calculation), back office (settlement and reconciliation), market data

#### Market-Specific FISC Response

| Standard | Requirement | Azure Implementation (Market-specific) | Application Level |
|------|------|----------------------|----------|
| P-5 | Tampering prevention | SQL MI **Ledger Tables** (Cryptographic tamper detection for trade data) + External Digest Storage | ◎ |
| P-10 | Access history management | Complete **audit trail of all orders stored in immutable storage** (Blob WORM) | ◎ |
| P-17 | Abnormal transaction detection | Microsoft Sentinel + **Stream Analytics** (Real-time detection of market manipulation patterns) | ◎ |
| P-18 | Exceptional transaction monitoring | Sentinel Custom Analytics Rules (Insider trading and large-volume trade detection) | ◎ |

#### Market-Specific Additional Requirements

| Requirement | Azure Implementation |
|------|-----------|
| Ultra-low latency order execution | AKS + **Proximity Placement Group** + Accelerated Networking |
| Large-scale parallel risk calculation | Azure Batch (HBv4 / NCv5 VM) + AKS Job |
| Tick data management | **Azure Data Explorer** (Hot cache 30 days / Cold 7 years) |
| Market data stream | Event Hubs Dedicated (Millions of events/sec) |

---

### External Connectivity

> 📎 Landing Zone: [External Connectivity (Zengin/SWIFT, etc.)](../landing-zone/external-connectivity.md)

**Scope**: Zengin Net, BOJ-NET, SWIFT, CAFIS, Densai Net, connections to securities exchanges

#### External Connectivity-Specific FISC Response

| Standard | Requirement | Azure Implementation (External Connectivity-specific) | Application Level |
|------|------|--------------------------|----------|
| C-20 to C-24 | Outsourcing controls | Contract management with connected parties, Azure certifications (SOC 2 / ISO 27001), Microsoft Service Trust Portal | ◎ |
| P-4 | Message encryption | **MACsec (ExpressRoute)** + Application-layer encryption (dual protection) | ◎ |
| P-5 | Message tampering prevention | **MAC (Message Authentication Code) generation and verification**, Ledger Tables, Confidential Ledger | ◎ |
| P-10 | Full message audit log | **10+ year long-term retention** in Immutable Storage (Blob WORM) | ◎ |
| P-13 | Cryptographic key management | Key Vault Managed HSM + **Azure Payment HSM** (PIN translation, card cryptographic processing) | ◎ |
| P-34 | External connection operations management | Dedicated ExpressRoute circuits per connected party (dual-circuit redundancy), Azure Firewall Premium | ◎ |

#### Azure Implementation by Connected Party

| Connected Party | Connection Method | Encryption | Redundancy | Message Format |
|-------|---------|-------|-------|---------------|
| Zengin Net | ExpressRoute Private Peering | MACsec + App-layer encryption | 2 circuits | Zengin → ISO 20022 (migrating) |
| BOJ-NET | ExpressRoute Private Peering | Dedicated encryption device | 2 circuits | ISO 20022 |
| SWIFT | Alliance Connect Virtual (vSRX HA) | SWIFT CSP compliant | Gold/Silver Active-Active | MT → MX (migrating) |
| CAFIS | ExpressRoute Private Peering | MACsec + TLS 1.3 | 2 circuits | ISO 8583 |
| Densai Net | ExpressRoute Private Peering | MACsec + TLS 1.3 | 2 circuits | Zengin format |
| Securities Exchange | ExpressRoute Private Peering | MACsec | 2 circuits | FIX / arrowhead |

---

## Channel Systems

### Internet Banking

> 📎 Landing Zone: [Internet Banking](../landing-zone/internet-banking.md)

**Scope**: Corporate/retail web banking (balance inquiry, transfers, tax and utility payments, etc.)

#### Channel-Specific Standards (P-112 to P-117)

| Standard | Requirement | Azure Implementation | Application Level |
|------|------|-----------|----------|
| P-112 | Prevention of unauthorized use | Entra ID (**MFA / Risk-based Authentication**), Entra ID Protection (Anomalous Sign-in Detection) | ◎ |
| P-113 | Means for confirming usage status | Application Insights for recording login and transaction history, Customer-facing history screen | ◎ |
| P-115 | Clarification of customer response methods | Azure Bot Service (FAQ Chatbot), Azure Communication Services (Call Center Integration) | ◎ |
| P-117 | Identity verification for online account opening | Azure AI Document Intelligence + Face API (eKYC) | ◎ |

#### IB-Specific Additional Security Requirements

| Standard | Requirement | Azure Implementation |
|------|------|-----------|
| P-1 | Password protection | Passwordless authentication (**FIDO2 / Passkeys**) recommended |
| P-8 | Identity verification | Entra ID Protection (**Risk-based Authentication**: IP / Device / Behavioral Analysis) |
| P-9 | Unauthorized ID use prevention | Account Lockout + Conditional Access + Anomaly Detection |
| P-14 | Intrusion prevention | Azure Front Door WAF + DDoS Protection Standard + **Bot Protection** multi-layer defense |

---

### Mobile Banking

> 📎 Landing Zone: [Mobile Banking](../landing-zone/mobile-banking.md)

**Scope**: Banking services via smartphone apps (balance inquiry, transfers, QR code payments, biometric authentication, etc.)

#### Channel-Specific Standards (Common with IB + Mobile-specific)

| Standard | Requirement | Azure Implementation | Application Level |
|------|------|-----------|----------|
| P-112 | Prevention of unauthorized use | **Biometric authentication + Passkeys** + Risk-based authentication + Fraudulent login detection | ◎ |
| P-113 | Usage status confirmation | In-app login and transaction history display | ◎ |
| P-115 | Customer response | In-app FAQ + Chatbot | ◎ |
| P-117 | Online identity verification | Document Intelligence + Face API (**eKYC**) | ◎ |

#### Mobile-Specific Security Requirements

| Standard | Requirement | Azure Implementation |
|------|------|-----------|
| P-1 | Password protection | Passkeys / FIDO2, On-device keys stored in **Secure Enclave / TEE** |
| P-4 | Communication security | TLS 1.3 + **Certificate Pinning (SPKI method)** for MITM attack prevention |
| P-6 | App integrity | **Root/JB detection + App tamper detection + App Attestation** |
| P-8 | Identity verification | Device biometrics (**Face ID / Touch ID / Fingerprint Authentication**) |
| P-9 | Unauthorized ID use prevention | **Device Binding** + Conditional Access + Account Lockout |
| P-14 | Intrusion prevention | Azure Front Door WAF + DDoS Protection + **Bot Protection + Rate Limiting** |

---

### ATM Systems

> 📎 Landing Zone: [ATM Systems](../landing-zone/atm.md)

**Scope**: ATM terminal management, transaction authorization, cryptographic key management, abnormal transaction detection, convenience store ATM / partner ATM integration

#### ATM-Specific Standards (P-107 to P-121, F-113 to F-138)

| Standard | Requirement | Azure Implementation | Application Level |
|------|------|-----------|----------|
| P-107 | Card management methods | Key Vault (Card encryption key management) + **Payment HSM** (Master key storage) | ◎ |
| P-108 | Card transaction crime awareness | ATM screen display (Operational) + IoT Hub D2C message terminal status monitoring | ◎ |
| P-109 | IC card adoption promotion | EMV kernel processing + **Payment HSM (ARQC/ARPC verification)** | ◎ |
| P-110 | Card transaction monitoring | **Stream Analytics** (Real-time detection) + Sentinel (SIEM correlation analysis) | ◎ |
| P-119 | ATM corner operations management | Payment HSM (PIN verification / PIN translation) + AKS Transaction Authorization Service | ◎ |
| P-120 | Prevention of unauthorized withdrawals | Stream Analytics **MATCH_RECOGNIZE** (Sequential anomaly pattern detection) + Automatic Blocking | ◎ |
| P-121 | ATM corner crime prevention system | IoT Hub (Surveillance camera integration / Anomaly detection event forwarding) | ◎ |
| F-113 to F-138 | ATM facility standards | ATM vendor compliant (Azure handles terminal management and monitoring) | ◎ |

---

### API Banking (Open API)

> 📎 Landing Zone: [API Banking (Open API)](../landing-zone/api-banking.md)

**Scope**: Reference APIs (balance inquiry, etc.), update APIs (transfer instructions, etc.), TPP (Third-Party Provider) integration

#### API Banking-Specific FISC Response

| Standard | Requirement | Azure Implementation (API-specific) | Application Level |
|------|------|---------------------|----------|
| P-1 to P-9 | Authentication and authorization | **FAPI 2.0 Security Profile** compliant (JBA API Specification compliant), Entra External ID | ◎ |
| P-14 to P-16 | Intrusion prevention and monitoring | APIM Policy (**Rate Limiting / IP Filtering / JWT Validation**), Azure Front Door WAF | ◎ |
| P-25 to P-28 | Access permission management | TPP-specific **scope-based permission control** (OAuth 2.0 scope), API product-level management | ◎ |
| P-112 | Prevention of unauthorized use | TPP client certificate (**MTLS) + FAPI-based authorization code flow** | ◎ |

#### API Banking-Specific Additional Requirements

| Requirement | Azure Implementation |
|------|-----------|
| FAPI 2.0 compliance | Entra External ID + APIM Custom Policies |
| TPP management | APIM Developer Portal (TPP registration, API key management, usage monitoring) |
| API versioning | APIM Revision Management + API Gateway Pattern |
| Tier 1 compliance for update APIs | Apply backup and DR configurations equivalent to core banking |

---

## Information and Management Systems

### Information Systems / DWH/BI

> 📎 Landing Zone: [Information Systems / DWH/BI](../landing-zone/dwh-bi.md)

**Scope**: Data warehouse, BI reporting, data lake, marketing analytics

#### DWH/BI-Specific FISC Response

| Standard | Requirement | Azure Implementation (DWH-specific) | Application Level |
|------|------|---------------------|----------|
| C-7 | Data management | **Microsoft Purview** (Data Catalog + Data Lineage + Sensitivity Labels) | ◎ |
| P-3 | Stored data protection | Fabric / Synapse **encryption + masking + anonymization** | ◎ |
| P-10 | Access history management | **Complete audit logging of all data access** (Purview + Fabric Audit Log) | ◎ |
| P-25 | Access permission management | **Row-Level Security (RLS) / Column-Level Security (CLS)**, Fabric Workspace Roles | ◎ |
| P-150 to P-153 | AI safety management | Applied when using models in Fabric ML / Synapse ML (Fairness, Explainability) | △ When using AI |

#### DWH/BI-Specific Additional Requirements

| Requirement | Azure Implementation |
|------|-----------|
| Personal information anonymization and pseudonymization | Microsoft Purview + Custom Transformation Pipeline |
| Data lineage management | Microsoft Purview Data Map (Source → Transformation → Report tracking) |
| Regulatory reporting data retention | Azure Blob Storage GRS + WORM (Statutory retention period) |
| Data quality management | Fabric Data Quality Rules / Great Expectations |

---

### Risk Management

> 📎 Landing Zone: [Risk Management](../landing-zone/risk-management.md)

**Scope**: Credit risk, market risk, operational risk, ALM, regulatory reporting (Basel III, etc.)

#### Risk Management-Specific FISC Response

| Standard | Requirement | Azure Implementation (Risk Management-specific) | Application Level |
|------|------|---------------------------|----------|
| P-39 | Data backup | **Computation result preservation** (Azure Blob Storage ZRS + GRS, Intermediate computation data storage) | ◎ |
| P-71 | Recovery procedures | RTO design premised on **regulatory reporting deadline compliance** | ◎ |
| P-73 | Contingency plan | Design enabling computation execution on alternative environments within regulatory reporting deadlines | ◎ |

#### Risk Management-Specific Additional Requirements

| Requirement | Azure Implementation |
|------|-----------|
| Computation result reproducibility | Version management (Snapshots of model + data + parameters) |
| Large-scale parallel computation | Azure Batch (HBv4 VM), AKS Job for VaR / Monte Carlo calculations |
| Model risk management | Azure ML Model Registry + Responsible AI Dashboard |
| Computation logic audit trail | Model version management via Git + MLflow Tracking |

---

### AML/KYC

> 📎 Landing Zone: [AML/KYC (Anti-Money Laundering)](../landing-zone/aml-kyc.md)

**Scope**: Transaction monitoring, suspicious transaction reporting, customer due diligence (CDD/EDD), sanctions list screening

#### AML/KYC-Specific FISC Response

| Standard | Requirement | Azure Implementation (AML/KYC-specific) | Application Level |
|------|------|--------------------------|----------|
| C-7 | Data management | Microsoft Purview (Personal information **lifecycle management + retention period management**) | ◎ |
| P-3 | Stored data protection | **Encryption of personal and transaction information** (Always Encrypted + CMK) | ◎ |
| P-10 | Access history management | **Complete audit logging of all inquiries and detection results** (SQL Auditing + Immutable Storage) | ◎ |
| P-25 | Access permission management | **Data access control based on separation of duties** (Separation of review, reporting, and administrator roles) | ◎ |
| P-150 | AI use policy development | Develop **fairness policy** for fraud detection AI models, Responsible AI Dashboard | ◎ |
| P-151 | AI operations management | Azure ML Model Registry, **Model Drift Monitoring**, Regular Retraining | ◎ |
| P-152 | AI safety measures | **Explainable AI** (SHAP/LIME) for presenting detection reasons, **Ensuring human final judgment** | ◎ |
| P-153 | AI education and awareness | Training on interpreting AI detection results, **False positive handling guidelines** | ◎ |

#### AML/KYC-Specific Additional Requirements (Legal and Regulatory)

| Requirement | Legal Basis | Azure Implementation |
|------|---------|-----------|
| Transaction record retention (7 years) | Act on Prevention of Transfer of Criminal Proceeds | Azure Blob Storage GRS + WORM (7-year retention) |
| Identity verification record retention (7 years) | Act on Prevention of Transfer of Criminal Proceeds | Azure SQL MI + Long-term Retention Policy |
| Risk-based approach | FATF Recommendations | Custom Risk Scoring Model (Azure ML) |
| Suspicious transaction reporting | Act on Prevention of Transfer of Criminal Proceeds | Secure Reporting Workflow (Logic Apps) |

---

## Infrastructure and Cross-cutting Systems

### Generative AI / Agent Platform

> 📎 Landing Zone: [Generative AI / Agent Platform](../landing-zone/ai-platform.md)

**Scope**: LLM (Large Language Models), ML model training and inference, AI agents, RAG pipelines

#### Detailed Mapping of AI Safety Management Standards (P-150 to P-153)

| Standard | Requirement | Azure Implementation | Application Level |
|------|------|-----------|----------|
| P-150 | Policy development and structure establishment | Develop AI usage policy, Assign AI safety management officer under CISO/CDO, **Responsible AI Dashboard** for risk visualization | ◎ |
| P-151 | Operations management methods | **Microsoft Foundry** for model version management, evaluation, and deployment management, Model Drift Monitoring, A/B Testing | ◎ |
| P-152 | Safety measures | **Azure AI Content Safety** (Prompt Shields + Groundedness Detection + PII Detection), **Defender for AI** threat protection, DLP integration | ◎ |
| P-153 | Education and awareness | Develop AI usage guidelines, Raise awareness of hallucination risks, Audit trail verification procedures for agent use | ◎ |

#### AI Platform-Specific Additional Security

| Requirement | Azure Implementation |
|------|-----------|
| Prompt injection countermeasures | Azure AI Content Safety Prompt Shields |
| Data leakage prevention | Private Endpoint + VNet Integration, Purview DLP |
| Model fairness and bias detection | Azure ML Responsible AI Dashboard |
| AI agent audit trail | Application Insights + Custom Logs |
| Grounding | Azure AI Search + RAG Pattern, Groundedness Detection |

---

### Development Platform (Engineering Platform)

> 📎 Landing Zone: [Development Platform (Engineering Platform)](../landing-zone/engineering-platform.md)

**Scope**: Source code management, CI/CD pipelines, development environments, container registry, security scanning

#### Development Platform-Specific FISC Response

| Standard | Requirement | Azure Implementation (Development Platform-specific) | Application Level |
|------|------|--------------------------|----------|
| P-25 | Access permission management | **GitHub EMU + Entra ID OIDC Authentication + SCIM Provisioning** (Principle of least privilege) | ◎ |
| P-26 | Privileged ID management | Organization Owner / Repository Admin managed via **Entra PIM** | ◎ |
| P-39 | Backup | **GitHub Enterprise Backup** + **ACR Geo-Replication** | ◎ |
| P-7 | Program tampering prevention | **Signed Commits + Branch Protection + CODEOWNERS** + Container Image Signing | ◎ |
| P-75 | Development and change procedures | GitHub Flow (Branching Strategy) + **GitHub Actions CI/CD** | ◎ |
| P-76 | Test environment setup | **AVD / Windows 365 / GitHub Codespaces** (Isolated development environments) | ◎ |
| P-89 | Incorporating security functions | **GitHub Advanced Security** (CodeQL / Secret Scanning / Dependabot) | ◎ |

#### Development Platform-Specific Additional Requirements

| Requirement | Azure Implementation |
|------|-----------|
| Domestic source code storage | GitHub Enterprise Cloud — **Japan Region** Data Residency |
| Complete separation from production | Separate subscription and separate VNet (Network boundary isolation) |
| Test data masking | Production data anonymization required, Dedicated test data generation |
| Supply chain security | Dependabot + SBOM Generation + Container Image Scanning |
| Firewall Allow List | IP range management via GitHub [Meta API](https://api.github.com/meta) |

---

### Cyber Resilience

> 📎 Landing Zone: [Cyber Resilience](../landing-zone/cyber-resilience.md)

**Scope**: Defense, detection, response, and recovery from cyberattacks (ransomware, etc.), isolated data backup, forensics

#### Cyber Resilience-Specific FISC Response

| Standard | Requirement | Azure Implementation (Cyber Resilience-specific) | Application Level |
|------|------|-------------------------------------|----------|
| C-28 | Supply chain security | GitHub Advanced Security (SBOM / Vulnerability Scanning), Defender for Cloud CSPM | ◎ |
| P-19 | Unauthorized access response/recovery | **Sentinel SOAR** (Automated isolation playbooks: NSG Deny All / Account Disable / PIM Revocation) | ◎ |
| P-25 to P-30 | Cybersecurity measures | **4-subscription isolation** (Workload / Data Bunker / Restore / Forensics) | ◎ |
| P-39 | Backup | **Immutable Vault** (Irreversible lock + Soft delete always enabled + CMK encryption + 180+ day retention) | ◎ |
| P-71 | Recovery procedures | **Automated restore environment reconstruction via IaC (Bicep)**, DB PITR Restoration | ◎ |
| P-73 | Contingency plan | **Biannual cyber recovery drills** (Azure Chaos Studio + Manual exercises) | ◎ |
| P-73-1 | Cyberattack incident response | Sentinel Automation Rules → Logic Apps → **Automated network isolation + Evidence preservation** | ◎ |

#### Cyber Resilience-Specific Additional Requirements

| Requirement | Azure Implementation |
|------|-----------|
| Resource Guard (MUA) | **Placed in a separate tenant**, Contributor role not grantable to Backup Admin, JIT access via Entra PIM |
| Forensic evidence preservation | VM Snapshots + Network Watcher Packet Capture + **Immutable Storage (Legal Hold)** |
| Chain of custody | Cryptographic hash-based evidence tamper detection |
| Defender for Cloud + Backup integration | Automatic backup recovery point protection upon ransomware detection (Logic Apps Trigger) |

---

### Mainframe Integration and Migration

> 📎 Landing Zone: [Mainframe Integration and Migration](../landing-zone/mainframe-integration.md)

**Scope**: Data replication (CDC), messaging integration (IBM MQ / CICS / IMS), file transfer (HULFT / SFTP), application migration (rehost / refactor)

#### Mainframe Integration-Specific FISC Response

| Standard | Requirement | Azure Implementation (Mainframe-specific) | Application Level |
|------|------|-------------------------------|----------|
| C-20 to C-24 | Outsourcing management | **Contract management, auditing, and incident response** for partner products (Precisely / Raincode / HULFT, etc.) | ◎ |
| P-3 | Stored data protection | **Encryption** of CDC replication targets (TDE + CMK), Data protection during EBCDIC→ASCII conversion | ◎ |
| P-4 | Transmitted data protection | **ExpressRoute (MACsec)** for closed-network communication between mainframe and Azure | ◎ |
| P-34 | External connection operations management | ExpressRoute monitoring for mainframe connections, CDC agent operation monitoring | ◎ |
| P-39 | Data backup | Backup of CDC replication targets, MQ message persistence | ◎ |
| P-75 to P-101 | Development process | **Testing and quality management during migration** (Regression testing / Performance testing / Data integrity verification) | ◎ |

#### Mainframe Integration-Specific Additional Requirements

| Requirement | Azure Implementation |
|------|-----------|
| Logic Apps built-in connectors | CICS / IMS / IBM MQ / Host Files connectors (HIS Designer artifacts) |
| CDC replication | Precisely Connect / RDRS (Log-based CDC, minimal production impact) |
| HULFT file transfer | HULFT on Azure VM (Active/Standby + Clustering) |
| AI-assisted migration | GitHub Copilot (Code-to-Doc / Doc-to-Code), Legacy Modernization Agents (OSS) |
| Data integrity verification | Source-target record count and hash comparison (Azure Data Factory Data Quality Rules) |

---

## Common Application Patterns

Common Azure service FISC compliance patterns applied across all workloads.

### Authentication and Authorization (P-1, P-8, P-9, P-25 to P-27)

| Azure Service | FISC Compliance | Configuration |
|---------------|----------|------|
| Microsoft Entra ID | P-1, P-8, P-9 | MFA / Passwordless / FIDO2 / Conditional Access |
| Microsoft Entra PIM | P-25, P-36 | Just-In-Time Privileged Access, Approval Workflows |
| Microsoft Entra Access Reviews | P-27 | Quarterly Access Permission Reviews |
| Microsoft Entra ID Protection | P-9, P-16 | Risk-based Authentication, Anomalous Sign-in Detection |

### Encryption and Key Management (P-2, P-3, P-4, P-13)

| Azure Service | FISC Compliance | Configuration |
|---------------|----------|------|
| Azure Key Vault Managed HSM | P-13 | FIPS 140-2 Level 3, Automated Key Rotation |
| Azure Payment HSM | P-4, P-13 | Thales payShield 10K (Payment cryptographic processing) — Used in FX/Settlement, ATM, and External Connectivity systems |
| TDE + CMK | P-3 | Database encryption for Azure SQL MI / SQL Database |
| Azure Storage Encryption | P-3 | AES-256, CMK supported |
| TLS 1.2+ / MACsec | P-4 | Communication encryption (ExpressRoute + Private Link) |

### Network Isolation (P-14, P-15)

| Azure Service | FISC Compliance | Configuration |
|---------------|----------|------|
| Private Endpoint | P-15 | Private connectivity to all PaaS services |
| Azure Firewall Premium | P-14 | IDS/IPS + TLS Inspection |
| Azure Front Door WAF | P-14 | OWASP Core Rule Set + Custom Rules |
| Azure DDoS Protection Standard | P-14 | L3/L4 DDoS Protection |
| NSG / ASG | P-15 | Subnet / NIC level filtering |

### Monitoring and Detection (P-10, P-14-1, P-16 to P-18)

| Azure Service | FISC Compliance | Configuration |
|---------------|----------|------|
| Microsoft Sentinel | P-14-1, P-16 to P-18 | SIEM + SOAR, Custom Detection Rules, Playbook Automation |
| Microsoft Defender for Cloud | P-14-1 | CSPM + CWP, Secure Score, Regulatory Compliance Dashboard |
| Azure Monitor / Log Analytics | P-10 | Metrics and log aggregation/analysis, 1+ year retention |
| Application Insights | P-10 | Application-level Distributed Tracing |

### Backup and DR (P-39 to P-45, P-71, P-73)

| Azure Service | FISC Compliance | Configuration |
|---------------|----------|------|
| Azure Backup | P-39 | Zone Redundant + Geo Redundant, Immutable Vault (Tier 1 systems) |
| Azure Site Recovery | P-71 | Cross-region Replication |
| Availability Zones | P-71 | High availability with 3-zone configuration |
| SQL MI Failover Group | P-71 | Cross-region Automatic Failover |
| Azure Chaos Studio | P-73 | Fault Injection Testing, DR Drill Automation |

### Compliance and Audit (C-13, A-1, A-1-1)

| Azure Service | FISC Compliance | Configuration |
|---------------|----------|------|
| Defender for Cloud Regulatory Compliance | C-13, A-1 | FISC Benchmark (Custom Initiative) |
| Azure Policy | C-13 | Automated Guardrail Enforcement, Non-compliant Resource Detection |
| Microsoft Service Trust Portal | C-20 to C-23 | Verification of Azure third-party certifications (SOC 2 / ISO 27001, etc.) |
| Microsoft Purview | C-7 | Data Catalog, Classification, and Governance |

---

## Related Resources

- [FISC Standards → Azure Services Mapping (Full Version)](fisc-to-azure-services.md) — Azure service mapping for all 324 FISC standards
- [Azure Landing Zone Reference Architecture for FSI](../landing-zone/reference-architecture.md) — Overall Architecture
- [FISC Security Standards Guidebook, 13th Edition](https://www.fisc.or.jp/) — FISC Original (Paid)
- [Microsoft Azure Compliance Certifications](https://learn.microsoft.com/ja-jp/azure/compliance/) — Azure Third-party Certification List
- [Azure Well-Architected Framework](https://learn.microsoft.com/ja-jp/azure/well-architected/) — WAF 5 Pillars
