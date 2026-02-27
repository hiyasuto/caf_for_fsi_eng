# AML/KYC System Landing Zone

> Azure design guidance for systems responsible for Anti-Money Laundering and Identity Verification

## Prerequisites

- This reference architecture targets Anti-Money Laundering (AML) and Identity Verification (KYC/eKYC) systems based on the Act on Prevention of Transfer of Criminal Proceeds and FATF recommendations.
- It is designed to integrate transaction monitoring (real-time + batch), Suspicious Transaction Reports (STR), sanctions list screening, and eKYC capabilities.
- AI/ML-based fraud detection and network analysis form the core, including **graph analysis** for fund flow visualization.
- Because it processes large volumes of personal information, FISC standards classify it as a "system with sensitivity," requiring a high security level.
- For scenarios involving AML information sharing across multiple FSIs, the use of **Azure Confidential Computing** is considered.

> **Reference**: [Azure Confidential Computing — Anti-money laundering use case](https://learn.microsoft.com/azure/confidential-computing/use-cases-scenarios#anti-money-laundering) — AML analysis through confidential data sharing across multiple banks

## System Overview

| Item | Details |
|------|------|
| System Name | AML/KYC System (Anti-Money Laundering / Identity Verification) |
| Main Functions | Transaction monitoring, suspicious transaction detection/reporting (STR), eKYC, sanctions list screening, graph analysis |
| FISC Externality | **Has sensitivity** (processes large volumes of personal and transaction information) |
| Importance | **Tier 2 (High)** (Regulatory requirements — halting transaction monitoring poses regulatory violation risk) |
| Processing Characteristics | Real-time detection + batch analysis + AI/ML + graph analysis |
| Availability Requirements | 99.95% or higher |

## Use Cases

- **Real-time Transaction Monitoring**: Stream-processes transaction data from core banking and payment/settlement systems to detect suspicious transaction patterns in real time.
- **Batch Analysis**: Performs comprehensive pattern analysis and risk scoring of historical transactions in daily batches.
- **Suspicious Transaction Reports (STR)**: Investigates detected suspicious transactions and manages reporting to the Financial Services Agency JAFIC.
- **eKYC (Online Identity Verification)**: Automates identity verification through OCR reading of identification documents (driver's license, My Number card, passport, etc.) and facial matching.
- **Sanctions List Screening**: Performs real-time screening of customers and counterparties against OFAC, EU, UN, and Japanese sanctions lists.
- **Graph Analysis**: Analyzes fund flows and stakeholder networks using graph structures to detect organized fraudulent remittance patterns.
- **Inter-bank Information Sharing (Future)**: Secure sharing of AML analysis data across multiple banks leveraging Confidential Computing.

## FISC Standards Positioning

The AML/KYC system processes large volumes of personal information and carries reporting obligations to regulatory authorities, requiring a high level of safety measures as a "system with sensitivity" under FISC standards.

**Applicable Key Standards**:
- C-1 to C-3: Safety measure policies and plans (base standards + additional standards applied)
- C-7: **Data Management** — Personal information lifecycle management and retention period management
- P-1 to P-19: Technical safety measures (all items applied)
- P-3: **Protection of Stored Data** — Encryption of personal and transaction information
- P-10: **Access History Management** — Audit logs for all queries and detection results
- P-14: **Unauthorized Access Prevention** — Protection of eKYC API endpoints and external integrations (WAF / DDoS Protection)
- P-25: **Access Authorization Management** — Data access control based on segregation of duties
- P-39 to P-45: Backup (statutory retention period: 7 years)

**AML/KYC-Specific Additional Requirements**:
- P-150 to P-153: **AI Safety Management** — Fairness, explainability, and human oversight of fraud detection AI models
- Act on Prevention of Transfer of Criminal Proceeds: **Transaction Record Retention** — 7-year retention obligation for transaction records and identity verification records
- FATF Recommendations: **Risk-Based Approach** — Adjusting monitoring intensity based on customer risk assessment

## Architecture Characteristics

### Real-time Transaction Monitoring

Stream-processes transaction data from core banking and payment/settlement systems in real time to immediately detect suspicious transaction patterns.

```
Core Banking / Payment Settlement Systems
        │ Event Hubs (CDC / Real-time Integration)
        ▼
┌─────────────────────────────────┐
│ Azure Stream Analytics          │
│ -Rule-based Detection           │
│   - Large Cash Transactions(CTR)│
│   - Structured Transactions     │
│     (Structuring)               │
│   - Remittance to Sanctioned    │
│     Countries                   │
│ -Time Series Pattern Analysis   │
│   - Consecutive Transactions    │
│     in Short Period             │
│   - Abnormal Transaction        │
│     Frequency/Amount            │
└──────────┬──────────────────────┘
           │
     ┌─────┼─────────────┐
     ▼     ▼             ▼
 ┌──────┐ ┌──────────┐ ┌───────────────┐
 │Immed.│ │Sentinel  │ │ Cosmos DB     │
 │Alert │ │Correlat. │ │(Detection     │
 │      │ │Analysis  │ │ Results Store)│
 └──────┘ └──────────┘ └───────────────┘
```

| Detection Category | Detection Rule Example | Detection Method |
|------------|------------|---------|
| Large Cash Transactions (CTR) | Cash transactions of 2 million yen or more | Rule-based (immediate) |
| Structured Transactions | Consecutive transactions split below the threshold | Time series pattern analysis |
| Remittance Destination Risk | Remittances to sanctioned or high-risk countries | List screening |
| Abnormal Transaction Patterns | Deviation from historical transaction patterns | ML anomaly detection model |
| Network Fraud | Circular remittance / roundabout remittance patterns | Graph analysis |

### Advanced Fraud Detection with AI/ML

Detects complex fraud patterns that cannot be captured by rule-based detection using AI/ML models.

| Model | Algorithm | Input Data | Output |
|-------|-----------|-----------|------|
| Abnormal Transaction Detection | Isolation Forest / AutoEncoder | Transaction amount, frequency, time of day, remittance destination | Anomaly score (0-1) |
| Customer Risk Scoring | LightGBM / XGBoost | Customer attributes, transaction history, related party information | Risk score (Low/Med/High) |
| Network Analysis | Graph Neural Network (GNN) | Remittance network (graph structure) | Candidate fraud networks |
| Text Analysis | Azure OpenAI (GPT-4o) | Remittance memos, transaction notes | Suspicious keywords, contextual analysis |
| Image Forgery Detection | Custom Vision / Document Intelligence | eKYC submitted document images | Forgery suspicion score |

#### FISC P-150 to P-153 AI Safety Management Compliance

| FISC Standard | Requirement | Implementation in AML/KYC |
|---------|------|----------------|
| P-150 | Establishment of AI usage policy | Formulation and approval of AI usage policy for AML/KYC |
| P-151 | Ensuring AI fairness | Fairness metrics via Responsible AI dashboard (bias checks by gender, nationality, age, etc.) |
| P-152 | AI explainability | Detection reason explanation generation using SHAP / LIME, explanation reports for investigators |
| P-153 | Human oversight | AI detection results must be reviewed by investigators (Human-in-the-Loop); automatic reporting is prohibited |

### Graph Analysis (Fund Flow / Stakeholder Network)

**Graph analysis** is used to detect organized money laundering patterns (circular remittances, roundabout remittances, straw man transactions, etc.).

| Component | Azure Service | Purpose |
|-------------|--------------|------|
| Graph DB (Transactions) | Cosmos DB for Apache Gremlin | Real-time graph construction and querying of remittance networks |
| Graph Analysis (Batch) | Fabric Graph / Azure Databricks (GraphX) | Large-scale network analysis (community detection, centrality analysis) |
| Graph Visualization | Linkurious / Cambridge Intelligence | Interactive network visualization for investigators |

```
Customer A ──Remit──▶ Customer B ──Remit──▶ Customer C
  ▲                                │
  └────────Remit (Roundabout)──────┘
     ↑ Circular remittance pattern detected by graph analysis
```

> **Reference**: [Azure Cosmos DB for Apache Gremlin](https://learn.microsoft.com/azure/cosmos-db/gremlin/overview) — Storage, querying, and traversal of property graph data

### eKYC (Online Identity Verification)

An eKYC platform leveraging Azure AI services is built to conduct identity verification online based on the Act on Prevention of Transfer of Criminal Proceeds.

| Verification Method | Azure Service | Processing Details |
|---------|--------------|---------|
| ID Document OCR | Azure AI Document Intelligence (prebuilt-idDocument) | Reading driver's licenses, My Number cards, and passports |
| Facial Matching | Azure AI Face API | Matching selfie images with ID document photos |
| Liveness Detection | Azure AI Face API (Liveness Detection) | Anti-spoofing (detection of photos, videos, and masks) |
| Forgery Detection | Custom Vision + Document Intelligence | Detection of ID document forgery and tampering |
| Data Verification | Custom API | External DB matching of address, name, and date of birth |

```
┌──────────┐   ┌──────────────────┐   ┌──────────────────┐   ┌──────────┐
│ Customer  │──▶│ Document Intel.  │──▶│ Face API         │──▶│ Decision │
│ (Smart-  │   │ -ID Doc OCR     │   │ -Facial Matching│   │ -Auto    │
│  phone/  │   │ -Forgery Detect.│   │ -Liveness Detect│   │  Approve │
│  Browser)│   │                  │   │                  │   │ -Manual  │
│          │   │                  │   │                  │   │  Review  │
└──────────┘   └──────────────────┘   └──────────────────┘   └──────────┘
```

> **Reference**: [Document Intelligence ID document model](https://learn.microsoft.com/azure/ai-services/document-intelligence/prebuilt/id-document) — OCR reading model for ID documents

### Sanctions List Screening

Screens customers and counterparties against OFAC (US), EU, UN, and Japanese sanctions lists.

| Item | Design |
|------|------|
| Screening Engine | Azure AI Search (fuzzy matching + scoring) |
| Screening Timing | ① At account opening ② At remittance (real-time) ③ On list update (full customer batch) |
| List Management | Sanctions lists stored in Azure SQL DB with periodic update pipeline |
| Fuzzy Matching | Scoring that handles name variations and alphabet/katakana conversions |
| Hit Response | Hit → Investigation queue → Investigator review → Transaction hold or release |

### Inter-bank Information Sharing via Confidential Computing (Future Vision)

Sharing AML analysis data across multiple FSIs has traditionally been difficult from a personal information protection perspective. **Azure Confidential Computing** enables integrated analysis without exposing each bank's raw data to one another.

| Component | Azure Service | Purpose |
|-------------|--------------|------|
| Confidential VM | DCasv5 / ECasv5 (AMD SEV-SNP) | Processing data while keeping it encrypted |
| Confidential Clean Room | Azure Confidential Clean Rooms (Preview) | Secure data sharing environment across multiple banks |
| Confidential Database | Azure SQL Always Encrypted with Secure Enclaves | Query execution on encrypted data |

> **Reference**: [Cleanroom and Multi-party Data Analytics](https://learn.microsoft.com/azure/confidential-computing/multi-party-data) — Confidential data sharing including Scotiabank AML case study

## Architecture Diagram

### Overall Architecture (Multi-location × Multi-region)

```
┌──────────────────────────┐
│  On-Premises DC           │
│  ┌────────────────────┐  │
│  │ Existing/Core System│  │
│  │ Connectivity        │  │
│  └─────────┬──────────┘  │
└────────────┼─────────────┘
             │ ExpressRoute (Redundant 2 circuits)
┌────────────┼────────────────────────────────────────────────────┐
│ Azure      │                                                    │
│  ┌─────────▼──────────┐                                         │
│  │  Hub VNet           │                                         │
│  │  Azure Firewall     │                                         │
│  │  ExpressRoute GW    │                                         │
│  └──┬──────────────┬──┘                                         │
│     │ Peering      │ Peering                                     │
│     ▼              ▼                                             │
│  ┌───────────────────────────┐    ┌────────────────────────────┐ │
│  │ East Japan Region(Primary)│    │ West Japan Region (DR)     │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Real-time Detection   │ │    │ │ Real-time Detection    │ │ │
│  │ │ Layer                 │ │    │ │ Layer                  │ │ │
│  │ │ Stream Analytics      │ │    │ │ (Warm Standby)         │ │ │
│  │ │ + Event Hubs          │ │    │ │                        │ │ │
│  │ └──────────┬────────────┘ │    │ └────────────────────────┘ │ │
│  │            │               │    │                            │ │
│  │ ┌──────────▼────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ AKS Private Cluster   │ │    │ │ AKS Private Cluster    │ │ │
│  │ │ (Availability Zones   │ │    │ │ (Warm Standby)         │ │ │
│  │ │  x3)                  │ │    │ │                        │ │ │
│  │ │ ┌──────┐ ┌──────┐    │ │    │ │ ┌──────┐ ┌──────┐     │ │ │
│  │ │ │AML   │ │KYC   │    │ │    │ │ │AML   │ │KYC   │     │ │ │
│  │ │ │Engine│ │Engine│    │ │    │ │ │Engine│ │Engine│     │ │ │
│  │ │ └──────┘ └──────┘    │ │    │ │ └──────┘ └──────┘     │ │ │
│  │ │ ┌──────┐ ┌──────┐    │ │    │ │ ┌──────┐ ┌──────┐     │ │ │
│  │ │ │Sanct.│ │Invest│    │ │    │ │ │Sanct.│ │Invest│     │ │ │
│  │ │ │Screen│ │Mgmt  │    │ │    │ │ │Screen│ │Mgmt  │     │ │ │
│  │ │ └──────┘ └──────┘    │ │    │ │ └──────┘ └──────┘     │ │ │
│  │ └──────────┬────────────┘ │    │ └──────────┬─────────────┘ │ │
│  │            │               │    │            │                │ │
│  │ ┌──────────▼────────────┐ │    │ ┌──────────▼─────────────┐ │ │
│  │ │ Azure SQL DB          │ │Async│ │ Azure SQL DB           │ │ │
│  │ │ Business Critical     │ │─────▶│ │ (Active Geo-Rep)       │ │ │
│  │ │ + Always Encrypted    │ │    │ │                        │ │ │
│  │ └──────────────────────┘  │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Cosmos DB Gremlin     │ │Glo-│ │ Cosmos DB Gremlin      │ │ │
│  │ │ (Graph DB /           │ │bal │ │ (Global                │ │ │
│  │ │  Network Analysis)    │ │Ta- │ │  Tables)               │ │ │
│  │ └───────────────────────┘ │ble │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Azure ML / Fabric DS  │ │    │ │ (ML Endpoint replica)  │ │ │
│  │ │ (Fraud Detection ML   │ │    │ │                        │ │ │
│  │ │  Models)              │ │    │ │                        │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ AI Document Intel.   │ │    │ │ AI Document Intel.     │ │ │
│  │ │ + Face API (eKYC)    │ │    │ │ (eKYC replica)         │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ AI Search (Sanctions  │ │    │ │ AI Search (replica)    │ │ │
│  │ │ List)                 │ │    │ │                        │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Key Vault (Premium)  │ │    │ │ Key Vault (Premium)    │ │ │
│  │ │ Always Encrypted CMK │ │    │ │                        │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  └───────────────────────────┘    └────────────────────────────┘ │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │ Common Services                                            │  │
│  │ ┌──────────────┐ ┌──────────────┐ ┌─────────────────────┐ │  │
│  │ │ Log Analytics │ │ Sentinel     │ │ Purview            │ │  │
│  │ │ Workspace    │ │ (Correlation │ │ (Personal Info     │ │  │
│  │ │              │ │  Analysis)   │ │  Governance)       │ │  │
│  │ └──────────────┘ └──────────────┘ └─────────────────────┘ │  │
│  └────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Computing

| Component | Azure Service | Configuration | Selection Rationale |
|-------------|-------------|------|---------|
| AML/KYC Engine | AKS Private Cluster | Availability Zones x3 | Microservices-based detection and screening engine |
| Real-time Detection | Azure Stream Analytics | Event Hubs integration | Real-time pattern analysis of transaction streams |
| Rule Engine / SIEM | Microsoft Sentinel | Custom analytics rules | Correlation analysis and detection of suspicious transaction patterns |
| eKYC | Azure AI Document Intelligence + Face API | Private Endpoint | ID document OCR, facial matching, liveness detection |

### Databases

| Component | Azure Service | Configuration | Selection Rationale |
|-------------|-------------|------|---------|
| AML/KYC Data | Azure SQL DB Business Critical | Active Geo-Rep (East/West), Always Encrypted | ACID guarantees + column-level encryption of personal information |
| Graph DB | Cosmos DB for Apache Gremlin | Global Tables (East/West) | Graph analysis of fund flows and stakeholder networks |
| Sanctions List | Azure AI Search + Azure SQL DB | Fuzzy matching | List screening with name variation handling |
| Detection Results / Investigation Records | Cosmos DB (Session Consistency) | Global Tables | Management of detection results and investigation workflows |

### AI/ML

| Component | Azure Service | Configuration | Selection Rationale |
|-------------|-------------|------|---------|
| Fraud Detection ML | Azure ML / Fabric Data Science | Managed Endpoint, MLflow | Anomaly detection and risk scoring models |
| Graph Analysis (Batch) | Azure Databricks (GraphX) / Fabric Graph | VNet Injection | Large-scale network analysis |
| Text Analysis | Azure OpenAI Service (East Japan) | Private Endpoint | Analysis of suspicious keywords in remittance memos and notes |
| ID Document OCR | Azure AI Document Intelligence | prebuilt-idDocument | Automated reading of ID documents |
| Facial Matching / Liveness Detection | Azure AI Face API | Liveness Detection | Facial matching and anti-spoofing for eKYC |

### Security & Governance

| Component | Azure Service | Configuration | Selection Rationale |
|-------------|-------------|------|---------|
| Personal Information Encryption | Always Encrypted + CMK (Key Vault) | Column-level encryption | Personal information inaccessible from outside the application |
| Identity Verification Image Protection | Blob Storage (CMK + Immutable Storage) | WORM Policy (7 years) | Compliance with Act on Prevention of Transfer of Criminal Proceeds retention obligations |
| Data Governance | Microsoft Purview | Sensitivity labels, DLP, Lineage | Data classification and protection of personal information |
| Privileged Access Management | Entra PIM + Break-Glass | JIT + dual-operator operations | FISC P-25, P-36 compliant |
| Audit Logs | Blob Storage (RA-GRS) + WORM | Immutable Storage (10 years) | Audit trail for all queries and detection results |

## Security Design

| Measure | Implementation | FISC Standard |
|------|------|---------|
| Personal Information Encryption | Always Encrypted + CMK (column-level encryption of name, address, My Number, etc.) | P-3 |
| Identity Verification Image Protection | Blob Storage (CMK + Immutable Storage) — facial photos and ID document images | P-3 |
| Data Access Control | RBAC + Row-Level Security (investigators can only view assigned cases) | P-25 |
| Segregation of Duties | Separation of permissions for detection staff / investigation staff / reporting approvers | P-25, P-36 |
| Audit Logs | Immutable log storage for all queries, detection results, and investigation operations | P-10 |
| AI Fairness | Responsible AI dashboard (bias checks for detection models) | P-150 to P-153 |
| Data Retention | Automatic management of statutory retention period (7 years) + WORM policy | C-7, Act on Prevention of Transfer of Criminal Proceeds |
| DLP | Purview DLP policies (detection of My Number and account numbers) | P-3 |

## Availability & DR Design

### Target Values

| Metric | Real-time Detection | Batch Analysis / eKYC |
|------|---------------|----------------|
| **Availability** | 99.95% | 99.9% |
| **RTO** | < 1 hour | < 4 hours |
| **RPO** | < 15 minutes | < 1 hour |

### Response by Failure Level

| Failure Level | Event | Response | RTO |
|-----------|------|------|-----|
| Level 1 | Single component failure | AKS Pod auto-restart, SQL DB intra-AZ FO | < 30 seconds |
| Level 2 | Availability Zone failure | AKS traffic migration to another AZ, SQL DB sync replica FO | < 2 minutes |
| Level 3 | Region failure | Automated Runbook switchover to West Japan | < 1 hour |

### Region Switchover Automation Flow

```
┌──────────────────────────────────────────┐
│  Step 1: Failure Detection                │
│    Synthetic monitoring (3 locations)     │
│    detects East Japan region failure      │
│    → Azure Monitor alert fires           │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 2: Automated Decision               │
│    Azure Automation Runbook (runs in      │
│    West Japan) → Confirms failure from    │
│    multiple monitoring sources (consensus)│
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 3: Data Layer Failover              │
│    SQL DB Active Geo-Rep → Promote West   │
│    Japan                                  │
│    Cosmos DB → Write region switchover    │
│    Event Hubs → Geo-DR failover           │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 4: ML Endpoint Switchover           │
│    Activate West Japan ML Managed         │
│    Endpoint                               │
│    Start Stream Analytics job in West     │
│    Japan                                  │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 5: Health Check & Notification      │
│    Synthetic monitoring and health check  │
│    of West Japan environment              │
│    → Confirm transaction monitoring       │
│      resumption                           │
│    → Switchover completion notification   │
│      (internal & regulatory authorities)  │
└──────────────────────────────────────────┘
```

> **Design Point**: Halting transaction monitoring poses a risk of violating the Act on Prevention of Transfer of Criminal Proceeds, so confirming the resumption of transaction monitoring after failover is of the highest priority. Transactions not processed during the outage are retroactively analyzed in batch after recovery.

### Backup & Ransomware Protection

| Item | Design |
|------|------|
| Backup | Azure Backup (GRS) + SQL DB PITR (up to 35 days) |
| Immutable Vault | Azure Backup Immutable Vault (compliance mode) |
| Identity Verification Records | Blob Storage (RA-GRS) + Immutable (WORM) Policy (7-year retention) |
| Audit Logs | Blob Storage (RA-GRS) + Immutable (WORM) Policy (10-year retention) |
| Restore Testing | Monthly restore tests to a separate environment |

### DR Drills

| Item | Details |
|------|------|
| Fault Injection Testing | Monthly execution using Azure Chaos Studio + Azure Load Testing |
| Failover Drill | Planned failover of SQL DB Active Geo-Replication conducted quarterly |
| Transaction Monitoring Recovery Drill | Verification of the end-to-end flow: monitoring halt → recovery → retroactive analysis |
| Drill Environment | Conducted in a production-equivalent E2E verification environment (to avoid production risk); personal information is anonymized |

> **Reference**: [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: AML/KYC System East Japan (10.18.0.0/16)
│               ├── snet-app        (10.18.0.0/24)  — AKS AML/KYC Engine
│               ├── snet-stream     (10.18.1.0/24)  — Stream Analytics / Event Hubs PE
│               ├── snet-db         (10.18.2.0/24)  — SQL DB Private Endpoint
│               ├── snet-cosmos     (10.18.3.0/24)  — Cosmos DB Gremlin PE
│               ├── snet-ml         (10.18.4.0/24)  — Azure ML Managed Endpoint PE
│               ├── snet-ai         (10.18.5.0/24)  — Document Intelligence / Face API PE
│               ├── snet-search     (10.18.6.0/24)  — AI Search PE (Sanctions List)
│               ├── snet-openai     (10.18.7.0/24)  — Azure OpenAI PE
│               ├── snet-pe         (10.18.8.0/24)  — Other Private Endpoints
│               └── snet-source-pe  (10.18.9.0/24)  — Core System Data Source PE
│
└── Peering ──▶ Spoke VNet: AML/KYC System West Japan (10.19.0.0/16)
                ├── (Same subnet configuration)
                └── ...

NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Only via Hub Firewall (no direct internet access)
- snet-ai: Allow only Private Endpoint communication to AI services
- snet-source-pe: Allow only communication to core system SQL MI (least privilege)
```

## Monitoring & Observability

### Synthetic Monitoring

| Item | Details |
|------|------|
| Monitoring Method | Application Insights Availability Tests (Standard Test) |
| Monitoring Locations | 3 or more locations: East Japan, West Japan, Southeast Asia (third region) |
| Test Content | Health checks for transaction monitoring API and sanctions list screening API |
| Test Frequency | 1-minute intervals |
| Alert Condition | Alert fires when consecutive failures occur at 2 or more locations |

### Alerts

| Monitoring Item | Tool | Alert Condition |
|---------|-------|------------|
| Transaction Monitoring Delay | Stream Analytics Metrics | Input-to-output delay > 30 seconds |
| Detection Rate Anomaly | Custom Metrics | Sudden increase or decrease in detection rate (sign of model anomaly) |
| ML Model Drift | Azure ML Monitor | Inference accuracy falls below threshold |
| Sanctions List Screening Delay | Application Insights | P99 > 500ms |
| eKYC Processing Failure Rate | Application Insights | Error rate > 5% |
| DB CPU Utilization | Azure Monitor | > 80% |
| Audit Log Write Failure | Azure Monitor | Write failure to immutable storage |
| Synthetic Monitoring Failure | Application Insights Availability Tests | Failure at 2 or more locations |
| Personal Information Access Anomaly | Microsoft Sentinel | Detection of bulk queries and access during abnormal hours |

## Deployment & IaC

| Item | Details |
|------|------|
| IaC | Infrastructure definition using Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Environment Strategy | Development → Staging → Production (promotion model) |
| Test Integration | Azure Load Testing + Chaos Studio integrated into CI/CD pipelines |
| Container Images | Azure Container Registry (Premium, Geo-Replication) |
| GitOps | Declarative deployment with AKS + Flux v2 |
| ML Model Deployment | MLflow + Azure ML Managed Endpoint (blue-green deployment) |
| Detection Rule Management | Git-versioned rule definitions + automated deployment via CI/CD |

## Related Resources

- [Azure Confidential Computing — Anti-money laundering](https://learn.microsoft.com/azure/confidential-computing/use-cases-scenarios#anti-money-laundering)
- [Cleanroom and Multi-party Data Analytics](https://learn.microsoft.com/azure/confidential-computing/multi-party-data)
- [Azure Cosmos DB for Apache Gremlin](https://learn.microsoft.com/azure/cosmos-db/gremlin/overview)
- [Document Intelligence ID document model](https://learn.microsoft.com/azure/ai-services/document-intelligence/prebuilt/id-document)
- [Azure AI Face — Liveness Detection](https://learn.microsoft.com/azure/ai-services/computer-vision/tutorials/liveness)
- [Azure AI Search overview](https://learn.microsoft.com/azure/search/search-what-is-azure-search)
- [Azure Stream Analytics overview](https://learn.microsoft.com/azure/stream-analytics/stream-analytics-introduction)
- [Azure Machine Learning — Responsible AI](https://learn.microsoft.com/azure/machine-learning/concept-responsible-ai)
- [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)
- [Application Insights availability tests](https://learn.microsoft.com/azure/azure-monitor/app/availability)
- [FISC compliance on Microsoft Cloud](https://learn.microsoft.com/compliance/regulatory/offering-fisc-japan)
