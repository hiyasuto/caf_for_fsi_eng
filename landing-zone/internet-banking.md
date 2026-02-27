# Internet Banking Landing Zone

> Azure design guidance for consumer and corporate Internet Banking

## Prerequisites

- This reference architecture targets Internet Banking (IB) systems for a bank's consumer and corporate customers. For mobile banking, refer to [mobile-banking.md](mobile-banking.md).
- This architecture is designed in compliance with the [Azure Well-Architected Framework](https://learn.microsoft.com/azure/well-architected/) guidance.
- As this system accepts access from the internet, **Defense in Depth** is the most critical design principle.
- Connectivity to the core banking system is via Private Link closed network connections, eliminating direct access from the internet side.
- Customer authentication adopts **Microsoft Entra External ID** (CIAM), with passwordless authentication (FIDO2 / Passkeys) recommended.

## System Overview

| Item | Details |
|------|---------|
| System Name | Internet Banking (IB) |
| Key Functions | Balance inquiry, transfers/remittances, internal transfers, time deposits, various notifications, loan applications, foreign currency deposits |
| FISC Externality | At the discretion of each FSI (high externality if primary channel) |
| Criticality | **Tier 2-3** |
| Processing Characteristics | Web/API (HTTPS), 24/365 operation, high load variance (payday/month-end peaks) |
| Availability Requirements | 99.95% or higher (annual downtime within 4.38 hours) |

## Use Cases

- Assumes retail banking for consumer customers (balance inquiry, transfers, internal transfers, time deposits, foreign currency deposits, etc.).
- Business banking for corporate customers (bulk transfers, payroll transfers, account transfers, foreign exchange remittances, etc.) is also provided on the same platform.
- **24/365** operation is required, and since it is difficult to secure maintenance windows, blue-green deployment for zero-downtime updates is adopted.
- During peak times such as paydays, month-end, and bonus days, traffic increases **5-10x** over normal levels, making auto-scaling essential.

## FISC Standards Positioning

Internet Banking is classified as a "Direct Channel" under FISC standards. As it provides services to customers via the internet, standards P-112 to P-117 specific to internet and mobile services apply.

**Key applicable standards**:
- C-1 to C-3: Security policy and planning (basic standards + supplementary standards applied)
- P-1 to P-19: Technical security measures (all items applied)
- P-112: **Prevention of unauthorized use** — MFA, risk-based authentication, unauthorized login detection
- P-113: **Means to confirm usage status** — Display of login history and transaction history
- P-115: **Clarification of customer response methods** — FAQ, chatbot, call center integration
- P-117: **Identity verification for online account opening** — eKYC integration
- P-39 to P-45: Backup
- P-71, P-73: DR and contingency plans

**IB-specific additional requirements**:
- P-1: **Password protection** — Passwordless authentication (FIDO2 / Passkeys) recommended
- P-8: **Identity verification** — Risk-based authentication (Entra ID Protection)
- P-9: **ID unauthorized use prevention** — Account lockout + anomaly detection
- P-14: **Intrusion prevention** — Multi-layer defense with WAF + DDoS Protection + Bot Protection

## Architecture Highlights

### Defense in Depth

As Internet Banking is a system directly exposed to the internet, **7 layers of defense** are designed.

```
Layer 1: Azure Front Door + DDoS Protection (L3/L4 DDoS defense)
    ↓
Layer 2: Azure WAF (L7 defense — SQLi, XSS, CSRF, OWASP Top 10)
    ↓
Layer 3: Bot Protection + Rate Limiting (unauthorized login attempts/scraping defense)
    ↓
Layer 4: Authentication/Authorization (Entra External ID + MFA + risk-based authentication)
    ↓
Layer 5: Application Layer (input validation, session management, CSRF tokens)
    ↓
Layer 6: Network Isolation (NSG + Private Link — closed connectivity to core banking)
    ↓
Layer 7: Data Protection (TDE + CMK + TLS 1.3 + encryption at rest)
```

### Customer Authentication Platform (Microsoft Entra External ID)

**Microsoft Entra External ID** (formerly Azure AD B2C) is adopted as the customer authentication and authorization platform. It provides CIAM (Customer Identity and Access Management) capabilities designed for large-scale customer authentication.

| Feature | Implementation | FISC Compliance |
|---------|---------------|-----------------|
| Password Authentication | Entra External ID local accounts | P-1 |
| **Passwordless Authentication (Recommended)** | FIDO2 / Passkey support | P-1 (enhanced) |
| MFA | SMS / Authenticator app / FIDO2 | P-112 |
| Risk-based Authentication | Entra ID Protection + Conditional Access | P-8, P-9 |
| Account Lockout | Smart lockout (IP-based) | P-9 |
| Self-service Registration | Custom user flows | P-117 |
| eKYC Integration | Via custom API connector | P-117 |
| Branding | Corporate logo, colors, and text customization | — |

> **Reference**: [Microsoft Entra External ID overview](https://learn.microsoft.com/entra/external-id/customers/overview-customers-ciam) — Customer CIAM solution

### Azure Front Door Global Edge Protection

Azure Front Door Premium is adopted, integrating **edge security processing** and **content delivery**.

| Feature | Configuration | Effect |
|---------|--------------|--------|
| **WAF** | OWASP Core Rule Set 3.2 + custom rules | Web attack defense for SQLi/XSS/CSRF, etc. |
| **Bot Protection** | Bot Manager Rule Set | Unauthorized login attempt and scraping defense |
| **Rate Limiting** | Per-IP / per-session rate limiting | Brute force attack defense |
| **Geo Filtering** | Japan only (corporate requirements may vary) | Defense against unauthorized access from overseas |
| **DDoS Protection** | Front Door built-in DDoS + Azure DDoS Protection | L3/L4/L7 DDoS defense |
| **Private Link Origin** | Private Link connection to App Service / AKS | Origin concealment |
| **CDN** | Edge caching of static content | Response time improvement |
| **TLS 1.3** | TLS termination at edge + managed certificate | Encrypted communication |

> **Reference**: [Azure Front Door DDoS protection](https://learn.microsoft.com/azure/frontdoor/front-door-ddos) — Front Door DDoS protection and WAF integration

### Application Platform

The following options are available as Web application execution platforms depending on requirements.

| Option | Characteristics | Recommended Case |
|--------|----------------|------------------|
| **App Service (Premium v3)** | Fully managed, auto-scale, VNet integration | Simple configuration, minimize operational burden |
| **App Service Environment v3 (ASE v3)** | Complete isolation, dedicated hardware, in-VNet placement | Highest-level network isolation requirements |
| **AKS Private Cluster** | Container orchestration, microservices | Complex app architecture, fine-grained scaling |

All options deploy across **Availability Zones × 3** with auto-scaling enabled.

### Core Banking Integration (Private Link)

Connectivity from Internet Banking to the core banking system is via **Private Link** closed network connection, completely eliminating direct access from the internet side.

```
┌─────────────────────┐          ┌──────────────────────┐
│ IB Spoke VNet        │          │ Core Banking          │
│                     │          │ Spoke VNet            │
│ App Service / AKS   │──Private──▶│ APIM (Internal)     │
│                     │  Link    │ → AKS (Core Banking   │
│                     │          │        API)           │
│                     │          │ → SQL MI (Core        │
│                     │          │   Banking DB)         │
└─────────────────────┘          └──────────────────────┘
```

| Design Item | Details |
|------------|---------|
| Connection Method | Via APIM (Internal VNet) Private Endpoint |
| Authentication | Managed Identity + OAuth 2.0 Client Credentials |
| Rate Limiting | IB-specific API rate limiting applied via APIM |
| Circuit Breaker | Automatic disconnection on core banking failure via APIM policy |

### Session Management

| Item | Design |
|------|--------|
| Session Store | Azure Cache for Redis Enterprise (Availability Zones, Active Geo-Replication) |
| Session Expiration | 30 minutes (auto-timeout on inactivity) |
| OTP Management | One-time password expiration management via Redis TTL |
| Session Fixation Protection | Session ID regeneration upon successful login |
| Concurrent Login Control | Detection and control of multiple sessions per user via Redis |

## Architecture Diagram

### Overall Architecture (Multi-Location × Multi-Region)

```
                        Internet
                             │
                    ┌────────▼────────┐
                    │ Azure Front Door │
                    │ Premium          │
                    │ ・WAF (OWASP)    │
                    │ ・Bot Protection │
                    │ ・Rate Limiting  │
                    │ ・Geo Filtering  │
                    │ ・DDoS Protection│
                    │ ・CDN            │
                    └───┬─────────┬───┘
                        │         │
          Private Link  │         │ Private Link
                        ▼         ▼
┌───────────────────────────┐ ┌────────────────────────────┐
│ East Japan Region          │ │ West Japan Region           │
│ (Primary)                  │ │ (Standby)                   │
│                           │ │                            │
│ ┌───────────────────────┐ │ │ ┌────────────────────────┐ │
│ │ App Service / AKS     │ │ │ │ App Service / AKS      │ │
│ │ (Availability Zones   │ │ │ │ (Warm Standby)         │ │
│ │  x3)                  │ │ │ │                        │ │
│ │ ┌──────┐ ┌──────┐    │ │ │ │ ┌──────┐ ┌──────┐     │ │
│ │ │Web UI│ │API   │    │ │ │ │ │Web UI│ │API   │     │ │
│ │ │SPA   │ │Layer │    │ │ │ │ │SPA   │ │Layer │     │ │
│ │ └──────┘ └──────┘    │ │ │ │ └──────┘ └──────┘     │ │
│ │ ┌──────────────────┐ │ │ │ │ ┌───────────────────┐ │ │
│ │ │ Entra External ID│ │ │ │ │ │ Entra External ID │ │ │
│ │ │ (Auth/MFA)       │ │ │ │ │ │ (Auth/MFA)        │ │ │
│ │ └──────────────────┘ │ │ │ │ └───────────────────┘ │ │
│ └──────────┬───────────┘ │ │ └──────────┬────────────┘ │
│            │              │ │            │               │
│ ┌──────────▼───────────┐ │ │ ┌──────────▼────────────┐ │
│ │ Azure SQL DB         │ │ │ │ Azure SQL DB           │ │
│ │ Business Critical    │ │ │ │ (Active Geo-Rep)       │ │
│ │ (Intra-AZ sync)      │ │ │ │                        │ │
│ └──────────────────────┘ │ │ └────────────────────────┘ │
│                          │ │                            │
│ ┌──────────────────────┐ │ │ ┌────────────────────────┐ │
│ │ Redis Enterprise     │ │ │ │ Redis Enterprise       │ │
│ │ (Session/OTP)        │ │ │ │ (Active Geo-Rep)       │ │
│ └──────────────────────┘ │ │ └────────────────────────┘ │
│                          │ │                            │
│ ┌──────────────────────┐ │ │ ┌────────────────────────┐ │
│ │ Cosmos DB            │ │ │ │ Cosmos DB              │ │
│ │ (User settings /     │ │ │ │ (Global Tables)        │ │
│ │  notification mgmt)  │ │ │ │                        │ │
│ └──────────────────────┘ │ │ └────────────────────────┘ │
│                          │ │                            │
│ ┌──────────────────────┐ │ │                            │
│ │ Private Link         │ │ │                            │
│ │ → Core Banking APIM  │ │ │                            │
│ └──────────────────────┘ │ │                            │
│                          │ │                            │
│ ┌──────────────────────┐ │ │ ┌────────────────────────┐ │
│ │ Key Vault            │ │ │ │ Key Vault              │ │
│ │ (Encryption keys /   │ │ │ │                        │ │
│ │  certificates)       │ │ │ │                        │ │
│ └──────────────────────┘ │ │ └────────────────────────┘ │
└──────────────────────────┘ └────────────────────────────┘
                                                          
┌──────────────────────────────────────────────────────────┐
│ Shared Services                                           │
│ ┌──────────────┐ ┌──────────────┐ ┌───────────────────┐ │
│ │ Log Analytics │ │ Sentinel     │ │ Defender for Cloud│ │
│ │ Workspace    │ │ (Fraud       │ │                   │ │
│ │              │ │  detection)  │ │                   │ │
│ └──────────────┘ └──────────────┘ └───────────────────┘ │
└──────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Computing

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Web App | App Service (Premium v3) / AKS | Availability Zones x3 + Autoscale | 24/365 operation, load variance handling |
| Edge Delivery | Azure Front Door Premium | Global POP, Private Link Origin | Static delivery and security integration |
| WAF | Azure Front Door WAF | OWASP Core Rule Set 3.2 + Bot Protection | Web attack defense |
| Authentication Platform | Microsoft Entra External ID | External tenant, MFA, risk-based authentication | Customer CIAM |

### Database

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Transaction History/Config DB | Azure SQL Database Business Critical | Active Geo-Replication (East/West), Availability Zones | ACID guarantee |
| User Settings/Notifications | Cosmos DB (Session Consistency) | Global Tables (East/West) | Low-latency reference |

### Storage and Messaging

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| Session / OTP | Azure Cache for Redis Enterprise | Availability Zones, Active Geo-Replication | High-speed session management |
| Notification Delivery | Azure Communication Services / Event Grid | SMS and email sending | Transaction notifications and OTP delivery |
| Static Content | Blob Storage (ZRS) + Front Door CDN | Edge caching | SPA asset delivery |
| Audit Logs | Blob Storage (RA-GRS) + WORM policy | Immutable storage | Long-term retention (10 years) |

### Security

| Component | Azure Service | Configuration | Selection Rationale |
|-----------|--------------|---------------|---------------------|
| DDoS Defense | Azure DDoS Protection + Front Door built-in | L3/L4/L7 | Large-scale DDoS attack defense |
| Encryption Key Management | Key Vault (Premium) | CMK management, certificate management | TDE CMK and app encryption keys |
| Fraud Detection | Microsoft Sentinel | Custom analytics rules | Unauthorized login and abnormal transaction detection |
| CSPM | Defender for Cloud | Security score monitoring | Continuous security assessment |
| Privileged Access Management | Entra PIM | JIT access | FISC P-25 compliance |

## FISC Practical Standards Compliance (Internet and Mobile Services)

| FISC Standard | Requirement | Azure Implementation |
|--------------|-------------|---------------------|
| P-112 | Prevention of unauthorized use | Entra External ID MFA + Conditional Access + Bot Protection + Rate Limiting |
| P-113 | Means to confirm usage status | Login history and transaction history display (last login date/time shown on screen) |
| P-115 | Clarification of customer response methods | Azure Bot Service (FAQ) + Azure Communication Services (notifications) |
| P-117 | Identity verification for online account opening | Entra External ID + eKYC API connector integration |
| P-1 | Password protection | Passwordless authentication (FIDO2 / Passkeys) recommended, password policy enforcement |
| P-8 | Identity verification | Risk-based authentication (Entra ID Protection — location, device, behavioral patterns) |
| P-9 | ID unauthorized use prevention | Smart lockout + anomaly detection (Sentinel) + concurrent login control |
| P-14 | Intrusion prevention | Front Door WAF + DDoS Protection + Azure Firewall |

## Availability and DR Design

### Target Values

| Indicator | Target |
|-----------|--------|
| **Availability** | 99.95% (annual downtime within 4.38 hours) |
| **RTO** | < 15 minutes |
| **RPO** | < 5 minutes |

### Response by Failure Level

| Failure Level | Event | Response | RTO |
|--------------|-------|----------|-----|
| Level 1 | Single component failure | App Service instance auto-restart, SQL DB intra-AZ FO | < 30 seconds |
| Level 2 | Availability Zone failure | Front Door routes traffic to healthy AZ, SQL DB synchronous replica FO | < 2 minutes |
| Level 3 | Region failure | Front Door routes to West Japan (see flow below) | < 15 minutes |

### Region Failover Automation Flow

```
┌──────────────────────────────────────────┐
│  Step 1: Failure Detection                │
│    Front Door health probes detect        │
│    East Japan origin anomaly              │
│    + Synthetic monitoring (3 locations)   │
│      alert                               │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 2: Front Door Auto-Routing          │
│    Front Door automatically routes        │
│    traffic to West Japan origin           │
│    * Front Door built-in failover         │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 3: Data Layer Failover              │
│    Azure Automation Runbook               │
│    (executed in West Japan)               │
│    SQL DB Active Geo-Replication →        │
│    West Japan promotion                   │
│    Redis → Active Geo-Replication switch  │
│    Cosmos DB → Write region switch         │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 4: Core Banking Connection Switch   │
│    West Japan IB → West Japan core        │
│    banking APIM Private Link connection   │
│    enabled                                │
│    * Coordinated with core banking        │
│      failover                             │
└────────────────────┬─────────────────────┘
                     ▼
┌──────────────────────────────────────────┐
│  Step 5: Health Check and Notification    │
│    West Japan environment synthetic       │
│    monitoring and health check            │
│    → Failover completion notification     │
│      (internal, customer announcement)    │
└──────────────────────────────────────────┘
```

> **Design Point**: The IB system leverages Front Door's built-in failover feature to automatically route to the West Japan origin when health probes fail. Since backend systems such as core banking are Tier 1, coordination with core banking failover is required in addition to IB standalone failover.

### Backup and Ransomware Protection

| Item | Design |
|------|--------|
| Backup | Azure Backup (GRS) + SQL DB PITR (up to 35 days) |
| Immutable Vault | Azure Backup Immutable Vault (compliance mode) |
| Vault Lock | Once locked, data cannot be deleted or modified until retention period expires |
| Audit Log Storage | Blob Storage (RA-GRS) + immutable (WORM) policy (10-year retention) |
| Restore Testing | Monthly restore tests to a separate environment |

> **Note**: In the event of data encryption/unavailability due to ransomware, recovery is performed from immutable backups. Creating a vault lock in compliance mode makes it immutable, preventing data deletion or modification until the data retention period expires.

### DR Drills

| Item | Details |
|------|---------|
| Fault Injection Testing | Monthly implementation with Azure Chaos Studio + Azure Load Testing |
| Failover Drills | Planned failover of SQL DB Active Geo-Replication conducted quarterly |
| Front Door Failover Drills | Routing failover verification through planned origin downtime |
| Load Testing | Scaling verification under peak traffic (payday/bonus day equivalent) |
| Drill Environment | Conducted in production-equivalent E2E verification environment (production risk avoidance) |

> **Reference**: [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)

## Network Design

```
Azure Front Door Premium (Global)
│
│ Private Link Origin
│
├──▶ Spoke VNet: IB East Japan (10.14.0.0/16)
│    ├── snet-app        (10.14.0.0/24)  — App Service VNet Integration / AKS Nodes
│    ├── snet-db         (10.14.1.0/24)  — SQL Database Private Endpoint
│    ├── snet-redis      (10.14.2.0/24)  — Redis Enterprise Private Endpoint
│    ├── snet-cosmos     (10.14.3.0/24)  — Cosmos DB Private Endpoint
│    ├── snet-pe         (10.14.4.0/24)  — Other Private Endpoints (Key Vault, etc.)
│    ├── snet-core-pe    (10.14.5.0/24)  — Core Banking APIM Private Endpoint
│    └── snet-logic      (10.14.6.0/24)  — Notification Services (Communication Services, etc.)
│
└──▶ Spoke VNet: IB West Japan (10.15.0.0/16)
     ├── (Same subnet configuration)
     └── ...

NSG Rules:
- Inbound: Allow only from Front Door service tag (no direct access)
- Outbound: Via Hub Firewall only (no direct internet access)
- snet-core-pe: Allow only communication to Core Banking APIM (least privilege)
- SQL DB / Redis: Allow only access via Private Endpoint
```

> **Design Point**: Direct outbound internet communication from the IB VNet is prohibited, with external communication permitted only via Azure Firewall in the Hub VNet. Inbound from Front Door is restricted by the Front Door service tag, eliminating direct access that bypasses Front Door.

## Monitoring and Observability

### Synthetic Monitoring

| Item | Details |
|------|---------|
| Monitoring Method | Application Insights availability tests (Standard Test) |
| Monitoring Locations | 3+ locations: East Japan, West Japan, Southeast Asia (third region) |
| Test Content | IB login page display and balance inquiry API simulated requests |
| Test Frequency | 1-5 minute intervals |
| Alert Condition | Alert fires when failures occur at 2+ locations consecutively |

### Microservice Observability

| Component | Tool | Purpose |
|-----------|------|---------|
| Distributed Tracing | Application Insights + OpenTelemetry | E2E tracing and latency analysis from IB to core banking API |
| RUM (Real User Monitoring) | Application Insights JavaScript SDK | End-user actual experience performance measurement |
| Service Map | Application Insights Application Map | Dependency and bottleneck visualization across IB components |
| Metrics Collection | Azure Monitor | Real-time monitoring of CPU, memory, request count, error rate |
| Log Aggregation | Log Analytics Workspace | Integrated log analysis across all components |
| SIEM | Microsoft Sentinel | Unauthorized login detection, abnormal transaction detection, security event correlation analysis |

> For the IB system, end-user experience quality directly impacts customer satisfaction, so **Real User Monitoring (RUM)** for actual browser performance measurement is prioritized.

### Alerts

| Monitoring Item | Tool | Alert Condition |
|----------------|------|-----------------|
| Page Response Time | Application Insights | P95 > 3 seconds |
| API Response Time | Application Insights | P99 > 1 second |
| Error Rate | Application Insights | > 1% |
| Login Failure Rate | Entra External ID + Sentinel | Mass failures in short time (brute force detection) |
| Fraudulent Transaction Pattern | Microsoft Sentinel | Abnormal transfer patterns and high-value transaction detection |
| DDoS Detection | Azure DDoS Protection | Immediate notification on attack detection |
| WAF Block Surge | Front Door WAF logs | Sudden increase in block count |
| DB CPU Usage | Azure Monitor | > 80% |
| Redis Memory Usage | Azure Monitor | > 80% |
| Synthetic Monitoring Failure | Application Insights availability tests | Failure at 2+ locations |
| Front Door Origin Health | Front Door diagnostic logs | Origin health < 80% |

## Deployment and IaC

| Item | Details |
|------|---------|
| IaC | Infrastructure definition with Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Environment Strategy | Development → Staging → Production (promotion method) |
| Deployment Strategy | **Blue-green deployment** (App Service slots / AKS Canary) |
| Test Integration | Azure Load Testing + Chaos Studio integrated into CI/CD pipeline |
| Container Images | Azure Container Registry (Premium, Geo-Replication) |
| Frontend | SPA build → Blob Storage + Front Door CDN delivery |

## Related Resources

- [Azure Well-Architected Framework](https://learn.microsoft.com/azure/well-architected/)
- [Microsoft Entra External ID overview](https://learn.microsoft.com/entra/external-id/customers/overview-customers-ciam)
- [Azure Front Door DDoS protection](https://learn.microsoft.com/azure/frontdoor/front-door-ddos)
- [Azure Web Application Firewall on Azure Front Door](https://learn.microsoft.com/azure/web-application-firewall/afds/afds-overview)
- [App Service Environment v3 overview](https://learn.microsoft.com/azure/app-service/environment/overview)
- [Enterprise deployment using App Service Environment](https://learn.microsoft.com/azure/architecture/reference-architectures/enterprise-integration/ase-standard-deployment)
- [Azure SQL Database Business Critical tier](https://learn.microsoft.com/azure/azure-sql/database/service-tier-business-critical)
- [Azure Cache for Redis Enterprise](https://learn.microsoft.com/azure/azure-cache-for-redis/cache-overview#service-tiers)
- [Continuous validation with Azure Load Testing and Azure Chaos Studio](https://learn.microsoft.com/azure/architecture/guide/testing/mission-critical-deployment-testing)
- [Application Insights availability tests](https://learn.microsoft.com/azure/azure-monitor/app/availability)
- [FISC compliance on Microsoft Cloud](https://learn.microsoft.com/compliance/regulatory/offering-fisc-japan)
