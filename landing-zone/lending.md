# Lending System Landing Zone

> Azure design guidance for systems handling lending assessment, execution, and management

## Prerequisites

- This reference architecture targets the Lending system, covering lending assessment (scoring), loan execution, ongoing management, collateral management, and repayment management.
- When using AI/ML for lending assessment, compliance with FISC 13th Edition AI safety standards (P-150 to P-153) is required.
- As the system handles personal credit information (including sensitive personal information), high-level security measures are required as a "system handling sensitive data."
- Connectivity with on-premises environments is based on closed network connections via ExpressRoute.

## System Overview

| Item | Details |
|------|---------|
| System Name | Lending System |
| Key Functions | Lending assessment (scoring), loan execution, ongoing management, collateral management, repayment management |
| FISC Externality | Handles sensitive data (personal credit information) |
| Criticality | **Tier 2 (High)** |
| Processing Characteristics | Assessment processing (including AI/ML) + OLTP + batch processing (daily/monthly) |
| Availability Requirements | 99.95% or higher (annual downtime within approximately 4.4 hours) |
| External Integration | CIC (Installment Sales Act), JICC (Money Lending Act), KSC (Japanese Bankers Association), and other credit information agencies |

## Use Cases

- Assumes lending assessment for both consumer and corporate loans (mortgage loans, business loans, consumer loans, etc.).
- AI/ML-powered credit scoring models are used to accelerate assessment and improve accuracy.
- Includes OCR processing of application forms, contracts, and collateral-related documents (Azure AI Document Intelligence) for operational efficiency.
- This architecture is applicable to any system that handles large volumes of sensitive personal information and requires AI/ML model fairness and explainability.

## FISC Standards Positioning

The Lending system handles personal credit information (including sensitive personal information) and is therefore subject to high-level security measures as a "system handling sensitive data" under FISC standards. Data encryption, access control, and audit log preservation are particularly important.

**Key applicable standards**:
- C-1 to C-3: Security policy and planning (basic standards + supplementary standards applied)
- C-7: Information asset classification and management (classification of personal credit information)
- P-1 to P-19: Technical security measures (all items applied)
- P-3: Stored data protection (encryption of personal credit information)
- P-25: Access control (column and row-level security)
- P-39 to P-45: Backup
- P-71, P-73: DR and contingency plans
- P-150 to P-153: AI safety measures (when using AI/ML)

## Architecture Highlights

### Multi-Region Warm Standby Configuration

As a Tier 2 system, the Lending system processes all workloads in the primary region (East Japan), with the secondary region (West Japan) on warm standby. While it does not require the immediate failover of Tier 1 (core banking), recovery within 1 hour is targeted from a business continuity perspective.

### Multi-Location Connectivity

Connectivity from on-premises data centers to the Azure environment uses closed network connections via ExpressRoute. Connectivity with external credit information agencies (CIC/JICC/KSC) uses dedicated lines via on-premises.

### AI/ML Scoring Engine

**Azure Machine Learning** managed online endpoints are used for lending assessment scoring. Model fairness, explainability, and drift monitoring are continuously monitored through the **Responsible AI Dashboard**, complying with FISC AI safety standards (P-150 to P-153).

### Document Processing Automation

Paper forms such as loan applications, contracts, and collateral-related documents are processed through OCR and data extraction with **Azure AI Document Intelligence** to streamline assessment operations. Document Intelligence also provides pre-built models for mortgage loan applications (e.g., Form 1003).

