# Mobile Banking Landing Zone

> Azure design guidance for smartphone app banking services

## Prerequisites

- This reference architecture targets mobile banking systems for bank smartphone apps (iOS / Android). For internet banking via web browsers, refer to [internet-banking.md](internet-banking.md).
- This architecture is designed in compliance with the [Azure Well-Architected Framework](https://learn.microsoft.com/azure/well-architected/) guidance.
- To address mobile app-specific threats (device tampering, man-in-the-middle attacks, reverse engineering), a multi-layered defense combining **app integrity verification + certificate pinning + device binding** is adopted.
- **Microsoft Entra External ID** (CIAM) is adopted for customer authentication, with **passkey / FIDO2 authentication** linked to device biometrics (Face ID / Touch ID / fingerprint authentication) recommended.
- A mobile-dedicated BFF (Backend for Frontend) layer is provided to deliver APIs optimized for device characteristics.
- Connectivity to core banking systems is via private network connectivity through Private Link.

## System Overview

| Item | Details |
|------|---------|
| System Name | Mobile Banking (MB) |
| Key Functions | Balance inquiry, transfers/remittances, QR code payments, push notifications, biometric login, account opening |
| FISC Externality | At each FSI's discretion (significant externality if primary channel) |
| Criticality | **Tier 2–3** |
| Processing Characteristics | REST API (Mobile BFF), push notifications, event-driven async processing, 24/7 operation |
| Availability Requirements | 99.95% or higher (annual downtime within 4.38 hours) |

## Use Cases

- Provides retail banking for individual customers (balance inquiry, transfers, account transfers, time deposits, etc.) via smartphone app.
- Supports **QR code payments** (JPQR-compatible) for in-store payments and P2P remittances.
- Completes **account opening** (eKYC integration) within the app, executing identity document photography/upload/facial matching on mobile.
- Delivers real-time **push notifications** for transaction notifications (deposit/withdrawal notifications, transfer result notifications) and security alerts (login notifications, fraud detection).
- Payday, month-end, and bonus days generate **5–10x** normal traffic peaks, making auto-scaling essential.
- Update operations such as transfers and account opening are processed asynchronously via **event sourcing + transactional outbox pattern**, ensuring consistency without degrading the app-side experience.

## FISC Standards Positioning

Mobile Banking is classified as a "direct channel" under FISC standards, and P-112 to P-117 channel-specific standards apply, similar to internet banking. Additionally, measures against mobile device-specific risks (device loss, tampering, malicious apps) are required.

**Key applicable standards**:
- C-1 to C-3: Security policy and planning (foundation standards + supplementary standards apply)
- P-1 to P-19: Technical security measures (all items apply)
- P-112: **Prevention of unauthorized use** — Biometric authentication, passkeys, risk-based authentication, fraudulent login detection
- P-113: **Means to confirm usage status** — In-app display of login history and transaction history
- P-115: **Clarification of customer support methods** — In-app FAQ and chatbot
- P-117: **Identity verification for online account opening** — eKYC integration (Document Intelligence + Face API)
- P-39 to P-45: Backup
- P-71, P-73: DR and contingency plans

**Mobile-specific additional requirements**:
- P-1: **Password protection** — Passkey / FIDO2 authentication recommended, keys stored in device Secure Enclave / TEE
- P-4: **Communication security** — TLS 1.3 + certificate pinning (SPKI method) for man-in-the-middle attack prevention
- P-6: **App integrity** — Root/JB detection + app tampering detection + App Attestation
- P-8: **Identity verification** — Device biometrics integration (Face ID / Touch ID / fingerprint authentication)
- P-9: **ID misuse prevention** — Device binding + conditional access + account lockout
- P-14: **Unauthorized intrusion prevention** — WAF + DDoS Protection + Bot Protection + rate limiting

## Architecture Characteristics

### BFF (Backend for Frontend) Pattern

A mobile app-dedicated **BFF (Backend for Frontend)** layer is provided to deliver APIs optimized for device characteristics. Since different data formats, response sizes, and authentication flows are required compared to web-based internet banking, backends are separated per frontend.

| Element | Mobile BFF Optimization |
|---------|------------------------|
| Response Size | Optimized to minimal payload considering mobile network conditions |
| Pagination | Cursor-based pagination supporting infinite scroll |
| Offline Support | Differential sync API (based on last sync timestamp) |
| Push Notification Integration | Notification Hubs device token management integrated within BFF |
| Biometrics | Device authentication result (Attestation Token) verification performed at BFF layer |

> **Reference**: [Backends for Frontends pattern](https://learn.microsoft.com/azure/architecture/patterns/backends-for-frontends)

### Event Sourcing + Transactional Outbox

Update operations such as transfers and account opening adopt the **event sourcing** pattern, recording all state changes as a sequence of events. The **transactional outbox pattern** guarantees atomicity between DB updates and event publishing, ensuring consistency in integration with core banking APIs.

```
┌─────────┐    ┌──────────┐    ┌──────────────┐    ┌──────────────┐
│ Mobile   │───▶│ BFF API   │───▶│ Event Store   │───▶│ Outbox Table  │
│ App      │    │ (Accept)  │    │ (Cosmos DB)   │    │ (Cosmos DB)   │
└─────────┘    └──────────┘    └──────────────┘    └──────┬───────┘
                                                          │ Change Feed
                                                   ┌──────▼───────┐
                                                   │ Event Hubs    │
                                                   └──────┬───────┘
                                                          │
                                                   ┌──────▼───────┐
                                                   │ Worker        │
                                                   │ (Core Banking │
                                                   │  API Call)    │
                                                   └──────────────┘
```

- Returns "accepted" immediately to the app, then asynchronously calls the core banking API
- Prevents duplicate processing during retries via idempotency key
- Loosely coupled event-driven architecture via Cosmos DB Change Feed + Event Hubs
- Processing results are notified to the app via push notification

### Push Notification Architecture

An enterprise push notification platform is built combining **Azure Notification Hubs** and **Azure Service Bus**.

```
┌──────────────────┐    ┌──────────────┐    ┌──────────────────┐
│ Backend Systems    │───▶│ Service Bus   │───▶│ Notification     │
│ (Core Banking/    │    │ Topic         │    │ Worker           │
│  AML, etc.)       │    └──────────────┘    └────────┬─────────┘
└──────────────────┘                                  │
                                              ┌───────▼────────┐
                                              │ Notification    │
                                              │ Hubs            │
                                              │ ├─ APNs (iOS)   │
                                              │ └─ FCM (Android)│
                                              └───────┬────────┘
                                                      │
                                              ┌───────▼────────┐
                                              │ Mobile App      │
                                              └────────────────┘
```

| Notification Type | Trigger | Priority |
|-------------------|---------|----------|
| Deposit/Withdrawal Notification | Transaction completion event from core banking | High |
| Transfer Result Notification | Async processing completion event | High |
| Security Alert | Abnormal login detection, password change | Highest (immediate) |
| Marketing | Scheduled delivery | Low |
| Silent Push | Data sync trigger | Medium |

> **Reference**: [Enterprise push architectural guidance](https://learn.microsoft.com/azure/notification-hubs/notification-hubs-enterprise-push-notification-architecture)

### Mobile App Security (OWASP MASVS Compliant)

Against mobile app-specific threats, defense is provided across 3 layers: **device layer → communication layer → server layer**.

#### Device Layer Protection

| Measure | Implementation | Description |
|---------|---------------|-------------|
| Root/JB Detection | App-side implementation + Intune MAM integration | Block app launch on tampered devices |
| App Attestation | iOS: App Attest / Android: Play Integrity API | Server-side verification of app authenticity |
| Secure Enclave / TEE | Hardware storage of authentication keys within device | Hardware-level protection of passkey/FIDO2 private keys |
| App Obfuscation | Code obfuscation + tamper detection | Reverse engineering prevention |
| Local Data Protection | iOS Keychain / Android Keystore + encrypted DB | Encrypted storage of cached data and tokens on device |
| Screen Capture Prevention | App-side implementation (balance display screens, etc.) | Restrict screenshots and screen recording |

#### Communication Layer Protection

| Measure | Implementation | Description |
|---------|---------------|-------------|
| TLS 1.3 Enforcement | Azure Front Door + app-side configuration | Allow only the latest TLS protocol |
| Certificate Pinning (SPKI) | App-side implementation + backup pins | Man-in-the-middle attack prevention. Public key hash method accommodates certificate renewal |
| Request Signing | Request signing via HMAC-SHA256 | API request tamper prevention |
| Attestation Token | Attach App Attest / Play Integrity tokens to API calls | Prevent API access from unauthorized clients |

> **Reference**: [Certificate pinning and Azure services](https://learn.microsoft.com/azure/security/fundamentals/certificate-pinning)

#### Server Layer Protection

| Measure | Implementation | Description |
|---------|---------------|-------------|
| Front Door WAF | OWASP Core Rule Set + custom rules | Prevention of SQLi/XSS/RCE and other attacks |
| Bot Protection | Front Door Premium Bot Manager | Prevention of automated attacks and credential stuffing |
| DDoS Protection | Azure DDoS Protection Standard | Automatic mitigation of L3/L4/L7 DDoS attacks |
| Rate Limiting | APIM throttling (per user/device) | Prevention of API overuse and brute force attacks |
| Attestation Verification | App Attest / Play Integrity token verification at BFF layer | Accept only requests from legitimate apps |

### Customer Authentication (CIAM)

**Microsoft Entra External ID** is adopted as the CIAM platform, enabling passwordless authentication linked to mobile device biometrics.

| Authentication Method | Description | Security Level |
|----------------------|-------------|----------------|
| Passkey / FIDO2 | Linked to device Face ID / Touch ID / fingerprint authentication | Highest (phishing-resistant) |
| SMS OTP | One-time password (fallback) | Medium (SIM swap risk) |
| Device Binding | Device compliance check via conditional access | High |
| Risk-Based Authentication | Anomaly detection via Entra ID Protection | Adaptive |
| Transaction Authentication | Additional authentication for high-value transfers (biometric + PIN) | Highest |

Authentication Flow: OAuth 2.0 + PKCE (Authorization Code Flow with PKCE) is adopted, enabling secure token management suitable for mobile apps.

## Architecture Diagram

### Overall Architecture (Multi-Location × Multi-Region)

```
┌──────────────────────┐
│  On-Premises DC        │
│  ┌────────────────┐   │
│  │ Existing Systems / │   │
│  │ Core Banking    │   │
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
│  │ │ Azure Front Door Premium   │ │  │ │ (Front Door auto-routing │ │ │
│  │ │ - WAF (OWASP + Custom)    │ │  │ │  automatically switches  │ │ │
│  │ │ - Bot Protection           │ │  │ │  to DR region)           │ │ │
│  │ │ - DDoS Protection          │ │  │ └──────────────────────────┘ │ │
│  │ │ - Geo Filter               │ │  │                              │ │
│  │ │ - Rate Limiting            │ │  │ ┌──────────────────────────┐ │ │
│  │ └───────────┬───────────────┘ │  │ │ APIM (Premium)           │ │ │
│  │             │ Private Link     │  │ │ (Standby)                │ │ │
│  │ ┌───────────▼───────────────┐ │  │ └──────────┬───────────────┘ │ │
│  │ │ APIM (Premium)            │ │  │            │                │ │
│  │ │ Internal VNet Integration  │ │  │ ┌──────────▼───────────────┐ │ │
│  │ │ - Rate Limiting / Auth     │ │  │ │ Container Apps / AKS     │ │ │
│  │ │   Validation              │ │  │ │ (Warm Standby)           │ │ │
│  │ │ - API Version Management   │ │  │ │ Mobile BFF               │ │ │
│  │ │ - Attestation Token Verify│ │  │ └──────────┬───────────────┘ │ │
│  │ └───────────┬───────────────┘ │  │            │                │ │
│  │             │                   │  │ ┌──────────▼───────────────┐ │ │
│  │ ┌───────────▼───────────────┐ │  │ │ Azure SQL DB             │ │ │
│  │ │ Container Apps / AKS      │ │  │ │ Business Critical        │ │ │
│  │ │ (Availability Zones x3)   │ │  │ │ (Failover Group)         │ │ │
│  │ │ ┌────────┐ ┌────────────┐│ │  │ └──────────────────────────┘ │ │
│  │ │ │Mobile  │ │Account     ││ │  │                              │ │
│  │ │ │BFF     │ │Opening     ││ │  │ ┌──────────────────────────┐ │ │
│  │ │ ├────────┤ │Service     ││ │  │ │ Cosmos DB                │ │ │
│  │ │ │Transfer│ ├────────────┤│ │  │ │ (Global Table)           │ │ │
│  │ │ │Service │ │QR Payment  ││ │  │ └──────────────────────────┘ │ │
│  │ │ ├────────┤ │Service     ││ │  │                              │ │
│  │ │ │Notif.  │ ├────────────┤│ │  │ ┌──────────────────────────┐ │ │
│  │ │ │Service │ │Auth        ││ │  │ │ Redis Enterprise         │ │ │
│  │ │ └────────┘ │Service     ││ │  │ │ (Active Geo-Rep)         │ │ │
│  │ │            └────────────┘│ │  │ └──────────────────────────┘ │ │
│  │ └───────────────────────────┘ │  └──────────────────────────────┘ │
│  │                               │                                  │
│  │ ┌───────────────────────────┐ │                                  │
│  │ │ Azure SQL DB               │ │                                  │
│  │ │ Business Critical          │ │Async                             │
│  │ │ (Intra-AZ Sync)            │ │─────▶ Failover Group            │
│  │ └───────────────────────────┘ │                                  │
│  │                               │                                  │
│  │ ┌───────────────────────────┐ │                                  │
│  │ │ Cosmos DB                  │ │                                  │
│  │ │ - Event Store (Event      │ │Global                            │
│  │ │   Sourcing)               │ │Table                             │
│  │ │ - Session Management      │ │                                  │
│  │ │ - Outbox Table            │ │                                  │
│  │ └───────────────────────────┘ │                                  │
│  │                               │                                  │
│  │ ┌───────────────────────────┐ │                                  │
│  │ │ Redis Enterprise           │ │                                  │
│  │ │ (Active Geo-Replication)   │ │                                  │
│  │ └───────────────────────────┘ │                                  │
│  │                               │                                  │
│  │ ┌───────────────────────────┐ │                                  │
│  │ │ Event Hubs / Service Bus  │ │                                  │
│  │ │ (Geo-DR)                  │ │                                  │
│  │ │ ├─ Transaction Event Stream│ │                                  │
│  │ │ └─ Push Notification Topic │ │                                  │
│  │ └───────────────────────────┘ │                                  │
│  │                               │                                  │
│  │ ┌───────────────────────────┐ │                                  │
│  │ │ Notification Hubs          │ │                                  │
│  │ │ ├─ APNs (iOS)             │ │                                  │
│  │ │ └─ FCM (Android)          │ │                                  │
│  │ └───────────────────────────┘ │                                  │
│  │                               │                                  │
│  │ ┌───────────────────────────┐ │                                  │
│  │ │ Entra External ID (CIAM)  │ │                                  │
│  │ │ - Passkey / FIDO2         │ │                                  │
│  │ │ - Face ID / Touch ID      │ │                                  │
│  │ │   integration             │ │                                  │
│  │ │ - SMS OTP (Fallback)      │ │                                  │
│  │ │ - Risk-based Auth         │ │                                  │
│  │ └───────────────────────────┘ │                                  │
│  └───────────────────────────────┘                                  │
│                                                                      │
│  ┌────────────────────────────────────────────────────────────────┐  │
│  │                 Monitoring & Automation (Global)                │  │
│  │  Log Analytics Workspace | Application Insights                 │  │
│  │  Azure Monitor (External Monitoring) | Microsoft Sentinel       │  │
│  │  Azure Automation (FO Automation) | App Center (Crash Analysis) │  │
│  └────────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Computing

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Mobile BFF | Azure Container Apps / AKS | 3 Availability Zones, HTTP scaling | Delivering mobile-optimized APIs, auto-scaling during traffic spikes |
| Async Worker | Azure Container Apps / AKS Job | Dedicated node pool | Event sourcing outbox processing, core banking API integration |
| API Gateway | Azure API Management (Premium) | Internal VNet integration, Availability Zones | Rate limiting, authentication, API version management, Attestation Token verification |
| Edge Protection | Azure Front Door Premium | WAF + Bot Protection + DDoS + CDN | Multi-layered defense, CDN, automatic region routing |

### Databases

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Main DB | Azure SQL DB Business Critical | Availability Zones + Failover Group | Transaction history and user settings. 99.995% SLA |
| Event Store | Azure Cosmos DB (NoSQL) | Global Table | Event sourcing event storage, Outbox Table, session management |
| Cache | Azure Cache for Redis Enterprise | Active Geo-Replication | Token cache, balance cache, session management |

> **DB Configuration Design Intent**: The main DB (SQL DB) is optimized for transaction processing (ACID properties), while the event store (Cosmos DB) uses global tables to serve as the append-only store for event sourcing and to eliminate failover operations during region switches.

### Storage & Messaging

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Messaging | Azure Event Hubs + Service Bus Premium | Availability Zones + Geo-DR | Event sourcing event delivery + push notification topics |
| Push Notifications | Azure Notification Hubs (Standard) | iOS APNs + Android FCM | Multi-platform notification delivery, high-volume delivery support |
| File Storage | Azure Blob Storage (ZRS) | Private Endpoint | Identity document upload for eKYC |

### Security

| Component | Azure Service | FISC Standard |
|-----------|--------------|---------------|
| Customer Authentication (CIAM) | Microsoft Entra External ID | P-1, P-8 (Passkey / FIDO2 / SMS OTP) |
| Encryption Key Management | Azure Key Vault (Premium) | P-13 (FIPS 140-2 Level 2) |
| DB Encryption | TDE + Customer-Managed Key (CMK) | P-3 (Data at rest protection) |
| Network Isolation | Private Endpoint + NSG | P-15 (Connection device minimization) |
| WAF | Azure Front Door WAF | P-14 (Unauthorized intrusion prevention) |
| DDoS | Azure DDoS Protection Standard | P-14 (Unauthorized intrusion prevention) |
| Container Security | Microsoft Defender for Containers | P-14 (Container image vulnerability scanning) |
| Data Governance | Microsoft Purview | P-3 (Training data classification and lineage) |

## Availability & DR Design

### Target Values

| Requirement | Design |
|-------------|--------|
| **RTO** | < 15 min (instant switch via Front Door auto-routing) |
| **RPO** | < 5 min (SQL DB Failover Group async replication) |

### Response by Failure Level

| Failure Level | Response Method | RTO | RPO |
|--------------|----------------|-----|-----|
| Single Node Failure | Container Apps self-healing | < 1 min | 0 |
| Availability Zone Failure | SQL DB Business Critical inter-AZ auto FO | < 5 min | 0 |
| Region Failure | Automated switch flow (described below) to Japan West | < 15 min | < 5 min |
| Ransomware / Data Destruction | Restore from immutable backup | Business decision | Depends on PITR settings |

### Region Failover Automation Flow

```
┌─ External Monitoring (from Japan East + Japan West + SE Asia) ─┐
│  Application Insights availability tests                       │
│  (Synthetic transactions to Mobile BFF API)                    │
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
│  Step 1: Application Quiesce              │
│    → Block inbound requests via APIM      │
│    → Wait for in-process events           │
│      (transfers, etc.) to complete        │
│                                          │
│  Step 2: Data Sync Verification           │
│    → Check SQL DB replication_lag_sec     │
│    → Verify Cosmos DB global table sync   │
│                                          │
│  Step 3: SQL DB Failover Group Switch     │
│    → Planned failover or forced FO        │
│                                          │
│  Step 4: Application Switch               │
│    → Promote Japan West Container Apps    │
│      to production                        │
│    → Release APIM quiesce (Japan West)    │
│    → Update Front Door backend            │
│                                          │
│  Step 5: Health Verification              │
│    → Mobile BFF API health check          │
│    → Push notification delivery test      │
│    → Switch completion notification       │
└──────────────────────────────────────────┘
```

> **Mobile-Specific Consideration**: Mobile apps can switch to the DR region without endpoint changes via Front Door auto-routing. Combined with app-side retry logic, this minimizes impact on user experience.

### Backup & Ransomware Protection

| Item | Design |
|------|--------|
| Backup | Azure Backup (GRS) + SQL DB PITR (up to 35 days) |
| Immutable Vault | Azure Backup Immutable Vault (compliance mode) |
| Long-Term Retention | Azure Blob Storage (RA-GRS) + Immutable (WORM) policy |
| Event Store | Cosmos DB continuous backup (PITR 30 days) |
| Restore Testing | Monthly restore test to separate environment |

### DR Drills

| Item | Details |
|------|---------|
| Fault Injection Testing | Monthly execution via Azure Chaos Studio + Azure Load Testing |
| Failover Drills | Quarterly planned failover of Failover Group |
| Mobile-Specific Testing | Push notification delivery test, Attestation verification test, certificate pinning update test |
| Load Testing | Quarterly load testing at peak levels (equivalent to payday) |

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: MB Japan East (10.22.0.0/16)
│               ├── snet-apim      (10.22.0.0/24)  — API Management
│               ├── snet-app       (10.22.1.0/24)  — Container Apps / AKS (Mobile BFF)
│               ├── snet-db        (10.22.2.0/24)  — SQL DB Private Endpoint
│               ├── snet-cosmos    (10.22.3.0/24)  — Cosmos DB Private Endpoint
│               ├── snet-cache     (10.22.4.0/24)  — Redis Enterprise
│               ├── snet-msg       (10.22.5.0/24)  — Event Hubs / Service Bus PE
│               ├── snet-notify    (10.22.6.0/24)  — Notification Hubs PE
│               └── snet-pe        (10.22.7.0/24)  — Other Private Endpoints
│
└── Peering ──▶ Spoke VNet: MB Japan West (10.23.0.0/16)
                ├── (Same subnet configuration)
                └── ...

NSG Rules:
- Inbound: Allow only Front Door (service tag) → APIM
- Outbound: Hub Firewall only (no direct internet)
- Inter-subnet: Allow only minimum required ports
- Core Banking Integration: Allow communication only to Core Banking Spoke VNet via Hub VNet
```

## Monitoring & Observability

### External Monitoring

| Item | Details |
|------|---------|
| Monitoring Method | Application Insights availability tests (Standard Test) |
| Monitoring Locations | 3+ locations: Japan East, Japan West, Southeast Asia (third region) |
| Test Content | Synthetic requests to Mobile BFF API (balance inquiry API, etc.) |
| Test Frequency | 1–5 minute intervals |
| Alert Condition | Alert fires when consecutive failures from 2+ locations |

### Microservice Observability

| Component | Tool | Purpose |
|-----------|------|---------|
| Distributed Tracing | Application Insights + OpenTelemetry | Request trace from BFF → each service → core banking |
| Service Map | Application Insights Application Map | Service dependency and bottleneck visualization |
| Metrics Collection | Azure Monitor + Container Apps Metrics | CPU, memory, request count, error rate |
| Log Aggregation | Log Analytics Workspace | Integrated log analysis across all components |
| SIEM | Microsoft Sentinel | Fraudulent login detection, abnormal transaction patterns |
| Crash Analysis | App Center / Application Insights | App crash and ANR analysis, per-device distribution |

### Alerts

| Monitoring Item | Tool | Alert Condition |
|-----------------|------|-----------------|
| API Response Time | Application Insights | P99 > 2 sec |
| Error Rate | Application Insights | 5xx error rate > 1% |
| DB Replication Lag | Azure Monitor | > 3 sec |
| Push Notification Failure Rate | Notification Hubs Metrics | Delivery failure rate > 5% |
| Authentication Failure Spike | Entra External ID + Sentinel | Authentication failures exceed 5x normal |
| External Monitoring Failure | Application Insights availability tests | Failure from 2+ locations |
| Event Processing Delay | Azure Monitor custom metrics | Outbox backlog > 100 items or processing delay > 5 min |

## Deployment & IaC

| Item | Details |
|------|---------|
| IaC | Infrastructure definition via Bicep / Terraform |
| Backend CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Mobile App CI/CD | App Center Build + GitHub Actions (iOS / Android) |
| Mobile App Distribution | App Center Distribution (tester distribution) + App Store / Google Play (production) |
| Environment Strategy | Development → Staging → Production (promotion model) |
| Container Images | Azure Container Registry (Premium, Geo-Replication) |
| Test Integration | Azure Load Testing + Chaos Studio integrated into CI/CD pipeline |
| Certificate Pin Updates | Backup pins pre-embedded aligned with app release cycle |
| API Version Management | Version management via APIM (v1 / v2 parallel operation, phased migration) |

## Related Resources

- [Azure Well-Architected Framework](https://learn.microsoft.com/azure/well-architected/)
- [Backends for Frontends pattern](https://learn.microsoft.com/azure/architecture/patterns/backends-for-frontends)
- [Enterprise push architectural guidance — Notification Hubs](https://learn.microsoft.com/azure/notification-hubs/notification-hubs-enterprise-push-notification-architecture)
- [What is Azure Notification Hubs?](https://learn.microsoft.com/azure/notification-hubs/notification-hubs-push-notification-overview)
- [Microsoft Entra External ID overview](https://learn.microsoft.com/entra/external-id/external-identities-overview)
- [Passkeys (FIDO2) in Microsoft Entra ID](https://learn.microsoft.com/entra/identity/authentication/concept-authentication-passkeys-fido2)
- [Certificate pinning and Azure services](https://learn.microsoft.com/azure/security/fundamentals/certificate-pinning)
- [Azure SQL Database: High availability and disaster recovery](https://learn.microsoft.com/azure/azure-sql/database/high-availability-sla-local-zone-redundancy)
- [Azure SQL Database: Failover groups](https://learn.microsoft.com/azure/azure-sql/database/failover-group-sql-db)
- [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)
- [Application Insights availability tests](https://learn.microsoft.com/azure/azure-monitor/app/availability)
