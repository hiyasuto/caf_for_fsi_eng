# Core Banking System Landing Zone

> Azure Design Guidance for Core Banking Systems Handling Deposits and Account Management

## Prerequisites

- This reference architecture targets core banking systems that handle deposits, foreign exchange, lending, and other banking operations. For channel systems (Internet Banking, etc.) and information systems (DWH/BI, etc.), please refer to the respective system-specific Landing Zones.
- This architecture is designed in compliance with the [Azure Well-Architected Framework Mission-Critical Workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/) guidance.
- On-premises connectivity is assumed to use Private Network connectivity via ExpressRoute.

## System Overview

| Item | Details |
|------|------|
| System Name | Core Banking System |
| Primary Functions | Deposit account management, deposit/withdrawal processing, interest calculation, balance management |
| FISC External Impact | **Has significant external impact** — Failures broadly affect other financial institutions and customers |
| Criticality | **Tier 1 (Highest)** |
| Processing Characteristics | OLTP (high-frequency, low-latency), batch processing (daily/monthly) |
| Availability Requirements | 99.99% or higher (annual downtime within 52 minutes) |

## Use Cases

- This architecture targets core banking systems that handle deposits, foreign exchange, lending, and other banking operations.
- The configuration presented in this reference architecture is generic and applicable to mission-critical systems requiring high availability, not limited to bank core banking systems.
- Transaction processing adopts a microservices architecture, enabling independent scaling of each service (balance inquiry, transaction processing, account management, etc.).

## Positioning Under FISC Security Standards

Core banking systems are classified as "systems with significant external impact" and require the highest level of safety measures under FISC Security Standards. As systems handling foreign exchange, deposits, and other operations, stable operation as social infrastructure is essential.

**Primary applicable standards**:
- C-1 to C-3: Safety policy and planning (all base and supplementary standards apply)
- P-1 to P-19: Technical safety measures (all items apply)
- P-3: **Stored data protection** — Encryption of deposit and account data (TDE + CMK + Always Encrypted)
- P-25 to P-27: **Access rights management** — Least privilege, PIM, periodic reviews
- P-34: **External connection management** — Protection of integration paths with external connectivity systems
- P-39 to P-45: Backup (highest level)
- P-71, P-73: DR and contingency plans (highest level)
- F-1 to F-70: Data center facility standards (all items apply)

## Architecture Characteristics

### Multi-Region Warm Standby Configuration

Considering latency requirements and strong data consistency for core banking systems, a **warm standby configuration** is adopted. All processing is performed in the primary region (Japan East), while the secondary region (Japan West) remains in an always-on standby state.

### Multi-Location Connectivity

Connectivity from on-premises data centers to the Azure environment uses Private Network connectivity via ExpressRoute. ExpressRoute circuits are configured with redundancy (2 or more circuits) using different peering locations to eliminate single points of failure.

### Application Compute Environment

**Azure Kubernetes Service (AKS)**, a fully managed container orchestration service, is adopted as a private cluster. Depending on requirements, App Service Environment v3 (ASE v3) or Azure Container Apps can be selected instead of AKS.

### Transaction Processing Patterns

Core banking transaction processing manages distributed transactions using the **Saga pattern** (orchestration approach). Following the Microsoft CSE team's financial transaction reference, **Azure Durable Functions** is adopted as the Saga orchestrator, implementing state management via finite state machines (FSM), timeouts, and restarts as built-in capabilities. Azure Event Hubs / Service Bus serves as the event stream infrastructure, enabling asynchronous coordination and compensating transactions between microservices.

> **Design Decision — Rationale for Durable Functions**: Traditional orchestrator implementations face challenges with custom implementations for state management, timeouts, and failure restarts. Durable Functions provides these at the runtime level, significantly reducing development overhead. Each microservice on AKS (balance inquiry, transaction processing, account management, etc.) participates in the Saga via Event Hubs, while Durable Functions orchestrates the entire workflow.

### Event Sourcing / CQRS Pattern

The **Event Sourcing** pattern is adopted for core banking transaction history management, recording all state changes as events. Current account balances can be derived by replaying the event stream. This enables reconstruction of account state at any point in time, complete audit trails, and transaction traceability.

The **CQRS (Command Query Responsibility Segregation)** pattern is used in conjunction, separating the write model (event store) from the read model (materialized views).

```
Write Path (Command):
  Transaction Request → Durable Functions (Saga) → Event Hubs → Event Store (Cosmos DB)
                                                                │
Read Path (Query):                                              ▼
  Balance Inquiry ← Redis (Cache) ← Materialized View ← Event Projection
```

