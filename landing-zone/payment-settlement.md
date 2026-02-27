# FX/Payment/Settlement System Landing Zone

> Azure Design Guidance for Systems Handling Domestic FX, Foreign Exchange, and Payment/Settlement

## Prerequisites

- This reference architecture targets FX/payment/settlement systems that handle domestic foreign exchange (transfers/remittances), foreign exchange, and payment/settlement operations at banks. For core banking (deposit account management, etc.), please refer to [core-banking.md](core-banking.md).
- This architecture is designed in compliance with the [Azure Well-Architected Framework Mission-Critical Workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/) guidance.
- Connectivity to external parties (Zengin Net, BOJ-NET, SWIFT, etc.) is assumed to use Private Network connectivity via ExpressRoute or dedicated lines.
- The SWIFT connectivity environment complies with the [SWIFT Alliance Connect Virtual on Azure](https://learn.microsoft.com/industry/financial-services/architecture/swift-on-azure-vsrx-content) reference architecture.

## System Overview

| Item | Details |
|------|------|
| System Name | FX/Payment/Settlement System |
| Primary Functions | Domestic FX (transfers/remittances), foreign exchange, payment/settlement, direct debit |
| FISC External Impact | **Has significant external impact** — Risk of propagation across the entire financial system |
| Criticality | **Tier 1 (Highest)** |
| Processing Characteristics | Real-time processing (originating/receiving) + Batch processing (Zengin files, etc.) |
| Availability Requirements | 99.99% or higher (annual downtime within 52 minutes) |
| External Connectivity | Zengin Net, BOJ-NET, SWIFT, CAFIS |

## Use Cases

- This architecture targets domestic FX systems (originating/receiving) that handle inter-bank transfers and remittances.
- It includes foreign exchange remittance and international settlement processing via SWIFT.
- It includes fund settlement and government bond settlement through BOJ-NET.
- The configuration presented in this reference architecture is also applicable to other financial messaging processing as a real-time messaging processing platform requiring high availability, data consistency, and idempotency.

## Positioning Under FISC Security Standards

FX systems are explicitly cited in FISC Security Standards as a representative example of "systems with significant external impact." Failures can broadly affect other financial institutions and their customers, potentially causing economic losses to society as a whole.

**Primary applicable standards**:
- C-1 to C-3: Safety policy and planning (all base and supplementary standards apply)
- P-1 to P-19: Technical safety measures (all items apply)
- P-4, P-13: Message encryption and signing (addressed by Payment HSM)
- P-39 to P-45: Backup (highest level)
- P-71, P-73: DR and contingency plans (highest level)
- F-1 to F-70: Data center facility standards (all items apply)

## Architecture Characteristics

### Multi-Region Warm Standby Configuration

Considering latency requirements and message consistency/ordering guarantees for FX/payment/settlement systems, a **warm standby configuration** is adopted. All processing is performed in the primary region (Japan East), while the secondary region (Japan West) remains in an always-on standby state.

### Multi-Location Connectivity (External Connectivity Gateway)

FX/payment/settlement systems require connectivity to multiple external networks. Connectivity to Zengin Net, BOJ-NET, and other networks is established through external connectivity gateways installed in on-premises data centers, with ExpressRoute (redundant 2+ circuits, different peering locations) used for connectivity to the Azure environment.

### SWIFT Connectivity Environment

SWIFT connectivity deploys **SWIFT Alliance Connect Virtual (vSRX)** on Azure in a high-availability configuration (2 nodes, different availability zones) to achieve secure connectivity to SWIFTNet. It is isolated in a dedicated subscription compliant with SWIFT CSP-CSCF (Customer Security Programme - Customer Security Controls Framework).

### Message Processing Patterns

FX message processing manages distributed transactions using the **Saga pattern** (orchestration approach). A **unique ID** is assigned to every message, ensuring **idempotency** to prevent duplicate processing during failure retries and resends.

- **Originating Processing**: Transfer request acceptance → Credit check → Message generation/signing → External transmission → Result posting
- **Receiving Processing**: Message reception → Format validation → Credit processing → Result notification

### Message Format Conversion

Conversion between different message formats such as Zengin format, SWIFT MT/MX (ISO 20022), and BOJ-NET messages is achieved using **Azure Logic Apps** SWIFT connectors or **Azure Functions**.

> **Reference**: [SWIFT Alliance Connect Virtual on Azure](https://learn.microsoft.com/industry/financial-services/architecture/swift-on-azure-vsrx-content) — SWIFT connectivity reference architecture on Azure

## Architecture Diagram

### Overall Architecture (Multi-Location × Multi-Region)

```
┌──────────────────────────────────┐
│  On-Premises DC                    │
│  ┌────────────────────────────┐   │
│  │  External Connectivity GW    │   │
│  │  ├── Zengin Net Connection  │   │
│  │  ├── BOJ-NET               │   │
│  │  └── CAFIS Connection      │   │
│  └──────────┬─────────────────┘   │
└─────────────┼─────────────────────┘
              │ ExpressRoute (Redundant 2 circuits)
              │ *Different peering locations
┌─────────────┼───────────────────────────────────────────────────┐
│ Azure       │                                                   │
│  ┌──────────▼─────────┐                                         │
│  │  Hub VNet            │                                         │
│  │  Azure Firewall      │                                         │
│  │  ExpressRoute GW     │                                         │
│  └──┬───────────┬──────┘                                         │
│     │ Peering   │ Peering                                         │
│     ▼           ▼                                                 │
│  ┌───────────────────────────┐    ┌────────────────────────────┐  │
│  │ Japan East (Primary)       │    │ Japan West (DR)             │  │
│  │                           │    │                            │  │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │  │
│  │ │ APIM (Premium)        │ │    │ │ APIM (Premium)         │ │  │
│  │ │ Internal VNet Integ.  │ │    │ │ (Standby)              │ │  │
│  │ └──────────┬────────────┘ │    │ └──────────┬─────────────┘ │  │
│  │            │               │    │            │                │  │
│  │ ┌──────────▼────────────┐ │    │ ┌──────────▼─────────────┐ │  │
│  │ │ AKS Private Cluster   │ │    │ │ AKS Private Cluster    │ │  │
│  │ │ (Availability Zones x3)│ │    │ │ (Warm Standby)         │ │  │
│  │ │ ┌──────┐ ┌──────┐    │ │    │ │ ┌──────┐ ┌──────┐     │ │  │
│  │ │ │Orig. │ │Recv. │    │ │    │ │ │Orig. │ │Recv. │     │ │  │
│  │ │ │Proc. │ │Proc. │    │ │    │ │ │Proc. │ │Proc. │     │ │  │
│  │ │ └──────┘ └──────┘    │ │    │ │ └──────┘ └──────┘     │ │  │
│  │ │ ┌──────┐ ┌──────┐    │ │    │ │ ┌──────┐ ┌──────┐     │ │  │
│  │ │ │Msg.  │ │Post- │    │ │    │ │ │Msg.  │ │Post- │     │ │  │
│  │ │ │Conv. │ │ing   │    │ │    │ │ │Conv. │ │ing   │     │ │  │
│  │ │ └──────┘ └──────┘    │ │    │ │ └──────┘ └──────┘     │ │  │
│  │ └──────────┬────────────┘ │    │ └──────────┬─────────────┘ │  │
│  │            │               │    │            │                │  │
│  │ ┌──────────▼────────────┐ │    │ ┌──────────▼─────────────┐ │  │
│  │ │ Azure SQL MI          │ │Async│ │ Azure SQL MI           │ │  │
│  │ │ Business Critical     │ │─────▶│ │ (Failover Group)       │ │  │
│  │ │ (FX Ledger DB)        │ │    │ │                        │ │  │
│  │ └──────────────────────┘  │    │ └────────────────────────┘ │  │
│  │                           │    │                            │  │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │  │
│  │ │ Cosmos DB             │ │Glo-│ │ Cosmos DB              │ │  │
│  │ │ (Message State Mgmt/  │ │bal │ │ (Global                │ │  │
│  │ │  Idempotency Key Mgmt)│ │Tab-│ │  Tables)               │ │  │
│  │ └───────────────────────┘ │le  │ └────────────────────────┘ │  │
│  │                           │    │                            │  │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │  │
│  │ │ Service Bus Premium   │ │    │ │ Service Bus Premium    │ │  │
│  │ │ (Geo-DR / Sessions)   │ │    │ │ (Geo-DR Pair)          │ │  │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │  │
│  │                           │    │                            │  │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │  │
│  │ │ Event Hubs            │ │    │ │ Event Hubs             │ │  │
│  │ │ (Transaction Event    │ │    │ │ (Geo-DR Pair)          │ │  │
│  │ │  Stream)              │ │    │ │                        │ │  │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │  │
│  │                           │    │                            │  │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │  │
│  │ │ Azure Payment HSM     │ │    │ │ Azure Payment HSM      │ │  │
│  │ │ (Thales payShield 10K)│ │    │ │ (HA Pair)              │ │  │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │  │
│  │                           │    │                            │  │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │  │
│  │ │ Key Vault Managed HSM │ │    │ │ Key Vault Managed HSM  │ │  │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │  │
│  │                           │    │                            │  │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │  │
│  │ │ Redis Enterprise      │ │    │ │ Redis Enterprise       │ │  │
│  │ │ (Active Geo-Rep)      │ │    │ │ (Active Geo-Rep)       │ │  │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │  │
│  └───────────────────────────┘    └────────────────────────────┘  │
│                                                                   │
│  ┌──────────────────────────────────────────────────┐             │
│  │  SWIFT Dedicated Subscription (CSP-CSCF Compliant) │             │
│  │  ┌─────────────────────┐  ┌────────────────────┐ │             │
│  │  │ Alliance Connect    │  │ Alliance Access /  │ │             │
│  │  │ Virtual (vSRX HA)   │  │ Alliance Lite2     │ │             │
│  │  │ (2 Nodes, Diff. AZs)│  │                    │ │             │
│  │  └─────────────────────┘  └────────────────────┘ │             │
│  └──────────────────────────────────────────────────┘             │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐     │
│  │                 Monitoring/Automation (Global)               │     │
│  │  Log Analytics Workspace | Application Insights           │     │
│  │  Azure Monitor (Synthetic Monitoring) | Microsoft Sentinel│     │
│  │  Azure Automation (FO Automation) | Azure Chaos Studio    │     │
│  └──────────────────────────────────────────────────────────┘     │
└───────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Compute

| Component | Azure Service | Configuration | Rationale |
|-------------|-------------|------|------|
| FX Processing Engine | AKS (Private Cluster) | 3 Availability Zones, dedicated node pools | Real-time processing, microservices support, KEDA event-driven scaling |
| Batch Processing | Azure Batch / AKS Job | Dedicated pools | Zengin file processing, daily batch processing |
| Message Format Conversion | Azure Functions (Premium) / Logic Apps | VNet integrated | Message conversion between Zengin ⇔ SWIFT MT/MX (ISO 20022), etc. Leveraging Logic Apps SWIFT connectors |
| API Gateway | Azure API Management (Premium) | Internal VNet integration, Availability Zones | API management, rate limiting, backend protection |

### Databases

| Component | Azure Service | Configuration | Rationale |
|-------------|-------------|------|------|
| FX Ledger DB | Azure SQL MI Business Critical | Availability Zones + Failover Group | ACID guarantees, 99.99% SLA, AZ synchronous replication |
| Message State Management DB | Azure Cosmos DB (NoSQL) | Global Tables (Multi-Region) | Message processing state and idempotency key management. No DB switchover needed during region failover |
| Cache | Azure Cache for Redis Enterprise | Active Geo-Replication, Availability Zones | Message cache, session management |

> **DB Configuration Design Intent**: The FX ledger DB (SQL MI) is optimized for transaction posting processing (ACID properties), while the message state management DB (Cosmos DB) is used for managing message processing states and idempotency keys (unique IDs). With Cosmos DB Global Tables, the idempotency check infrastructure continues without switchover operations during region failover, reliably preventing duplicate processing.

### Messaging & Storage

| Component | Azure Service | Configuration | Rationale |
|-------------|-------------|------|------|
| Message Queue | Azure Service Bus Premium | Availability Zones + Geo-DR + Sessions | Message **ordering guarantees**, **duplicate detection**, transaction sessions |
| Event Stream | Azure Event Hubs | Availability Zones + Geo-DR | Transaction event stream processing, audit logs, KEDA integration |
| File Storage | Azure Blob Storage (ZRS) | Zone Redundant | Zengin batch files, reports |
| Audit Log Storage | Azure Blob Storage (RA-GRS) | Immutable (WORM) Policy | Statutory retention period compliance for all transaction messages (immutable storage) |

### Security

| Component | Azure Service | FISC Standard |
|-------------|-------------|---------|
| Payment HSM | Azure Payment HSM (Thales payShield 10K) | P-4, P-13 (PCI PTS HSM v3 / FIPS 140-2 Level 3 compliant) |
| Encryption Key Management | Azure Key Vault Managed HSM | P-13 (FIPS 140-2 Level 3) |
| DB Encryption | TDE + Customer Managed Key (CMK) | P-3 (Stored Data Protection) |
| Message Encryption/Signing | Message signing and encryption via Azure Payment HSM | P-4 (Transmitted Data Protection) |
| Network Isolation | Private Endpoint + NSG | P-15 (Connected Device Minimization) |
| WAF | Azure Front Door WAF | P-14 (Unauthorized Intrusion Prevention) |
| DDoS | Azure DDoS Protection Standard | P-14 (Unauthorized Intrusion Prevention) |
| Container Security | Microsoft Defender for Containers | P-14 (Container Image Vulnerability Scanning) |
| SWIFT CSP-CSCF | Azure Policy (SWIFT CSP-CSCF Policy Set) | SWIFT security requirements compliance |

> **Azure Payment HSM**: [Azure Payment HSM](https://learn.microsoft.com/azure/payment-hsm/overview) is adopted as a dedicated HSM for payment transactions. It is a BareMetal service based on Thales payShield 10K, directly connected to the customer's VNet with sole customer management control. It is used for cryptographic processing including PIN verification, card authentication, and message signing.

### External Connectivity

| Destination | Connectivity Method | Azure Service | Notes |
|-------|---------|-------------|------|
| Zengin Net | Dedicated Line → ExpressRoute | ExpressRoute + NVA | Via on-premises external connectivity GW |
| BOJ-NET | Dedicated Line → ExpressRoute | ExpressRoute Private Peering | Via on-premises external connectivity GW |
| SWIFT | SWIFTNet (MVSIPN) | Alliance Connect Virtual (vSRX) on Azure | Deployed directly on Azure. Dedicated subscription compliant with CSP-CSCF |
| CAFIS | Dedicated Line → ExpressRoute | ExpressRoute | Via on-premises external connectivity GW |

> **SWIFT on Azure Design Points**: SWIFT components are isolated in a **dedicated subscription** for CSP-CSCF compliance. Alliance Connect Virtual is deployed across 2 nodes in different availability zones, achieving high availability through HA VM monitoring and route table control.

## Availability & DR Design

### Target Values

| Requirement | Design |
|------|------|
| **RTO** | < 5 min (AZ automatic FO) / < 5 min (cross-region automatic switchover *with the automation flow described below) |
| **RPO** | ≈ 0 (AZ synchronous replication) / < 5 sec (cross-region asynchronous replication) |

> **Note on RPO**: Failover Groups use asynchronous replication across regions, which typically replicates within 1 second; however, replication lag during disaster recovery requires consideration based on business requirements. Due to the nature of FX messages, the **handling of in-flight messages** (compensating transactions, manual reconciliation, etc.) when unsynchronized data exists must be designed in advance.

### Response by Failure Level

| Failure Level | Response Method | RTO | RPO |
|-----------|---------|-----|-----|
| Single Node Failure | AKS Self-Healing / SQL MI AZ Automatic FO | < 1 min | 0 |
| Availability Zone Failure | SQL MI Business Critical AZ Automatic FO + AKS Multi-AZ | < 5 min | 0 |
| Region Failure | Automatic switchover flow (described below) to Japan West | < 5 min | < 5 sec |
| Ransomware/Data Destruction | Restore from immutable backup | Business decision | Depends on PITR settings |

### Region Switchover Automation Flow

Region switchover automates a series of steps including **application quiescing to ensure message integrity** via **Azure Automation Runbook**. To ensure reliable execution, the automation logic runs in the **unaffected secondary region (Japan West)**.

```
┌─ Synthetic Monitoring (from Japan East + Japan West + 3rd Region) ──┐
│  Application Insights Availability Tests                              │
│  (Synthetic FX API transactions from multiple locations)              │
└──────────────────┬────────────────────────────────────────────────────┘
                   │ Anomaly detection (multiple location failures)
                   ▼
┌──────────────────────────────────────────────┐
│  Azure Monitor Alert → Action Group           │
│  *Fires on 2+ location monitoring failures    │
└──────────────────┬───────────────────────────┘
                   │
                   ▼
┌──────────────────────────────────────────────┐
│  Azure Automation Runbook (runs in           │
│  Japan West)                                 │
│                                              │
│  Step 1: Application Quiescing               │
│    → Block inbound message reception via APIM│
│    → Wait for in-flight messages to complete │
│    → Verify Service Bus queue drain          │
│                                              │
│  Step 2: Data Synchronization Check          │
│    → Verify SQL MI replication_lag_sec       │
│    → Verify Cosmos DB replication state      │
│    → Forced FO decision if unsync'd messages │
│    → Record in-flight message list           │
│      (for reconciliation)                    │
│                                              │
│  Step 3: SQL MI Failover Group Switchover    │
│    → Planned failover or forced FO           │
│    *Cosmos DB Global Tables require no       │
│     switchover                               │
│                                              │
│  Step 4: Messaging Infrastructure Switchover │
│    → Service Bus Geo-DR failover             │
│    → Event Hubs Geo-DR failover              │
│                                              │
│  Step 5: Application Switchover              │
│    → Promote Japan West AKS cluster to       │
│      production                              │
│    → Release APIM quiescing (Japan West)     │
│    → Switch external connectivity routing    │
│                                              │
│  Step 6: DNS / Traffic Switchover            │
│    → Change ExpressRoute routing             │
│    → Switch on-premises DNS resolution       │
│                                              │
│  Step 7: Health Verification                 │
│    → Synthetic monitoring/health checks      │
│      on Japan West environment               │
│    → Reconcile/resend in-flight messages     │
│    → Switchover completion notification      │
└──────────────────────────────────────────────┘
```

> **FX-System-Specific Design Points**:
> - **In-Flight Message Management**: A mechanism to record messages in progress during failover and perform reconciliation/resend determination after switchover is necessary. Idempotency keys (Cosmos DB) prevent duplicate processing.
> - **External Connectivity Switchover**: Connectivity to Zengin Net, BOJ-NET, etc. is via on-premises, requiring route changes on the external connectivity gateway side in addition to ExpressRoute routing changes.
> - **SWIFT Connectivity**: The HA configuration of SWIFT Alliance Connect Virtual handles intra-region switchover automatically, but inter-region switchover may require SWIFT-side configuration changes.

### Backup & Ransomware Protection

| Item | Design |
|------|------|
| Backup | Azure Backup (GRS) + SQL MI PITR (up to 35 days) |
| Immutable Vault | Azure Backup Immutable Vault (Compliance Mode) |
| Vault Lock | Once locked, data cannot be deleted or modified until retention period expires |
| Message Archive | Azure Blob Storage (RA-GRS) + Immutable (WORM) Policy (statutory retention period compliance) |
| Restore Testing | Monthly restore tests to a separate environment |

> **Note**: In case data is encrypted and rendered unusable by ransomware, recovery is performed by restoring from immutable backups. FX message archives are stored in Blob Storage with an immutable (WORM) policy applied, considering the statutory retention period (minimum 10 years).

### DR Drills

| Item | Details |
|------|------|
| Fault Injection Testing | Monthly execution with Azure Chaos Studio + Azure Load Testing |
| Failover Drills | Planned Failover Group failover executed quarterly |
| Drill Environment | Conducted in a production-equivalent E2E validation environment (to avoid production risk) |
| Combined Load Testing | Simultaneous fault injection and load testing to verify system behavior during failures |
| Drill Content | DNS fault injection, AZ failure simulation, DB failover, network partitioning, message backlog simulation |
| External Connectivity Testing | Switchover tests with Zengin Net/SWIFT (advance coordination with counterparties required) |

> **Reference**: [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: FX/Settlement Japan East (10.3.0.0/16)
│               ├── snet-apim        (10.3.0.0/24)  — API Management
│               ├── snet-app         (10.3.1.0/24)  — AKS Nodes (Originating/Receiving/Msg Conv./Posting)
│               ├── snet-db          (10.3.2.0/24)  — SQL MI Subnet (dedicated delegation)
│               ├── snet-cosmos      (10.3.3.0/24)  — Cosmos DB Private Endpoint
│               ├── snet-cache       (10.3.4.0/24)  — Redis Enterprise
│               ├── snet-msg         (10.3.5.0/24)  — Service Bus / Event Hubs PE
│               ├── snet-pe          (10.3.6.0/24)  — Other Private Endpoints
│               ├── snet-batch       (10.3.7.0/24)  — Batch Processing Nodes
│               ├── snet-phsm-host   (10.3.8.0/24)  — Payment HSM Host Interface
│               └── snet-phsm-mgmt   (10.3.9.0/24)  — Payment HSM Management Interface
│
├── Peering ──▶ Spoke VNet: FX/Settlement Japan West (10.4.0.0/16)
│               ├── (Same subnet configuration)
│               └── ...
│
└── Peering ──▶ Spoke VNet: SWIFT Dedicated (10.5.0.0/16)
                ├── snet-swift-trust    (10.5.0.0/24)  — vSRX Trust Zone
                ├── snet-swift-untr     (10.5.1.0/24)  — vSRX Untrust Zone
                ├── snet-swift-interc   (10.5.2.0/24)  — vSRX Interconnect
                └── snet-swift-app      (10.5.3.0/24)  — Alliance Access / Lite2

NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Only via Hub Firewall (no direct internet access)
- Inter-subnet: Allow only minimum required ports
- SQL MI Subnet: SQL MI-specific NSG rules applied
- Payment HSM Subnet: Strict HSM-specific NSG rules applied
- SWIFT Subnet: Strict isolation based on SWIFT CSP-CSCF requirements
```

## Monitoring & Observability

### Synthetic Monitoring

| Item | Details |
|------|------|
| Monitoring Method | Application Insights Availability Tests (Standard Test) |
| Monitoring Locations | 3+ locations: Japan East, Japan West, Southeast Asia (3rd region) |
| Test Content | Synthetic transactions to FX APIs (transfer inquiry, status check, etc.) |
| Test Frequency | 1–5 minute intervals |
| Alert Condition | Alert fires on consecutive failures from 2+ locations |

> **Design Point**: Performing synthetic monitoring from the primary region and a monitoring region (3rd region) enables independent detection of region failures.

### Microservice Observability

| Component | Tool | Purpose |
|-------------|-------|------|
| Distributed Tracing | Application Insights + OpenTelemetry | Request tracing and latency analysis across originating/receiving/message conversion microservices |
| Service Map | Application Insights Application Map | Visualization of service dependency bottlenecks and failure hotspots (FX processing flow) |
| Metrics Collection | Azure Monitor + Prometheus (AKS) | Real-time monitoring of CPU, memory, request count, error rate, message processing count |
| Log Aggregation | Log Analytics Workspace | Unified log analysis across all components |
| SIEM | Microsoft Sentinel | Anomalous remittance pattern detection, fraudulent FX transaction detection, security event correlation analysis |

> OpenTelemetry Collector is deployed as a sidecar container on each AKS Pod, enabling distributed tracing without application code changes. Application Map provides an at-a-glance view of the interrelationships and health of each FX microservice (originating processing, receiving processing, message conversion, posting processing, etc.).

### Alerts

| Monitoring Item | Tool | Alert Condition |
|---------|-------|------------|
| Message Processing Response Time | Application Insights | P99 > 500ms |
| DB CPU Usage | Azure Monitor | > 80% |
| DB Replication Lag | Azure Monitor (replication_lag_sec) | > 1 second |
| Message Queue Backlog | Azure Monitor (Service Bus Metrics) | Active message count > threshold or dead-letter queue > 0 |
| Batch Processing Delay | Azure Monitor Custom Metrics | Zengin file processing schedule exceeded |
| Failover Event | Azure SQL MI Diagnostic Logs | Immediate notification on FO occurrence |
| Synthetic Monitoring Failure | Application Insights Availability Tests | Failure from 2+ locations |
| Payment HSM Anomaly | Azure Monitor | HSM response delay, connection failure |
| Anomalous Remittance Pattern | Microsoft Sentinel | Custom detection rules for high-value transfers, frequency anomalies, off-hours transactions, etc. |
| SWIFT Connectivity Anomaly | Azure Monitor Custom Metrics | Alliance Connect Virtual connection status anomaly |

## Security Special Notes

| Measure | Implementation | FISC Standard |
|------|------|---------|
| Message Encryption/Signing | PIN verification, message signing, and encryption via Azure Payment HSM | P-4, P-13 |
| Idempotency Guarantee | Unique ID assigned to all messages, idempotency key management via Cosmos DB | P-10 (Transaction Accuracy Assurance) |
| Anomalous Transaction Monitoring | Microsoft Sentinel + custom analytics rules (high-value transfers, frequency anomalies, etc.) | P-17, P-18 |
| Access Control | Entra PIM + JIT + dual-person operations (FX operations) | P-25, P-36 |
| Audit Logs | Immutable log storage for all transaction messages (Azure Storage Immutable WORM) | P-10 |
| SWIFT CSP-CSCF | SWIFT security requirements-compliant policy set application, dedicated subscription isolation | SWIFT proprietary standards |

## Deployment & IaC

| Item | Details |
|------|------|
| IaC | Infrastructure definition with Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Environment Strategy | Development → Staging → Production (promotion approach) |
| Test Integration | Azure Load Testing + Chaos Studio integrated into CI/CD pipeline |
| Container Images | Azure Container Registry (Premium, Geo-Replication) |
| GitOps | AKS + Flux v2 for declarative deployment |
| SWIFT Environment | Automatic application of SWIFT CSP-CSCF policy set, compliance monitoring |

## Related Resources

- [Azure Well-Architected Framework: Mission-Critical Workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/)
- [SWIFT Alliance Connect Virtual on Azure](https://learn.microsoft.com/industry/financial-services/architecture/swift-on-azure-vsrx-content)
- [SWIFT Alliance Remote Gateway with Alliance Connect Virtual on Azure](https://learn.microsoft.com/industry/financial-services/architecture/swift-alliance-remote-gateway-with-alliance-connect-virtual-gateway-content)
- [Azure Payment HSM Overview](https://learn.microsoft.com/azure/payment-hsm/overview)
- [Banking system cloud transformation on Azure](https://learn.microsoft.com/industry/financial-services/architecture/banking-system-cloud-transformation-content)
- [Azure SQL MI: High availability and disaster recovery checklist](https://learn.microsoft.com/azure/reliability/reliability-sql-managed-instance)
- [Azure SQL MI: Failover groups](https://learn.microsoft.com/azure/azure-sql/managed-instance/failover-group-sql-mi)
- [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)
- [Application Insights availability tests](https://learn.microsoft.com/azure/azure-monitor/app/availability)
- [Architecture strategies for availability zones and regions](https://learn.microsoft.com/azure/well-architected/design-guides/regions-availability-zones)