> **Reference**: [Document Intelligence mortgage document models](https://learn.microsoft.com/azure/ai-services/document-intelligence/prebuilt/mortgage-documents) — Pre-built models for mortgage-related documents

## Architecture Diagram

### Overall Architecture (Multi-Location × Multi-Region)

```
┌──────────────────────────┐
│  On-premises DC            │
│  ┌────────────────────┐   │
│  │ Legacy Systems /     │   │
│  │ Credit Info          │   │
│  │ Connectivity         │   │
│  │ ├── CIC Connection  │   │
│  │ ├── JICC Connection │   │
│  │ └── KSC Connection  │   │
│  └──────────┬─────────┘   │
└─────────────┼─────────────┘
              │ ExpressRoute (Redundant 2 circuits)
┌─────────────┼──────────────────────────────────────────────────┐
│ Azure       │                                                  │
│  ┌──────────▼────────┐                                         │
│  │  Hub VNet          │                                         │
│  │  Azure Firewall    │                                         │
│  │  ExpressRoute GW   │                                         │
│  └──┬─────────────┬──┘                                         │
│     │ Peering     │ Peering                                     │
│     ▼             ▼                                             │
│  ┌───────────────────────────┐   ┌────────────────────────────┐ │
│  │ East Japan Region          │   │ West Japan Region           │ │
│  │ (Primary)                  │   │ (DR)                        │ │
│  │                           │   │                            │ │
│  │ ┌───────────────────────┐ │   │ ┌────────────────────────┐ │ │
│  │ │ APIM (Standard v2)   │ │   │ │ APIM (Standard v2)     │ │ │
│  │ │ Internal VNet         │ │   │ │ (Standby)              │ │ │
│  │ │ integration           │ │   │ │                        │ │ │
│  │ └──────────┬────────────┘ │   │ └──────────┬─────────────┘ │ │
│  │            │               │   │            │                │ │
│  │ ┌──────────▼────────────┐ │   │ ┌──────────▼─────────────┐ │ │
│  │ │ AKS Private Cluster   │ │   │ │ AKS Private Cluster    │ │ │
│  │ │ (Availability Zones   │ │   │ │ (Warm Standby)         │ │ │
│  │ │  x3)                  │ │   │ │                        │ │ │
│  │ │ ┌──────┐ ┌──────┐    │ │   │ │ ┌──────┐ ┌──────┐     │ │ │
│  │ │ │Loan  │ │Loan  │    │ │   │ │ │Loan  │ │Loan  │     │ │ │
│  │ │ │App & │ │Exec  │    │ │   │ │ │App & │ │Exec  │     │ │ │
│  │ │ │Review│ │Mgmt  │    │ │   │ │ │Review│ │Mgmt  │     │ │ │
│  │ │ └──────┘ └──────┘    │ │   │ │ └──────┘ └──────┘     │ │ │
│  │ │ ┌──────┐ ┌──────┐    │ │   │ │ ┌──────┐ ┌──────┐     │ │ │
│  │ │ │Colla-│ │Repay-│    │ │   │ │ │Colla-│ │Repay-│     │ │ │
│  │ │ │teral │ │ment  │    │ │   │ │ │teral │ │ment  │     │ │ │
│  │ │ │Mgmt  │ │Mgmt  │    │ │   │ │ │Mgmt  │ │Mgmt  │     │ │ │
│  │ │ └──────┘ └──────┘    │ │   │ │ └──────┘ └──────┘     │ │ │
│  │ └──────────┬────────────┘ │   │ └──────────┬─────────────┘ │ │
│  │            │               │   │            │                │ │
│  │ ┌──────────▼────────────┐ │   │ ┌──────────▼─────────────┐ │ │
│  │ │ Azure SQL MI          │ │Async│ │ Azure SQL MI           │ │ │
│  │ │ General Purpose       │ │────▶│ │ (Failover Group)       │ │ │
│  │ │ (Loan ledger /        │ │   │ │                        │ │ │
│  │ │  collateral ledger)   │ │   │ │                        │ │ │
│  │ └──────────────────────┘  │   │ └────────────────────────┘ │ │
│  │                           │   │                            │ │
│  │ ┌───────────────────────┐ │   │ ┌────────────────────────┐ │ │
│  │ │ Azure ML Workspace    │ │   │ │ Azure ML Workspace     │ │ │
│  │ │ (Assessment scoring    │ │   │ │ (Standby Endpoint)     │ │ │
│  │ │  managed endpoint)    │ │   │ │                        │ │ │
│  │ └───────────────────────┘ │   │ └────────────────────────┘ │ │
│  │                           │   │                            │ │
│  │ ┌───────────────────────┐ │   │ ┌────────────────────────┐ │ │
│  │ │ AI Document           │ │   │ │ AI Document            │ │ │
│  │ │ Intelligence          │ │   │ │ Intelligence           │ │ │
│  │ │ (Contract OCR)        │ │   │ │                        │ │ │
│  │ └───────────────────────┘ │   │ └────────────────────────┘ │ │
│  │                           │   │                            │ │
│  │ ┌───────────────────────┐ │   │ ┌────────────────────────┐ │ │
│  │ │ Cosmos DB             │ │Glo-│ │ Cosmos DB              │ │ │
│  │ │ (Assessment state     │ │bal │ │ (Global Tables)        │ │ │
│  │ │  management)          │ │Tab-│ │                        │ │ │
│  │ └───────────────────────┘ │les │ └────────────────────────┘ │ │
│  │                           │   │                            │ │
│  │ ┌───────────────────────┐ │   │ ┌────────────────────────┐ │ │
│  │ │ Key Vault             │ │   │ │ Key Vault              │ │ │
│  │ │ (CMK / personal info  │ │   │ │                        │ │ │
│  │ │  encryption)          │ │   │ │                        │ │ │
│  │ └───────────────────────┘ │   │ └────────────────────────┘ │ │
│  │                           │   │                            │ │
│  │ ┌───────────────────────┐ │   │ ┌────────────────────────┐ │ │
│  │ │ Microsoft Purview     │ │   │ │ Microsoft Purview      │ │ │
│  │ │ (Data classification  │ │   │ │                        │ │ │
│  │ │  and DLP)             │ │   │ │                        │ │ │
│  │ └───────────────────────┘ │   │ └────────────────────────┘ │ │
│  └───────────────────────────┘   └────────────────────────────┘ │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │              Monitoring and Automation (Global)              │  │
│  │  Log Analytics Workspace | Application Insights             │  │
│  │  Azure Monitor (Synthetic Monitoring) | Microsoft Sentinel  │  │
│  │  Azure Automation (FO Automation) | Azure Chaos Studio      │  │
│  └────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Computing

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Lending Web App | AKS (Private Cluster) | Availability Zones x3 | Microservices support and scalability |
| Alternative Computing | App Service (Premium v3) / Azure Container Apps | Availability Zones | When reducing container management overhead |
| Assessment Scoring Engine | Azure Machine Learning | Managed online endpoint, Availability Zones | Real-time inference, model management, Responsible AI |
| Batch Processing | Azure Batch / AKS Job | Dedicated node pool | Monthly interest calculation, repayment schedule updates, etc. |
| API Gateway | Azure API Management (Standard v2) | Internal VNet integration | API management and external credit inquiry mediation |

### Database

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Loan Ledger DB | Azure SQL MI General Purpose | Availability Zones + Failover Group | ACID guarantee for loan ledger, collateral ledger, and repayment management |
| Assessment State Management DB | Azure Cosmos DB (NoSQL) | Global Tables (multi-region) | Assessment workflow state management. No DB switch needed during region failover |
| Cache | Azure Cache for Redis Enterprise | Availability Zones | Assessment result cache and session management |

> **DB Configuration Design Intent**: The Loan Ledger DB (SQL MI General Purpose) is optimized for ACID characteristics of lending transactions, while the Assessment State Management DB (Cosmos DB) is used for assessment workflow progress state management. Cosmos DB's Global Tables allow assessment state to continue seamlessly during region failover without any switchover operations. As the Lending system is Tier 2, SQL MI General Purpose tier is selected for cost optimization.

### Storage and Messaging

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Document Storage | Azure Blob Storage (ZRS) | Zone-redundant + immutable (WORM) policy | Storage of contracts and collateral documents (statutory retention period compliance) |
| Message Queue | Azure Service Bus Premium | Availability Zones + Geo-DR | Assessment workflow integration |
| Event Stream | Azure Event Hubs | Availability Zones + Geo-DR | Lending event stream processing and audit logs |

### AI/ML

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Scoring Model | Azure Machine Learning | Managed online endpoint | Real-time credit scoring |
| Responsible AI | Azure ML Responsible AI Dashboard | Fairness, explainability, error analysis | FISC AI safety standards compliance |
| Document OCR | Azure AI Document Intelligence | Managed service | Automated data extraction from contracts and applications |
| Model Registry | Azure ML Model Registry | Version control | Model lifecycle management and audit trails |

### Security (Sensitive Information Protection)

| Component | Azure Service | FISC Standard |
|-----------|--------------|---------------|
| Personal Information Encryption | Always Encrypted + CMK (Key Vault) | P-3 (stored data protection) |
| Data Masking | Azure SQL Dynamic Data Masking | P-3 (prevention of unnecessary information exposure) |
| Column and Row-Level Security | Azure SQL RLS/CLS | P-25 (access control) |
| Data Classification | Microsoft Purview sensitivity labels | C-7 (information asset classification and management) |
| DLP | Microsoft Purview DLP | P-3 (data leakage prevention) |
| Audit Logs | Azure SQL Auditing + immutable storage | P-10 (audit log preservation) |
| Network Isolation | Private Endpoint + NSG | P-15 (minimize connected devices) |
| Container Security | Microsoft Defender for Containers | P-14 (container image vulnerability scanning) |

### External Integration

| Integration Target | Connection Method | Azure Service | Notes |
|-------------------|------------------|---------------|-------|
| CIC (Installment Sales Act) | Dedicated line → ExpressRoute | APIM + ExpressRoute | Via on-premises external connectivity GW |
| JICC (Money Lending Act) | Dedicated line → ExpressRoute | APIM + ExpressRoute | Via on-premises external connectivity GW |
| KSC / Japanese Bankers Association | Dedicated line → ExpressRoute | APIM + ExpressRoute | Via on-premises external connectivity GW |
| Real Estate Registry Information | API/Dedicated line | APIM | For collateral valuation |

## AI/ML Usage Considerations (P-150 to P-153)

When using AI/ML for lending assessment, compliance with FISC 13th Edition AI safety standards is required.

| Perspective | Measure | Azure Implementation |
|------------|---------|---------------------|
| Fairness/Bias | Detection and mitigation of unfair decisions based on protected attributes (gender, age, ethnicity, etc.) | Monitor fairness metrics in Azure ML [Responsible AI Dashboard](https://learn.microsoft.com/azure/machine-learning/concept-responsible-ai-dashboard) |
| Explainability | Enable explanation of assessment result rationale to customers and assessment officers | Model interpretation features (SHAP/LIME) for [local and global explanations](https://learn.microsoft.com/azure/machine-learning/how-to-machine-learning-interpretability), auto-generated [Responsible AI Scorecard](https://learn.microsoft.com/azure/machine-learning/how-to-responsible-ai-scorecard) |
| Model Drift | Early detection of model accuracy degradation due to economic environment changes, etc. | Continuous monitoring via Azure ML [data drift monitoring](https://learn.microsoft.com/azure/machine-learning/how-to-monitor-datasets) |
| Human Involvement | Human review and final approval process for AI assessment results | Approval steps built into assessment workflow, AI limited to decision support |
| Model Governance | Model version control, approval flow, and audit trails | Azure ML Model Registry + Azure DevOps MLOps pipeline |
| Anti-social Forces Check | Screening of borrowers against anti-social forces | Microsoft Sentinel + external database integration |

> **Summary of FISC P-150 to P-153**: When using AI in business operations, the following are required: establishing AI usage policies (P-150), AI quality management (P-151), AI risk management (P-152), and AI auditing (P-153). Particularly for AI application to decisions that directly affect customers, such as lending assessment, ensuring fairness and explainability and maintaining human involvement are essential.

## Availability and DR Design

### Target Values

| Requirement | Design |
|------------|--------|
| **RTO** | < 15 minutes (intra-AZ auto FO) / < 1 hour (inter-region DR) |
| **RPO** | ≈ 0 (intra-AZ synchronous replication) / < 15 minutes (inter-region asynchronous replication) |

> **Note on RPO**: The General Purpose tier Failover Group uses asynchronous replication. Replication lag may be greater compared to the Business Critical tier, so please review tier selection based on RPO requirements.

### Response by Failure Level

| Failure Level | Response Method | RTO | RPO |
|--------------|----------------|-----|-----|
| Single node failure | AKS self-healing / SQL MI auto FO | < 1 minute | 0 |
| Availability Zone failure | SQL MI inter-AZ auto FO + AKS multi-AZ | < 15 minutes | 0 |
| Region failure | Automated failover flow to West Japan (see below) | < 1 hour | < 15 minutes |
| Ransomware/data destruction | Restore from immutable backup | Business decision | Depends on PITR settings |

### Region Failover Automation Flow

Region failover is automated using **Azure Automation Runbook**. To ensure reliable execution, the automation logic is **executed in the secondary region (West Japan)**.

```
┌─ Synthetic Monitoring (from East Japan + West Japan + third region) ─┐
│  Application Insights availability tests                              │
│  (Simulated requests to Lending API from multiple locations)          │
└──────────────────┬────────────────────────────────────────────────────┘
                   │ Anomaly detection (failure at multiple locations)
                   ▼
┌──────────────────────────────────────────────┐
│  Azure Monitor Alert → Action Group           │
│  * Fires on synthetic monitoring failure       │
│    at 2+ locations                            │
└──────────────────┬───────────────────────────┘
                   │
                   ▼
┌──────────────────────────────────────────────┐
│  Azure Automation Runbook                     │
│  (executed in West Japan)                     │
│                                              │
│  Step 1: Application Quiesce                  │
│    → Block inbound requests via APIM          │
│    → Preserve state of in-progress            │
│      assessment workflows                     │
│                                              │
│  Step 2: Data Sync Verification               │
│    → Check SQL MI replication_lag_sec          │
│    → Forced FO decision if unsynchronized     │
│      data exists                              │
│                                              │
│  Step 3: SQL MI Failover Group Switch         │
│    → Planned failover or forced FO            │
│    * Cosmos DB Global Tables require no        │
│      switchover                               │
│                                              │
│  Step 4: Application Switch                   │
│    → Promote West Japan AKS cluster to        │
│      production                               │
│    → Switch Azure ML endpoint                  │
│    → Release APIM quiesce (West Japan side)    │
│                                              │
│  Step 5: DNS / Traffic Switch                  │
│    → Modify Azure Front Door backend           │
│    → Modify ExpressRoute routing               │
│                                              │
│  Step 6: Health Verification                   │
│    → West Japan environment synthetic           │
│      monitoring and health check               │
│    → Confirm assessment workflow resumption     │
│    → Failover completion notification           │
└──────────────────────────────────────────────┘
```

> **Lending system-specific design point**: Lending assessment has relatively lower immediacy requirements compared to core banking and foreign exchange systems, so the RTO is set to within 1 hour. However, since in-progress assessment workflow states are maintained in Cosmos DB, workflows can be resumed from where they left off after region failover.

### Backup and Ransomware Protection

| Item | Design |
|------|--------|
| Backup | Azure Backup (GRS) + SQL MI PITR (up to 35 days) |
| Immutable Vault | Azure Backup Immutable Vault (compliance mode) |
| Vault Lock | Once locked, data cannot be deleted or modified until retention period expires |
| Contract Archive | Azure Blob Storage (RA-GRS) + immutable (WORM) policy (statutory retention period compliance) |
| ML Model Backup | Azure ML Model Registry + Azure Container Registry (Geo-Replication) |
| Restore Testing | Monthly restore tests to a separate environment |

### DR Drills

| Item | Details |
|------|---------|
| Fault Injection Testing | Monthly implementation with Azure Chaos Studio + Azure Load Testing |
| Failover Drills | Planned failover of Failover Group conducted quarterly |
| Drill Environment | Conducted in production-equivalent E2E verification environment (production risk avoidance) |
| Load Testing Integration | Simultaneous execution of fault injection and load testing to verify system behavior under failure |
| Drill Content | DNS fault injection, AZ failure simulation, DB failover, ML endpoint failure |

> **Reference**: [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: Lending East Japan (10.6.0.0/16)
│               ├── snet-apim      (10.6.0.0/24)  — API Management
│               ├── snet-app       (10.6.1.0/24)  — AKS Nodes (loan application, assessment, execution, management)
│               ├── snet-db        (10.6.2.0/24)  — SQL MI Subnet (dedicated delegation)
│               ├── snet-cosmos    (10.6.3.0/24)  — Cosmos DB Private Endpoint
│               ├── snet-ml        (10.6.4.0/24)  — Azure ML Managed Endpoint PE
│               ├── snet-cache     (10.6.5.0/24)  — Redis Enterprise
│               ├── snet-msg       (10.6.6.0/24)  — Service Bus / Event Hubs PE
│               ├── snet-pe        (10.6.7.0/24)  — Other Private Endpoints (AI Document Intelligence, etc.)
│               └── snet-batch     (10.6.8.0/24)  — Batch Processing Nodes
│
└── Peering ──▶ Spoke VNet: Lending West Japan (10.7.0.0/16)
                ├── (Same subnet configuration)
                └── ...

NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Via Hub Firewall only (no direct internet access)
- Inter-subnet: Allow only minimum required ports
- SQL MI Subnet: SQL MI-specific NSG rules applied
- ML Subnet: Allow only inference requests to Azure ML endpoint
```

## Monitoring and Observability

### Synthetic Monitoring

| Item | Details |
|------|---------|
| Monitoring Method | Application Insights availability tests (Standard Test) |
| Monitoring Locations | 3+ locations: East Japan, West Japan, Southeast Asia (third region) |
| Test Content | Simulated requests to Lending API (assessment status inquiry, etc.) |
| Test Frequency | 5-minute intervals |
| Alert Condition | Alert fires when failures occur at 2+ locations consecutively |

### Microservice Observability

| Component | Tool | Purpose |
|-----------|------|---------|
| Distributed Tracing | Application Insights + OpenTelemetry | Request tracing and latency analysis across entire assessment workflow |
| Service Map | Application Insights Application Map | Dependency and bottleneck visualization across loan application → assessment → execution → management |
| ML Model Monitoring | Azure ML Monitoring | Continuous monitoring of model accuracy, data drift, and inference latency |
| Metrics Collection | Azure Monitor + Prometheus (AKS) | Real-time monitoring of CPU, memory, request count, error rate |
| Log Aggregation | Log Analytics Workspace | Integrated log analysis across all components |
| SIEM | Microsoft Sentinel | Fraudulent loan application detection and security event correlation analysis |

> OpenTelemetry Collector is deployed as a sidecar container on each AKS Pod, enabling distributed tracing. The entire assessment workflow (application receipt → credit information inquiry → scoring → assessment decision → loan execution) can be visualized as a single trace.

### Alerts

| Monitoring Item | Tool | Alert Condition |
|----------------|------|-----------------|
| Assessment Processing Response Time | Application Insights | P99 > 3 seconds |
| DB CPU Usage | Azure Monitor | > 80% |
| DB Replication Lag | Azure Monitor (replication_lag_sec) | > 5 seconds |
| ML Endpoint Latency | Azure ML Metrics | P99 > 1 second |
| ML Model Drift | Azure ML Data Drift Monitor | Drift score > threshold |
| Batch Processing Delay | Azure Monitor Custom Metrics | Schedule exceeded |
| Failover Event | Azure SQL MI diagnostic logs | Immediate notification on FO occurrence |
| Synthetic Monitoring Failure | Application Insights availability tests | Failure at 2+ locations |
| Personal Information Access Anomaly | Microsoft Sentinel | Access pattern outside normal detected |

## Deployment and IaC

| Item | Details |
|------|---------|
| IaC | Infrastructure definition with Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| MLOps | Azure ML Pipelines + Azure DevOps for ML model CI/CD |
| Environment Strategy | Development → Staging → Production (promotion method) |
| Test Integration | Azure Load Testing + Chaos Studio integrated into CI/CD pipeline |
| Container Images | Azure Container Registry (Premium, Geo-Replication) |
| GitOps | AKS + Flux v2 for declarative deployment |
| Model Deployment | Azure ML managed online endpoint (Blue/Green deployment) |

## Related Resources

- [Azure Well-Architected Framework: Mission-Critical Workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/)
- [Azure Machine Learning: Responsible AI](https://learn.microsoft.com/azure/machine-learning/concept-responsible-ai)
- [Azure ML: Model interpretability](https://learn.microsoft.com/azure/machine-learning/how-to-machine-learning-interpretability)
- [Azure ML: Responsible AI scorecard](https://learn.microsoft.com/azure/machine-learning/how-to-responsible-ai-scorecard)
- [Azure ML: Model performance and fairness](https://learn.microsoft.com/azure/machine-learning/concept-fairness-ml)
- [Azure AI Document Intelligence: Mortgage documents](https://learn.microsoft.com/azure/ai-services/document-intelligence/prebuilt/mortgage-documents)
- [Azure SQL MI: High availability and disaster recovery checklist](https://learn.microsoft.com/azure/reliability/reliability-sql-managed-instance)
- [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)
- [Application Insights availability tests](https://learn.microsoft.com/azure/azure-monitor/app/availability)
- [Microsoft Fabric for Financial Services](https://learn.microsoft.com/industry/financial-services/fabric/)
