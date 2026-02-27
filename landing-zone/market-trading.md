# Market/Trading System Landing Zone

> Azure design guidance for systems handling securities trading, derivatives trading, and foreign exchange trading

## Prerequisites

- This reference architecture targets market/trading systems in securities firms and bank market divisions handling securities trading, derivatives trading, and foreign exchange trading.
- It is designed with a 3-layer structure: front office (order execution / trading), middle office (risk management / trade matching), and back office (settlement / reconciliation / accounting).
- This architecture is designed in compliance with the [Azure Well-Architected Framework Mission-Critical Workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/) guidance.
- Connectivity to on-premises environments, exchanges, and information vendors is assumed to be via private network connectivity using ExpressRoute.
- Risk calculations (VaR, Monte Carlo simulation, etc.) are designed to leverage HPC/GPU computing.

> **Reference**: [Host a Murex MX.3 workload on Azure](https://learn.microsoft.com/industry/financial-services/architecture/murex-mx3-azure-content) — Microsoft's Azure reference architecture for a market system package (Murex MX.3)

## System Overview

| Item | Details |
|------|---------|
| System Name | Market/Trading System |
| Key Functions | Securities trading, derivatives trading, foreign exchange trading, position management, P&L calculation, risk calculation |
| FISC Externality | **May have significant externality** (core business for securities firms, bank market divisions) |
| Criticality | **Tier 1–2 (varies by FSI type: Securities = Tier 1, Bank Market Division = Tier 2)** |
| Processing Characteristics | **Ultra-low latency** (millisecond-level response requirements), high-volume concurrent processing, HPC batch calculations |
| Availability Requirements | 99.99% or higher (during trading hours: TSE 9:00-15:30), 99.95% (outside trading hours) |

## Use Cases

- Targets order management/execution systems (OMS/EMS) for equities, bonds, derivatives, and foreign exchange at securities firms.
- Front office requires **ultra-low latency order execution**, middle office requires **large-scale parallel risk calculations**, and back office requires **settlement reconciliation and position management**.
- Includes **real-time streaming processing** and **time-series analysis** of market data (stock tick data, etc.).
- Risk calculations (VaR, stress testing, Monte Carlo simulation) support both **intraday real-time** and **daily batch** processing.

## FISC Standards Positioning

In securities firms, market systems are classified as "having significant externality" as they support core business operations. In bank market divisions, high security measure levels are also required depending on trading volume and risk exposure.

**Key applicable standards**:
- C-1 to C-3: Security policy and planning (foundation standards + all supplementary standards apply)
- P-1 to P-19: Technical security measures (all items apply)
- P-39 to P-45: Backup (highest level — trade data must not be lost)
- P-71, P-73: DR and contingency plans (including exchange connectivity failover)
- Facility Standards F-1 to F-70: Data center facility standards (all items apply)

**Market system-specific additional requirements**:
- P-5: **Order and trade data tamper prevention** — Cryptographic proof via SQL MI Ledger tables
- P-17, P-18: **Abnormal trading and market manipulation detection** — Monitoring via real-time stream analysis
- P-10: **Trade log integrity assurance** — Audit trail of all orders stored in immutable storage

## Architecture Characteristics

### Front / Middle / Back Office Separation

Market systems are composed of **front / middle / back** 3 layers. Since each layer has different non-functional requirements, they are designed as independent microservices with individual scaling capabilities.

| Office | Key Functions | Non-Functional Requirements | Azure Services |
|--------|--------------|----------------------------|----------------|
| **Front** | Order Management (OMS), Order Execution (EMS), Market Making | Ultra-low latency (< 10ms), high throughput | AKS (Proximity Placement Group) |
| **Middle** | Risk Calculation (VaR), Trade Matching, Position Management | Large-scale parallel computation, burst support | AKS + Azure Batch (HPC) |
| **Back** | Settlement instructions, delivery processing, accounting entries, regulatory reporting | Batch processing, data consistency | AKS / App Service |

### Ultra-Low Latency Design

Front office order execution requires **millisecond-level latency**. The following Azure features are combined to achieve low latency.

| Design Element | Azure Implementation | Effect |
|---------------|---------------------|--------|
| **Proximity Placement Group** | AKS node pools placed in PPG | Minimizes physical distance between VMs to reduce network latency |
| **Accelerated Networking** | High-speed networking via SR-IOV enabled NIC | Eliminates network stack overhead |
| **Premium SSD v2** | IOPS / throughput individually adjustable | Minimizes storage I/O latency |
| **Ultra Disk** | For risk calculation intermediate result writes | Sub-millisecond write latency |
| **KEDA + HPA** | Event-driven scaling based on Event Hubs lag | Auto-scaling linked to market data volume |

> **Reference**: [Proximity placement groups](https://learn.microsoft.com/azure/virtual-machines/co-location) — Placement control for minimizing VM network latency

### HPC / GPU Risk Calculation

Middle office risk calculations (VaR, CVA/DVA, stress testing, Monte Carlo simulation) are computationally intensive and leverage **Azure Batch** HPC clusters.

| Calculation Type | VM Size | Purpose |
|-----------------|---------|---------|
| Monte Carlo VaR | HBv4 (176 vCPU, high-bandwidth memory) | CPU-based large-scale parallel simulation |
| Deep learning pricing | NCv5 / ND H100 v5 (GPU) | Derivatives valuation via neural networks |
| Stress testing | HBv4 + Premium SSD v2 | Batch calculation of thousands of scenarios |
| Daily batch risk calculation | Azure Batch low-priority VMs | Cost-optimized batch processing |

Azure Batch's **auto pool** feature starts HPC nodes only when risk calculation jobs are submitted and automatically deletes them after calculation completion, optimizing costs. Always-on pools are used for intraday real-time VaR calculations, and temporary pools with low-priority VMs are used for daily batch processing.

### Market Data Platform

To process high-volume tick data from exchanges and information vendors (Bloomberg, Refinitiv, etc.), a dedicated market data platform combining **Event Hubs Dedicated** and **Azure Data Explorer** is built.

```
Exchanges / Information Vendors
        │ ExpressRoute (Private Network)
        ▼
┌─────────────────────────────┐
│ Event Hubs Dedicated         │
│ (Capacity Unit × N)          │
│ Millions of events/sec       │
│ ingestion capacity            │
└──────────┬──────────────────┘
           │
     ┌─────┼─────────┐
     ▼     ▼         ▼
 ┌──────┐ ┌──────┐ ┌──────────────────┐
 │ AKS  │ │ ADX  │ │ Blob Storage     │
 │ OMS  │ │ Time │ │ (Capture/Archive)│
 │ EMS  │ │Series│ │ Long-term storage │
 └──────┘ │Analyt│ └──────────────────┘
          └──────┘
```

- **Event Hubs Dedicated**: Ensures stable throughput unaffected by other tenants via dedicated cluster. Scales by Capacity Unit
- **Azure Data Explorer (ADX)**: Executes real-time time-series analysis of tick data (moving averages, volume profiles, anomaly detection)
- **Event Hubs Capture**: Auto-archives all tick data to Blob Storage (WORM policy) for regulatory-compliant long-term retention

> **Reference**: [Azure Event Hubs — Dedicated tier](https://learn.microsoft.com/azure/event-hubs/event-hubs-dedicated-overview) — Dedicated cluster with millions of events/sec processing capacity

### Order and Trade Tamper Prevention

For order and trade data tamper prevention required by financial regulations (FIEA / FISC P-5), **Azure SQL MI Ledger table** functionality is utilized.

- **Append-Only Ledger table**: Records order logs and trade logs in append-only tables, detecting tampering via cryptographic hash chains
- **Digest management**: Stores digests externally in Azure Confidential Ledger or immutable Blob Storage, enabling independent verification
- **Audit verification**: Cryptographically verifies data integrity at any time via the `sp_verify_database_ledger` stored procedure

> **Reference**: [Ledger overview](https://learn.microsoft.com/sql/relational-databases/security/ledger/ledger-overview) — Tamper prevention feature for SQL Server / Azure SQL

### Position Management (Cosmos DB)

**Cosmos DB** is adopted for real-time position management (holdings, unrealized P&L, risk exposure). Unlike SQL MI (ACID transactions), it is optimized for frequently updated aggregate data such as positions.

| Design Item | Details |
|-------------|---------|
| Consistency Level | **Strong Consistency** (strong consistency required for position management) |
| Partition Key | Security code + Account ID |
| Global Table | 2-region configuration: Japan East (write) + Japan West (read) |
| During Failover | Automatic failover to Japan West (write region switch) |
| Change Feed | Cosmos DB Change Feed → Event Hubs → Risk calculation pipeline |

The Cosmos DB **Change Feed** is used as a trigger to propagate position changes in real-time to the risk calculation pipeline. This enables an **event-driven** flow from trade execution → position update → risk recalculation.

### Exchange and Information Vendor Connectivity

Connectivity to exchanges (TSE arrowhead, OSE J-GATE, etc.) and information vendors (Bloomberg, Refinitiv, etc.) uses **ExpressRoute** private network connectivity.

| Destination | Connectivity Method | Redundancy Configuration |
|-------------|--------------------|--------------------------| 
| TSE arrowhead | Via ExpressRoute (dedicated line) proximity provider | 2 circuits (different peering locations) |
| OSE J-GATE | Via ExpressRoute | 2 circuits |
| Bloomberg Terminal | Via ExpressRoute BPIPE | 2 circuits |
| Refinitiv Eikon | Via ExpressRoute | 2 circuits |
| JSCC (Clearing) | Via ExpressRoute | 2 circuits |

## Architecture Diagram

### Overall Architecture (Multi-Location × Multi-Region)

```
┌──────────────────────────┐
│  On-Premises DC            │
│  ┌────────────────────┐  │
│  │ Existing Systems /    │  │
│  │ Exchange Connectivity │  │
│  │ arrowhead / J-GATE  │  │
│  │ Bloomberg / Refinitiv│  │
│  └─────────┬──────────┘  │
└────────────┼─────────────┘
             │ ExpressRoute (2 redundant circuits)
             │ *Different peering locations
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
│  │ Japan East Region (Primary) │    │ Japan West Region (DR)      │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ APIM (Premium)        │ │    │ │ APIM (Premium)         │ │ │
│  │ │ Internal VNet Integ.  │ │    │ │ (Standby)              │ │ │
│  │ └──────────┬────────────┘ │    │ └──────────┬─────────────┘ │ │
│  │            │               │    │            │                │ │
│  │ ┌──────────▼────────────┐ │    │ ┌──────────▼─────────────┐ │ │
│  │ │ AKS Private Cluster   │ │    │ │ AKS Private Cluster    │ │ │
│  │ │ (Availability Zones x3)│ │    │ │ (Warm Standby)         │ │ │
│  │ │ ┌──────┐ ┌──────┐    │ │    │ │ ┌──────┐ ┌──────┐     │ │ │
│  │ │ │Front │ │Middle│    │ │    │ │ │Front │ │Middle│     │ │ │
│  │ │ │Office│ │Office│    │ │    │ │ │Office│ │Office│     │ │ │
│  │ │ │(PPG) │ │      │    │ │    │ │ │(PPG) │ │      │     │ │ │
│  │ │ └──────┘ └──────┘    │ │    │ │ └──────┘ └──────┘     │ │ │
│  │ │ ┌──────┐              │ │    │ │ ┌──────┐              │ │ │
│  │ │ │Back  │              │ │    │ │ │Back  │              │ │ │
│  │ │ │Office│              │ │    │ │ │Office│              │ │ │
│  │ │ └──────┘              │ │    │ │ └──────┘              │ │ │
│  │ └──────────┬────────────┘ │    │ └──────────┬─────────────┘ │ │
│  │            │               │    │            │                │ │
│  │ ┌──────────▼────────────┐ │    │ ┌──────────▼─────────────┐ │ │
│  │ │ Azure SQL MI          │ │Async│ │ Azure SQL MI           │ │ │
│  │ │ Business Critical     │ │─────▶│ │ (Failover Group)       │ │ │
│  │ │ + Ledger Tables       │ │    │ │ + Ledger Tables        │ │ │
│  │ │ (Intra-AZ Sync)       │ │    │ │                        │ │ │
│  │ └──────────────────────┘  │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Cosmos DB             │ │Glob-│ │ Cosmos DB              │ │ │
│  │ │ (Position Management/ │ │al   │ │ (Global                │ │ │
│  │ │  Session Management)  │ │Table│ │  Table)                │ │ │
│  │ │ Strong Consistency    │ │     │ │                        │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Event Hubs Dedicated  │ │    │ │ Event Hubs Dedicated   │ │ │
│  │ │ (Market Data)         │ │    │ │ (Geo-DR Pair)          │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Azure Data Explorer   │ │    │ │ Azure Data Explorer    │ │ │
│  │ │ (Time-Series Analysis)│ │    │ │ (Replica)              │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Azure Batch (HPC)    │ │    │ │ Azure Batch (HPC)      │ │ │
│  │ │ HBv4 / NCv5          │ │    │ │ (Standby Pool)         │ │ │
│  │ │ (Risk Calculation)    │ │    │ │                        │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Key Vault Managed HSM│ │    │ │ Key Vault Managed HSM  │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  └───────────────────────────┘    └────────────────────────────┘ │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │ Shared Services                                             │  │
│  │ ┌──────────────┐ ┌──────────────┐ ┌─────────────────────┐ │  │
│  │ │ Log Analytics │ │ Sentinel     │ │ Defender for Cloud  │ │  │
│  │ │ Workspace    │ │(Abnormal     │ │                     │ │  │
│  │ │              │ │Trading Det.) │ │                     │ │  │
│  │ └──────────────┘ └──────────────┘ └─────────────────────┘ │  │
│  └────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Computing

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Front Office (OMS/EMS) | AKS Private Cluster (PPG) | Availability Zones x3, Accelerated Networking | Ultra-low latency order execution |
| Middle Office (Risk Calculation) | AKS + Azure Batch | HBv4 / NCv5 VMs, auto pool | Large-scale parallel VaR and Monte Carlo calculations |
| Back Office (Settlement/Reconciliation) | AKS Private Cluster | Availability Zones x3 | Batch processing and settlement instructions |
| API Gateway | APIM (Premium, Internal VNet) | Japan East/West x2 | Internal API integration and rate control |

### Databases

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Trade DB (Transactions) | Azure SQL MI Business Critical | Failover Group (East/West), Ledger Tables | ACID guarantee + tamper prevention |
| Position DB (Real-time) | Cosmos DB (Strong Consistency) | Global Table (East/West), Change Feed | Real-time position management |
| Time-Series DB (Market Data) | Azure Data Explorer | Hot cache 30 days, cold 7 years | High-speed tick data query and analysis |

### Storage & Messaging

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Market Data Stream | Event Hubs Dedicated | Capacity Unit × N, Capture enabled | Stable processing of millions of events/sec |
| Inter-Service Async Integration | Service Bus Premium | Geo-DR, session feature | Order → trade → settlement sequence guarantee |
| Tick Data Archive | Blob Storage (RA-GRS) | WORM policy, immutable storage | Regulatory-compliant long-term retention |
| Risk Calculation Intermediate Data | Blob Storage (ZRS) + Ultra Disk | Batch task I/O | High-speed I/O for HPC jobs |

### Security

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Encryption Key Management | Key Vault Managed HSM | FIPS 140-2 Level 3 | Protection of TDE CMK and application encryption keys |
| Trade Tamper Prevention | SQL MI Ledger Tables | Append-Only + external digest storage | Cryptographic tamper detection |
| Abnormal Trading Detection | Microsoft Sentinel | Custom analytics rules + Stream Analytics | Market manipulation and insider trading detection |
| Privileged Access Management | Entra PIM + Break-Glass | JIT (Just-In-Time) access | FISC P-25 compliant |
| Network Protection | Azure Firewall Premium | IDS/IPS + TLS inspection | FISC P-14 compliant |

## Availability & DR Design

### Target Values

| Metric | During Trading Hours (9:00-15:30) | Outside Trading Hours |
|--------|-----------------------------------|----------------------|
| **Availability** | 99.99% | 99.95% |
| **RTO** | < 5 min | < 30 min |
| **RPO** | 0 (trade data loss is unacceptable) | < 5 sec |

### Response by Failure Level

| Failure Level | Event | Response | RTO |
|--------------|-------|----------|-----|
| Level 1 | Single component failure | AKS Pod auto-restart, SQL MI intra-AZ FO | < 30 sec |
| Level 2 | Availability zone failure | AKS traffic migration to alternate AZ, SQL MI sync replica FO | < 2 min |
| Level 3 | Region failure | Automated Runbook switch to Japan West (see flow below) | < 5 min |
| Level 4 | Large-scale disaster | Coordinated with exchange contingency, exchange connectivity DR switch | Per exchange instructions |

### Region Failover Automation Flow

```
┌──────────────────────────────────────────┐
│  Step 1: Failure Detection                │
│    External monitoring (3 locations)      │
│    detects Japan East region failure      │
│    → Azure Monitor alert fires            │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 2: Automated Decision               │
│    Azure Automation Runbook               │
│    (executed in Japan West)               │
│    *Decision made from location           │
│     unaffected by primary failure         │
│    → Multi-source failure consensus       │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 3: New Order Intake Suspension      │
│    (Application Quiesce)                  │
│    APIM policy returns 503 for new orders │
│    *Wait for in-flight orders             │
│     to complete (max 30 sec)              │
│    *Exchange orders: Cancel-On-Disconnect │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 4: Data Layer Failover              │
│    SQL MI Failover Group                  │
│    → Japan West promotion                 │
│    Cosmos DB → Write region switch         │
│    Event Hubs → Geo-DR failover            │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 5: Exchange Connectivity Switch     │
│    Switch ExpressRoute path to            │
│    Japan West side                        │
│    Re-establish exchange session           │
│    (arrowhead FIX reconnect)              │
│    *Follow exchange-side contingency       │
│     procedures                            │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 6: Position Consistency Verification│
│    Reconciliation check between           │
│    Cosmos DB positions and SQL MI trades  │
│    (automated reconciliation)             │
│    → If inconsistency detected, suspend   │
│      trading for affected securities      │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 7: Order Intake Resumption          │
│    Release quiesce on Japan West APIM     │
│    → External monitoring and health       │
│      check of Japan West environment      │
│    → Switch completion notification       │
│      (exchange, customers, internal)      │
└──────────────────────────────────────────┘
```

> **Design Point**: A market system-specific consideration is the exchange connectivity switch in Step 5. Re-establishing FIX sessions with exchanges (arrowhead, etc.) requires coordination with exchange-side contingency procedures, and switch procedures must be pre-agreed with the exchange. Additionally, Step 3 ensures in-flight orders are safely processed to completion or cancelled before the switch.

### Backup & Ransomware Protection

| Item | Design |
|------|--------|
| Backup | Azure Backup (GRS) + SQL MI PITR (up to 35 days) |
| Immutable Vault | Azure Backup Immutable Vault (compliance mode) |
| Vault Lock | Once locked, data cannot be deleted or modified until retention period ends |
| Tick Data Retention | Blob Storage (RA-GRS) + Immutable (WORM) policy (regulatory requirement: 7-year retention) |
| Ledger Digest | Externally stored in Azure Confidential Ledger (for independent tamper detection verification) |
| Restore Testing | Monthly restore test to separate environment |

> **Note**: In case data is encrypted and rendered unusable by ransomware, recovery is performed from immutable backups. Creating a vault lock in compliance mode makes it immutable, preventing data deletion or modification until the data retention period expires.

### DR Drills

| Item | Details |
|------|---------|
| Fault Injection Testing | Monthly execution via Azure Chaos Studio + Azure Load Testing |
| Failover Drills | Quarterly planned failover of Failover Group |
| Exchange Connectivity Switch Drills | Annual switch drill coordinated with exchange contingency tests |
| Position Consistency Verification | Verification of reconciliation process after failover |
| Drill Environment | Conducted in production-equivalent E2E verification environment (to avoid production risk) |
| Load Testing Integration | Verification of failure scenarios during high market load (equivalent to market open/close) |

> **Reference**: [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: Market System Japan East (10.8.0.0/16)
│               ├── snet-apim      (10.8.0.0/24)  — API Management
│               ├── snet-front     (10.8.1.0/24)  — AKS Front Office (PPG)
│               ├── snet-middle    (10.8.2.0/24)  — AKS Middle Office
│               ├── snet-back      (10.8.3.0/24)  — AKS Back Office
│               ├── snet-db        (10.8.4.0/24)  — SQL MI Subnet (dedicated delegation)
│               ├── snet-cosmos    (10.8.5.0/24)  — Cosmos DB Private Endpoint
│               ├── snet-batch     (10.8.6.0/23)  — Azure Batch HPC Nodes (/23 for expansion)
│               ├── snet-adx       (10.8.8.0/24)  — Azure Data Explorer
│               ├── snet-msg       (10.8.9.0/24)  — Event Hubs / Service Bus PE
│               ├── snet-pe        (10.8.10.0/24) — Other Private Endpoints
│               └── snet-exchange  (10.8.11.0/24) — Exchange Connectivity NVA

│
└── Peering ──▶ Spoke VNet: Market System Japan West (10.9.0.0/16)
                ├── (Same subnet configuration)
                └── ...

NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Hub Firewall only (no direct internet)
- snet-front: Allow low-latency communication between VMs within PPG
- snet-batch: Allow MPI communication between Batch nodes (for HPC workloads)
- snet-exchange: Dedicated NSG rules for exchange connectivity (source IP restriction)
- SQL MI subnet: SQL MI-specific NSG rules applied
```

## Monitoring & Observability

### External Monitoring

| Item | Details |
|------|---------|
| Monitoring Method | Application Insights availability tests (Standard Test) |
| Monitoring Locations | 3+ locations: Japan East, Japan West, Southeast Asia (third region) |
| Test Content | Synthetic order inquiries to market system APIs (balance inquiry, order status check, etc.) |
| Test Frequency | 1-minute intervals (during trading hours), 5-minute intervals (outside trading hours) |
| Alert Condition | Alert fires when consecutive failures from 2+ locations |

> **Design Point**: External monitoring from both the primary region and monitoring region (third region) enables independent detection of region failures. Monitoring frequency is increased during trading hours to prioritize early failure detection.

### Microservice Observability

| Component | Tool | Purpose |
|-----------|------|---------|
| Distributed Tracing | Application Insights + OpenTelemetry | E2E trace and latency analysis from order → trade → settlement |
| Service Map | Application Insights Application Map | Front/middle/back office dependency and bottleneck visualization |
| Metrics Collection | Azure Monitor + Prometheus (AKS) | Real-time monitoring of CPU, memory, order processing count, latency |
| Log Aggregation | Log Analytics Workspace | Integrated log analysis across all components |
| HPC Job Monitoring | Azure Batch diagnostic logs + custom metrics | Risk calculation job progress, completion time, failure rate |
| SIEM | Microsoft Sentinel | Abnormal trading pattern detection, market manipulation monitoring, security event correlation analysis |

> OpenTelemetry Collector is deployed as a sidecar container on each AKS Pod, enabling distributed tracing without application code changes. Visualization of order E2E latency (order receipt → exchange submission → trade receipt → position reflection) is operationally critical for market systems.

### Alerts

| Monitoring Item | Tool | Alert Condition |
|-----------------|------|-----------------|
| Order Processing Latency | Application Insights | P99 > 10ms (front office) |
| Risk Calculation Completion Time | Azure Batch metrics | Daily VaR calculation not completed by T+0 15:45 |
| Position Inconsistency | Custom metrics | Discrepancy detected between trade totals and position balance |
| Market Data Delay | Event Hubs metrics | IncomingMessages interrupted > 5 sec |
| DB CPU Usage | Azure Monitor | > 80% |
| DB Replication Lag | Azure Monitor (replication_lag_sec) | > 1 sec |
| Failover Event | Azure SQL MI diagnostic logs | Immediate notification on FO occurrence |
| External Monitoring Failure | Application Insights availability tests | Failure from 2+ locations |
| Abnormal Trading Pattern | Microsoft Sentinel | Detection of rapid bulk orders, spoofing, wash trading |

## Deployment & IaC

| Item | Details |
|------|---------|
| IaC | Infrastructure definition via Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Environment Strategy | Development → Staging → Production (promotion model) |
| Test Integration | Azure Load Testing + Chaos Studio integrated into CI/CD pipeline |
| Container Images | Azure Container Registry (Premium, Geo-Replication) |
| GitOps | AKS + Flux v2 for declarative deployment |
| HPC Job Definition | Azure Batch job definitions managed via IaC (pool configuration, VM size, auto-scale settings) |

## Related Resources

- [Azure Well-Architected Framework: Mission-Critical Workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/)
- [Host a Murex MX.3 workload on Azure using Oracle](https://learn.microsoft.com/industry/financial-services/architecture/murex-mx3-azure-content)
- [Host a Murex MX.3 workload on Azure using SQL](https://learn.microsoft.com/industry/financial-services/architecture/murex-mx3-sql-content)
- [Proximity placement groups](https://learn.microsoft.com/azure/virtual-machines/co-location)
- [Azure Event Hubs — Dedicated tier](https://learn.microsoft.com/azure/event-hubs/event-hubs-dedicated-overview)
- [Azure Data Explorer overview](https://learn.microsoft.com/azure/data-explorer/data-explorer-overview)
- [Ledger overview (SQL Server / Azure SQL)](https://learn.microsoft.com/sql/relational-databases/security/ledger/ledger-overview)
- [Azure SQL MI: Failover groups](https://learn.microsoft.com/azure/azure-sql/managed-instance/failover-group-sql-mi)
- [Azure Batch HPC solutions](https://learn.microsoft.com/azure/batch/batch-technical-overview)
- [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)
- [Application Insights availability tests](https://learn.microsoft.com/azure/azure-monitor/app/availability)