| Pattern | Implementation | Purpose |
|---------|------|------|
| Event Sourcing | Cosmos DB (Event Store) | Immutable record of all transaction events. State reconstruction at any point in time |
| CQRS — Write | Durable Functions + Event Hubs | Transaction command processing. Saga orchestration |
| CQRS — Read | Redis + SQL MI (Materialized Views) | Fast response for balance and statement inquiries |
| Channel Holder | Azure Cache for Redis (Pub/Sub) | Bridge between synchronous API responses and asynchronous backend processing |

> **Channel Holder Pattern**: In the MS CSE reference, the Redis Pub/Sub is used to wait for asynchronous backend processing results for synchronous requests from the API Gateway, returning synchronous responses to the caller. This provides a synchronous API experience to the frontend while keeping the backend fully asynchronous.

> **Reference**: [Banking system cloud transformation on Azure](https://learn.microsoft.com/industry/financial-services/architecture/banking-system-cloud-transformation-content) — Financial transaction system cloud transformation case study by the Microsoft CSE team
> **Reference**: [Patterns and implementations for a banking cloud transformation](https://learn.microsoft.com/industry/financial-services/architecture/patterns-and-implementations-content) — Implementation patterns for Saga / KEDA / Event Sourcing

## Architecture Diagram

### Overall Architecture (Multi-Location × Multi-Region)

```
┌──────────────────────┐
│  On-Premises DC        │
│  ┌────────────────┐   │
│  │ Legacy/External  │   │
│  │ Connectivity     │   │
│  └───────┬────────┘   │
└──────────┼────────────┘
           │ ExpressRoute (Redundant 2 circuits)
           │ *Different peering locations
┌──────────┼──────────────────────────────────────────────────┐
│ Azure    │                                                  │
│  ┌───────▼────────┐                                         │
│  │  Hub VNet       │                                         │
│  │  Azure Firewall │                                         │
│  │  ExpressRoute GW│                                         │
│  └──┬──────────┬──┘                                         │
│     │ Peering  │ Peering                                     │
│     ▼          ▼                                             │
│  ┌─────────────────────────┐    ┌──────────────────────────┐ │
│  │ Japan East (Primary)     │    │ Japan West (DR)           │ │
│  │                         │    │                          │ │
│  │ ┌─────────────────────┐ │    │ ┌──────────────────────┐ │ │
│  │ │ APIM (Premium)      │ │    │ │ APIM (Premium)       │ │ │
│  │ │ Internal VNet Integ.│ │    │ │ (Standby)            │ │ │
│  │ └──────────┬──────────┘ │    │ └──────────┬───────────┘ │ │
│  │            │             │    │            │              │ │
│  │ ┌──────────▼──────────┐ │    │ ┌──────────▼───────────┐ │ │
│  │ │ AKS Private Cluster │ │    │ │ AKS Private Cluster  │ │ │
│  │ │ (Availability Zones  │ │    │ │ (Warm Standby)       │ │ │
│  │ │  x3)                │ │    │ │                      │ │ │
│  │ │ ┌───┐ ┌───┐ ┌───┐  │ │    │ │ ┌───┐ ┌───┐ ┌───┐   │ │ │
│  │ │ │Svc│ │Svc│ │Svc│  │ │    │ │ │Svc│ │Svc│ │Svc│   │ │ │
│  │ │ │ A │ │ B │ │ C │  │ │    │ │ │ A │ │ B │ │ C │   │ │ │
│  │ │ └───┘ └───┘ └───┘  │ │    │ │ └───┘ └───┘ └───┘   │ │ │
│  │ └──────────┬──────────┘ │    │ └──────────┬───────────┘ │ │
│  │            │             │    │            │              │ │
│  │ ┌──────────▼──────────┐ │    │ ┌──────────▼───────────┐ │ │
│  │ │ Azure SQL MI        │ │Async│ │ Azure SQL MI         │ │ │
│  │ │ Business Critical   │ │─────▶│ │ (Failover Group)     │ │ │
│  │ │ (AZ Synchronous     │ │    │ │                      │ │ │
│  │ │  Replication)       │ │    │ │                      │ │ │
│  │ └────────────────────┘  │    │ └──────────────────────┘ │ │
│  │                         │    │                          │ │
│  │ ┌─────────────────────┐ │    │ ┌──────────────────────┐ │ │
│  │ │ Cosmos DB           │ │Glo-│ │ Cosmos DB            │ │ │
│  │ │ (State Management/  │ │bal │ │ (Global              │ │ │
│  │ │  Session Management)│ │Tab-│ │  Tables)             │ │ │
│  │ └─────────────────────┘ │le  │ └──────────────────────┘ │ │
│  │                         │    │                          │ │
│  │ ┌─────────────────────┐ │    │ ┌──────────────────────┐ │ │
│  │ │ Event Hubs / SB     │ │    │ │ Event Hubs / SB      │ │ │
│  │ │ (Geo-DR)            │ │    │ │ (Geo-DR Pair)        │ │ │
│  │ └─────────────────────┘ │    │ └──────────────────────┘ │ │
│  │                         │    │                          │ │
│  │ ┌─────────────────────┐ │    │ ┌──────────────────────┐ │ │
│  │ │ Key Vault Managed   │ │    │ │ Key Vault Managed    │ │ │
│  │ │ HSM                 │ │    │ │ HSM                  │ │ │
│  │ └─────────────────────┘ │    │ └──────────────────────┘ │ │
│  │                         │    │                          │ │
│  │ ┌─────────────────────┐ │    │ ┌──────────────────────┐ │ │
│  │ │ Redis Enterprise    │ │    │ │ Redis Enterprise     │ │ │
│  │ │ (Active Geo-Rep)    │ │    │ │ (Active Geo-Rep)     │ │ │
│  │ └─────────────────────┘ │    │ └──────────────────────┘ │ │
│  └─────────────────────────┘    └──────────────────────────┘ │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐  │
│  │                 Monitoring/Automation (Global)           │  │
│  │  Log Analytics Workspace | Application Insights         │  │
│  │  Azure Monitor (Synthetic Monitoring) | Microsoft Sentinel│  │
│  │  Azure Automation (FO Automation) | Azure Chaos Studio  │  │
│  └────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Compute

| Component | Azure Service | Configuration | Rationale |
|-------------|-------------|------|------|
| Application Platform | AKS (Private Cluster) | 3 Availability Zones, dedicated node pools | High availability, microservices support, KEDA event-driven scaling |
| Alternative Compute | ASE v3 / Azure Container Apps | Availability Zones | When reducing container orchestration management overhead |
| Batch Processing | Azure Batch / AKS Job | Dedicated node pools | High-volume daily/monthly batch processing |
| Saga Orchestrator | Azure Durable Functions | Premium plan (VNet integrated) | Saga FSM state management, timeouts, restarts |
| API Gateway | Azure API Management (Premium) | Internal VNet integration, Availability Zones | API management, rate limiting, backend protection |

### Databases

| Component | Azure Service | Configuration | Rationale |
|-------------|-------------|------|------|
| Main DB | Azure SQL MI Business Critical | Availability Zones + Failover Group | 99.99% SLA, AZ synchronous replication, cross-region asynchronous replication |
| Event Store | Azure Cosmos DB (NoSQL) | Global Tables (Multi-Region) | Immutable event log for Event Sourcing. No DB switchover needed during region failover |
| Cache / Channel Holder | Azure Cache for Redis Enterprise | Active Geo-Replication, Availability Zones | Balance cache, session management, synchronous response bridge (Pub/Sub) |
| Audit Log | Azure SQL Database (Ledger Tables) | Zone Redundant + Long-Term Retention | Tamper-proof transaction logs. Cryptographic proofs via integration with Azure Confidential Ledger |

> **DB Configuration Design Intent**: The main DB (SQL MI BC) is optimized for core banking transaction processing (ACID properties), while the event store (Cosmos DB) leverages Global Tables for immutable event sourcing logs and eliminating switchover operations during region failover. Ledger Tables automatically generate tamper-proof audit trails for all transactions.

> **Rationale for Selecting SQL MI Business Critical**:
> - **Local SSD**: Business Critical uses local SSDs across all 4 nodes in the cluster, delivering low-latency I/O optimal for OLTP. Hyperscale uses distributed storage via page servers, giving BC an advantage in write latency.
> - **Failover Group Maturity**: BC's Failover Groups fully support cross-region automatic failover and have extensive track records in mission-critical workloads.
> - **Read Scale-Out**: BC provides free read-only replicas, enabling load separation for account inquiries via `ApplicationIntent=ReadOnly` connections.
> - **In-Memory OLTP**: BC supports [In-Memory OLTP](https://learn.microsoft.com/azure/azure-sql/managed-instance/in-memory-oltp-overview), enabling high-frequency transaction processing (deposit/withdrawal, balance updates, etc.) to be accelerated with memory-optimized tables. This can potentially improve peak processing throughput by 10–30x.
> - **When Hyperscale is More Suitable**: When data volumes reach several TB to 100+ TB or when OLAP/analytics ratios are high, Hyperscale is more suitable, but BC is optimal for core banking OLTP workloads.

### Storage & Messaging

| Component | Azure Service | Configuration | Rationale |
|-------------|-------------|------|------|
| File Storage | Azure Blob Storage (ZRS) | Zone Redundant | Batch files, reports |
| Message Queue | Azure Service Bus Premium | Availability Zones + Geo-DR | Transaction coordination, compensating transactions |
| Event Stream | Azure Event Hubs | Availability Zones + Geo-DR | Transaction event stream processing, KEDA integration |

### Security

| Component | Azure Service | FISC Standard |
|-------------|-------------|---------|
| Encryption Key Management | Azure Key Vault Managed HSM | P-13 (FIPS 140-2 Level 3) |
| DB Encryption | TDE + Customer Managed Key (CMK) | P-3 (Stored Data Protection) |
| Network Isolation | Private Endpoint + NSG | P-15 (Connected Device Minimization) |
| WAF | Azure Front Door WAF | P-14 (Unauthorized Intrusion Prevention) |
| DDoS | Azure DDoS Protection Standard | P-14 (Unauthorized Intrusion Prevention) |
| Container Security | Microsoft Defender for Containers | P-14 (Container Image Vulnerability Scanning) |
| Confidential Computing | DCsv3 VM / Always Encrypted with Secure Enclaves | P-3 (In-Use Encryption for Highest Confidentiality Data) |

> **Confidential Computing (Optional)**: For the highest confidentiality data in core banking (account balances, transaction details, etc.), if in-use encryption is required, consider adopting [Azure Confidential Computing](https://learn.microsoft.com/azure/confidential-computing/overview). Always Encrypted with Secure Enclaves enables query execution on SQL MI without decrypting data. Using Confidential VMs (DCsv3) for AKS nodes also enables application memory encryption.

### Deployment Stamps (Scale Units)

Microsoft's [Mission-Critical Workload Guidance](https://learn.microsoft.com/azure/well-architected/mission-critical/mission-critical-application-design#scale-unit-architecture) recommends the **Deployment Stamp / Scale Unit** pattern. Each stamp is an independently deployable and scalable logical unit, offering the following benefits:

- **Zero-Downtime Deployment**: Deploy new stamps in parallel, switch traffic after validation
- **Fault Isolation**: Localize fault impact between stamps
- **Incremental Scaling**: Add capacity at the stamp level

```
           Azure Front Door
          ┌─────┼─────┐
          ▼     ▼     ▼
       Stamp A  Stamp B  Stamp C
       (v2.1)  (v2.1)   (v2.2 Canary)
         │       │        │
     ┌───┴───┐ ┌─┴──┐  ┌──┴──┐
     │AKS+DB │ │AKS │  │AKS  │
     │+Redis │ │+DB │  │+DB  │
     └───────┘ └────┘  └─────┘
```

> **Application Guidance**: Introduce incrementally based on the scale and maturity of the core banking system. It is recommended to start with a single-stamp multi-region configuration (the basic configuration in this document) and migrate to a multi-stamp configuration as scale requirements and zero-downtime deployment needs increase.

## Availability & DR Design

### Target Values

| Requirement | Design |
|------|------|
| **RTO** | < 5 min (AZ automatic FO) / < 5 min (cross-region automatic switchover *with the automation flow described below) |
| **RPO** | ≈ 0 (AZ synchronous replication) / < 5 sec (cross-region asynchronous replication) |

> **Note on RPO**: Failover Groups use asynchronous replication across regions, which typically replicates within 1 second; however, replication lag during disaster recovery requires additional consideration based on business requirements and application characteristics. If complete data loss prevention is required, consider using `sp_wait_for_database_copy_sync` to block the commit thread and confirm propagation to the secondary.

### Response by Failure Level

| Failure Level | Response Method | RTO | RPO |
|-----------|---------|-----|-----|
| Single Node Failure | AKS Self-Healing / SQL MI AZ Automatic FO | < 1 min | 0 |
| Availability Zone Failure | SQL MI Business Critical AZ Automatic FO + AKS Multi-AZ | < 5 min | 0 |
| Region Failure | Automatic switchover flow (described below) to Japan West | < 5 min | < 5 sec |
| Ransomware/Data Destruction | Restore from immutable backup | Business decision | Depends on PITR settings |

### Region Switchover Automation Flow

Region switchover automates a series of steps including **application quiescing to ensure data integrity** via **Azure Automation Runbook**. To ensure reliable execution, the automation logic runs in the **unaffected secondary region (Japan West)**.

```
┌─ Synthetic Monitoring (from Japan East + Japan West + 3rd Region) ─┐
│  Application Insights Availability Tests                            │
│  (Synthetic transactions from multiple locations)                   │
└──────────────────┬──────────────────────────────────────────────────┘
                   │ Anomaly detection (multiple location failures)
                   ▼
┌──────────────────────────────────────────┐
│  Azure Monitor Alert → Action Group      │
│  *Fires on 2+ location monitoring failures│
└──────────────────┬───────────────────────┘
                   │
                   ▼
┌──────────────────────────────────────────┐
│  Azure Automation Runbook (runs in       │
│  Japan West)                             │
│                                          │
│  Step 1: Application Quiescing           │
│    → Block inbound requests via APIM     │
│    → Wait for in-flight transactions     │
│      to complete                         │
│                                          │
│  Step 2: Data Synchronization Check      │
│    → Verify SQL MI replication_lag_sec   │
│    → Forced FO decision if unsync'd data │
│                                          │
│  Step 3: SQL MI Failover Group Switchover│
│    → Planned failover or forced FO       │
│                                          │
│  Step 4: Application Switchover          │
│    → Promote Japan West AKS cluster to   │
│      production                          │
│    → Release APIM quiescing (Japan West) │
│                                          │
│  Step 5: DNS / Traffic Switchover        │
│    → Change Azure Front Door backend     │
│    → Change ExpressRoute routing         │
│                                          │
│  Step 6: Health Verification             │
│    → Synthetic monitoring/health checks  │
│      on Japan West environment           │
│    → Switchover completion notification  │
└──────────────────────────────────────────┘
```

> **Design Point**: Performing synthetic monitoring assessments from multiple regions prevents false positives caused by localized network path failures. When enabling automatic failover, there is also an option to keep it disabled and explicitly enable it during operation (opt-in approach).

### Backup & Ransomware Protection

| Item | Design |
|------|------|
| Backup | Azure Backup (GRS) + SQL MI PITR (up to 35 days) |
| Immutable Vault | Azure Backup Immutable Vault (Compliance Mode) |
| Vault Lock | Once locked, data cannot be deleted or modified until retention period expires |
| Long-Term Retention | Azure Blob Storage (RA-GRS) + Immutable (WORM) Policy |
| Restore Testing | Monthly restore tests to a separate environment |

> **Note**: In case data is encrypted and rendered unusable by ransomware, recovery is performed by restoring from immutable backups. Creating a vault lock in compliance mode makes it immutable, preventing data deletion or modification until the data retention period expires.

### DR Drills

| Item | Details |
|------|------|
| Fault Injection Testing | Monthly execution with Azure Chaos Studio + Azure Load Testing |
| Failover Drills | Planned Failover Group failover executed quarterly |
| Drill Environment | Conducted in a production-equivalent E2E validation environment (to avoid production risk) |
| Combined Load Testing | Simultaneous fault injection and load testing to verify system behavior during failures |
| Drill Content | DNS fault injection, AZ failure simulation, DB failover, network partitioning |

> **Reference**: [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: Core Banking Japan East (10.1.0.0/16)
│               ├── snet-apim      (10.1.0.0/24)  — API Management
│               ├── snet-app       (10.1.1.0/24)  — AKS Nodes
│               ├── snet-db        (10.1.2.0/24)  — SQL MI Subnet (dedicated delegation)
│               ├── snet-cosmos    (10.1.3.0/24)  — Cosmos DB Private Endpoint
│               ├── snet-cache     (10.1.4.0/24)  — Redis Enterprise
│               ├── snet-msg       (10.1.5.0/24)  — Service Bus / Event Hubs PE
│               ├── snet-pe        (10.1.6.0/24)  — Other Private Endpoints
│               └── snet-batch     (10.1.7.0/24)  — Batch Processing Nodes
│
└── Peering ──▶ Spoke VNet: Core Banking Japan West (10.2.0.0/16)
                ├── (Same subnet configuration)
                └── ...

NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Only via Hub Firewall (no direct internet access)
- Inter-subnet: Allow only minimum required ports
- SQL MI Subnet: SQL MI-specific NSG rules applied
```

## Monitoring & Observability

### Synthetic Monitoring

| Item | Details |
|------|------|
| Monitoring Method | Application Insights Availability Tests (Standard Test) |
| Monitoring Locations | 3+ locations: Japan East, Japan West, Southeast Asia (3rd region) |
| Test Content | Synthetic transactions to core banking APIs (balance inquiry, etc.) |
| Test Frequency | 1–5 minute intervals |
| Alert Condition | Alert fires on consecutive failures from 2+ locations |

> **Design Point**: Performing synthetic monitoring from the primary region and a monitoring region (3rd region) enables independent detection of region failures.

### Microservice Observability

| Component | Tool | Purpose |
|-------------|-------|------|
| Distributed Tracing | Application Insights + OpenTelemetry | Request tracing and latency analysis across microservices |
| Service Map | Application Insights Application Map | Visualization of service dependencies, bottlenecks, and failure hotspots |
| Metrics Collection | Azure Monitor + Prometheus (AKS) | Real-time monitoring of CPU, memory, request count, error rate |
| Log Aggregation | Log Analytics Workspace | Unified log analysis across all components |
| SIEM | Microsoft Sentinel | Anomalous transaction pattern detection, security event correlation analysis |

> OpenTelemetry Collector is deployed as a sidecar container on each AKS Pod, enabling distributed tracing without application code changes. Application Map provides an at-a-glance view of the interrelationships and health of each core banking microservice (balance inquiry, transaction processing, account management, etc.).

### Alerts

| Monitoring Item | Tool | Alert Condition |
|---------|-------|------------|
| Transaction Response Time | Application Insights | P99 > 500ms |
| DB CPU Usage | Azure Monitor | > 80% |
| DB Replication Lag | Azure Monitor (replication_lag_sec) | > 1 second |
| Batch Processing Delay | Azure Monitor Custom Metrics | Schedule exceeded |
| Failover Event | Azure SQL MI Diagnostic Logs | Immediate notification on FO occurrence |
| Synthetic Monitoring Failure | Application Insights Availability Tests | Failure from 2+ locations |
| Anomalous Transaction Pattern | Microsoft Sentinel | Custom detection rules |

## Deployment & IaC

| Item | Details |
|------|------|
| IaC | Infrastructure definition with Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Environment Strategy | Development → Staging → Production (promotion approach) |
| Test Integration | Azure Load Testing + Chaos Studio integrated into CI/CD pipeline |
| Container Images | Azure Container Registry (Premium, Geo-Replication) |
| GitOps | AKS + Flux v2 for declarative deployment |

## Related Resources

- [Azure Well-Architected Framework: Mission-Critical Workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/)
- [Mission-Critical Workload: Scale-Unit Architecture](https://learn.microsoft.com/azure/well-architected/mission-critical/mission-critical-application-design#scale-unit-architecture)
- [Banking system cloud transformation on Azure](https://learn.microsoft.com/industry/financial-services/architecture/banking-system-cloud-transformation-content)
- [Patterns and implementations for a banking cloud transformation](https://learn.microsoft.com/industry/financial-services/architecture/patterns-and-implementations-content)
- [Saga distributed transactions pattern](https://learn.microsoft.com/azure/architecture/patterns/saga)
- [CQRS pattern](https://learn.microsoft.com/azure/architecture/patterns/cqrs)
- [Event Sourcing pattern](https://learn.microsoft.com/azure/architecture/patterns/event-sourcing)
- [Azure SQL MI: High availability and disaster recovery checklist](https://learn.microsoft.com/azure/reliability/reliability-sql-managed-instance)
- [Azure SQL MI: Failover groups](https://learn.microsoft.com/azure/azure-sql/managed-instance/failover-group-sql-mi)
- [Azure SQL MI: In-Memory OLTP](https://learn.microsoft.com/azure/azure-sql/managed-instance/in-memory-oltp-overview)
- [Azure SQL Database Ledger](https://learn.microsoft.com/azure/azure-sql/database/ledger-overview)
- [Azure Confidential Computing](https://learn.microsoft.com/azure/confidential-computing/overview)
- [Azure Durable Functions: Overview](https://learn.microsoft.com/azure/azure-functions/durable/durable-functions-overview)
- [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)
- [Application Insights availability tests](https://learn.microsoft.com/azure/azure-monitor/app/availability)
- [Architecture strategies for availability zones and regions](https://learn.microsoft.com/azure/well-architected/design-guides/regions-availability-zones)
