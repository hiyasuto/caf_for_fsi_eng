# External Connectivity System Landing Zone

> Azure design guidance for systems connecting to Zengin Network, BOJ-NET, SWIFT, and other external networks

## Prerequisites

- This reference architecture targets the external connectivity infrastructure of banks, covering systems responsible for connecting to financial infrastructure such as Zengin Network, BOJ-NET, SWIFT, and CAFIS.
- The External Connectivity system functions as a hub for the entire financial system, centrally managing message relay from individual Landing Zones such as core banking, foreign exchange settlement, and market systems.
- This architecture is designed in compliance with the [Azure Well-Architected Framework for mission-critical workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/) guidance.
- Connectivity with on-premises environments and financial infrastructure is based on closed network connections via ExpressRoute, with Maximum Resiliency configuration recommended.
- For SWIFT connectivity, the architecture assumes **Alliance Connect Virtual (vSRX HA)** configuration deployed on Azure.

> **Reference**: [SWIFT Alliance Connect Virtual on Azure](https://learn.microsoft.com/industry/financial-services/architecture/swift-on-azure-vsrx-content) — Microsoft's Azure reference architecture for SWIFT connectivity

## System Overview

| Item | Details |
|------|---------|
| System Name | External Connectivity System (External Network Connectivity Infrastructure) |
| Key Functions | Zengin Network relay, BOJ-NET connectivity, SWIFT connectivity, CAFIS connectivity, Densai Network connectivity, stock exchange connectivity |
| FISC Externality | **Has significant externality** — direct connectivity to financial infrastructure |
| Criticality | **Tier 1 (Highest)** |
| Processing Characteristics | Message relay (real-time), file transfer (batch), protocol conversion |
| Availability Requirements | 99.99% or higher (annual downtime within 52 minutes) |

## Use Cases

- Assumes an integrated external message relay infrastructure for a bank's Zengin Network (domestic remittance), BOJ-NET (current deposits and government bonds), and SWIFT (overseas remittance).
- Connection points to each financial infrastructure are consolidated, with centralized management of message format conversion (Zengin format ↔ ISO 20022 ↔ SWIFT MT/MX), routing control, and audit log management.
- Infrastructure connections to CAFIS (credit card payment network) and Densai Network (electronically recorded monetary claims) are also managed within this Landing Zone.
- Includes format conversion and mapping functionality for **ISO 20022 migration** (Zengin 2025, SWIFT completion planned for 2025).

## FISC Standards Positioning

The External Connectivity system is directly subject to FISC Practical Standards related to "external connectivity" and requires the **highest level** of security and availability as a connection point to financial infrastructure.

**Key applicable standards**:
- C-1 to C-3: Security policy and planning (basic standards + all supplementary standards applied)
- C-20 to C-24: **Outsourcing controls** (contracts, audits, and incident response with connection partners)
- P-1 to P-19: Technical security measures (all items applied)
- P-34: **External network connectivity** — security measures at connection points (most critical)
- P-39 to P-45: Backup (highest level — message loss not permitted)
- P-71, P-73: DR and contingency plans (including coordinated failover procedures with connection partners)
- Facility Standards 1-70: Data center facility standards (all items applied)

**Additional requirements specific to External Connectivity**:
- P-4, P-13: **Message encryption and key management** — dual protection with line encryption + application layer encryption
- P-5: **Message tamper prevention** — MAC (Message Authentication Code) generation and verification, audit trails via Ledger tables
- P-10: **Audit logs for all messages** — long-term storage in immutable storage (10+ years)
- C-1 (Economic Security Promotion Act): **Notification for specified critical equipment** — the External Connectivity system may fall under critical infrastructure services

## Architecture Highlights

### Per-Connection Network Isolation (Dedicated Subscription / Dedicated VNet)

The External Connectivity system strictly isolates network segments by connection target to prevent traffic mixing. In particular, **SWIFT connectivity is isolated in a dedicated subscription** to comply with SWIFT CSP-CSCF (Customer Security Programme - Customer Security Controls Framework) requirements.

| Connection Target | Isolation Level | Reason |
|-------------------|----------------|--------|
| SWIFT | **Dedicated subscription** + dedicated VNet | SWIFT CSP-CSCF requirements (secure zone isolation) |
| Zengin Network | Dedicated subnet + dedicated NSG | Protection of domestic remittance infrastructure |
| BOJ-NET | Dedicated subnet + dedicated NSG | Highest-level protection for central bank connectivity |
| CAFIS | Dedicated subnet + dedicated NSG | PCI DSS compliance for card payment network |
| Densai Network | Dedicated subnet + dedicated NSG | Electronically recorded monetary claims infrastructure |

> **Reference**: [SWIFT Alliance Access with Alliance Connect Virtual on Azure](https://learn.microsoft.com/industry/financial-services/architecture/swift-alliance-access-vsrx-on-azure-content) — Details of SWIFT dedicated subscription configuration

### SWIFT Connectivity Architecture (Alliance Connect Virtual)

**Alliance Connect Virtual (vSRX HA)** is deployed on Azure to enable SWIFT connectivity. The following configuration is adopted for SWIFT CSP-CSCF compliance.

| Component | Configuration | Notes |
|-----------|--------------|-------|
| Alliance Connect Virtual | Juniper vSRX × 2 (HA), placed in different AZs | MVSIPN connectivity |
| Alliance Access / Gateway | Azure VM × 2 (HA) | SWIFT messaging |
| SWIFTNet Link (SNL) | Co-located on Alliance Access VM | SWIFTNet connectivity |
| SWIFT HSM | On-premises installation (CSP-CSCF requirement) | Physical protection of cryptographic keys |
| ExpressRoute | Dedicated circuit (Gold/Silver package) | MVSIPN connectivity |

```
┌─────────────────────────────────────────────────────────┐
│ SWIFT Dedicated Subscription                              │
│                                                         │
│ ┌──────────────────────────────────────────────────────┐│
│ │ Alliance Connect Virtual VNet                        ││
│ │ ┌────────────────┐  ┌────────────────┐              ││
│ │ │ vSRX-1 (AZ 1)  │  │ vSRX-2 (AZ 2)  │  ← HA config││
│ │ └───────┬────────┘  └───────┬────────┘              ││
│ │         │ Trust Zone        │                        ││
│ │ ┌───────▼───────────────────▼────────┐              ││
│ │ │ Alliance Access / Gateway (HA)     │              ││
│ │ │ + SWIFTNet Link                    │              ││
│ │ └───────────────────┬────────────────┘              ││
│ └─────────────────────│────────────────────────────────┘│
│                       │ VNet Peering                    │
│ ┌─────────────────────▼────────────────────────────────┐│
│ │ External Connectivity Spoke VNet                      ││
│ │ (Message Conversion and Routing)                      ││
│ └──────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────┘
       │                              │
       │ ExpressRoute (MVSIPN)        │ ExpressRoute (On-premises)
       ▼                              ▼
  SWIFTNet                     On-premises DC (SWIFT HSM)
```

> **Design Point**: SWIFT HSM must be physically installed on-premises or at a colocation facility per CSP-CSCF requirements. Azure Payment HSM is for payment purposes and differs from SWIFT HSM. Connectivity between SWIFT HSM and Alliance Access on Azure is via ExpressRoute.

### ExpressRoute Maximum Resiliency Configuration

The External Connectivity system adopts ExpressRoute **Maximum Resiliency** configuration as it handles connectivity to financial infrastructure. This consists of 2 circuits placed at different peering locations, with each circuit having 2 connections.

```
On-premises DC
├── ER Circuit 1 ─── Peering Location A ───┐
│   (Connection 1 + Connection 2)           │
│                                           ├──▶ ExpressRoute GW (Zone-Redundant)
├── ER Circuit 2 ─── Peering Location B ───┘       │
│   (Connection 1 + Connection 2)                  │
│                                                  ▼
└── S2S VPN (Backup) ──────────────────────▶ VPN GW (Zone-Redundant)
```

| Design Element | Configuration | Effect |
|---------------|--------------|--------|
| **Circuit Redundancy** | 2 circuits × 2 peering locations | Site failure tolerance |
| **Gateway Redundancy** | Zone-Redundant ExpressRoute Gateway | AZ failure tolerance |
| **BFD Enabled** | Bidirectional Forwarding Detection | Fast failure detection (< 1 second) |
| **VPN Backup** | S2S VPN (Zone-Redundant) | Backup for total ExpressRoute failure |
| **Bandwidth Reservation** | ExpressRoute Direct (if needed) | Bandwidth guarantee with dedicated ports |

> **Reference**: [Design and architect Azure ExpressRoute for resiliency](https://learn.microsoft.com/azure/expressroute/design-architecture-for-resiliency) — Details of Maximum Resiliency configuration

### Message Conversion and Routing Engine

Centrally manages conversion between different message formats (Zengin format, ISO 20022, SWIFT MT/MX, etc.) and routing based on destination across financial infrastructure connections.

| Component | Azure Service | Function |
|-----------|--------------|----------|
| Message Conversion Engine | AKS Private Cluster | Format conversion between Zengin ↔ ISO 20022 ↔ SWIFT MT/MX |
| Message Routing | Service Bus Premium (Topics/Subscriptions) | Routing based on destination and message type |
| ISO 20022 Mapping | Logic Apps (SWIFT connector) | SWIFT MX (ISO 20022) XML conversion and validation |
| Message Validation | AKS Microservices | Format verification, mandatory field checks, duplicate checks |
| Idempotency Management | Cosmos DB | Duplicate elimination by message ID (Exactly-Once guarantee) |

> **Reference**: Logic Apps with SWIFT connectors can convert SWIFT flat file messages to XML and perform validation based on document schemas.

### Encryption and Key Management

The External Connectivity system implements dual protection with **line encryption** and **application layer encryption**.

| Encryption Layer | Implementation | Purpose |
|-----------------|----------------|---------|
| Line Encryption | ExpressRoute MACsec | Layer 2 level line encryption |
| TLS Communication | TLS 1.3 (Azure Firewall TLS inspection) | Application-to-application communication |
| Message Encryption | Key Vault Managed HSM (FIPS 140-2 Level 3) | Message payload encryption |
| MAC Generation/Verification | Key Vault Managed HSM | MAC calculation for message tamper detection |
| SWIFT Key Management | SWIFT HSM (on-premises) | SWIFT-specific cryptographic key protection |
| Payment Key Management | Azure Payment HSM (Thales payShield 10K) | PIN conversion and payment cryptographic processing |

> **Reference**: [What is Azure Payment HSM?](https://learn.microsoft.com/azure/payment-hsm/overview) — Payment HSM based on Thales payShield 10K

### Message Audit Log and Tamper Prevention

Long-term preservation of audit trails for all messages required by financial regulations and FISC standards in a tamper-proof manner.

| Item | Design |
|------|--------|
| Message Log DB | Azure SQL MI Business Critical + **Ledger tables** (Append-Only) |
| Tamper Detection | Tamper detection via cryptographic hash chains in Ledger tables |
| External Digest Storage | Digests stored externally in Azure Confidential Ledger |
| Long-term Storage | Blob Storage (RA-GRS) + **immutable (WORM) policy** (10+ year retention) |
| Verification | Periodic tamper verification using `sp_verify_database_ledger` |

## Architecture Diagram

### Overall Architecture (Multi-Location × Multi-Region)

```
┌──────────────────────────┐
│  On-premises DC            │
│  ┌────────────────────┐   │
│  │ Legacy Systems /     │   │
│  │ External Connectivity│   │
│  │ Zengin Relay Device  │   │
│  │ BOJ-NET Terminal     │   │
│  │ SWIFT HSM            │   │
│  └─────────┬──────────┘   │
└────────────┼───────────────┘
             │ ExpressRoute (Maximum Resiliency: 2 circuits × 2 peering locations)
             │ + S2S VPN (Backup)
┌────────────┼────────────────────────────────────────────────────┐
│ Azure      │                                                    │
│  ┌─────────▼──────────┐                                         │
│  │  Hub VNet           │                                         │
│  │  Azure Firewall     │                                         │
│  │  ExpressRoute GW    │                                         │
│  │  (Zone-Redundant)   │                                         │
│  └──┬──────────────┬──┘                                         │
│     │ Peering      │ Peering                                     │
│     ▼              ▼                                             │
│  ┌───────────────────────────┐    ┌────────────────────────────┐ │
│  │ East Japan Region          │    │ West Japan Region           │ │
│  │ (Primary)                  │    │ (DR)                        │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ APIM (Premium)        │ │    │ │ APIM (Premium)         │ │ │
│  │ │ Internal VNet         │ │    │ │ (Standby)              │ │ │
│  │ │ integration           │ │    │ │                        │ │ │
│  │ └──────────┬────────────┘ │    │ └──────────┬─────────────┘ │ │
│  │            │               │    │            │                │ │
│  │ ┌──────────▼────────────┐ │    │ ┌──────────▼─────────────┐ │ │
│  │ │ AKS Private Cluster   │ │    │ │ AKS Private Cluster    │ │ │
│  │ │ (Availability Zones   │ │    │ │ (Warm Standby)         │ │ │
│  │ │  x3)                  │ │    │ │                        │ │ │
│  │ │ ┌───────────────────┐ │ │    │ │ ┌────────────────────┐ │ │ │
│  │ │ │Message Conversion │ │ │    │ │ │Message Conversion  │ │ │ │
│  │ │ │& Routing          │ │ │    │ │ │& Routing           │ │ │ │
│  │ │ │ISO 20022 Mapping  │ │ │    │ │ │ISO 20022 Mapping   │ │ │ │
│  │ │ │Message Validation │ │ │    │ │ │Message Validation  │ │ │ │
│  │ │ └───────────────────┘ │ │    │ │ └────────────────────┘ │ │ │
│  │ └──────────┬────────────┘ │    │ └──────────┬─────────────┘ │ │
│  │            │               │    │            │                │ │
│  │ ┌──────────▼────────────┐ │    │ ┌──────────▼─────────────┐ │ │
│  │ │ Service Bus Premium   │ │    │ │ Service Bus Premium    │ │ │
│  │ │ (Geo-DR)              │ │    │ │ (Geo-DR Pair)          │ │ │
│  │ │ Session and ordering  │ │    │ │                        │ │ │
│  │ │ guarantee             │ │    │ │                        │ │ │
│  │ └──────────┬────────────┘ │    │ └──────────┬─────────────┘ │ │
│  │            │               │    │            │                │ │
│  │ ┌──────────▼────────────┐ │    │ ┌──────────▼─────────────┐ │ │
│  │ │ Azure SQL MI          │ │Async│ │ Azure SQL MI           │ │ │
│  │ │ Business Critical     │ │────▶│ │ (Failover Group)       │ │ │
│  │ │ + Ledger tables       │ │    │ │ + Ledger tables        │ │ │
│  │ │ (Message log/audit)   │ │    │ │                        │ │ │
│  │ └──────────────────────┘  │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Cosmos DB             │ │Glo-│ │ Cosmos DB              │ │ │
│  │ │ (Idempotency mgmt /   │ │bal │ │ (Global                │ │ │
│  │ │  Session mgmt)        │ │Tab-│ │  Tables)               │ │ │
│  │ └───────────────────────┘ │les │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Key Vault Managed HSM│ │    │ │ Key Vault Managed HSM  │ │ │
│  │ │ (Message encryption   │ │    │ │                        │ │ │
│  │ │  and MAC)             │ │    │ │                        │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  │                           │    │                            │ │
│  │ ┌───────────────────────┐ │    │ ┌────────────────────────┐ │ │
│  │ │ Azure Payment HSM    │ │    │ │ Azure Payment HSM      │ │ │
│  │ │ (PIN conversion /     │ │    │ │ (HA Pair)              │ │ │
│  │ │  payment crypto)      │ │    │ │                        │ │ │
│  │ └───────────────────────┘ │    │ └────────────────────────┘ │ │
│  └───────────────────────────┘    └────────────────────────────┘ │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │ SWIFT Dedicated Subscription (East Japan)                   │  │
│  │ ┌──────────────────┐ ┌──────────────────────────────────┐ │  │
│  │ │ Alliance Connect │ │ Alliance Access / Gateway (HA)   │ │  │
│  │ │ Virtual (vSRX HA)│ │ + SWIFTNet Link                 │ │  │
│  │ └──────────────────┘ └──────────────────────────────────┘ │  │
│  └────────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │ Shared Services                                             │  │
│  │ ┌──────────────┐ ┌──────────────┐ ┌─────────────────────┐ │  │
│  │ │ Log Analytics │ │ Sentinel     │ │ Defender for Cloud  │ │  │
│  │ │ Workspace    │ │ (Fraudulent  │ │                     │ │  │
│  │ │              │ │  message     │ │                     │ │  │
│  │ │              │ │  detection)  │ │                     │ │  │
│  │ └──────────────┘ └──────────────┘ └─────────────────────┘ │  │
│  └────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Computing

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Message Conversion/Routing | AKS Private Cluster | Availability Zones x3 | Flexible scaling for format conversion and validation |
| ISO 20022 Mapping | Logic Apps (Standard) | VNet integration, SWIFT connector | SWIFT MX XML conversion and schema validation |
| SWIFT Alliance Access | Azure VM (HA) | Availability Zones × 2, memory-optimized | SWIFT messaging processing |
| Alliance Connect Virtual | Juniper vSRX VM (HA) | Availability Zones × 2 | MVSIPN connectivity |
| API Gateway | APIM (Premium, Internal VNet) | East/West Japan × 2 | Internal API integration and rate control |

### Database

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Message Log/Audit DB | Azure SQL MI Business Critical | Failover Group (East/West), Ledger tables | ACID guarantee + tamper prevention |
| Idempotency Management | Cosmos DB (Strong Consistency) | Global Tables (East/West), message ID-based | Message duplicate elimination (Exactly-Once) |
| Message Routing Rules | Cosmos DB | Partition: connection target code | Low-latency reference for routing definitions |

### Storage and Messaging

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Message Routing | Service Bus Premium | Geo-DR, session feature, Topics/Subscriptions | Message ordering guarantee and transaction guarantee |
| Message Archive | Blob Storage (RA-GRS) | WORM policy (10-year retention) | Long-term storage for regulatory compliance |
| Digest Storage | Azure Confidential Ledger | Tamper-proof digest storage | Independence assurance for Ledger table verification |
| File Transfer | Blob Storage (ZRS) + AzCopy | SFTP support | Batch file transfer (daily/monthly) |

### Security

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Message Encryption/MAC | Key Vault Managed HSM | FIPS 140-2 Level 3 | Message payload encryption and tamper detection |
| Payment Cryptographic Processing | Azure Payment HSM | Thales payShield 10K, HA Pair | PIN conversion and card cryptographic processing |
| Network Protection | Azure Firewall Premium | IDS/IPS + TLS inspection | FISC P-14 compliance |
| SWIFT CSP-CSCF | Azure Policy (SWIFT CSP-CSCF v2022) | Built-in initiative | Automated SWIFT security control application |
| Privileged Access Management | Entra PIM + Break-Glass | JIT + dual-operator procedures | FISC P-25, P-36 compliance |

> **Reference**: [SWIFT CSP-CSCF v2022 Azure Policy](https://learn.microsoft.com/azure/governance/policy/samples/swift-csp-cscf-2022) — Automated SWIFT CSP-CSCF control application via Azure Policy

## Detailed Configuration by Connection Target

| Connection Target | Connection Method | Encryption | Redundancy | Message Format |
|-------------------|------------------|------------|------------|----------------|
| Zengin Network | ExpressRoute Private Peering | MACsec + app-layer encryption | 2 circuits (different peering locations) | Zengin format → ISO 20022 (migrating) |
| BOJ-NET | ExpressRoute Private Peering | Dedicated encryption device | 2 circuits (different peering locations) | ISO 20022 |
| SWIFT | Alliance Connect Virtual (vSRX HA) | SWIFT CSP compliant | Gold/Silver package (Active-Active) | SWIFT MT → MX (ISO 20022 migration) |
| CAFIS | ExpressRoute Private Peering | MACsec + TLS 1.3 | 2 circuits | ISO 8583 |
| Densai Network | ExpressRoute Private Peering | MACsec + TLS 1.3 | 2 circuits | Zengin format |
| Stock Exchange | ExpressRoute Private Peering | MACsec | 2 circuits | FIX / arrowhead proprietary |

## Availability and DR Design

### Target Values

| Indicator | Target |
|-----------|--------|
| **Availability** | 99.99% (annual downtime within 52 minutes) |
| **RTO** | < 5 minutes |
| **RPO** | 0 (message loss not permitted) |

### Response by Failure Level

| Failure Level | Event | Response | RTO |
|--------------|-------|----------|-----|
| Level 1 | Single component failure | AKS Pod auto-restart, SQL MI intra-AZ FO | < 30 seconds |
| Level 2 | Availability Zone failure | AKS traffic migration to another AZ, SQL MI synchronous replica FO | < 2 minutes |
| Level 3 | Region failure | Automated Runbook failover to West Japan (see flow below) | < 5 minutes |
| Level 4 | Total ExpressRoute failure | Automatic failover to S2S VPN backup circuit | < 3 minutes |
| Level 5 | Large-scale disaster | Coordinated contingency with connection partners (Zengin, BOJ, SWIFT) | Per connection partner instructions |

### Region Failover Automation Flow

```
┌──────────────────────────────────────────┐
│  Step 1: Failure Detection                │
│    Synthetic monitoring (3 locations)      │
│    detects East Japan region failure       │
│    → Azure Monitor alert fires            │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 2: Automated Decision               │
│    Azure Automation Runbook               │
│    (executed in West Japan)               │
│    * Decision made from location          │
│      unaffected by primary failure        │
│    → Multi-source failure confirmation    │
│      (consensus decision)                 │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 3: Message Reception Suspension     │
│  (Application Quiesce)                    │
│    APIM policy returns 503 for new        │
│    messages                               │
│    * Wait for in-flight message           │
│      processing completion (max 60 sec)   │
│    * Evacuate unprocessed messages to     │
│      Service Bus DLQ                      │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 4: Data Layer Failover              │
│    SQL MI Failover Group → West Japan     │
│    promotion                              │
│    Cosmos DB → Write region switch         │
│    Service Bus → Geo-DR failover          │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 5: External Connection Route Switch │
│    Switch ExpressRoute routes to West     │
│    Japan side                             │
│    Zengin, BOJ, CAFIS session             │
│    re-establishment                       │
│    SWIFT Alliance Connect → DR site       │
│    switch                                 │
│    * Follow each connection partner's     │
│      contingency procedures               │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 6: Message Integrity Verification   │
│    DLQ message reprocessing               │
│    Sent/received message reconciliation   │
│    check (auto-reconciliation)            │
│    → Temporarily suspend sending to       │
│      affected connection targets upon     │
│      inconsistency detection              │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 7: Message Reception Resumption     │
│    Release West Japan APIM quiesce        │
│    → West Japan environment synthetic     │
│      monitoring and health check          │
│    → Failover completion notification     │
│      (connection partners, internal,      │
│       regulatory authorities)             │
└──────────────────────────────────────────┘
```

> **Design Point**: In External Connectivity system failover, Step 5 (external connection route switch) is the most critical. Since DR failover procedures differ for Zengin Network, BOJ-NET, and SWIFT respectively, it is necessary to pre-agree on failover procedures with each connection partner and conduct regular failover drills. For SWIFT, failover can be automated through Alliance Connect Virtual DR site configuration (vSRX HA pair in a different region).

### Backup and Ransomware Protection

| Item | Design |
|------|--------|
| Backup | Azure Backup (GRS) + SQL MI PITR (up to 35 days) |
| Immutable Vault | Azure Backup Immutable Vault (compliance mode) |
| Vault Lock | Once locked, data cannot be deleted or modified until retention period expires |
| Message Archive | Blob Storage (RA-GRS) + immutable (WORM) policy (10+ year retention) |
| Ledger Digest | Externally stored in Azure Confidential Ledger (for independent tamper verification) |
| Restore Testing | Monthly restore tests to a separate environment |

> **Note**: In the event of data encryption/unavailability due to ransomware, recovery is performed from immutable backups. Creating a vault lock in compliance mode makes it immutable, preventing data deletion or modification until the data retention period expires.

### DR Drills

| Item | Details |
|------|---------|
| Fault Injection Testing | Monthly implementation with Azure Chaos Studio + Azure Load Testing |
| Failover Drills | Planned failover of Failover Group conducted quarterly |
| External Connection Failover Drills | Contingency testing with Zengin, BOJ, and SWIFT connection partners (annually) |
| ExpressRoute Failure Drills | Circuit failure simulation + VPN backup failover verification (semi-annually) |
| Drill Environment | Conducted in production-equivalent E2E verification environment (production risk avoidance) |
| Load Testing Integration | Verify failure scenarios under peak-equivalent message volumes (month-end, bonus days, etc.) |

> **Reference**: [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway (Zone-Redundant) + Azure Firewall
│
├── Peering ──▶ Spoke VNet: External Connectivity East Japan (10.10.0.0/16)
│               ├── snet-apim       (10.10.0.0/24)  — API Management
│               ├── snet-app        (10.10.1.0/24)  — AKS Message Conversion/Routing
│               ├── snet-db         (10.10.2.0/24)  — SQL MI Subnet (dedicated delegation)
│               ├── snet-cosmos     (10.10.3.0/24)  — Cosmos DB Private Endpoint
│               ├── snet-msg        (10.10.4.0/24)  — Service Bus PE
│               ├── snet-phsm       (10.10.5.0/24)  — Payment HSM Subnet (dedicated delegation)
│               ├── snet-phsm-mgmt  (10.10.6.0/24)  — Payment HSM Management Subnet
│               ├── snet-zengin     (10.10.7.0/24)  — Zengin Network connectivity NVA
│               ├── snet-bojnet     (10.10.8.0/24)  — BOJ-NET connectivity NVA
│               ├── snet-cafis      (10.10.9.0/24)  — CAFIS connectivity NVA
│               ├── snet-pe         (10.10.10.0/24) — Other Private Endpoints
│               └── snet-logic      (10.10.11.0/24) — Logic Apps (VNet integration)
│
├── Peering ──▶ Spoke VNet: External Connectivity West Japan (10.11.0.0/16)
│               ├── (Same subnet configuration)
│               └── ...
│
└── Peering ──▶ SWIFT Dedicated VNet: East Japan (10.12.0.0/16)
                ├── snet-swift-trust   (10.12.0.0/24)  — Alliance Access / Gateway
                ├── snet-swift-untrust (10.12.1.0/24)  — vSRX Untrust Zone
                ├── snet-swift-mgmt    (10.12.2.0/24)  — Management Subnet
                └── snet-swift-ha      (10.12.3.0/24)  — vSRX HA Interconnect

NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Via Hub Firewall only (no direct internet access)
- Per-connection target subnets: Allow only connection target-specific IP ranges (least privilege)
- SWIFT VNet: Strict NSG per CSP-CSCF compliance (secure zone isolation)
- Payment HSM Subnet: Dedicated delegation + dedicated NSG
- SQL MI Subnet: SQL MI-specific NSG rules applied
```

## Monitoring and Observability

### Synthetic Monitoring

| Item | Details |
|------|---------|
| Monitoring Method | Application Insights availability tests (Standard Test) |
| Monitoring Locations | 3+ locations: East Japan, West Japan, Southeast Asia (third region) |
| Test Content | Simulated message send/receive to each connection target (echo-back / test messages) |
| Test Frequency | 1-minute intervals |
| Alert Condition | Alert fires when failures occur at 2+ locations consecutively |

> **Design Point**: Synthetic monitoring from the primary region and a monitoring region (third region) enables independent detection of region failures. Individual availability tests are configured for each connection target (Zengin, BOJ, SWIFT, etc.) to enable per-target failure detection.

### Microservice Observability

| Component | Tool | Purpose |
|-----------|------|---------|
| Distributed Tracing | Application Insights + OpenTelemetry | E2E tracing of messages (receive → convert → route → send) |
| Service Map | Application Insights Application Map | Dependency and bottleneck visualization per connection target |
| Metrics Collection | Azure Monitor + Prometheus (AKS) | Real-time monitoring of CPU, memory, message processing count, latency |
| Log Aggregation | Log Analytics Workspace | Integrated log analysis across all components |
| SIEM | Microsoft Sentinel | Fraudulent message detection and security event correlation analysis |
| Circuit Monitoring | ExpressRoute Monitor (Network Watcher) | Monitoring of circuit bandwidth, latency, and packet loss |

> OpenTelemetry Collector is deployed as a sidecar container on each AKS Pod, enabling distributed tracing without application code changes. E2E tracing of messages (receive → format conversion → routing → send to connection target → response receive) is operationally critical for the External Connectivity system.

### Alerts

| Monitoring Item | Tool | Alert Condition |
|----------------|------|-----------------|
| Message Processing Latency | Application Insights | P99 > 500ms |
| Message Processing Error Rate | Application Insights | Error rate > 0.1% |
| Connection Target Response Timeout | Custom Metrics | Response timeout detection per connection target |
| Service Bus DLQ | Azure Monitor | Dead Letter messages > 0 |
| DB CPU Usage | Azure Monitor | > 80% |
| DB Replication Lag | Azure Monitor (replication_lag_sec) | > 1 second |
| ExpressRoute Circuit Status | Network Watcher | Circuit down / BGP session disconnect |
| Failover Event | Azure SQL MI diagnostic logs | Immediate notification on FO occurrence |
| Synthetic Monitoring Failure | Application Insights availability tests | Failure at 2+ locations |
| Fraudulent Message Pattern | Microsoft Sentinel | Abnormal message format, source spoofing, mass transmission detection |
| SWIFT CSP Violation | Azure Policy compliance | CSP-CSCF control non-compliance detection |

## Deployment and IaC

| Item | Details |
|------|---------|
| IaC | Infrastructure definition with Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Environment Strategy | Development → Staging → Production (promotion method) |
| Test Integration | Azure Load Testing + Chaos Studio integrated into CI/CD pipeline |
| Container Images | Azure Container Registry (Premium, Geo-Replication) |
| GitOps | AKS + Flux v2 for declarative deployment |
| SWIFT Deployment | Manual deployment following SWIFT CSP-CSCF compliant change management procedures |
| Azure Policy | Automated application of SWIFT CSP-CSCF v2022 built-in initiative |

## Related Resources

- [Azure Well-Architected Framework: Mission-Critical Workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/)
- [SWIFT Alliance Connect Virtual on Azure](https://learn.microsoft.com/industry/financial-services/architecture/swift-on-azure-vsrx-content)
- [SWIFT Alliance Access with Alliance Connect Virtual on Azure](https://learn.microsoft.com/industry/financial-services/architecture/swift-alliance-access-vsrx-on-azure-content)
- [SWIFT Alliance Remote Gateway with Alliance Connect Virtual on Azure](https://learn.microsoft.com/industry/financial-services/architecture/swift-alliance-remote-gateway-with-alliance-connect-virtual-gateway-content)
- [SWIFT CSP-CSCF v2022 Azure Policy](https://learn.microsoft.com/azure/governance/policy/samples/swift-csp-cscf-2022)
- [Design and architect Azure ExpressRoute for resiliency](https://learn.microsoft.com/azure/expressroute/design-architecture-for-resiliency)
- [Azure Payment HSM overview](https://learn.microsoft.com/azure/payment-hsm/overview)
- [Azure SQL MI: Failover groups](https://learn.microsoft.com/azure/azure-sql/managed-instance/failover-group-sql-mi)
- [Ledger overview (SQL Server / Azure SQL)](https://learn.microsoft.com/sql/relational-databases/security/ledger/ledger-overview)
- [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)
- [Application Insights availability tests](https://learn.microsoft.com/azure/azure-monitor/app/availability)
- [FISC compliance on Microsoft Cloud](https://learn.microsoft.com/compliance/regulatory/offering-fisc-japan)
