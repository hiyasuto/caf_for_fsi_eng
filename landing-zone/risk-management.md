# Risk Management System Landing Zone

> Azure design guidance for market risk, credit risk, and operational risk management

## Prerequisites

- This reference architecture targets bank risk management systems (market risk, credit risk, operational risk, ALM, capital adequacy ratio calculation, stress testing).
- This architecture is designed in compliance with the [Azure Well-Architected Framework](https://learn.microsoft.com/azure/well-architected/) and [High Performance Computing (HPC) on Azure](https://learn.microsoft.com/azure/architecture/topics/high-performance-computing) guidance.
- **Azure Batch** + HPC-optimized VMs (HBv4 / NCv5) are adopted for the risk calculation engine, executing large-scale parallel calculations such as Monte Carlo simulations in a cloud-native manner.
- Compliance with international regulatory requirements such as Basel III / FRTB (Fundamental Review of the Trading Book) is assumed.
- Connectivity to on-premises environments is assumed to be via ExpressRoute private network connectivity through the Hub VNet.

## System Overview

| Item | Details |
|------|---------|
| System Name | Risk Management System |
| Key Functions | Market risk (VaR / ES), credit risk (PD/LGD/EAD), operational risk, ALM (IRRBB), capital adequacy ratio calculation, stress testing, xVA calculation |
| FISC Externality | Typically no externality (internal management system). However, regulatory reporting deadline compliance is mandatory |
| Criticality | **Tier 2–3** (regulatory reporting deadline compliance is essential) |
| Processing Characteristics | **Large-scale batch calculations** (Monte Carlo simulation, etc.), daily / monthly / quarterly reports |
| Availability Requirements | 99.9% or higher |

## Use Cases

### Market Risk Management

- **VaR / Expected Shortfall Calculation**: Daily risk calculation via Monte Carlo simulation (thousands to tens of thousands of scenarios)
- **FRTB Compliance**: Standardised Approach (SA) Sensitivities-Based Method (SBM) + Default Risk Charge (DRC) + Residual Risk Add-On (RRAO), or Internal Models Approach (IMA) capital charge calculation
- **Stress Testing**: Comprehensive stress testing using regulator-specified scenarios and bank's own proprietary scenarios
- **Backtesting / P&L Attribution Test**: Validation of internal model approach adequacy

### Credit Risk Management

- **Credit Rating Models**: Estimation of Probability of Default (PD), Loss Given Default (LGD), and Exposure at Default (EAD)
- **Credit Portfolio Analysis**: Risk concentration analysis by sector, region, and rating
- **ECL (Expected Credit Loss) Calculation**: IFRS 9-compliant expected credit loss calculation (stage classification + forward-looking scenarios)

### ALM / Liquidity Risk Management

- **IRRBB (Interest Rate Risk in the Banking Book)**: EVE / NII interest rate scenario analysis
- **Liquidity Coverage Ratio (LCR) / Net Stable Funding Ratio (NSFR)**: Daily and monthly regulatory metric calculation
- **Cash Flow Analysis**: Maturity structure analysis and gap analysis

### Capital Adequacy Ratio / Regulatory Reporting

- **Basel III Capital Adequacy Ratio**: CET1 ratio, Tier 1 ratio, and total capital ratio calculation
- **Leverage Ratio**: Balance sheet-wide leverage management
- **Regulatory Reporting**: Various reports to the FSA (Basel III monitoring reports, stress test result reports, etc.)

### xVA Calculation

- **CVA / DVA / FVA / KVA / MVA**: Counterparty credit risk adjustment calculations for derivatives
- **SA-CVA (Standardised Approach)**: FRTB-linked CVA capital charge calculation

## FISC Standards Positioning

Risk management systems are positioned at Tier 2–3 as internal management systems, but regulatory reporting deadline compliance is the top business priority. Accuracy, reproducibility, and audit trail preservation of calculation results are required.

**Key applicable standards**:
- C-1 to C-3: Security policy and planning (foundation standards apply)
- P-1 to P-19: Technical security measures (network and access control)
- P-39 to P-45: Backup (preservation of calculation results and market data)
- P-71, P-73: DR and contingency plans (regulatory reporting deadline compliance)

**Risk management-specific requirements**:
- **Reproducibility** of calculation results (identical inputs must produce identical results)
- **Audit trail** of calculation logic (complete records of model versions, parameters, and input data)
- **Model risk management** (model validation, backtesting, periodic adequacy verification)
- **Deadline compliance** for regulatory reporting (daily VaR: same day, stress tests: within deadline)

## Architecture Characteristics

### Large-Scale Parallel Computing (Azure Batch + HPC VMs)

Risk calculation is one of the most compute-resource-intensive workloads in FSI. **Azure Batch** is adopted as the job scheduler, with HPC-optimized VMs scaling out on-demand as compute nodes.

| Calculation Type | VM SKU | Calculation Scale (Example) | Characteristics |
|-----------------|--------|----------------------------|-----------------|
| Market Risk (VaR / ES) | HBv4 (176 vCPU) | 10,000 scenarios × portfolio × 100 nodes | CPU-optimized, InfiniBand support |
| Credit Risk (PD/LGD/EAD) | Dv5 (96 vCPU) | Default probability calculation for all borrowers × 50 nodes | General-purpose computing, cost-efficient |
| Stress Testing | HBv4 / Dv5 | Regulatory scenarios × full portfolio × burst scale | Quarterly burst, KEDA integration |
| xVA Calculation | NCv5 (GPU: H100) | Neural network approximation for CVA/FVA calculation | GPU acceleration, deep learning inference |
| FRTB SA Calculation | Dv5 | Sensitivity aggregation + DRC + RRAO | Daily batch |

> **Reference**: [Azure Batch — Financial risk modeling using Monte Carlo simulations](https://learn.microsoft.com/azure/batch/batch-technical-overview)

### Cost Optimization

| Strategy | Implementation | Reduction Effect |
|----------|---------------|-----------------|
| Azure Spot VM | Applied to portion of compute nodes (interruptible jobs). Checkpoint feature enables resumption from interruption point | Up to 90% reduction |
| On-Demand Scaling | Automatically scale down to 0 nodes after calculation completion | Non-calculation time cost = 0 |
| VM SKU Optimization | Optimal SKU selection based on calculation characteristics (CPU/GPU/general-purpose) | Shorter calculation time = cost reduction |
| Reserved Instances | 1-year / 3-year reservations for steady-state calculation nodes such as daily VaR | Up to 72% reduction |

### Data Architecture (Medallion Pattern)

The risk calculation data pipeline adopts the **Medallion Architecture** (Bronze / Silver / Gold), ensuring quality management of market data and trade data, and lineage of calculation results.

```
┌────────────────┐    ┌────────────────┐    ┌────────────────┐
│ Bronze          │    │ Silver          │    │ Gold            │
│ (Raw Data)      │───▶│ (Curated Data)  │───▶│ (Business Data) │
│                 │    │                 │    │                 │
│ - Market Data   │    │ - Cleansed      │    │ - VaR/ES Results│
│   (Bloomberg,   │    │   Market Data   │    │ - Capital       │
│    etc.)        │    │ - Standardized  │    │   Adequacy Ratio│
│ - Trade Data    │    │   Trade Data    │    │ - Regulatory    │
│   (Core Banking │    │ - Risk Factor   │    │   Reporting Data│
│    Integration) │    │   Master        │    │ - Management    │
│ - Rating Data   │    │                 │    │   Dashboard Data│
│ - Macro Econ.   │    │                 │    │                 │
│   Indicators    │    │                 │    │                 │
└────────────────┘    └────────────────┘    └────────────────┘
   Data Lake Gen2        Databricks /          SQL MI /
   (Raw Zone)            Synapse               Power BI
```

### Calculation Result Reproducibility and Audit Trail

As a regulatory requirement for risk calculations, **identical inputs must produce identical results**.

| Element | Implementation |
|---------|---------------|
| Input Data Snapshot | Immutable storage (WORM) with timestamps in Data Lake Gen2 |
| Model Version Management | Model code and parameter versioning via Azure ML / Git |
| Compute Environment Fixing | Docker container image version pinning + ACR immutable tags |
| Calculation Job Metadata | Logging of Batch job input parameters, VM SKU, start/end times |
| Result Lineage | Data lineage via Microsoft Purview (input → calculation → result tracking) |

## Architecture Diagram

### Overall Architecture (Multi-Location × Multi-Region)

```
┌──────────────────────┐
│  On-Premises DC        │
│  ┌────────────────┐   │
│  │ Existing Systems │   │
│  │ - Core Banking  │   │
│  │ - Market Systems│   │
│  │ - Market Data   │   │
│  │   (Bloomberg,   │   │
│  │    etc.)        │   │
│  └───────┬────────┘   │
└──────────┼────────────┘
           │ ExpressRoute (2 redundant circuits)
┌──────────┼──────────────────────────────────────────────────────────┐
│ Azure    │                                                          │
│  ┌───────▼────────┐                                                 │
│  │  Hub VNet       │                                                 │
│  │  Azure Firewall │                                                 │
│  │  ExpressRoute GW│                                                 │
│  └──┬──────────┬──┘                                                 │
│     │ Peering  │ Peering                                             │
│     ▼          ▼                                                     │
│  ┌───────────────────────────────┐  ┌──────────────────────────────┐ │
│  │ Japan East Region (Primary)    │  │ Japan West Region (DR)        │ │
│  │                               │  │                              │ │
│  │ ┌───────────────────────────┐ │  │ ┌──────────────────────────┐ │ │
│  │ │ Risk Calculation Engine   │ │  │ │ (DR Environment:          │ │ │
│  │ │                           │ │  │ │  Compute resources        │ │ │
│  │ │ ┌───────────────────────┐ │ │  │ │  launched on-demand)     │ │ │
│  │ │ │ Azure Batch            │ │ │  │ │                          │ │ │
│  │ │ │ ┌─────────┐ ┌───────┐│ │ │  │ │ ┌──────────────────────┐ │ │ │
│  │ │ │ │ HBv4     │ │ NCv5  ││ │ │  │ │ │ Azure Batch          │ │ │ │
│  │ │ │ │ Pool     │ │ Pool  ││ │ │  │ │ │ (Standby: 0 nodes)   │ │ │ │
│  │ │ │ │ (VaR/ES) │ │(xVA)  ││ │ │  │ │ └──────────────────────┘ │ │ │
│  │ │ │ └─────────┘ └───────┘│ │ │  │ │                          │ │ │
│  │ │ │ ┌─────────┐ ┌───────┐│ │ │  │ │ ┌──────────────────────┐ │ │ │
│  │ │ │ │ Dv5     │ │ Spot  ││ │ │  │ │ │ SQL MI               │ │ │ │
│  │ │ │ │ Pool    │ │ Pool  ││ │ │  │ │ │ General Purpose      │ │ │ │
│  │ │ │ │(Credit/ │ │(Aux.) ││ │ │  │ │ │ (Failover Group)     │ │ │ │
│  │ │ │ │  ST)    │ │       ││ │ │  │ │ └──────────────────────┘ │ │ │
│  │ │ │ └─────────┘ └───────┘│ │ │  │ │                          │ │ │
│  │ │ └───────────────────────┘ │ │  │ │ ┌──────────────────────┐ │ │ │
│  │ └───────────────────────────┘ │  │ │ │ Data Lake Gen2       │ │ │ │
│  │                               │  │ │ │ (GRS Replication)    │ │ │ │
│  │ ┌───────────────────────────┐ │  │ │ └──────────────────────┘ │ │ │
│  │ │ Data Platform              │ │  │ └──────────────────────────┘ │ │
│  │ │ ┌──────────────────────┐  │ │  └──────────────────────────────┘ │
│  │ │ │ Data Lake Storage     │  │ │                                  │
│  │ │ │ Gen2 (ZRS)            │  │ │                                  │
│  │ │ │ ├─ Bronze (Raw)       │  │ │                                  │
│  │ │ │ ├─ Silver (Curated)   │  │ │                                  │
│  │ │ │ └─ Gold (Business)    │  │ │                                  │
│  │ │ └──────────────────────┘  │ │                                  │
│  │ │ ┌──────────────────────┐  │ │                                  │
│  │ │ │ Azure Databricks      │  │ │                                  │
│  │ │ │ (Data Processing /    │  │ │                                  │
│  │ │ │  Analysis)            │  │ │                                  │
│  │ │ └──────────────────────┘  │ │                                  │
│  │ │ ┌──────────────────────┐  │ │                                  │
│  │ │ │ Azure SQL MI          │  │ │                                  │
│  │ │ │ General Purpose       │  │ │                                  │
│  │ │ │ (Calculation Results /│  │ │Async                            │
│  │ │ │  Regulatory Reports)  │  │ │─────▶ Failover Group            │
│  │ │ └──────────────────────┘  │ │                                  │
│  │ └───────────────────────────┘ │                                  │
│  │                               │                                  │
│  │ ┌───────────────────────────┐ │                                  │
│  │ │ Reporting                  │ │                                  │
│  │ │ ┌──────────────────────┐  │ │                                  │
│  │ │ │ Power BI Premium      │  │ │                                  │
│  │ │ │ - Regulatory Reporting│  │ │                                  │
│  │ │ │   Dashboard           │  │ │                                  │
│  │ │ │ - Management          │  │ │                                  │
│  │ │ │   Dashboard           │  │ │                                  │
│  │ │ │ - Risk Drill-Down     │  │ │                                  │
│  │ │ └──────────────────────┘  │ │                                  │
│  │ └───────────────────────────┘ │                                  │
│  └───────────────────────────────┘                                  │
│                                                                      │
│  ┌────────────────────────────────────────────────────────────────┐  │
│  │                 Monitoring & Automation (Global)                │  │
│  │  Log Analytics Workspace | Application Insights                 │  │
│  │  Azure Monitor (External Monitoring / Batch Job Monitoring)     │  │
│  │  Azure Automation (FO Automation / Job Scheduling)              │  │
│  │  Microsoft Purview (Data Lineage / Classification)              │  │
│  └────────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Computing

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| VaR / ES Calculation | Azure Batch — HBv4 Pool | 100–500 nodes, on-demand scale | CPU-optimized, InfiniBand support, Monte Carlo simulation |
| xVA Calculation | Azure Batch — NCv5 Pool (GPU: H100) | 10–50 nodes | High-speed CVA/FVA/KVA calculation via neural network approximation |
| Credit Risk / Stress Testing | Azure Batch — Dv5 Pool | 50–200 nodes | General-purpose computing, cost-efficient |
| Auxiliary Computation | Azure Batch — Spot VM Pool | With checkpoint feature | Up to 90% cost reduction, interruptible jobs |
| Data Processing | Azure Databricks | VNet Injection, Unity Catalog | Market data / trade data ETL and feature engineering |
| Job Orchestration | Azure Data Factory / Databricks Workflows | Schedule + event-driven | Automated execution of daily/monthly batches, dependency management |

### Databases

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Calculation Results DB | Azure SQL MI General Purpose | Availability Zones + Failover Group | Risk metrics and regulatory reporting data storage. ACID properties |
| Time-Series Data | Azure Data Explorer (ADX) | Cluster configuration | Market data and risk factor time-series analysis, high-speed queries |
| State Management | Azure Cosmos DB (NoSQL) | Global Table | Batch job state management, continuity during region failover |

### Storage & Messaging

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Data Lake | Azure Data Lake Storage Gen2 (ZRS) | Medallion (Bronze/Silver/Gold) | Hierarchical management of market data, trade data, and calculation results |
| Messaging | Azure Service Bus Premium | Availability Zones + Geo-DR | Calculation job queuing and completion notifications |
| File Shares | Azure NetApp Files / Managed Lustre | High-speed parallel access from HPC compute nodes | Large-scale simulation I/O data |

### Reporting

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Regulatory Reporting | Power BI Premium | Dedicated capacity, scheduled refresh | Regulatory reporting templates, management dashboards, drill-down analysis |
| Ad-hoc Analysis | Azure Databricks SQL | Serverless SQL | Ad-hoc queries and exploratory analysis by risk analysts |
| Data Catalog | Microsoft Purview | Data Map + Data Catalog | Data lineage, classification, and data quality management |

### Security

| Component | Azure Service | FISC Standard |
|-----------|--------------|---------------|
| Encryption Key Management | Azure Key Vault (Premium) | P-13 (FIPS 140-2 Level 2) |
| DB Encryption | TDE + Customer-Managed Key (CMK) | P-3 (Data at rest protection) |
| Network Isolation | Private Endpoint + NSG | P-15 (Connection device minimization) |
| Data Governance | Microsoft Purview | P-3 (Data classification, lineage, and access control) |
| Container Security | Microsoft Defender for Containers | P-14 (Compute container image vulnerability scanning) |
| Data Lake Access | Azure RBAC + ACL + Private Endpoint | P-15 (Least-privilege access) |

## Availability & DR Design

### Target Values

| Requirement | Design |
|-------------|--------|
| **RTO** | < 4 hours (including on-demand compute resource startup) |
| **RPO** | < 1 hour (calculation results DB) / ≈ 0 (market data: GRS replication) |

### Response by Failure Level

| Failure Level | Response Method | RTO | RPO |
|--------------|----------------|-----|-----|
| Single Compute Node Failure | Azure Batch auto-retry (task level) | < 1 min | 0 (resume from checkpoint) |
| Availability Zone Failure | SQL MI inter-AZ auto FO + Batch pool re-creation | < 30 min | 0 |
| Region Failure | Switch to Japan West (on-demand compute resource startup) | < 4 hours | < 1 hour |
| Ransomware / Data Destruction | Restore from immutable backup | Business decision | Depends on PITR settings |

> **Design Point**: For risk management systems, since compute resources are on-demand, there is no need to keep compute nodes on standby in the DR region. Only data is replicated to Japan West (SQL MI Failover Group + Data Lake GRS), and Batch pools are launched during a region failure, optimizing costs.

### Region Failover Automation Flow

```
┌─ External Monitoring (from Japan East + Japan West + SE Asia) ─┐
│  Application Insights availability tests                       │
│  (Batch API / SQL MI availability check)                       │
└──────────────────┬───────────────────────────────────────────┘
                   │ Anomaly detection (multi-location failure)
                   ▼
┌──────────────────────────────────────────┐
│  Azure Monitor Alert → Action Group      │
│  *Fires on external monitoring failure   │
│   from 2+ locations                      │
└──────────────────┬───────────────────────┘
                   │
                   ▼
┌──────────────────────────────────────────┐
│  Azure Automation Runbook                 │
│  (executed in Japan West)                 │
│                                          │
│  Step 1: Running Job Verification         │
│    → Record state of running Batch jobs   │
│    → Save checkpoints for incomplete jobs │
│                                          │
│  Step 2: Data Sync Verification           │
│    → Check SQL MI replication_lag_sec     │
│    → Verify Data Lake GRS sync status     │
│                                          │
│  Step 3: SQL MI Failover Group Switch     │
│    → Planned failover or forced FO        │
│                                          │
│  Step 4: Compute Environment Startup      │
│    → Create pools in Japan West Batch     │
│      account                              │
│    → Launch required VM nodes             │
│    → Verify Data Lake / NetApp Files      │
│      connectivity                         │
│                                          │
│  Step 5: Job Re-execution                 │
│    → Resume incomplete jobs from          │
│      checkpoints                          │
│    → Prioritize based on regulatory       │
│      reporting deadlines                  │
│    → Health verification / switch          │
│      completion notification              │
└──────────────────────────────────────────┘
```

### Backup & Ransomware Protection

| Item | Design |
|------|--------|
| Backup | Azure Backup (GRS) + SQL MI PITR (up to 35 days) |
| Immutable Vault | Azure Backup Immutable Vault (compliance mode) |
| Market Data | Data Lake Storage Gen2 (RA-GRS) + Immutable (WORM) policy |
| Calculation Results | Dual storage in SQL MI + Data Lake (long-term retention via Blob Archive) |
| Restore Testing | Monthly restore test to separate environment |

### DR Drills

| Item | Details |
|------|---------|
| Fault Injection Testing | Monthly execution via Azure Chaos Studio + Azure Load Testing |
| Failover Drills | Quarterly SQL MI Failover Group planned FO + Batch pool startup test in Japan West |
| Regulatory Reporting Deadline Testing | Semi-annual regulatory reporting data generation and submission simulation from DR region |
| Calculation Reproducibility Testing | Quarterly result reproduction testing from past input data |

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: Risk Management Japan East (10.24.0.0/16)
│               ├── snet-batch       (10.24.0.0/22)  — Azure Batch Compute Nodes (/22: up to 1024 nodes)
│               ├── snet-databricks  (10.24.4.0/23)  — Databricks VNet Injection
│               ├── snet-db          (10.24.6.0/24)  — SQL MI Subnet (dedicated delegation)
│               ├── snet-adx         (10.24.7.0/24)  — Azure Data Explorer
│               ├── snet-storage-pe  (10.24.8.0/24)  — Data Lake / NetApp Files PE
│               ├── snet-cosmos-pe   (10.24.9.0/24)  — Cosmos DB Private Endpoint
│               └── snet-pe          (10.24.10.0/24) — Other Private Endpoints
│
└── Peering ──▶ Spoke VNet: Risk Management Japan West (10.25.0.0/16)
                ├── (Same subnet configuration)
                └── ...

NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Hub Firewall only (no direct internet)
- Batch subnet: Allow management communication from Azure Batch service
- Inter-subnet: Allow only minimum required ports
- Market data integration: Allow connectivity to on-premises market data feeds via Hub VNet
```

## Monitoring & Observability

### External Monitoring

| Item | Details |
|------|---------|
| Monitoring Method | Application Insights availability tests (Standard Test) |
| Monitoring Locations | 3+ locations: Japan East, Japan West, Southeast Asia (third region) |
| Test Content | Batch API availability check, SQL MI connectivity check |
| Test Frequency | 5-minute intervals |
| Alert Condition | Alert fires when consecutive failures from 2+ locations |

### Batch Job Monitoring

| Monitoring Item | Tool | Details |
|-----------------|------|---------|
| Job Progress | Azure Batch Metrics + Azure Monitor | Task completion rate, remaining tasks, estimated completion time |
| Compute Node Status | Azure Batch Pool Metrics | Active node count, idle node count, preemption count (Spot VMs) |
| Calculation Time | Azure Monitor custom metrics | VaR calculation: daily completion time, stress test: batch duration |
| Data Pipeline | Data Factory / Databricks Workflows | ETL job success/failure, record count, delay |
| Regulatory Reporting Deadline | Azure Monitor custom alerts | Alert when time remaining until deadline falls below threshold |

### Alerts

| Monitoring Item | Tool | Alert Condition |
|-----------------|------|-----------------|
| VaR Calculation Completion Delay | Azure Monitor | Daily VaR calculation not completed by business hours start |
| Batch Task Failure Rate | Azure Batch Metrics | Failure rate > 5% |
| Spot VM Preemption | Azure Batch Events | Immediate notification on preemption |
| DB CPU Usage | Azure Monitor | > 80% |
| DB Replication Lag | Azure Monitor | > 30 sec |
| Data Lake Storage Capacity | Azure Monitor | Usage > 80% |
| External Monitoring Failure | Application Insights | Failure from 2+ locations |

## Deployment & IaC

| Item | Details |
|------|---------|
| IaC | Infrastructure definition via Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Environment Strategy | Development → UAT → Production (promotion model) |
| Calculation Engine | Stored as Docker container images in ACR (Premium, Geo-Replication) |
| Model Management | Risk model versioning via Azure ML / Git |
| Batch Job Definition | Batch pool definitions and job templates managed via IaC |
| Data Pipeline | Data Factory / Databricks pipeline definitions managed in Git |
| Test Integration | Calculation result regression testing (comparison with past results) integrated into CI/CD pipeline |

## Related Resources

- [High Performance Computing (HPC) on Azure](https://learn.microsoft.com/azure/architecture/topics/high-performance-computing)
- [Azure Batch overview](https://learn.microsoft.com/azure/batch/batch-technical-overview)
- [Azure Batch — Best practices](https://learn.microsoft.com/azure/batch/best-practices)
- [Azure CycleCloud overview](https://learn.microsoft.com/azure/cyclecloud/overview)
- [Azure Data Lake Storage Gen2](https://learn.microsoft.com/azure/storage/blobs/data-lake-storage-introduction)
- [Azure Databricks — Unity Catalog](https://learn.microsoft.com/azure/databricks/data-governance/unity-catalog/)
- [Microsoft Purview data governance](https://learn.microsoft.com/purview/governance-solutions-overview)
- [Azure SQL MI: Failover groups](https://learn.microsoft.com/azure/azure-sql/managed-instance/failover-group-sql-mi)
- [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)
- [Application Insights availability tests](https://learn.microsoft.com/azure/azure-monitor/app/availability)
