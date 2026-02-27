# ATM System Landing Zone

> Azure design guidance for systems responsible for ATM terminal management, ATM transaction processing, and partner network connectivity

## Prerequisites

- This reference architecture covers ATM switches (ISO 8583 transaction processing), ATM terminal management, and partner ATM network connectivity. For integration with the core banking system, refer to the [Core Banking System Landing Zone](core-banking.md).
- Hardware design of ATM terminals themselves (cash cassettes, card readers, etc.) is outside the scope of this document. Please follow the ATM vendor specifications.
- This architecture is designed in compliance with the [Azure Well-Architected Framework Mission-Critical Workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/) guidance.
- Connections from on-premises and ATM terminals assume private network connectivity via ExpressRoute / dedicated lines / VPN.
- Since ATM transactions involve cash, transaction data loss is not tolerable (RPO = 0).

## System Overview

| Item | Details |
|------|------|
| System Name | ATM System |
| Main Functions | Cash deposits/withdrawals, transfers/remittances, balance inquiries, passbook entries, partner ATM integration, cash recycling |
| Installation Types | Bank branches, convenience stores, train stations/airports, shopping centers, mobile branch vehicles |
| FISC Externality | At each FSI's discretion (externality applies when connected via partner ATM networks) |
| Criticality | **Tier 2** (own ATMs) to **Tier 1** (partner network connectivity) |
| Processing Characteristics | Real-time transactions (OLTP), 24/365 operation |
| Availability Requirements | 99.95% or higher (24x365 operation) |

## Use Cases

- **Cash Deposits/Withdrawals**: Withdrawal and deposit processing via cash cards/IC cards from ATM terminals. Receives ISO 8583 messages and processes the end-to-end flow of PIN verification → account balance check → transaction execution → cash dispensing/acceptance with low latency.
- **Transfers/Remittances**: Transfers to other bank accounts from ATM terminals. Processes immediate transfers (More Time System compatible) and standard transfers through integration with the Zengin System (domestic exchange).
- **Balance Inquiries/Passbook Entries**: Account balance inquiries and transaction detail printing on passbooks. Since this is read-only access to the core banking system, a cache layer is utilized to reduce load on the core banking system.
- **Partner ATM Integration (CAFIS / Integrated ATM / MICS)**: Mutual use with convenience store ATMs (Seven Bank, Lawson Bank, E-net, etc.) and other bank ATMs. Transactions are relayed through partner networks such as CAFIS (Credit And Finance Information Switching), Integrated ATM, and MICS (Multi Integrated Cash Service).
- **EMV Chip Card Processing**: IC chip card (EMV standard) authentication and cryptogram verification. Processes online authentication (ARQC/ARPC) and offline authentication (SDA/DDA/CDA).
- **Cash Management**: Cash balance monitoring per ATM terminal, optimization of replenishment plans based on cash demand forecasting. Analyzes patterns by day of week, time of day, events, etc. to minimize cash-outs and excess inventory.
- **Fraudulent Transaction Detection**: Detection of skimming, fraudulent withdrawal patterns (short-time/multi-location withdrawals, etc.), and card counterfeiting. Combines real-time stream processing for immediate blocking with SIEM for post-incident analysis.

## FISC Standards Positioning

ATM-related systems are among the most frequently referenced in FISC security standards. The FISC 13th Edition includes revised standards to accommodate the diversification of installation types (convenience stores, stations, mobile branch vehicles, etc.). A wide range of standards apply from ATM terminal physical security to network connectivity and encryption key management.

**Applicable Key Standards**:
- C-1 to C-3: Security policy and planning (basic standards apply)
- P-1 to P-19: Technical security measures (authentication, encryption, access control)
- P-39 to P-45: Backup (transaction data integrity assurance)
- P-71, P-73: DR and contingency planning
- P-107 to P-110: Card management and transaction monitoring (ATM-specific)
- P-119 to P-121: ATM area operations management and security systems (ATM-specific)
- Facility 113 to Facility 138: ATM equipment standards and physical security (ATM-specific)

**ATM-Specific FISC Standards Compliance**:

