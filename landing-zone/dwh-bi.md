# Information Systems / DWH/BI System Landing Zone

> Azure design guidance for Data Warehouse, Business Intelligence, Data Analytics, and AI/ML platforms

## Prerequisites

- This reference architecture targets data analytics platforms that support banking management information analysis, risk analysis, revenue management, regulatory reporting, marketing analytics, and more.
- A lakehouse architecture centered on **Microsoft Fabric** is adopted, managing structured data, semi-structured data, and unstructured data in an integrated manner.
- The design includes integration with Fabric Data Science workloads and Azure OpenAI Service, assuming AI/ML utilization of data.
- Data ingestion from core banking systems such as accounting, foreign exchange settlement, and market systems assumes closed-network connectivity via Private Link.
- Data governance is centrally managed by **Microsoft Purview**, achieving data classification, access control, and auditing in compliance with FISC standards.

> **Reference**: [Analytics end-to-end with Microsoft Fabric](https://learn.microsoft.com/azure/architecture/example-scenario/dataplate2e/data-platform-end-to-end) — End-to-end data analytics architecture leveraging Microsoft Fabric

## System Overview

| Item | Details |
|------|------|
| System Name | Information Systems / DWH/BI System (Integrated Data Analytics Platform) |
| Key Functions | Management information analysis, risk analysis, revenue management, regulatory reporting, marketing analytics, AI/ML |
| FISC Externality | Typically no externality (internal use). However, regulatory reporting data has submission obligations to supervisory authorities |
| Criticality | **Tier 3 (Medium)** |
| Processing Characteristics | Batch ETL/ELT, stream processing, OLAP, dashboards, ad-hoc queries, ML inference |
| Availability Requirements | 99.9% or higher (critical before regulatory reporting deadlines) |

## Use Cases

- **Management Dashboard**: Integrates data from accounting, market, and lending systems to provide real-time dashboards for executive management.
- **Regulatory Reporting**: Performs data aggregation and report generation for various regulatory reports (Basel III capital adequacy ratio, liquidity ratios, etc.) for the Financial Services Agency and Bank of Japan.
- **Risk Analysis**: Measures and monitors credit risk, market risk, and operational risk.
- **Marketing Analytics**: Achieves customer behavior analysis, segmentation, and recommendations using AI/ML.
- **Fraud Detection (AI)**: Detects signs of fraudulent transactions and Money Laundering through real-time analysis of transaction data.
- **Unstructured Data Analysis**: Analyzes documents such as contracts and application forms, call center voice recordings, social media data, and more.

## Positioning Under FISC Standards

While information systems have low direct externality, they aggregate data from multiple core systems, making **data governance** and **personal information protection** particularly important.

**Key applicable standards**:
- C-1 to C-3: Safety measures policy and planning
- C-7: **Data management** — Data classification, management, and lifecycle management
- P-1 to P-19: Technical safety measures (with emphasis on data protection and access control)
- P-3: **Protection of stored data** — Encryption, masking, anonymization
- P-10: **Access history management** — Audit logs of all data access
- P-14: **Unauthorized intrusion prevention** — Protection of BI dashboards and data integration APIs
- P-25: **Access privilege management** — Row-level / column-level security
- P-34: **External connection management** — Protection of data ingestion paths from core systems
- P-39 to P-45: Backup (regulatory reporting data retained for statutory retention periods)

**Additional requirements specific to information systems**:
- P-150 to P-153: **AI safety management** — Fairness, explainability, and data quality of AI/ML models (when utilizing AI)
- Personal Information Protection Act: **Anonymously processed information / Pseudonymously processed information** — Appropriate processing of personal information during marketing analytics

## Architecture Characteristics

### Lakehouse Architecture with Microsoft Fabric

**Microsoft Fabric** is adopted as the core of the data analytics platform. A lakehouse architecture is built using Fabric's OneLake as unified storage, managing structured, semi-structured, and unstructured data in a centralized manner.

| Fabric Workload | Purpose | FSI Use Case |
|-------------------|------|----------------|
| **Data Factory** | Data ingestion / ETL/ELT pipelines | Daily/real-time data ingestion from core systems |
| **Data Engineering** | Spark-based data transformation and processing | Medallion architecture Bronze → Silver → Gold transformation |
| **Data Warehouse** | T-SQL-based structured analytics | Aggregation and reporting queries for regulatory reporting |
| **Data Science** | ML model development and inference | Fraud detection models, customer segmentation |
| **Real-Time Intelligence** | Stream processing / real-time analytics | Real-time monitoring of transaction data |
| **Power BI** | Visualization / dashboards / reports | Management dashboards, regulatory reporting |

> **Reference**: [Microsoft Fabric overview](https://learn.microsoft.com/fabric/fundamentals/microsoft-fabric-overview) — Fabric's unified data platform

### Medallion Architecture (Bronze / Silver / Gold)

A **medallion architecture** is adopted to progressively improve data quality and reliability. Each layer is placed in an independent Workspace as a Fabric Lakehouse, separating governance.

```
Data Sources                    Bronze Layer           Silver Layer           Gold Layer
┌──────────────┐            ┌──────────────┐      ┌──────────────┐      ┌──────────────┐
│ Accounting DB │──CDC──────▶│ Raw Data      │─Trans─▶│ Cleansing    │─Aggr─▶│ Business     │
│ FX Settlement │            │ Stored As-Is  │  form  │ Normalization│      │ Metrics      │
│   DB         │──ETL──────▶│ Delta Lake    │      │ Deduplication │      │ KPI          │
│ Market DB    │            │ Format        │      │ Type Unific.  │      │ Dimension    │
│ Lending DB   │            └──────────────┘      │ Pseudonymiz.  │      │ Models       │
├──────────────┤            │              ▶  (Raw/Parquet)         │ Masking       │      └──────┬───────┘
│ Documents    │──Ingest───▶                       └──────────────┘             │
│ Voice Data   │                                    (Delta Tables)              │
│ Log Data     │                                                                ▼
└──────────────┘                                                        ┌──────────────┐
                                                                        │ Power BI     │
                                                                        │ AI/ML        │
                                                                        │ Regulatory   │
                                                                        │ Reporting    │
                                                                        └──────────────┘
```

| Layer | Storage Format | Retention Period | Governance |
|----|---------|---------|-----------|
| **Bronze** | Raw data (Parquet / Delta / JSON / Images / Audio) | 7+ years (statutory retention) | Write: Pipelines, Read: Data Engineers |
| **Silver** | Delta Tables (Cleansed / Pseudonymized) | 3 years | Write: Transformation Pipelines, Read: Data Scientists |
| **Gold** | Delta Tables / Fabric Warehouse (Business Models) | As needed | Write: Business Logic, Read: Business Users / BI |

> **Reference**: [Medallion lakehouse architecture in Microsoft Fabric](https://learn.microsoft.com/fabric/onelake/onelake-medallion-lakehouse-architecture) — Fabric implementation pattern for medallion architecture

### Integrated Management of Structured and Unstructured Data

In FSI data analytics platforms, leveraging unstructured data in addition to traditional structured data (DB tables) is important. OneLake provides integrated management of both.

| Data Type | Examples | Storage | Processing Method |
|-----------|-----|-------|---------|
| **Structured Data** | Transaction data, account data, position data | Lakehouse (Delta Tables) / Warehouse | Spark / T-SQL |
| **Semi-Structured Data** | API responses (JSON), log files, XML messages | Lakehouse (Delta / Parquet) | Spark |
| **Unstructured Data (Documents)** | Contracts, loan application forms, Identity Verification documents | Lakehouse (Files) | Azure AI Document Intelligence |
| **Unstructured Data (Audio)** | Call center call recordings | Lakehouse (Files) | Azure AI Speech / OpenAI Whisper |
| **Unstructured Data (Text)** | Customer inquiry emails, social media data | Lakehouse (Delta) | Azure OpenAI (Text Analytics) |
| **Time-Series Data** | Market data, sensor data | Eventhouse (KQL Database) | KQL / Real-Time Intelligence |

### AI/ML Utilization of Data

The following integrated design is implemented to leverage data accumulated in the data analytics platform through AI/ML.

#### ML Workloads with Fabric Data Science

| Use Case | ML Model | Input Data | Output |
|------------|----------|-----------|------|
| Fraudulent transaction detection | Anomaly detection (Isolation Forest / AutoML) | Transaction data (Silver layer) | Real-time score → Sentinel alert |
| Customer segmentation | Clustering (K-Means) | Customer attributes and behavioral data (Gold layer) | Segment labels → Marketing initiatives |
| Loan screening scoring | Classification model (LightGBM / XGBoost) | Credit information / transaction history (Silver layer) | Screening score → Lending system integration |
| Customer churn prediction | Survival analysis / Classification | Transaction frequency / balance trends (Gold layer) | Retention initiative prioritization |
| Document auto-classification | Azure AI Document Intelligence | Loan application forms / contracts (Bronze layer) | Extracted fields → Silver layer |

#### Integration with Azure OpenAI Service

| Use Case | Model | Purpose |
|------------|-------|------|
| Regulatory report draft generation | GPT-4o | Automatic generation of regulatory report text drafts |
| Internal knowledge search (RAG) | GPT-4o + AI Search | Natural language search of internal regulations and past cases |
| Call center summarization | GPT-4o + Whisper | Automatic summarization and sentiment analysis of call content |
| Code generation assistance | Copilot in Fabric | Code generation assistance for Spark / SQL / DAX |

> **Design Point**: Azure OpenAI Service is deployed in the **Japan East region** to prevent data cross-border transfer. When enabling Fabric's Copilot features, allow Azure OpenAI usage in tenant settings and verify the data processing region configuration.

#### MLOps Pipeline

```
┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐
│ Data     │──▶│ Feature  │──▶│ Model    │──▶│ Model    │──▶│ Model    │
│ Prep     │   │ Enginee- │   │ Training │   │ Evalua-  │   │ Deploy-  │
│ (Silver) │   │ ring     │   │ (Fabric  │   │ tion     │   │ ment     │
│          │   │ (Fabric) │   │  ML)     │   │ (Fairness│   │ (Serving │
│          │   │          │   │          │   │  Verif.) │   │  Endpoint)│
└──────────┘   └──────────┘   └──────────┘   └──────────┘   └──────────┘
                                                   │
                                    ┌──────────────▼──────────────┐
                                    │ FISC P-150 to P-153          │
                                    │ Compliance Verification      │
                                    │ - Fairness                   │
                                    │ - Explainability             │
                                    │ - Data Quality               │
                                    │ - Human Oversight             │
                                    └─────────────────────────────┘
```

### Data Governance (Microsoft Purview Integration)

**Microsoft Purview** is integrated with Fabric as the governance framework for the data analytics platform, providing the following capabilities.

| Function | Purview Component | FSI Use Case |
|------|---------------------|---------------|
| **Data Catalog** | Unified Catalog / Data Map | Data asset discovery and search, metadata management |
| **Data Classification** | Sensitivity Labels | Confidentiality classification of customer and transaction information |
| **Data Lineage** | Automatic lineage tracking | Traceability of transformation processes for regulatory reporting data |
| **DLP** | Data Loss Prevention Policies | Detection and protection of credit card numbers, My Number (national ID), etc. |
| **Access Auditing** | Audit Logs | Audit trail of all data access |
| **Data Quality** | Data quality rules | Quality checks for regulatory reporting data |

> **Reference**: [Use Microsoft Purview to govern Microsoft Fabric](https://learn.microsoft.com/fabric/governance/microsoft-purview-fabric) — Integrated governance of Purview and Fabric

## Architecture Diagram

### Overall Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│                     Azure Tenant                                  │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ Microsoft Fabric (Integrated Data Analytics Platform)          ││
│  │                                                              ││
│  │  ┌────────────────────────────────────────────────────────┐  ││
│  │  │ OneLake (Unified Storage)                               │  ││
│  │  │                                                        │  ││
│  │  │  ┌────────────┐  ┌────────────┐  ┌────────────────┐   │  ││
│  │  │  │ Bronze LH  │  │ Silver LH  │  │ Gold LH /      │   │  ││
│  │  │  │ (Raw Data) │─▶│ (Cleansed) │─▶│ Warehouse      │   │  ││
│  │  │  │ Structured │  │ Pseudonym- │  │ (Business Ready)│   │  ││
│  │  │  │+Unstructured│  │ ized      │  │                │   │  ││
│  │  │  └────────────┘  └────────────┘  └───────┬────────┘   │  ││
│  │  └──────────────────────────────────────────│─────────────┘  ││
│  │                                             │                ││
│  │  ┌───────────────┐  ┌───────────────┐  ┌───▼───────────┐   ││
│  │  │ Data Factory  │  │ Data Science  │  │ Power BI      │   ││
│  │  │ (ETL/ELT      │  │ (ML/AI        │  │ (Dashboards   │   ││
│  │  │  Pipelines)   │  │  Notebooks)   │  │  Reports)     │   ││
│  │  └───────────────┘  └───────────────┘  └───────────────┘   ││
│  │                                                              ││
│  │  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐   ││
│  │  │ Real-Time     │  │ Data          │  │ Copilot       │   ││
│  │  │ Intelligence  │  │ Warehouse     │  │ in Fabric     │   ││
│  │  │ (Eventhouse)  │  │ (T-SQL)       │  │ (AI Assist)   │   ││
│  │  └───────────────┘  └───────────────┘  └───────────────┘   ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                  │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ Azure Services (Outside Fabric)                                ││
│  │                                                              ││
│  │  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐   ││
│  │  │ Azure OpenAI  │  │ AI Document   │  │ AI Speech     │   ││
│  │  │ Service       │  │ Intelligence  │  │ Service       │   ││
│  │  │ (Japan East)  │  │ (Document     │  │ (Speech       │   ││
│  │  │               │  │  Extraction/  │  │  Recognition) │   ││
│  │  │               │  │  Analysis)    │  │               │   ││
│  │  └───────────────┘  └───────────────┘  └───────────────┘   ││
│  │                                                              ││
│  │  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐   ││
│  │  │ Azure AI      │  │ Azure         │  │ Azure         │   ││
│  │  │ Search        │  │ Databricks    │  │ Data Explorer │   ││
│  │  │ (Vector Search│  │ (Advanced ML/ │  │ (Real-Time    │   ││
│  │  │  for RAG)     │  │  Large-Scale  │  │  Time-Series  │   ││
│  │  │               │  │  Processing)  │  │  Analysis)    │   ││
│  │  └───────────────┘  └───────────────┘  └───────────────┘   ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                  │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ Governance & Security                                          ││
│  │ ┌──────────────┐ ┌──────────────┐ ┌─────────────────────┐   ││
│  │ │ Purview      │ │ Sentinel     │ │ Defender for Cloud  │   ││
│  │ │ (Catalog/DLP/│ │ (Fraud       │ │                     │   ││
│  │ │  Lineage)    │ │  Detection)  │ │                     │   ││
│  │ └──────────────┘ └──────────────┘ └─────────────────────┘   ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                  │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ Data Sources (via Private Link)                                ││
│  │ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐     ││
│  │ │Acctg │ │FX    │ │Market│ │Lend- │ │IB    │ │Exter-│     ││
│  │ │SQL MI│ │SQL MI│ │SQL MI│ │SQL MI│ │SQL DB│ │nal   │     ││
│  │ │      │ │      │ │      │ │ing   │ │      │ │Data  │     ││
│  │ └──────┘ └──────┘ └──────┘ └──────┘ └──────┘ └──────┘     ││
│  └──────────────────────────────────────────────────────────────┘│
└──────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Data Ingestion & Processing

| Component | Azure Service | Configuration | Selection Rationale |
|-------------|-------------|------|---------|
| ETL/ELT Pipeline | Fabric Data Factory | Managed VNet, CDC support | Incremental data ingestion from core systems |
| Stream Ingestion | Fabric Eventstream / Event Hubs | Real-time event ingestion | Real-time analysis of transaction data |
| Large-Scale Data Transformation | Fabric Data Engineering (Spark) | Notebooks / Spark Jobs | Transformation processing between medallion layers |
| Advanced ML / Large-Scale Processing | Azure Databricks (Premium) | VNet Injection, Unity Catalog | Large-scale ML workloads (when Fabric alone is insufficient) |

### Storage

| Component | Azure Service | Configuration | Selection Rationale |
|-------------|-------------|------|---------|
| Unified Data Lake | OneLake (Fabric) | Delta Lake format | Integrated management of structured + unstructured data |
| External Data Lake | Azure Data Lake Storage Gen2 | ZRS + Private Endpoint, OneLake Shortcut | Integration with existing ADLS |
| Regulatory Reporting Data Storage | Blob Storage (RA-GRS) | WORM Policy (statutory retention period) | Long-term storage with immutable storage |

### Analytics & AI/ML

| Component | Azure Service | Configuration | Selection Rationale |
|-------------|-------------|------|---------|
| SQL Analytics | Fabric Data Warehouse | T-SQL, Stored Procedures | Aggregation queries for regulatory reporting |
| Real-Time Analytics | Fabric Real-Time Intelligence (Eventhouse) | KQL Database | Transaction monitoring and anomaly detection |
| ML Model Development | Fabric Data Science | Notebooks, MLflow | Fraud detection and scoring models |
| Generative AI | Azure OpenAI Service (Japan East) | GPT-4o, Private Endpoint | RAG, draft generation, summarization |
| Document AI | Azure AI Document Intelligence | Custom Models | Automatic extraction from loan applications and contracts |
| Vector Search | Azure AI Search | Vector Index | Internal knowledge search with RAG pattern |

### Visualization

| Component | Azure Service | Configuration | Selection Rationale |
|-------------|-------------|------|---------|
| Dashboards & Reports | Power BI (Fabric integrated) | Premium capacity, DirectLake mode | Management dashboards, self-service BI |
| Regulatory Reporting | Power BI Paginated Reports | Formatted report output | Formatted reports for Financial Services Agency and Bank of Japan |

### Security & Governance

| Component | Azure Service | Configuration | Selection Rationale |
|-------------|-------------|------|---------|
| Data Catalog & Lineage | Microsoft Purview | Unified Catalog, Fabric integration | Data asset management and transformation tracking |
| Data Classification & DLP | Purview Information Protection | Sensitivity Labels, DLP Policies | Automatic classification and protection of sensitive data |
| Row / Column Level Security | Fabric Warehouse RLS / Power BI RLS | Role-based data access control | Data access control by department and position |
| Data Masking | Dynamic Data Masking | Column-level masking | Restriction of personal information access |
| Encryption Key Management | Key Vault (Premium) | CMK management | Key management for encryption at rest |

## Security Design

Since information systems aggregate data from multiple core systems, **data governance** is the most critical design element.

| Measure | Implementation | FISC Standard |
|------|------|---------|
| Data Classification | Purview Sensitivity Labels (Top Secret / Secret / Confidential / General) | C-7 |
| Row-Level Security | Fabric Warehouse RLS / Power BI RLS | P-25 |
| Column-Level Security | Fabric Warehouse CLS | P-25 |
| Data Masking | Dynamic Data Masking (My Number / account numbers, etc.) | P-3 |
| Anonymization / Pseudonymization | Pseudonymization processing at Silver layer (Data Factory transformation) | P-3, Personal Information Protection Act |
| Data Lineage | Purview automatic lineage tracking | C-7 |
| DLP | Purview DLP Policies (credit card number / My Number detection) | P-3 |
| Access Auditing | Purview Audit + Fabric Audit Logs | P-10 |
| Personal Information Protection | Generation of pseudonymously processed information during Bronze → Silver transformation | Personal Information Protection Act |
| AI Safety Management | Responsible AI Dashboard (fairness and explainability verification) | P-150 to P-153 |

## Availability & DR Design

### Target Values

| Metric | Normal Operations | Before Regulatory Reporting Deadlines |
|------|-------|-------------|
| **Availability** | 99.9% | 99.95% |
| **RTO** | < 4 hours | < 1 hour |
| **RPO** | < 1 hour | < 15 minutes |

### Response by Failure Level

| Failure Level | Event | Response | RTO |
|-----------|------|------|-----|
| Level 1 | Single component failure | Fabric automatic recovery, Spark job retry | < 5 min |
| Level 2 | Availability zone failure | Automatic recovery via Fabric built-in AZ redundancy | < 15 min |
| Level 3 | Region failure | Failover to Japan West via BCDR configuration | < 4 hours |

### Backup & Ransomware Protection

| Item | Design |
|------|------|
| OneLake Data | Fabric built-in redundancy + periodic export to ADLS Gen2 GRS |
| Regulatory Reporting Data | Blob Storage (RA-GRS) + Immutable (WORM) Policy (statutory retention period) |
| Databricks Notebooks | Version control via Git integration (Azure DevOps / GitHub) |
| Power BI Reports | Version control via Fabric Git integration |
| Immutable Vault | Azure Backup Immutable Vault (Compliance mode) |
| Recovery Testing | Quarterly restore testing to a separate environment |

### DR Drills

| Item | Details |
|------|------|
| Pipeline Failure Test | Fault injection and retry verification for Data Factory pipelines (monthly) |
| Data Recovery Drill | Restore verification of OneLake data from ADLS Gen2 backup (quarterly) |
| Regulatory Reporting DR | Region failure scenario verification just before regulatory reporting deadline (annual) |
| Drill Environment | Conducted in a verification environment with anonymized production-equivalent data |

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: Information Systems Japan East (10.16.0.0/16)
│               ├── snet-fabric     (10.16.0.0/24)  — Fabric Managed VNet PE
│               ├── snet-databricks (10.16.1.0/23)  — Databricks VNet Injection (/23)
│               ├── snet-openai     (10.16.3.0/24)  — Azure OpenAI Private Endpoint
│               ├── snet-ai-search  (10.16.4.0/24)  — AI Search Private Endpoint
│               ├── snet-doc-intel  (10.16.5.0/24)  — Document Intelligence PE
│               ├── snet-pe         (10.16.6.0/24)  — Other Private Endpoints (Key Vault, etc.)
│               ├── snet-source-pe  (10.16.7.0/24)  — Core System Data Source PE
│               └── snet-adls       (10.16.8.0/24)  — ADLS Gen2 Private Endpoint
│
└── Peering ──▶ Spoke VNet: Information Systems Japan West (10.17.0.0/16)
                ├── (Same subnet configuration)
                └── ...

NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Only via Hub Firewall (no direct internet access)
- snet-databricks: Allow communication to Databricks control plane
- snet-source-pe: Allow only Private Endpoint communication to core system SQL MI / SQL DB
- Azure OpenAI: Allow access only via Private Endpoint
```

## Monitoring & Observability

### Synthetic Monitoring

| Item | Details |
|------|------|
| Pipeline Monitoring | Dashboard for Fabric Data Factory pipeline execution status |
| Data Quality Monitoring | Data quality metrics for Silver/Gold layers (missing rate, type mismatch rate) |
| Report Usage | Power BI usage metrics (active user count, report view count) |

### Alerts

| Monitoring Item | Tool | Alert Condition |
|---------|-------|------------|
| ETL Pipeline Failure | Fabric Monitor / Azure Monitor | Pipeline failure / timeout |
| Data Quality Anomaly | Custom Metrics | Quality check violations during Bronze → Silver transformation |
| Spark Job Delay | Fabric Monitor | Daily batch SLA breach |
| ML Model Drift | Fabric Data Science | Model accuracy threshold degradation |
| DLP Policy Violation | Purview DLP | Sensitive data detection alert |
| Data Access Anomaly | Microsoft Sentinel | Bulk data export / anomalous access patterns |
| OpenAI Usage | Azure Monitor | Sudden increase in token consumption |
| Regulatory Reporting Deadline | Custom Alert | Data preparation status at T-3 days before reporting deadline |

## Deployment & IaC

| Item | Details |
|------|------|
| IaC | Infrastructure definition with Bicep / Terraform |
| Fabric Deployment | Fabric Git integration + Deployment Pipelines (Dev → Test → Prod) |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Notebook Version Control | Version control of Spark notebooks and SQL scripts via Git integration |
| ML Model Version Control | Model registry and experiment tracking with MLflow |
| Power BI Deployment | Report promotion via Fabric Deployment Pipelines |
| Azure Policy | Automated policy enforcement for data protection, encryption, and network restrictions |

## Related Resources

- [Analytics end-to-end with Microsoft Fabric](https://learn.microsoft.com/azure/architecture/example-scenario/dataplate2e/data-platform-end-to-end)
- [Greenfield lakehouse on Microsoft Fabric](https://learn.microsoft.com/azure/architecture/example-scenario/data/greenfield-lakehouse-fabric)
- [Microsoft Fabric overview](https://learn.microsoft.com/fabric/fundamentals/microsoft-fabric-overview)
- [Medallion lakehouse architecture in Microsoft Fabric](https://learn.microsoft.com/fabric/onelake/onelake-medallion-lakehouse-architecture)
- [What is a lakehouse in Microsoft Fabric?](https://learn.microsoft.com/fabric/data-engineering/lakehouse-overview)
- [Fabric Data Science overview](https://learn.microsoft.com/fabric/data-science/data-science-overview)
- [Copilot in Microsoft Fabric](https://learn.microsoft.com/fabric/fundamentals/copilot-fabric-overview)
- [Use Microsoft Purview to govern Microsoft Fabric](https://learn.microsoft.com/fabric/governance/microsoft-purview-fabric)
- [Disaster recovery architecture for an Azure data platform](https://learn.microsoft.com/azure/architecture/data-guide/disaster-recovery/dr-for-azure-data-platform-architecture)
- [Azure Databricks modern analytics architecture](https://learn.microsoft.com/azure/architecture/solution-ideas/articles/azure-databricks-modern-analytics-architecture)
- [Azure OpenAI Service documentation](https://learn.microsoft.com/azure/ai-services/openai/)
- [Azure AI Document Intelligence](https://learn.microsoft.com/azure/ai-services/document-intelligence/)
- [FISC compliance on Microsoft Cloud](https://learn.microsoft.com/compliance/regulatory/offering-fisc-japan)
