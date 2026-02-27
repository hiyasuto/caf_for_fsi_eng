# API Banking (Open API) Landing Zone

> Azure design guidance for Open API platforms for Electronic Payment Intermediary Service Providers based on Banking Act amendments

## Prerequisites

- This reference architecture targets the Open API publishing infrastructure for Electronic Payment Intermediary Service Providers (PISP/AISP) under the Banking Act. For core banking system connectivity, refer to the [Core Banking Landing Zone](core-banking.md), and for external connectivity, refer to the [External Connectivity Landing Zone](external-connectivity.md).
- The design assumes compliance with the Japanese Bankers Association (JBA) [Open API Message Specification Standard (2nd Edition)](https://www.zenginkyo.or.jp/fileadmin/res/news/news301227_3.pdf) for both read-only and read-write APIs.
- The security profile complies with [Financial-grade API (FAPI) 2.0 Security Profile](https://openid.net/wg/fapi/), building an authorization infrastructure based on OAuth 2.0 / OpenID Connect.
- This architecture is based on the guidance from the [Azure API Management Landing Zone Accelerator](https://learn.microsoft.com/azure/cloud-adoption-framework/scenarios/app-platform/api-management/landing-zone-accelerator).
- Connectivity with on-premises environments assumes private network connectivity via ExpressRoute.

## System Overview

| Item | Details |
|------|------|
| System Name | API Banking Platform (Open API) |
| Main Functions | Read-only APIs (balance inquiry, transaction history), Read-write APIs (transfer instructions), consent management, TPP management |
| FISC Externality | **Sensitivity** — Provision of account information and transaction instructions to external service providers. Read-write APIs have significant externality |
| Importance | **Tier 2 (Read-write APIs equivalent to Tier 1)** |
| Processing Characteristics | REST API (JSON/HTTPS), low-latency responses, burst handling |
| Availability Requirements | 99.95% or higher (read-only), 99.99% or higher (read-write) |

## Use Cases

- Electronic Payment Intermediary Service Providers (FinTech operators) reference bank account information for use in household budgeting apps, accounting software, etc. (Read-only API / AISP)
- Electronic Payment Intermediary Service Providers send transfer instructions to banks based on user consent (Read-write API / PISP)
- External integration of financial transactions such as stock/investment trust trading orders and fund transfers (transfers/remittances)
- Other group company apps (securities, insurance, etc.) within the banking group perform account integration through APIs (intra-group API)
- Market information inquiry such as stock prices and foreign exchange rates, point balance inquiry (public/lightweight API)
- Providing automated integration APIs with ERP/accounting systems for corporate customers (corporate API)
- Deployment of BaaS (Banking as a Service) model through the API platform

## FISC Standards Positioning

API Banking is classified as a "system with sensitivity" under FISC standards as a system that provides banking functions to external service providers. In particular, read-write APIs (transfer instructions, etc.) require safety measures comparable to core banking systems, as unauthorized use could result in direct financial losses.

**Applicable Key Standards**:
- C-1 to C-3 (C1–C3): Safety measure policies and plans (including supplementary standards for external connections)
- P-1 to P-9 (P1–P9): Authentication and authorization (strong authentication compliant with FAPI is mandatory)
- P-3: **Protection of stored data** — Encryption of transaction data and customer information
- P-14 to P-16 (P14–P16): Intrusion prevention and monitoring (threat countermeasures specific to APIs)
- P-25 to P-28 (P25–P28): Access privilege management (privilege control per TPP)
- P-34: **External connection management** — Protection and monitoring of connection paths with TPPs
- P-39 to P-45 (P39–P45): Backup (Tier 1 level for read-write APIs)
- P-150: Outsourcing and external connection management (TPP connection contract management)
- P-151: Cloud usage management

## Architecture Characteristics

### FAPI 2.0 Compliant Authorization Infrastructure

To achieve financial-grade API security, an authorization infrastructure compliant with the FAPI 2.0 Security Profile is built.

| FAPI Requirement | Implementation Method | Azure Service |
|----------|---------|--------------|
| Client Authentication | mTLS / private_key_jwt | API Management client certificate validation policy |
| PKCE (Proof Key for Code Exchange) | S256 mandatory | Microsoft Entra ID / Entra External ID |
| PAR (Pushed Authorization Request) | Pre-registration of authorization requests | Custom authorization server (on AKS) |
| Sender-Constrained Token | mTLS Certificate-Bound Token | API Management validate-jwt + certificate binding |
| Consent Management | Explicit consent acquisition and management | Cosmos DB (consent records) + custom UI |
| ID Token Encryption | JWE (A256GCM) | Key Vault (encryption key management) |

### Security Policies by API Product

On a single API Management gateway, the API Management Products feature is leveraged to apply tiered security policies based on the nature of each API. Rather than separating into two gateway layers, a **unified gateway × product-specific policy** configuration is adopted to achieve both operational centralization and security consistency.

| API Product | Target APIs | Authentication Method | Security Level |
|---------|--------|---------|-----------------|
| `public-data` | Market information, exchange rates | API Key (Subscription Key) | Low (public information) |
| `user-readonly` | Own account balance inquiry, transaction history inquiry | OAuth 2.0 + PKCE (Entra External ID) | Medium (personal information) |
| `aisp-fapi` | Read-only APIs for TPPs | FAPI 2.0 (mTLS + Certificate-Bound Token) | High (TPP integration) |
| `pisp-fapi` | Read-write APIs for TPPs (transfers, etc.) | FAPI 2.0 (mTLS + PAR + sender constraint) | Highest (financial transactions) |

> **Design Decision**: In the AWS reference architecture, a two-layer configuration is adopted that physically separates Amazon Cognito (non-FAPI compliant) from an external FAPI-compliant authorization server. In Azure, Microsoft Entra ID / External ID natively provides OAuth 2.0 / OIDC, and the API Management policy engine can perform mTLS and Certificate-Bound Token validation at the gateway level, making a **unified architecture that applies security levels per product on a single gateway** the optimal choice.

### Authorization Server Options

The FAPI 2.0 compliant authorization server is selected from the following three patterns based on organizational requirements.

| Option | Product Examples | Characteristics | Recommended Use Case |
|--------|-------|------|-----------|
| **Entra ID + APIM Policy** | Microsoft Entra ID / External ID | Azure native. PKCE and OAuth 2.0 are supported as standard. mTLS and Certificate-Bound Token are supplemented by APIM policies | When maximizing Azure integration (recommended) |
| **3rd Party Authorization Server** | Authlete | Certified for FAPI 1.0/2.0. Advanced features such as PAR, RAR, and CIBA are included as standard | When FAPI certification is a mandatory requirement |
| **OSS-based** | Keycloak (on AKS) | FAPI 1.0 compatible. High degree of customization freedom. Maximum operational overhead | When existing Keycloak assets are available |

> **Recommended Configuration**: The recommended configuration uses Entra ID as the base authentication infrastructure, with FAPI 2.0 specific requirements (mTLS Certificate Binding, PAR, etc.) supplemented by API Management custom policies and a lightweight authorization extension service on AKS. When adopting a dedicated authorization server such as Authlete, it should also be placed behind API Management, with traffic control and monitoring at the gateway layer being unified.

### Custom Domain and TLS Certificate Management

As the Open API platform is an externally published service, proper management of custom domains and TLS certificates is required.

| Component | Example Domain | TLS Certificate | Management Method |
|-------------|-----------|----------|---------|
| Azure Front Door | `api.bank.co.jp` | Front Door managed certificate (auto-renewal) | Front Door standard feature |
| API Management Gateway | `gateway.api.bank.co.jp` | Key Vault integration (auto-rotation) | Key Vault + APIM integration |
| Developer Portal | `developer.api.bank.co.jp` | Key Vault integration | App Service custom domain |
| Authorization Endpoint | `auth.api.bank.co.jp` | Key Vault integration | AKS Ingress + cert-manager |

**DNS Configuration**:
- `api.bank.co.jp` → Azure Front Door (CNAME) → APIM (Private Link Origin)
- Azure Private DNS Zone for internal name resolution (VNet only)
- Custom domain DNS is centrally managed with Azure DNS (CA issuer restriction via CAA records)

### JBA Message Specification Standard Compliance

APIs are designed based on the Open API Message Specification Standard (2nd Edition) established by the JBA for both read-only and read-write APIs.

**Read-only APIs (for AISP)**:

| API | Example Endpoint | Main Response Items |
|-----|----------------|-------------|
| Balance Inquiry | `GET /accounts/{id}/balances` | Account identifier, currency code (ISO 4217), current balance, reference date |
| Transaction History Inquiry | `GET /accounts/{id}/transactions` | Transaction date, amount, description, transaction type, balance |
| Account List | `GET /accounts` | Account number, account type, account holder name |

**Read-write APIs (for PISP)**:

| API | Example Endpoint | Main Request Items |
|-----|----------------|-------------|
| Transfer Instruction | `POST /payments/domestic-transfers` | Destination account information, amount, processing date, authentication information |
| Transfer Status Inquiry | `GET /payments/{id}/status` | Processing status, receipt number, error code |
| Transfer Cancellation | `DELETE /payments/{id}` | Cancellation reason, authentication information |

### API Gateway Architecture

A multi-layered defense API gateway is built with Azure API Management Premium v2 as the core.

```
TPP (FinTech)              Bank Users
     │                       │
     ▼                       ▼
┌──────────────────────────────────────┐
│ Azure Front Door Premium             │
│ - DDoS Protection                    │
│ - WAF (OWASP Top 10 / API Threats)   │
│ - Geo-filtering (Japan only)         │
└──────────┬───────────────────────────┘
           ▼
┌──────────────────────────────────────┐
│ Azure API Management Premium v2      │
│ - VNet Injection (Fully Private)     │
│ - mTLS Client Authentication         │
│ - OAuth 2.0 / FAPI Policy           │
│ - Rate Limiting / Quota Management   │
│ - API Versioning                     │
│ - Request/Response Validation        │
│ - Backend Circuit Breaker            │
└──────────┬───────────────────────────┘
           ▼
┌──────────────────────────────────────┐
│ Backend Microservices (AKS)           │
│ ┌─────────┐ ┌─────────┐ ┌─────────┐ │
│ │Authz    │ │Read-only│ │Read-    │ │
│ │Service  │ │API      │ │write API│ │
│ └────┬────┘ └────┬────┘ └────┬────┘ │
│      │           │           │       │
│      ▼           ▼           ▼       │
│ ┌─────────┐ ┌─────────┐ ┌─────────┐ │
│ │Consent  │ │TPP Mgmt │ │Audit    │ │
│ │Service  │ │Service  │ │Service  │ │
│ └─────────┘ └─────────┘ └─────────┘ │
└──────────────────────────────────────┘
```

### TPP (Electronic Payment Intermediary Service Provider) Management

Strict TPP management is implemented to ensure that only Electronic Payment Intermediary Service Providers registered with the Financial Services Agency (FSA) can use the APIs.

| Management Item | Implementation Method |
|----------|---------|
| TPP Registration Review | Verification of FSA registration number, security audit (ISO 27001, etc.) |
| Client Certificate Management | Key Vault + mTLS. Certificate expiration monitoring and automatic rotation |
| API Product/Subscription Management | API Management Products (separation of read-only/read-write) |
| Rate Limiting | Per-TPP, per-API product call limits (rate-limit-by-key policy) |
| Quota Management | Monthly call count limits (quota-by-key policy) |
| TPP Monitoring Dashboard | Call statistics via Application Insights + Workbooks |
| Contract Management | API usage contracts based on the Banking Act (compliant with JBA model terms) |

### Consent Management

A consent management infrastructure is built to centrally manage which accounts and which operations each user has authorized for each TPP.

```
User ──▶ Consent Screen (Bank Domain) ──▶ Consent Record Creation
                                         │
                                         ▼
                                    Cosmos DB
                                    ┌───────────────────────┐
                                    │ consent_id: "c-001"   │
                                    │ user_id: "u-123"      │
                                    │ tpp_id: "tpp-456"     │
                                    │ scope: ["balances",   │
                                    │         "transactions"]│
                                    │ accounts: ["acct-789"]│
                                    │ granted_at: "2025-..."│
                                    │ expires_at: "2026-..."│
                                    │ status: "active"      │
                                    │ revoked_at: null      │
                                    └───────────────────────┘
```

**Consent Lifecycle**:
1. **Consent Acquisition**: The user explicitly grants access permission to the TPP on the bank's consent screen
2. **Consent Verification**: Consent records are verified via API Management policies during API calls
3. **Consent Renewal**: TPP requests re-consent before expiration (refresh flow)
4. **Consent Revocation**: Users can revoke consent at any time through the bank's channels
5. **Consent Audit**: All consent operations are recorded in a Ledger table (tamper-proof)

### Read-Write API Transaction Guarantees

Read-write APIs (transfer instructions, etc.) involve monetary transactions, so strict transaction guarantees are implemented between the API layer and the core banking system.

| Requirement | Implementation Method |
|------|---------|
| Idempotency | x-idempotency-key header + deduplication via Redis |
| Asynchronous Processing | Transfer instruction → receipt number return → status inquiry pattern |
| Compensating Transaction | Distributed transactions via Saga pattern (Orchestration type) |
| Double Submission Prevention | Duplicate check of x-idempotency-key in API Management |
| Timeout Control | Transfer instruction: 30 seconds, balance inquiry: 5 seconds |
| Retry Control | Exponential Backoff + Circuit Breaker |

## Architecture Diagram

```
                    ┌────────────────────────────────────────────────────────────────────────┐
                    │                        Azure (East Japan Region)                        │
                    │                                                                        │
 TPP (FinTech)     │  ┌──────────────────────────────────────────────────────────────────┐   │
 ┌──────────┐      │  │                    API Banking Spoke VNet (10.30.0.0/16)         │   │
 │FinTech   │      │  │                                                                  │   │
 │App       │──┐   │  │  ┌────────────────────────────────────────────────────────────┐  │   │
 └──────────┘  │   │  │  │ Frontend Subnet (10.30.1.0/24)                             │  │   │
 ┌──────────┐  │   │  │  │  ┌──────────────────────────────────────────────────────┐  │  │   │
 │FinTech   │  │   │  │  │  │ Azure API Management Premium v2                      │  │  │   │
 │App       │──┤   │  │  │  │  - VNet Injection (No Public IP)                     │  │  │   │
 └──────────┘  │   │  │  │  │  - mTLS + FAPI Policy                                │  │  │   │
               │   │  │  │  │  - rate-limit-by-key / quota-by-key                   │  │  │   │
               │   │  │  │  │  - validate-jwt / validate-content                    │  │  │   │
 Bank Users   │   │  │  │  │  - Circuit Breaker (Backend Protection)                │  │  │   │
 ┌──────────┐  │   │  │  │  └──────────────────────────────────────────────────────┘  │  │   │
 │Consent   │──┤   │  │  └────────────────────────────────────────────────────────────┘  │   │
 │Screen    │  │   │  │                                                                  │   │
 │(Bank)    │  │   │  │  ┌────────────────────────────────────────────────────────────┐  │   │
 └──────────┘  │   │  │  │ App Subnet (10.30.2.0/24)                                  │  │   │
      ─────────┘   │  │  │  ┌────────────┐ ┌────────────┐ ┌────────────┐              │  │   │
          │        │  │  │  │Authz       │ │Read-only   │ │Read-write  │              │  │   │
  Azure Front Door │  │  │  │Service     │ │API         │ │API         │              │  │   │
  + WAF Policy     │  │  │  │(FAPI/OAuth)│ │(AISP)      │ │(PISP)      │              │  │   │
          │        │  │  │  └────────────┘ └────────────┘ └────────────┘              │  │   │
          └────────┤  │  │  ┌────────────┐ ┌────────────┐ ┌────────────┐              │  │   │
                   │  │  │  │Consent     │ │TPP Mgmt    │ │Audit       │              │  │   │
                   │  │  │  │Service     │ │Service     │ │Service     │              │  │   │
                   │  │  │  └────────────┘ └────────────┘ └────────────┘              │  │   │
                   │  │  │  * AKS Private Cluster (3 AZ distributed)                  │  │   │
                   │  │  └────────────────────────────────────────────────────────────┘  │   │
                   │  │                                                                  │   │
                   │  │  ┌────────────────────────────────────────────────────────────┐  │   │
                   │  │  │ Data Subnet (10.30.3.0/24)                                 │  │   │
                   │  │  │  ┌────────────┐ ┌────────────┐ ┌────────────┐              │  │   │
                   │  │  │  │Cosmos DB   │ │Azure Cache │ │Azure SQL   │              │  │   │
                   │  │  │  │(Consent/   │ │for Redis   │ │Ledger      │              │  │   │
                   │  │  │  │TPP)        │ │(Idempot.)  │ │(Audit Log) │              │  │   │
                   │  │  │  └────────────┘ └────────────┘ └────────────┘              │  │   │
                   │  │  └────────────────────────────────────────────────────────────┘  │   │
                   │  │                                                                  │   │
                   │  │  ┌────────────────────────────────────────────────────────────┐  │   │
                   │  │  │ Integration Subnet (10.30.4.0/24)                          │  │   │
                   │  │  │  ┌────────────┐ ┌────────────┐ ┌────────────┐              │  │   │
                   │  │  │  │Service Bus │ │Event Hubs  │ │Event Grid  │              │  │   │
                   │  │  │  │(Transfer Q)│ │(API Logs)  │ │(Webhook)   │              │  │   │
                   │  │  │  └────────────┘ └────────────┘ └────────────┘              │  │   │
                   │  │  └────────────────────────────────────────────────────────────┘  │   │
                   │  │                                                                  │   │
                   │  │  ┌────────────────────────────────────────────────────────────┐  │   │
                   │  │  │ Private Endpoint Subnet (10.30.5.0/24)                     │  │   │
                   │  │  │  Key Vault / Storage / Container Registry PE               │  │   │
                   │  │  └────────────────────────────────────────────────────────────┘  │   │
                   │  │                                                                  │   │
                   │  │         ┌─── VNet Peering ───┐                                   │   │
                   │  └─────────┘                    └───────────────────────────────────┘   │
                   │                                                                        │
                   │        Hub VNet (10.0.0.0/16)                                          │
                   │        ├── ExpressRoute Gateway                                        │
                   │        ├── Azure Firewall Premium                                      │
                   │        └── Private DNS Resolver                                        │
                   │                 │                                                      │
                   └─────────────────┼──────────────────────────────────────────────────────┘
                                     │ ExpressRoute
                                     ▼
                    ┌────────────────────────────────────────────┐
                    │ On-Premises                                │
                    │  ┌──────────┐  ┌──────────┐               │
                    │  │ Core     │  │ CRM      │               │
                    │  │ Banking  │  │          │               │
                    │  └──────────┘  └──────────┘               │
                    └────────────────────────────────────────────┘
```

## Azure Service Configuration

### Compute

| Service | Purpose | SKU/Configuration |
|---------|------|---------|
| Azure API Management | API Gateway | Premium v2 (VNet Injection, 3 AZ) |
| Azure Kubernetes Service | Backend Microservices | Private Cluster, Standard_D4s_v5 × 6+ |
| Azure Front Door | Global Entry Point | Premium (WAF + Private Link Origin) |

### Data Stores

| Service | Purpose | SKU/Configuration |
|---------|------|---------|
| Azure Cosmos DB | Consent Records / TPP Management | Multi-region Write, Session Consistency |
| Azure Cache for Redis | Idempotency Keys / Sessions / Rate Limiting | Enterprise E10 (Active Geo-Rep) |
| Azure SQL Database | API Usage Statistics / Analytics | Hyperscale (Ledger table enabled) |
| Azure SQL Ledger | Audit Logs (tamper-proof) | Automatic Digest (Azure Confidential Ledger integration) |

### Messaging & Integration

| Service | Purpose | SKU/Configuration |
|---------|------|---------|
| Azure Service Bus | Read-write API Asynchronous Processing | Premium (VNet integration, duplicate detection enabled) |
| Azure Event Hubs | API Access Log Streaming | Standard (Kafka compatible) |
| Azure Event Grid | Webhook Notifications (transfer completion notifications, etc.) | System Topics |

### Security & Authentication

| Service | Purpose | SKU/Configuration |
|---------|------|---------|
| Microsoft Entra ID | Internal Authentication / TPP OIDC Authorization | P2 (Conditional Access + PIM) |
| Microsoft Entra External ID | User Consent Flow (CIAM) | External tenant |
| Azure Key Vault | Certificate / Encryption Key / Secret Management | Premium HSM (FIPS 140-2 Level 3) |
| Azure Managed HSM | FAPI Signing Keys (JWS/JWE) | Standard B1 |

### Monitoring & Governance

| Service | Purpose | SKU/Configuration |
|---------|------|---------|
| Azure Monitor | Metrics / Log Integration | — |
| Application Insights | API Response Time / Error Rate | Workspace-based |
| Microsoft Sentinel | API Security Monitoring | Pay-as-you-go |
| Microsoft Defender for APIs | API Threat Detection | Defender for Cloud P2 |

## Availability & DR Design

### Availability Targets

| API Type | Availability Target | RTO | RPO |
|---------|----------|-----|-----|
| Read-only API | 99.95% | < 15 min | < 5 min |
| Read-write API | 99.99% | < 5 min | ≈ 0 (no message loss) |
| Consent Management | 99.95% | < 15 min | < 1 min |
| Developer Portal | 99.9% | < 1 hour | < 1 hour |

### Response by Failure Level

| Failure Level | Impact Scope | Response Method | Expected RTO |
|-----------|---------|---------|---------|
| L1: AZ Failure | Single AZ | Automatic inter-AZ failover (API Management + AKS) | Automatic (minutes) |
| L2: Service Failure | Specific Service | Circuit Breaker + Fallback Response | Automatic (seconds) |
| L3: Region Failure | Entire East Japan | DR failover to West Japan | < 30 min |
| L4: Data Corruption | Data Layer | Point-in-Time Restore + Ledger Verification | < 2 hours |

### DR Configuration (West Japan Region)

> **Design Point**: By using Microsoft Entra ID (external IdP) for the authentication/authorization infrastructure, synchronization of authentication information between regions is unnecessary. Entra ID can be referenced from the API infrastructure in both regions as a global service, and token validation can continue during DR failover. When adopting a 3rd party authorization server (Authlete, etc.), equivalent benefits can be obtained by selecting a SaaS product with multi-region support.

```
┌──────────────────────────┐     ┌──────────────────────────┐
│   East Japan (Primary)    │     │   West Japan (DR)         │
│                           │     │                          │
│ API Management Premium v2 │ ──▶ │ API Management Premium v2│
│ (Active)                  │     │ (Standby)                │
│                           │     │                          │
│ AKS Cluster               │ ──▶ │ AKS Cluster              │
│ (Active, 3 AZ)            │     │ (Warm Standby)           │
│                           │     │                          │
│ Cosmos DB                 │ ◀─▶ │ Cosmos DB                │
│ (Multi-region Write)      │     │ (Auto Failover)          │
│                           │     │                          │
│ Redis Enterprise          │ ◀─▶ │ Redis Enterprise         │
│ (Active Geo-Rep)          │     │ (Active Geo-Rep)         │
│                           │     │                          │
│ Service Bus Premium       │ ──▶ │ Service Bus Premium      │
│ (Geo-DR paired)           │     │ (Geo-DR paired)          │
└──────────────────────────┘     └──────────────────────────┘
        ▲                                ▲
        └──── Azure Front Door ──────────┘
              (Automatic Failover)
```

### Backup

| Data | Backup Method | Retention Period | Frequency |
|-------|----------------|---------|------|
| Consent Records (Cosmos DB) | Continuous Backup (PITR) | 30 days | Continuous |
| Audit Logs (SQL Ledger) | Automatic Backup + LTR | 10 years | Daily |
| API Usage Statistics | Geo-redundant Backup | 7 years | Daily |
| API Definitions / Policies | Git Repository (IaC) | Indefinite | Per commit |
| Key Vault (Certificates / Keys) | Soft Delete + Purge Protection | 90 days | — |

### DR Drills

| Drill Type | Frequency | Details |
|---------|------|------|
| Cosmos DB Failover | Quarterly | Manual failover execution of Multi-region Write |
| API Management DR Switchover | Semi-annually | Region switchover via Front Door and TPP notification drill |
| Read-write API Failure Simulation | Quarterly | Service Bus fault injection and compensating transaction verification |
| Full DR Drill | Annually | Switchover of all components to West Japan and recovery |

## Network Design

### Subnet Configuration

```
API Banking Spoke VNet - East Japan (10.30.0.0/16)
├── APIM Subnet (10.30.1.0/24)
│   └── API Management Premium v2 (VNet Injection)
├── App Subnet (10.30.2.0/24)
│   └── AKS Private Cluster (Node Pools)
├── Data Subnet (10.30.3.0/24)
│   └── Cosmos DB / Redis / SQL PE
├── Integration Subnet (10.30.4.0/24)
│   └── Service Bus / Event Hubs / Event Grid PE
├── Private Endpoint Subnet (10.30.5.0/24)
│   └── Key Vault / Storage / ACR PE
└── Developer Portal Subnet (10.30.6.0/24)
    └── App Service (Developer Portal Custom UI)

API Banking Spoke VNet - West Japan (10.31.0.0/16)
├── APIM Subnet (10.31.1.0/24)
├── App Subnet (10.31.2.0/24)
├── Data Subnet (10.31.3.0/24)
├── Integration Subnet (10.31.4.0/24)
├── Private Endpoint Subnet (10.31.5.0/24)
└── Developer Portal Subnet (10.31.6.0/24)
```

### NSG Rules (APIM Subnet)

| Direction | Source | Destination | Port | Protocol | Purpose |
|------|--------|------|--------|-----------|------|
| Inbound | Azure Front Door | APIM Subnet | 443 | TCP | API Requests |
| Inbound | AzureLoadBalancer | APIM Subnet | 6390 | TCP | APIM Management |
| Outbound | APIM Subnet | App Subnet | 443 | TCP | Backend Communication |
| Outbound | APIM Subnet | AzureKeyVault | 443 | TCP | Certificate / Secret Retrieval |
| Outbound | APIM Subnet | AzureMonitor | 443 | TCP | Log / Metrics Transmission |
| Outbound | APIM Subnet | Storage | 443 | TCP | Log / Configuration Storage |

### API Traffic Flow

```
TPP ──▶ Front Door ──▶ APIM (mTLS) ──▶ AKS ──▶ Service Bus ──▶ Core Banking
                        │                │              ↑
                        ├─▶ Key Vault    ├─▶ Cosmos DB  │
                        │   (Cert Valid.) │   (Consent   │
                        │                │    Valid.)    │
                        └─▶ Redis        └─▶ SQL Ledger │
                            (Rate Limit)     (Audit Rec.)│
                                                        │
                     Transfer Result ◀── Event Grid ◀───┘
                     (Webhook)
```

## Monitoring & Observability

### API-Specific Monitoring Metrics

| Metric | Threshold | Alert |
|-----------|------|---------|
| API Response Time (P95) | Read-only < 200ms / Read-write < 500ms | Warning: 150% / Critical: 200% |
| API Availability | Read-only 99.95% / Read-write 99.99% | When below target value |
| 4xx Error Rate | < 5% | Warning: 5% / Critical: 10% |
| 5xx Error Rate | < 0.1% | Warning: 0.1% / Critical: 0.5% |
| Rate Limit Hit Rate | — | Abnormal hit increase from specific TPP |
| mTLS Authentication Failure | — | Anomaly detection of failure patterns |
| API Calls with Expired Consent | 0 | Immediate alert for 1 or more |

### Security Monitoring

| Monitoring Item | Detection Method | Response |
|---------|---------|------|
| API Endpoint Scanning | Defender for APIs | Automatic block + SOC escalation |
| Abnormal API Call Patterns | Sentinel Analytics Rule | Confirmation with TPP + suspension consideration |
| Unauthorized Certificate Use | API Management Log Analysis | Immediate certificate revocation |
| Access Attempt Without Consent | Custom Detection Rule | Automatic block + audit record |
| DDoS Attack | Front Door + DDoS Protection | Automatic mitigation + notification |
| OWASP API Threats | WAF + API Management Validation | Automatic block |

### API Dashboard

| Dashboard | Target Audience | Key Display Items |
|-------------|--------|-------------|
| API Operations Dashboard | Operations Team | Availability, latency, error rate, throughput |
| TPP Usage Status | Business | Call count per TPP, API usage distribution, growth trends |
| Security Overview | CISO/SOC | Threat detection, authentication failures, anomalous patterns |
| SLA/KPI Report | Executive Management | SLA achievement rate, TPP count trends, read-write API usage growth |

## Deployment & IaC

### Repository Structure

```
api-banking-platform/
├── infra/
│   ├── modules/
│   │   ├── apim/              # API Management (Bicep)
│   │   ├── aks/               # AKS Private Cluster
│   │   ├── cosmos/            # Cosmos DB (Consent/TPP)
│   │   ├── redis/             # Azure Cache for Redis
│   │   ├── servicebus/        # Service Bus Premium
│   │   ├── keyvault/          # Key Vault + Certificates
│   │   ├── frontdoor/         # Front Door + WAF
│   │   └── monitoring/        # Monitoring / Alerts
│   ├── environments/
│   │   ├── dev.bicepparam
│   │   ├── staging.bicepparam
│   │   └── prod.bicepparam
│   └── main.bicep
├── apis/
│   ├── definitions/           # OpenAPI 3.0 Specifications
│   │   ├── accounts-v1.yaml   # Account API
│   │   ├── balances-v1.yaml   # Balance API
│   │   ├── transactions-v1.yaml # Transaction History API
│   │   └── payments-v1.yaml   # Transfer API
│   ├── policies/              # API Management Policies
│   │   ├── global-policy.xml
│   │   ├── fapi-validation.xml
│   │   ├── rate-limiting.xml
│   │   └── consent-check.xml
│   └── products/              # API Product Definitions
│       ├── aisp-product.json
│       └── pisp-product.json
├── services/
│   ├── auth-service/          # FAPI Authorization Service
│   ├── account-api/           # Read-only API
│   ├── payment-api/           # Read-write API
│   ├── consent-service/       # Consent Management
│   ├── tpp-service/           # TPP Management
│   └── audit-service/         # Audit Service
├── tests/
│   ├── conformance/           # FAPI Conformance Tests
│   ├── security/              # Security Tests
│   └── performance/           # Load Tests
└── docs/
    ├── developer-guide.md     # Developer Guide for TPPs
    └── api-changelog.md       # API Change Log
```

### API Management Policy (FAPI Validation)

```xml
<!-- FAPI 2.0 Compliant Global Policy -->
<policies>
  <inbound>
    <!-- mTLS Client Certificate Validation -->
    <choose>
      <when condition="@(context.Request.Certificate == null)">
        <return-response>
          <set-status code="401" reason="Client certificate required" />
        </return-response>
      </when>
    </choose>
    <!-- TPP Certificate Thumbprint Validation -->
    <validate-client-certificate
      validate-revocation="true"
      validate-trust="true"
      validate-not-before="true"
      validate-not-after="true" />
    <!-- JWT Access Token Validation -->
    <validate-jwt header-name="Authorization"
                  require-scheme="Bearer"
                  output-token-variable-name="jwt">
      <openid-config url="https://login.microsoftonline.com/{tenant}/v2.0/.well-known/openid-configuration" />
      <required-claims>
        <claim name="cnf" match="all">
          <!-- Certificate-Bound Token: Binding verification with mTLS certificate -->
        </claim>
      </required-claims>
    </validate-jwt>
    <!-- Rate Limiting (per TPP) -->
    <rate-limit-by-key
      calls="100" renewal-period="60"
      counter-key="@(context.Request.Certificate.Thumbprint)"
      remaining-calls-header-name="X-RateLimit-Remaining"
      total-calls-header-name="X-RateLimit-Limit" />
    <!-- Request Body Validation (OpenAPI Compliant) -->
    <validate-content
      unspecified-content-type-action="prevent"
      max-size="102400"
      errors-variable-name="validationErrors">
      <content type="application/json" validate-as="json"
               action="prevent" />
    </validate-content>
  </inbound>
</policies>
```

### FAPI Conformance Testing

To verify FAPI compliance, conformance testing is conducted using the [FAPI Conformance Test Suite](https://openid.net/certification/fapi_op_testing/) provided by the OpenID Foundation.

| Test Phase | Details | Timing |
|-------------|------|-------------|
| FAPI 2.0 Security Profile Test | Authorization Code Flow + PKCE + mTLS normal and abnormal cases | Upon completion of authorization infrastructure |
| Certificate-Bound Token Test | Token-certificate binding verification, rejection with different certificates | Upon completion of authorization infrastructure |
| PAR (Pushed Authorization Request) Test | Normal authorization request pre-registration, rejection of invalid requests | Upon completion of authorization infrastructure |
| TPP Integration Test | End-to-End communication verification with actual TPP apps | Staging environment |
| Penetration Test | API security assessment based on OWASP API Top 10 | Before production release (annually) |
| Load Test | Maximum load simulation based on TPP count × concurrent calls | Before production release |

### CI/CD Pipeline

```
┌─────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│ Commit   │───▶│ Build    │───▶│ Test     │───▶│ Stage    │───▶│ Prod     │
│          │    │          │    │          │    │          │    │          │
│- API Def │    │- Lint    │    │- FAPI    │    │- Canary  │    │- Blue/   │
│- Policies│    │- Build   │    │  Conform.│    │  Deploy  │    │  Green   │
│- Services│    │- SAST    │    │- Security│    │- TPP     │    │- TPP     │
│          │    │- SBOM    │    │          │    │  Integr. │    │  Notif.  │
│          │    │          │    │- Load    │    │  Test    │    │          │
└─────────┘    └──────────┘    └──────────┘    └──────────┘    └──────────┘
```

### API Versioning Strategy

| Policy | Details |
|------|------|
| Versioning Method | URL path-based (`/v1/accounts`, `/v2/accounts`) |
| Backward Compatibility | Deletion or type changes of existing fields are prohibited. Only additions are allowed |
| Deprecation Notice | Deprecation notice via `Sunset` HTTP header (at least 6 months in advance) |
| Parallel Operation Period | Previous versions are operated in parallel for at least 12 months |
| Change Notification | Email notification to TPPs + announcement on developer portal |

## Related Resources

### Microsoft Learn

- [Azure API Management Landing Zone Accelerator](https://learn.microsoft.com/azure/cloud-adoption-framework/scenarios/app-platform/api-management/landing-zone-accelerator)
- [API Management Security Design](https://learn.microsoft.com/azure/cloud-adoption-framework/scenarios/app-platform/api-management/security)
- [API Management Network Design](https://learn.microsoft.com/azure/cloud-adoption-framework/scenarios/app-platform/api-management/network-topology-and-connectivity)
- [API Management Premium v2 VNet Injection](https://learn.microsoft.com/azure/api-management/inject-vnet-v2)
- [API Management Authentication and Authorization](https://learn.microsoft.com/azure/api-management/authentication-authorization-overview)
- [API Management Rate Limiting](https://learn.microsoft.com/azure/api-management/api-management-sample-flexible-throttling)
- [API Management Backend Circuit Breaker](https://learn.microsoft.com/azure/api-management/backends#circuit-breaker)
- [Microsoft Defender for APIs](https://learn.microsoft.com/azure/defender-for-cloud/defender-for-apis-introduction)
- [Developer Experience Design with Azure API Management and GitHub](https://learn.microsoft.com/azure/architecture/example-scenario/web/design-api-developer-experiences-management-github)
- [Azure Cosmos DB — Continuous Backup](https://learn.microsoft.com/azure/cosmos-db/continuous-backup-restore-introduction)
- [Azure SQL Database Ledger](https://learn.microsoft.com/azure/azure-sql/database/ledger-overview)

### Industry Standards & Regulations

- [Financial-grade API (FAPI) 2.0 Security Profile — OpenID Foundation](https://openid.net/wg/fapi/)
- [JBA Open API Message Specification Standard (2nd Edition)](https://www.zenginkyo.or.jp/fileadmin/res/news/news301227_3.pdf)
- [JBA Model Terms for API Usage Contracts under the Banking Act](https://www.zenginkyo.or.jp/news/2018/n10918/)
- [FSA Electronic Payment Intermediary Service Provider Registration List](https://www.fsa.go.jp/menkyo/menkyoj/denshikessai.pdf)
- [FISC Security Standards (13th Edition)](https://www.fisc.or.jp/)

### Case Studies

- [ClearBank — Banking API Platform with Azure API Management](https://customers.microsoft.com/story/1790114264617229624-clearbank-azure-api-management-banking-and-capital-markets-en-united-kingdom)