| FISC Standard | Requirement | Azure Implementation |
|---------|------|----------|
| P-107 | Card management methods | Azure Key Vault (card encryption key management) + Payment HSM (master key storage) |
| P-108 | Card transaction crime awareness | ATM screen display (business operations) + IoT Hub D2C messages for terminal status monitoring |
| P-109 | IC card usage promotion | EMV kernel processing + Payment HSM (ARQC/ARPC verification) |
| P-110 | Card transaction monitoring | Stream Analytics (real-time detection) + Sentinel (SIEM correlation analysis) |
| P-119 | ATM area operations management | Payment HSM (PIN verification/PIN translation) + Transaction authorization service on AKS |
| P-120 | Prevention of unauthorized refunds | Stream Analytics MATCH_RECOGNIZE (continuous anomaly pattern detection) + automatic blocking |
| P-121 | ATM area security systems | IoT Hub (surveillance camera integration/anomaly detection event forwarding) |
| Facility 113-138 | ATM equipment standards | ATM vendor compliant (Azure handles terminal management and monitoring) |

## Architecture Characteristics

### ATM Switch (ISO 8583 Transaction Processing)

The ATM switch is the core component that receives, parses, routes, and responds to ISO 8583 messages. It is implemented as microservices on **AKS Private Cluster** and separated into the following services.

| Service | Role |
|---------|------|
| Gateway Service | ISO 8583 message reception, parsing, and response generation |
| Authorization Service | PIN verification, account balance check, and transaction authorization |
| Routing Service | Message routing to own bank/partner networks |
| Settlement Service | Partner transaction settlement data generation and batch aggregation |
| Reversal Service | Timeout/failure reversal processing |

ISO 8583 message processing requires **low latency** (P99 < 200ms), so **Proximity Placement Group** is applied to AKS nodes to ensure physical proximity to Payment HSM. Each transaction is assigned a **unique transaction ID** (STAN: Systems Trace Audit Number + RRN: Retrieval Reference Number) to guarantee **idempotency**.

### ATM Terminal Management (IoT Hub Device Twin)

Thousands to tens of thousands of ATM terminals are centrally managed with **Azure IoT Hub**. Each ATM terminal is registered as an IoT device, and the terminal state is centrally managed on the cloud side via **Device Twin**.

| Device Twin Property | Purpose |
|----------------------|------|
| Reported Properties | Terminal operating status, cash balance (by denomination), fault codes, firmware version |
| Desired Properties | Firmware update instructions, operational parameter changes, transaction limit settings |
| Tags | Installation location, terminal model, management group, maintenance contact |

**Device Provisioning Service (DPS)** in IoT Hub enables automatic provisioning (X.509 certificate authentication) of new ATM terminals. Terminal firmware updates are safely performed with staged rollout (canary deployment) using **IoT Hub Direct Method** + **Automatic Device Management**.

> **Reference**: [IoT Hub Device Twin](https://learn.microsoft.com/azure/iot-hub/iot-hub-devguide-device-twins) — Synchronization of device metadata, state, and configuration

### Payment HSM (PIN Verification / Encryption Key Management)

ATM transaction cryptographic processing is executed with **Azure Payment HSM** (Thales payShield 10K). Payment HSM is connected directly to the customer's VNet as a bare-metal service and is operated under full customer control.

| Cryptographic Processing | Description |
|---------|------|
| PIN Verification | Verification of PIN blocks encrypted at ATM terminals (IBM 3624 / Visa PVV / ARQC) |
| PIN Translation | PIN block format conversion between partner networks (Zone PIN Key conversion) |
| MAC Generation/Verification | ISO 8583 message integrity verification (MAC: Message Authentication Code) |
| EMV Cryptogram Verification | IC card online authentication (ARQC → ARPC response generation) |
| Remote Key Loading | Encryption key distribution to ATM terminals (TR-31 / TR-34 key blocks) |
| Master Key Management | Key hierarchy management for TMK (Terminal Master Key), ZPK (Zone PIN Key), etc. |

Payment HSM is deployed in an **HA pair configuration** (2 units) to maintain service continuity during a single-unit failure. PCI PIN / PCI DSS compliance is mandatory, and key management procedures follow PCI PIN Security Requirements.

> **Reference**: [Azure Payment HSM](https://learn.microsoft.com/azure/payment-hsm/overview) — PCI PIN / PCI DSS / FIPS 140-2 Level 3 compliant

### Partner Network Connectivity (CAFIS / Integrated ATM / MICS)

Japanese bank ATMs are interconnected with other bank ATMs and convenience store ATMs through multiple partner networks.

| Network | Role | Connection Method |
|------------|------|---------|
| CAFIS | Card payment relay network operated by NTT Data | ExpressRoute (dedicated line) |
| Integrated ATM | Mutual ATM use for Japan Post Bank and national banks | ExpressRoute (dedicated line) |
| MICS | Mutual ATM use for credit unions and cooperatives | ExpressRoute (dedicated line) |
| BANCS | City bank mutual ATM use network | ExpressRoute (dedicated line) |
| Seven Bank / Lawson Bank | Convenience store ATM partnership | ExpressRoute / VPN |

Connectivity to each partner network is established via private network connections through **Hub VNet via ExpressRoute**. Since each partner network uses a **different Zone PIN Key (ZPK)**, PIN translation (PIN Block conversion) is performed by the Payment HSM.

### Fraudulent Transaction Detection (Real-time + SIEM)

ATM fraudulent transaction detection is implemented in a **2-layer architecture**.

**Layer 1: Real-time Detection (Stream Analytics)**
- ISO 8583 transaction logs are ingested into Stream Analytics via Event Hubs
- **MATCH_RECOGNIZE** pattern matching enables immediate detection of continuous anomalies
  - Same card short-time/multi-location withdrawals (Travel Rule violation)
  - Successful withdrawal after consecutive PIN entry errors
  - Split withdrawals near transaction limits
  - Abnormally high-amount withdrawals during late-night hours
- Upon detection, immediate block instructions are sent to the Authorization Service via **Service Bus queue**

**Layer 2: SIEM Correlation Analysis (Microsoft Sentinel)**
- Skimming terminal detection (continuous fraud patterns from the same ATM)
- Wide-area analysis of card counterfeiting (simultaneous use at geographically distant locations)
- Correlation with terminal anomaly events from IoT Hub (card reader anomalies, enclosure opening, etc.)
- Time correlation between ATM area surveillance camera footage and transaction logs

> **Reference**: [Stream Analytics MATCH_RECOGNIZE](https://learn.microsoft.com/azure/stream-analytics/stream-analytics-stream-analytics-query-patterns#advanced-pattern-matching-with-match_recognize) — ATM continuous failure detection pattern

### Cash Management (Cash Demand Forecasting)

ATM terminal cash balances are collected via IoT Hub Device Twin Reported Properties, and an optimal replenishment plan is developed using a **cash demand forecasting model**.

| Component | Purpose |
|-------------|------|
| IoT Hub Reported Properties | Real-time collection of cash balances by denomination |
| Azure Machine Learning | Cash demand forecasting model (pattern analysis of day of week, time of day, payday, events, etc.) |
| Azure SQL DB | Replenishment plan/performance management, replenishment instruction data for security companies |
| Power BI | Cash balance dashboard, replenishment efficiency analysis, cash-out risk visualization |

Since cash-out directly impacts customer satisfaction and brand image, it is managed in two stages: **threshold alerts** (denomination-specific balance < 20%) and **predictive alerts** (predicted depletion time < next scheduled replenishment time).

### ATM Offline Fallback (Store and Forward)

The **Store and Forward** pattern is adopted for ATM terminal operation during communication outages.

| Mode | Condition | Permitted Transactions | Limits |
|-------|------|---------|-------|
| Online Mode | Normal communication with ATM switch | All transactions | Standard limits |
| Stand-in Processing | ATM switch failure | Withdrawals only (restricted) | Reduced limits (e.g., 50,000 yen) |
| Offline Mode | Complete communication outage | Transactions suspended | — |

During stand-in processing, transaction data is accumulated in the ATM terminal's **SAF (Store and Forward) queue** and sent in bulk when communication is restored. To prevent duplicate transactions during recovery, **idempotency checks** using STAN + RRN are performed on the ATM switch side.

## Architecture Diagram

### Overall Architecture (Multi-Location × Multi-Region)

```
┌──────────────────────────────────────────────────────────────┐
│  ATM Terminal Fleet                                           │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐     │
│  │ Own ATM   │  │ Conveni- │  │ Partner  │  │ Mobile   │     │
│  │ (Branch)  │  │ ence ATM │  │ ATM(Other│  │ Branch   │     │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘     │
│       │ Dedicated/VPN│ VPN        │ Partner NW   │ LTE/VPN   │
└───────┼──────────────┼────────────┼──────────────┼───────────┘
        │              │            │              │
┌───────▼──────────────▼────────────│──────────────▼───────────┐
│  On-Premises DC                   │                          │
│  ┌────────────────────────┐       │                          │
│  │ ATM Terminal Aggregator │       │                          │
│  │ (Existing Front-End)    │       │                          │
│  └───────────┬────────────┘       │                          │
└──────────────┼────────────────────│──────────────────────────┘
               │ ExpressRoute        │
               │ (Redundant 2 lines) │ ExpressRoute
               │                     │ (Partner Network)
┌──────────────┼─────────────────────┼─────────────────────────┐
│ Azure        │                     │                          │
│  ┌───────────▼─────────────────────▼──────────┐              │
│  │  Hub VNet (10.0.0.0/16)                     │              │
│  │  Azure Firewall Premium                     │              │
│  │  ExpressRoute Gateway (Redundant)           │              │
│  └──────┬──────────────────────┬───────────────┘              │
│         │ Peering              │ Peering                      │
│         ▼                      ▼                              │
│  ┌─────────────────────────┐  ┌──────────────────────────┐   │
│  │ East Japan Region       │  │ West Japan Region (DR)   │   │
│  │ (Primary)               │  │                          │   │
│  │                         │  │                          │   │
│  │ ┌─────────────────────┐ │  │ ┌──────────────────────┐ │   │
│  │ │ APIM (Internal VNet │ │  │ │ APIM (Standby)       │ │   │
│  │ │ Integration)        │ │  │ │                      │ │   │
│  │ │ ISO 8583 ← → REST   │ │  │ │                      │ │   │
│  │ └──────────┬──────────┘ │  │ └──────────┬───────────┘ │   │
│  │            │             │  │            │              │   │
│  │ ┌──────────▼──────────┐ │  │ ┌──────────▼───────────┐ │   │
│  │ │ AKS Private Cluster │ │  │ │ AKS Private Cluster  │ │   │
│  │ │ (Availability Zone  │ │  │ │ (Warm Standby)       │ │   │
│  │ │  x3)                │ │  │ │                      │ │   │
│  │ │ ┌────┐ ┌────┐ ┌───┐│ │  │ │ ┌────┐ ┌────┐ ┌───┐ │ │   │
│  │ │ │GW  │ │Auth│ │Rtg││ │  │ │ │GW  │ │Auth│ │Rtg│ │ │   │
│  │ │ │Svc │ │Svc │ │Svc││ │  │ │ │Svc │ │Svc │ │Svc│ │ │   │
│  │ │ └────┘ └────┘ └───┘│ │  │ │ └────┘ └────┘ └───┘ │ │   │
│  │ │ ┌────┐ ┌────┐      │ │  │ │ ┌────┐ ┌────┐       │ │   │
│  │ │ │Stl │ │Rev │      │ │  │ │ │Stl │ │Rev │       │ │   │
│  │ │ │Svc │ │Svc │      │ │  │ │ │Svc │ │Svc │       │ │   │
│  │ │ └────┘ └────┘      │ │  │ │ └────┘ └────┘       │ │   │
│  │ └──────────┬─────────┘  │  │ └──────────┬──────────┘ │   │
│  │            │             │  │            │              │   │
│  │ ┌──────────▼──────────┐ │  │ ┌──────────▼───────────┐ │   │
│  │ │ SQL MI Bus.Critical │ │Async│ │ SQL MI               │ │   │
│  │ │ (ATM Transaction DB)│ │Rep- │ │ (Failover Group)     │ │   │
│  │ │ (Intra-AZ Sync)     │ │lica │ │                      │ │   │
│  │ │                     │ │ ──▶│ │                      │ │   │
│  │ └────────────────────┘  │  │ └──────────────────────┘ │   │
│  │                         │  │                          │   │
│  │ ┌─────────────────────┐ │  │ ┌──────────────────────┐ │   │
│  │ │ Cosmos DB            │ │Glo-│ │ Cosmos DB            │ │   │
│  │ │ (Session Mgmt /      │ │bal │ │ (Global              │ │   │
│  │ │  Terminal State      │ │Tab-│ │  Tables)             │ │   │
│  │ │  Cache)              │ │les │ │                      │ │   │
│  │ └─────────────────────┘ │  │ └──────────────────────┘ │   │
│  │                         │  │                          │   │
│  │ ┌─────────────────────┐ │  │ ┌──────────────────────┐ │   │
│  │ │ Payment HSM (HA)    │ │  │ │ Payment HSM (HA)     │ │   │
│  │ │ PIN Verif/Transl/EMV│ │  │ │ (DR Pair)            │ │   │
│  │ └─────────────────────┘ │  │ └──────────────────────┘ │   │
│  │                         │  │                          │   │
│  │ ┌─────────────────────┐ │  │ ┌──────────────────────┐ │   │
│  │ │ IoT Hub (S3)        │ │  │ │ IoT Hub (S3)         │ │   │
│  │ │ ATM Terminal Mgmt   │ │Man-│ │ (Manual FO)          │ │   │
│  │ │ Device Twin          │ │ual │ │                      │ │   │
│  │ │                     │ │FO  │ │                      │ │   │
│  │ └─────────────────────┘ │  │ └──────────────────────┘ │   │
│  │                         │  │                          │   │
│  │ ┌─────────────────────┐ │  │ ┌──────────────────────┐ │   │
│  │ │ Event Hubs Std      │ │  │ │ Event Hubs Std       │ │   │
│  │ │ (Geo-DR)            │ │  │ │ (Geo-DR Pair)        │ │   │
│  │ │ ATM Transaction     │ │  │ │                      │ │   │
│  │ │ Stream              │ │  │ │                      │ │   │
│  │ └──────────┬──────────┘ │  │ └──────────────────────┘ │   │
│  │            │             │  │                          │   │
│  │ ┌──────────▼──────────┐ │  │                          │   │
│  │ │ Stream Analytics    │ │  │                          │   │
│  │ │ (Fraud Detection)   │ │  │                          │   │
│  │ └─────────────────────┘ │  │                          │   │
│  │                         │  │                          │   │
│  │ ┌─────────────────────┐ │  │ ┌──────────────────────┐ │   │
│  │ │ Key Vault (HSM)     │ │  │ │ Key Vault (HSM)      │ │   │
│  │ │ App Key Mgmt        │ │  │ │                      │ │   │
│  │ └─────────────────────┘ │  │ └──────────────────────┘ │   │
│  │                         │  │                          │   │
│  │ ┌─────────────────────┐ │  │                          │   │
│  │ │ Microsoft Sentinel  │ │  │                          │   │
│  │ │ (Fraud SIEM)        │ │  │                          │   │
│  │ └─────────────────────┘ │  │                          │   │
│  └─────────────────────────┘  └──────────────────────────┘   │
│                                                               │
│  ┌────────────────────────────────────────────────────────┐   │
│  │ Partner Network Connectivity                            │   │
│  │ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────────────┐│   │
│  │ │CAFIS │ │Integ-│ │MICS  │ │BANCS │ │Convenience   ││   │
│  │ │      │ │rated │ │      │ │      │ │Store ATM     ││   │
│  │ │      │ │ATM   │ │      │ │      │ │(Seven, etc.) ││   │
│  │ └──────┘ └──────┘ └──────┘ └──────┘ └──────────────┘│   │
│  │ ← ExpressRoute (Dedicated line per partner) →         │   │
│  └────────────────────────────────────────────────────────┘   │
└───────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Compute

| Component | Azure Service | SKU/Configuration | Purpose |
|-------------|-------------|---------|------|
| ATM Switch | AKS Private Cluster | Standard_D8s_v5 x 6 nodes or more | ISO 8583 message processing (Availability Zone x3) |
| API Gateway | API Management | Premium (Internal VNet Integration) | ISO 8583 ↔ REST protocol conversion and rate limiting |
| ATM Terminal Management | Azure IoT Hub | S3 (large-scale device management) | Device Twin, DPS, firmware updates |

### Database

| Component | Azure Service | SKU/Configuration | Purpose |
|-------------|-------------|---------|------|
| ATM Transaction DB | Azure SQL MI Business Critical | 8 vCore or more, Availability Zone redundant | Transaction journal (ACID guarantee, Ledger tables) |
| Session/State Management | Azure Cosmos DB | Session Consistency | Terminal state cache, transaction sessions (Global Tables) |
| Settlement Data | Azure SQL DB | General Purpose | Daily settlement and fee calculation for partner transactions |

### Security / Cryptography

| Component | Azure Service | SKU/Configuration | Purpose |
|-------------|-------------|---------|------|
| PIN/EMV Cryptographic Processing | Azure Payment HSM | payShield 10K HA Pair | PIN verification, PIN translation, MAC, ARQC/ARPC, RKL |
| App Key Management | Azure Key Vault | Premium (HSM-backed) | TLS certificates, API keys, encryption keys |
| SIEM | Microsoft Sentinel | — | Fraudulent transaction correlation analysis and incident management |
| CSPM | Defender for Cloud | — | Security posture management and PCI DSS compliance assessment |

### Messaging / Stream Processing

| Component | Azure Service | SKU/Configuration | Purpose |
|-------------|-------------|---------|------|
| Transaction Stream | Azure Event Hubs | Standard (Geo-DR) | Real-time streaming of ATM transaction logs |
| Real-time Detection | Azure Stream Analytics | Standard | Fraud pattern detection with MATCH_RECOGNIZE |
| Command/Event | Azure Service Bus | Premium | Transaction block instructions and terminal control commands |

### Network / Connectivity

| Component | Azure Service | SKU/Configuration | Purpose |
|-------------|-------------|---------|------|
| Private Network Connectivity | Azure ExpressRoute | Standard / Premium | Partner network and on-premises DC connectivity |
| Network Control | Azure Firewall | Premium | L7 filtering and IDPS |
| Private DNS | Azure Private DNS Zone | — | Private name resolution |

## Availability / DR Design

### Target Values

| Item | Target Value | Rationale |
|------|-------|------|
| **RTO** | < 15 min (AZ failure), < 30 min (region failure) | Failover completes while ATM terminals continue transactions in stand-in processing |
| **RPO** | 0 (transaction data loss not allowed) | No single transaction can be lost due to cash transactions |
| **Availability** | 99.95% or higher | 24/365 operation |

### Response by Failure Level

| Failure Level | Impact | Response |
|-----------|------|------|
| Single Pod failure | Temporary response delay for specific service | Automatic restart by AKS ReplicaSet (seconds) |
| Availability Zone failure | Loss of AKS nodes/SQL MI replica in 1 zone | AKS zone distribution + SQL MI intra-zone automatic FO (< 30 sec) |
| Payment HSM single failure | Temporary interruption of PIN verification processing | Automatic failover to HA pair secondary (< 5 sec) |
| IoT Hub failure | Temporary inability to manage terminals (no impact on transaction processing) | Manual failover + terminal-side cache continues operation |
| Region failure | Complete outage of primary region | SQL MI Failover Group + AKS DR startup + ATM terminal stand-in |
| Communication failure | Communication outage between ATM terminals and switch | ATM terminal Store and Forward (restricted transaction continuation) |

### Region Failover Automation Flow

```
┌──────────────────────────────────────────┐
│  Failure Detection (East Japan Region)    │
│    App Insights Availability Test:        │
│    3-location monitoring                  │
│    Consecutive failures at 2+ locations   │
│    → Alert triggered                      │
└──────────────┬───────────────────────────┘
               │
               ▼
┌──────────────────────────────────────────┐
│  Step 1: ATM Terminal Stand-in Mode       │
│    → Send restricted mode instruction     │
│      to ATM terminals                     │
│    → Continue withdrawals with stand-in   │
│      processing (reduced limits)          │
│    → Apply reduced limits to new          │
│      transactions                         │
└──────────────┬───────────────────────────┘
               │
               ▼
┌──────────────────────────────────────────┐
│  Step 2: SQL MI Failover Group Switch     │
│    → West Japan promoted to primary       │
│    → Transaction data loss = 0            │
│      (synchronous replication)            │
└──────────────┬───────────────────────────┘
               │
               ▼
┌──────────────────────────────────────────┐
│  Step 3: AKS / APIM / Payment HSM Start  │
│    → West Japan AKS Pod scale-out         │
│    → APIM traffic switch                  │
│    → Payment HSM DR pair activation       │
└──────────────┬───────────────────────────┘
               │
               ▼
┌──────────────────────────────────────────┐
│  Step 4: ATM Terminal Connection Switch   │
│    → DNS update / routing change          │
│    → ATM terminal online mode restore     │
│    → SAF queue data collection from       │
│      stand-in period                      │
└──────────────┬───────────────────────────┘
               │
               ▼
┌──────────────────────────────────────────┐
│  Step 5: Health Verification              │
│    → Execute PIN verification test        │
│      transaction                          │
│    → Verify partner network connectivity  │
│    → SAF data duplicate check and         │
│      settlement                           │
│    → Failover completion notification     │
└──────────────────────────────────────────┘
```

> **Design Point**: ATM terminal stand-in processing enables end users to continue withdrawals (with restrictions) during region failover. When recovering SAF queue data, idempotency checks using STAN + RRN prevent duplicate transactions.

### Backup / Ransomware Protection

| Item | Design |
|------|------|
| Backup | Azure Backup (GRS) + SQL MI PITR (up to 35 days) |
| Immutable Vault | Azure Backup Immutable Vault (compliance mode) |
| Vault Lock | Once locked, data cannot be deleted or modified until the retention period ends |
| Long-term Retention | Azure Blob Storage (RA-GRS) + Immutable (WORM) policy |
| Transaction Journal | Tamper detection via SQL MI Ledger tables (blockchain-based verification) |
| Restore Testing | Monthly restore tests to a separate environment |

> **Note**: ATM transaction journals use **SQL MI Ledger tables** to cryptographically guarantee the immutability of transaction data. For ransomware data encryption, in addition to restoring from immutable backups, Ledger table digests can verify whether tampering has occurred.

### DR Drills

| Item | Details |
|------|------|
| Fault Injection Testing | Monthly execution with Azure Chaos Studio + Azure Load Testing |
| Failover Drills | Planned failover of SQL MI Failover Group quarterly |
| ATM Stand-in Drills | Quarterly training of ATM terminal Store and Forward operation |
| Drill Environment | Conducted in a production-equivalent E2E verification environment (to avoid production risk) |
| Combined Load Testing | Simultaneous execution of fault injection and load testing to verify system behavior during failures |
| Drill Scope | Payment HSM failure, IoT Hub failure, partner NW outage, AZ failure, DB FO, communication outage |

> **Reference**: [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: ATM System East Japan (10.26.0.0/16)
│               ├── snet-apim      (10.26.0.0/24)  — API Management
│               ├── snet-app       (10.26.1.0/24)  — AKS Nodes (ATM Switch)
│               ├── snet-db        (10.26.2.0/24)  — SQL MI Subnet (dedicated delegation)
│               ├── snet-cosmos    (10.26.3.0/24)  — Cosmos DB Private Endpoint
│               ├── snet-phsm      (10.26.4.0/24)  — Payment HSM (dedicated delegation)
│               ├── snet-iot       (10.26.5.0/24)  — IoT Hub Private Endpoint
│               ├── snet-msg       (10.26.6.0/24)  — Event Hubs / Service Bus PE
│               ├── snet-stream    (10.26.7.0/24)  — Stream Analytics
│               └── snet-pe        (10.26.8.0/24)  — Other Private Endpoints
│
└── Peering ──▶ Spoke VNet: ATM System West Japan (10.27.0.0/16)
                ├── (Same subnet configuration)
                └── ...

NSG Rules:
- Inbound: Allow only from Hub Firewall (ATM Terminal → Switch)
- Outbound: Only via Hub Firewall (no direct internet access)
- Payment HSM Subnet: NSG not supported, controlled via Firewall SNAT
- Inter-subnet: Allow only minimum required ports
- SQL MI Subnet: SQL MI dedicated NSG rules applied
- IoT Hub: Only via Private Endpoint (public endpoint disabled)
```

## Monitoring / Observability

### Synthetic Monitoring

| Item | Details |
|------|------|
| Monitoring Method | Application Insights Availability Test (Standard Test) |
| Monitoring Locations | 3 or more locations: East Japan, West Japan, Southeast Asia (third region) |
| Test Content | Simulated ISO 8583 messages (balance inquiry) to ATM switch |
| Test Frequency | Every 1 minute |
| Alert Condition | Alert triggered on consecutive failures at 2 or more locations |

### ATM Terminal Fleet Monitoring

| Monitoring Item | Tool | Purpose |
|---------|-------|------|
| Terminal Operating Status | IoT Hub + Device Twin | Centralized monitoring of online/offline/fault status |
| Cash Balance | IoT Hub Reported Properties | Balance by denomination and depletion forecasting |
| Hardware Status | IoT Hub D2C Messages | Card reader, banknote transport, receipt printer, enclosure open/close |
| Firmware | IoT Hub Device Twin Tags | Version management and update status tracking |
| Terminal Connectivity | Event Grid + Monitor | Real-time tracking of connection/disconnection events |

> With **Event Grid integration** in IoT Hub, terminal connection/disconnection events are detected in real time. Device Twin queries enable immediate extraction across the entire fleet, such as "list of terminals with cash balance below 20%" or "terminals with unapplied firmware updates."

### Microservice Observability

| Component | Tool | Purpose |
|-------------|-------|------|
| Distributed Tracing | Application Insights + OpenTelemetry | ISO 8583 message processing trace and latency analysis |
| Service Map | Application Insights Application Map | Visualization of inter-service dependencies within the ATM switch |
| Metrics Collection | Azure Monitor + Prometheus (AKS) | Real-time monitoring of TPS, latency, and error rate |
| Log Aggregation | Log Analytics Workspace | Unified log analysis across all components |
| SIEM | Microsoft Sentinel | Fraudulent transaction pattern detection and security event correlation analysis |

> OpenTelemetry Collectors are deployed as sidecar containers in each Pod on AKS, enabling distributed tracing without application code changes. The ISO 8583 message processing flow (reception → PIN verification → account inquiry → response) can be traced end-to-end.

### Alerts

| Monitoring Item | Tool | Alert Condition |
|---------|-------|------------|
| ATM Switch Response Time | Application Insights | P99 > 200ms |
| PIN Verification Response Time | Application Insights | P99 > 100ms (Payment HSM latency) |
| DB CPU Utilization | Azure Monitor | > 80% |
| DB Replication Lag | Azure Monitor | > 1 second |
| ATM Terminal Offline Count | IoT Hub Metrics | Offline terminals > threshold (5% of terminal count) |
| Cash Balance Low | IoT Hub + Logic Apps | Denomination-specific balance < 20% |
| Fraudulent Transaction Detection | Stream Analytics | MATCH_RECOGNIZE pattern match |
| Failover Event | Azure SQL MI Diagnostic Logs | Immediate notification on FO occurrence |
| Payment HSM Operating Status | Azure Monitor | HA pair single-side failure detection |
| Synthetic Monitoring Failure | Application Insights | Consecutive failures at 2 or more locations |
| Anomalous Transaction Pattern | Microsoft Sentinel | Custom detection rules (skimming, card counterfeiting) |

## Deployment / IaC

| Item | Details |
|------|------|
| IaC | Infrastructure definition with Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Environment Strategy | Development → Staging → Production (promotion model) |
| Test Integration | Azure Load Testing + Chaos Studio integrated into CI/CD pipelines |
| Container Images | Azure Container Registry (Premium, Geo-Replication) |
| GitOps | Declarative deployment with AKS + Flux v2 |
| Payment HSM | Configuration management via Thales payShield Manager (outside IaC scope) |
| ATM Firmware | Staged rollout via IoT Hub Automatic Device Management |

## Related Resources

- [Azure Well-Architected Framework: Mission-Critical Workloads](https://learn.microsoft.com/azure/well-architected/mission-critical/)
- [Azure Payment HSM Overview](https://learn.microsoft.com/azure/payment-hsm/overview)
- [Azure Payment HSM: Security best practices](https://learn.microsoft.com/azure/payment-hsm/secure-payment-hsm)
- [Azure Payment HSM: Certification and compliance (PCI PIN/DSS/3DS)](https://learn.microsoft.com/azure/payment-hsm/certification-compliance)
- [Azure IoT Hub: Device Twin](https://learn.microsoft.com/azure/iot-hub/iot-hub-devguide-device-twins)
- [Azure IoT Hub: Device Provisioning Service](https://learn.microsoft.com/azure/iot-dps/)
- [Azure IoT Hub: Device management overview](https://learn.microsoft.com/azure/iot-hub/iot-hub-device-management-overview)
- [Stream Analytics: MATCH_RECOGNIZE pattern matching](https://learn.microsoft.com/azure/stream-analytics/stream-analytics-stream-analytics-query-patterns)
- [Stream Analytics: Real-time fraud detection tutorial](https://learn.microsoft.com/azure/stream-analytics/stream-analytics-real-time-fraud-detection)
- [Azure SQL MI: Failover groups](https://learn.microsoft.com/azure/azure-sql/managed-instance/failover-group-sql-mi)
- [Azure SQL MI: Ledger tables](https://learn.microsoft.com/azure/azure-sql/database/ledger-overview)
- [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)
- [Application Insights availability tests](https://learn.microsoft.com/azure/azure-monitor/app/availability)
