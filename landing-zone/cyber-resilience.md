# Cyber Resilience Landing Zone

> Azure design guidance for rapid recovery from cyber attacks (ransomware, etc.) and business continuity

## Prerequisites

- This reference architecture targets designs that assume cyber attacks will occur, and addresses logical isolation of backups, recovery to alternate environments, and network isolation of compromised systems.
- This architecture is positioned as a **cross-cutting security layer** used in combination with each system-specific Landing Zone (core banking, foreign exchange settlement, etc.).
- It complies with the FSA "Guidelines on Cybersecurity in the Financial Sector" (published October 2024) and the FISC Security Standards 13th Edition cyber resilience enhancement requirements.
- Connectivity with on-premises environments assumes private network connectivity via ExpressRoute.

## System Overview

| Item | Details |
|------|---------|
| System Name | Cyber Resilience Platform |
| Main Functions | Backup isolation, recovery from cyber attacks, automated network isolation, forensic support |
| FISC Externality | **Cross-cutting platform** — impacts business continuity of all workloads |
| Criticality | **Tier 1 (Highest)** |
| Processing Characteristics | Event-driven (automated response triggered by security alerts) |
| Availability Requirements | Aligned with production workload SLA |

## Use Cases

- Rapidly recover to an alternate environment from clean backup data taken before infection during a ransomware incident
- Automatically isolate compromised systems via network isolation upon cyber attack detection, minimizing the blast radius
- Logically isolate backup data to prevent attackers from encrypting or deleting backups
- Perform evidence preservation and safe analysis in an isolated environment for forensic investigation
- Verify the effectiveness of recovery procedures through periodic Cyber Recovery Drills

## FISC Standards Positioning

Cyber resilience is a priority area strengthened in FISC 13th Edition, directly addressing the FSA Guidelines' "2.3.3 Data Protection" and "Operational Resilience" requirements.

**Applicable Key Standards**:
- C-20 to C-24: Outsourcing management / cloud risk (clarification of responsibility boundaries)
- C-28: Supply chain security (newly established in 13th Edition)
- P-25 to P-30: Cybersecurity measures (detection, response, recovery)
- P-39 to P-45: Backup (logical isolation, tamper prevention)
- P-71, P-73, P-73-1: DR / contingency plan
- P-150 to P-153: AI safety measures (including defense against AI-powered attacks)

## Architecture Characteristics

### Account Design with Subscription Separation

To ensure the effectiveness of cyber resilience, **4 subscriptions** are operated in isolation. This guarantees the safety of backup data and recovery environments even if the workload environment is compromised.

| Subscription | Role | Access Permissions |
|-------------|------|-------------------|
| **Workload** | Each production system (core banking, etc.) runs here | Regular operations team |
| **Data Bunker** | Logically isolated backup storage | Security administrators only (MUA required) |
| **Restore** | Recovery environment completely separate from production | Incident response team |
| **Forensic** | Evidence preservation and analysis of compromised systems | Security investigation team |

> **Design Rationale**: Even if the administrator privileges of the workload subscription are compromised, the data bunker is placed in a separate subscription (recommended: separate tenant), so access to backup data is blocked. Multi-user Authorization (MUA) via Azure Resource Guard prevents backup deletion by a single administrator.

### Logical Isolation of Backups

To address the risk of ransomware infecting and encrypting backups, the following defense-in-depth measures are implemented.

#### Immutable Vault

```
┌─────────────────────────────────────────────────────────────────┐
│                    Workload Subscription                         │
│  ┌──────────────┐    Azure Backup    ┌───────────────────────┐  │
│  │ Production    │ ──────────────→  │ Recovery Services Vault │  │
│  │ VM/DB         │  (Daily/Multiple) │  (Soft Delete Enabled) │  │
│  └──────────────┘                    └───────┬───────────────┘  │
└──────────────────────────────────────────────┼──────────────────┘
                                               │ Cross-subscription
                                               │ Replication
┌──────────────────────────────────────────────┼──────────────────┐
│                    Data Bunker Subscription                      │
│                                              ▼                  │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │         Immutable Vault (Immutable Lock)                   │  │
│  │  ┌─────────────────────────────────────────────────────┐  │  │
│  │  │ - Immutability: Enabled (Irreversible Lock recommended)│  │  │
│  │  │ - Soft Delete: Always-On (cannot be disabled)          │  │  │
│  │  │ - Retention: Minimum 180 days (extend per regulations) │  │  │
│  │  │ - MUA: Multi-user authorization via Resource Guard     │  │  │
│  │  │ - Encryption: CMK (Customer Managed Key)               │  │  │
│  │  └─────────────────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │  Resource Guard (Separate tenant recommended)              │  │
│  │  - Do not grant Contributor permissions to Backup admins   │  │
│  │  - Protected operations: Delete/Shorten retention/         │  │
│  │    Disable Soft Delete                                     │  │
│  └───────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────┘
```

#### Multi-user Authorization (MUA)

For critical Azure Backup operations (backup deletion, shortening retention period, disabling Soft Delete), multi-user authorization via **Resource Guard** is enforced.

| Configuration Pattern | Isolation Level | Recommendation |
|----------------------|----------------|---------------|
| Same subscription | Lowest | Not recommended |
| Separate subscription / Same tenant | Medium | Acceptable |
| **Separate subscription / Separate tenant** | **Highest** | **Recommended** |

> **Implementation Note**: Place Resource Guard in a separate tenant and do not grant Contributor / Backup MUA Admin / Backup MUA Operator permissions on the Resource Guard to Backup administrators. Execution of critical operations requires a Just-in-Time access request via Entra ID Privileged Identity Management (PIM).

### Automated Network Isolation of Compromised Systems

Upon cyber attack detection, compromised systems are automatically isolated from the network.

```
┌──────────────────────────────────────────────────────────────┐
│                    Detection → Isolation Flow                 │
│                                                              │
│  ┌───────────┐      Alert     ┌──────────────────┐           │
│  │ Microsoft  │ ──────────→ │ Microsoft Sentinel │           │
│  │ Defender   │              │  (SIEM/SOAR)      │           │
│  │ for Cloud  │              └────────┬─────────┘           │
│  └───────────┘                        │                      │
│                                       │ Automation Rule      │
│  ┌───────────┐                        ▼                      │
│  │ Defender   │              ┌──────────────────┐           │
│  │ for        │ ──────────→ │  Logic Apps       │           │
│  │ Endpoint   │              │  (Playbook)       │           │
│  └───────────┘              └────────┬─────────┘           │
│                                       │                      │
│                          ┌────────────┼────────────┐        │
│                          ▼            ▼            ▼        │
│                   ┌──────────┐ ┌──────────┐ ┌──────────┐   │
│                   │ NSG      │ │ Entra ID │ │ Admin    │   │
│                   │ Change   │ │ Account  │ │ Notifi-  │   │
│                   │ (Deny All)│ │ Disable  │ │ cation   │   │
│                   │          │ │          │ │ (Teams/  │   │
│                   │          │ │          │ │  Email)  │   │
│                   └──────────┘ └──────────┘ └──────────┘   │
└──────────────────────────────────────────────────────────────┘
```

#### Automated Isolation Actions

| # | Trigger | Action | Implementation Service |
|---|---------|--------|----------------------|
| 1 | Defender for Cloud: Ransomware detection | Add Deny All rule to NSG for affected VM/subnet | Sentinel → Logic Apps |
| 2 | Defender for Endpoint: Malware detection | Network isolation of endpoint | Defender for Endpoint API |
| 3 | Entra ID Protection: High-risk sign-in | Disable compromised account + revoke sessions | Sentinel → Logic Apps |
| 4 | Azure Backup: Destructive operation detection | Enable Soft Delete protection for backup + alert | Defender for Cloud → Logic Apps |
| 5 | GuardRails: Anomalous management operations | Immediate PIM access revocation + approval flow freeze | Sentinel → Logic Apps |

> **Approval Workflow**: For high-impact actions (e.g., isolation of an entire subnet), an approval workflow is configured to prevent business impact from false positives. For low-impact actions (e.g., isolation of a single VM), automated execution is recommended.

### Recovery to Alternate Environment (Restore)

Considering the possibility that the production environment may still be compromised, recovery is designed for **an environment completely separate from production**.

#### Restore Architecture

```
┌──────────────────────────────────────────────────────────────┐
│                    Recovery Flow                              │
│                                                              │
│  ┌────────────────────┐                                      │
│  │ Data Bunker         │                                      │
│  │ (Immutable Vault)  │                                      │
│  └────────┬───────────┘                                      │
│           │                                                   │
│           │ Cross-subscription Sharing                        │
│           │ (Azure Resource Manager)                          │
│           ▼                                                   │
│  ┌──────────────────────────────────────────────────────────┐│
│  │              Restore Subscription                         ││
│  │                                                          ││
│  │  ┌─────────────┐    ┌─────────────────────────────┐     ││
│  │  │ Bicep/       │    │  Recovered Infrastructure    │     ││
│  │  │ Terraform    │───→│  - AKS / Container Apps      │     ││
│  │  │ (IaC Rebuild)│    │  - VNet / NSG / UDR          │     ││
│  │  └─────────────┘    │  - Key Vault / Managed ID     │     ││
│  │                      └─────────────────────────────┘     ││
│  │                                                          ││
│  │  ┌─────────────────────────────────────────────────┐     ││
│  │  │  Data Restore                                    │     ││
│  │  │  - SQL MI: PITR restore from backup              │     ││
│  │  │  - Cosmos DB: Point-in-time restore              │     ││
│  │  │  - Storage: Copy from Immutable Blob             │     ││
│  │  │                                                   │     ││
│  │  │  * DB connection switch performed after manual    │     ││
│  │  │    verification (not automated)                   │     ││
│  │  └─────────────────────────────────────────────────┘     ││
│  └──────────────────────────────────────────────────────────┘│
└──────────────────────────────────────────────────────────────┘
```

#### Recovery Procedure Overview

| # | Step | Details | Automation |
|---|------|---------|-----------|
| 1 | Backup health verification | Health assessment of restore points based on Defender for Cloud ransomware scan results | Automated |
| 2 | Restore subscription preparation | Automated infrastructure rebuild via IaC (Bicep/Terraform) | Automated |
| 3 | Data restore | Cross-subscription restore execution from data bunker | Semi-automated |
| 4 | Data integrity verification | Tamper detection and completeness verification of restored data | Semi-automated |
| 5 | Application connection switch | Connection configuration change to recovery DB and application restart | **Manual** |
| 6 | Business verification | Production switchover after business impact assessment and risk evaluation | **Manual** |

> **Design Rationale**: Steps 5-6 are manual because business impact assessment and risk evaluation of recovery data are required. Especially for Tier 1 systems, human judgment is involved to avoid the risk of unintended data inconsistencies from automated switching.

### Forensic Investigation

Provides evidence preservation and a safe analysis environment for compromised systems.

| Function | Azure Service | Description |
|----------|--------------|-------------|
| VM snapshot capture | Azure Managed Disk Snapshot | Preserve point-in-time snapshots of compromised VMs as evidence |
| Network capture | Azure Network Watcher | Network forensics via packet capture |
| Immutable log storage | Azure Storage (Immutable Policy + Legal Hold) | Tamper prevention and legal preservation of evidence logs |
| Memory dump | Azure VM Extension | Collection of volatile evidence |
| Safe analysis environment | Isolated VNet within forensic subscription | Safely analyze copies of compromised systems in an isolated environment |
| Timeline analysis | Microsoft Sentinel | Visualization of attack chains via MITRE ATT&CK mapping |

> **Chain of Custody**: To maintain evidence integrity, cryptographic hashes and access logs are recorded. Azure Storage Immutable Policy (WORM) and Legal Hold are used together to achieve evidence preservation that withstands legal proceedings.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                          Azure Tenant (Production)                               │
│                                                                                 │
│  ┌───────────────────────────────────────────────────────────────────────────┐  │
│  │ Workload Subscriptions                                                     │  │
│  │                                                                           │  │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐    │  │
│  │  │ Core Banking │ │ FX Settlement│ │ Channel LZ   │ │ Other LZ     │    │  │
│  │  │ LZ           │ │ LZ           │ │              │ │              │    │  │
│  │  │ ┌──────────┐ │ │ ┌──────────┐ │ │ ┌──────────┐ │ │ ┌──────────┐ │    │  │
│  │  │ │Azure     │ │ │ │Azure     │ │ │ │Azure     │ │ │ │Azure     │ │    │  │
│  │  │ │Backup    │ │ │ │Backup    │ │ │ │Backup    │ │ │ │Backup    │ │    │  │
│  │  │ └────┬─────┘ │ │ └────┬─────┘ │ │ └────┬─────┘ │ │ └────┬─────┘ │    │  │
│  │  └──────┼───────┘ └──────┼───────┘ └──────┼───────┘ └──────┼───────┘    │  │
│  │         └────────────────┴────────────────┴────────────────┘             │  │
│  │                          │ Cross-subscription Replication                 │  │
│  └──────────────────────────┼───────────────────────────────────────────────┘  │
│                             ▼                                                  │
│  ┌───────────────────────────────────────────────────────────────────────────┐  │
│  │ Data Bunker Subscription                                                   │  │
│  │                                                                           │  │
│  │  ┌─────────────────────────────────────────────────────────────────────┐  │  │
│  │  │ Immutable Vault (GRS)                                               │  │  │
│  │  │ - Immutable Lock + Soft Delete Always-On + MUA (Resource Guard)     │  │  │
│  │  │ - Cross-Region Restore Enabled                                      │  │  │
│  │  └─────────────────────────────────────────────────────────────────────┘  │  │
│  │                                                                           │  │
│  │  ┌──────────────────────┐  ┌──────────────────────────────────────────┐  │  │
│  │  │ Resource Guard        │  │ Azure Storage (Immutable / Legal Hold)   │  │  │
│  │  │ (Separate tenant      │  │ - WORM storage for logs / evidence       │  │  │
│  │  │  recommended)         │  │                                          │  │  │
│  │  └──────────────────────┘  └──────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────────────────────────┘  │
│                                                                                 │
│  ┌───────────────────────────────────────────────────────────────────────────┐  │
│  │ Security Monitoring Platform (Cross-cutting)                               │  │
│  │                                                                           │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌─────────────┐  │  │
│  │  │ Microsoft    │  │ Defender for │  │ Defender for │  │ Entra ID    │  │  │
│  │  │ Sentinel     │  │ Cloud        │  │ Endpoint     │  │ Protection  │  │  │
│  │  │ (SIEM/SOAR)  │  │              │  │              │  │             │  │  │
│  │  └──────┬───────┘  └──────────────┘  └──────────────┘  └─────────────┘  │  │
│  │         │ Automation Rule + Playbook                                     │  │
│  │         ▼                                                                │  │
│  │  ┌──────────────────────────────────────────────────────────────────┐    │  │
│  │  │ Logic Apps Playbook                                              │    │  │
│  │  │ - NSG Deny All application - Account disable - Backup protection │    │  │
│  │  │ - Teams/Email notification - PIM access revocation               │    │  │
│  │  │ - Evidence preservation trigger                                  │    │  │
│  │  └──────────────────────────────────────────────────────────────────┘    │  │
│  └───────────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────┐
│                         Restore / Forensic Environment                           │
│                                                                                 │
│  ┌──────────────────────────────────┐  ┌──────────────────────────────────────┐│
│  │ Restore Subscription              │  │ Forensic Subscription                ││
│  │                                  │  │                                      ││
│  │ ┌──────────────────────────────┐ │  │ ┌──────────────────────────────────┐ ││
│  │ │ Automated rebuild via        │ │  │ │ Isolated VNet (Internet blocked) │ ││
│  │ │ IaC (Bicep)                  │ │  │ │ - Compromised VM copy analysis   │ ││
│  │ │ - AKS / Container Apps       │ │  │ │ - Memory dump analysis           │ ││
│  │ │ - VNet / NSG                 │ │  │ │ - Malware scanning               │ ││
│  │ │ - Key Vault                  │ │  │ │ - MITRE ATT&CK mapping           │ ││
│  │ └──────────────────────────────┘ │  │ └──────────────────────────────────┘ ││
│  │                                  │  │                                      ││
│  │ ┌──────────────────────────────┐ │  │ ┌──────────────────────────────────┐ ││
│  │ │ Data Restore                  │ │  │ │ Evidence Storage                  │ ││
│  │ │ - SQL MI PITR               │ │  │ │ - Immutable Storage              │ ││
│  │ │ - Cosmos DB Restore         │ │  │ │ - Legal Hold                     │ ││
│  │ │ - Storage Blob Copy         │ │  │ │ - Cryptographic hash /           │ ││
│  │ └──────────────────────────────┘ │  │ │   Access logs                    │ ││
│  └──────────────────────────────────┘  │ └──────────────────────────────────┘ ││
│                                         └──────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Security Monitoring and Detection

| Category | Service | SKU / Configuration | Purpose |
|----------|---------|-------------------|---------|
| SIEM/SOAR | Microsoft Sentinel | Log Analytics Workspace Integration | Security event aggregation, correlation analysis, automated response |
| CSPM/CWPP | Microsoft Defender for Cloud | Enhanced Security (P2) | Ransomware detection, vulnerability management, security score |
| EDR | Microsoft Defender for Endpoint | Plan 2 | Endpoint protection, network isolation, threat hunting |
| ID Protection | Entra ID Protection | P2 | Risk-based authentication, compromised account detection |
| Network | Azure Network Watcher | Standard | Packet capture, flow analysis, connection monitor |
| Threat Intelligence | Microsoft Defender Threat Intelligence | Standard | IoC feed, attacker profiling |

### Backup and Recovery

| Category | Service | SKU / Configuration | Purpose |
|----------|---------|-------------------|---------|
| Backup | Azure Backup | Recovery Services Vault (GRS) | Backup for VM / SQL MI / Cosmos DB / Storage |
| Immutable Storage | Immutable Vault | Irreversible Lock | Tamper prevention of backup data |
| Multi-user Authorization | Resource Guard | Separate tenant deployment recommended | MUA for critical operations (delete/shorten retention) |
| DR | Azure Site Recovery | Standard | VM replication and failover |
| DB Recovery | SQL MI / Cosmos DB | PITR (Point-in-Time Restore) | Database point-in-time restore |
| Evidence Storage | Azure Storage | Immutable Policy + Legal Hold | WORM storage for forensic evidence |

### Automated Response

| Category | Service | SKU / Configuration | Purpose |
|----------|---------|-------------------|---------|
| Workflow | Azure Logic Apps | Consumption / Standard | Sentinel Playbook (automated isolation and notification) |
| Automation | Azure Automation | Runbook | NSG rule changes and resource isolation scripts |
| IaC | Bicep / Terraform | — | Automated rebuild of restore environment |
| Privileged Access Management | Entra ID PIM | P2 | Just-in-Time access and emergency access management |

### Compute (Restore Environment)

| Category | Service | SKU / Configuration | Purpose |
|----------|---------|-------------------|---------|
| Container | AKS / Container Apps | Same configuration as production | Application redeployment |
| VM | Azure Virtual Machines | Same configuration as production | Restore of VM-based workloads |
| DB | SQL MI / Cosmos DB | Restore instance | Database recovery target |

## Availability and DR Design

### Backup Strategy

| Target | Backup Frequency | Retention Period | Replication | Isolation Method |
|--------|-----------------|-----------------|-------------|-----------------|
| Azure VM | Daily + Every 4 hours | 180 days or more | GRS (Cross-Region) | Immutable Vault (Data Bunker) |
| SQL MI | Automatic (5-10 min intervals) | PITR 35 days + LTR 1 year or more | Failover Group + GRS | Immutable Vault |
| Cosmos DB | Continuous backup | PITR 30 days + Periodic LTR | Multi-region | Immutable Vault |
| Storage (Blob) | — | Versioning + Immutable | GRS / RA-GRS | Immutable Policy + Legal Hold |
| Key Vault | Automatic | — | Soft Delete 90 days + Purge Protection | Separate subscription |

### Defender for Cloud and Backup Integration

Microsoft Defender for Cloud ransomware alerts are integrated with Azure Backup to automatically protect backup recovery points upon ransomware detection.

| Function | Description |
|----------|-------------|
| Restore point health assessment | Detect ransomware infection in backup snapshots using Defender for Servers signals |
| Automated protection enhancement | Automatically extend recovery point expiration via Logic Apps upon ransomware alert |
| Clean restore point identification | Rapidly identify safe restore points before infection and reduce recovery time |

### Recovery Objectives

| Scenario | RTO | RPO | Recovery Method |
|----------|-----|-----|----------------|
| Single VM ransomware infection | Within 4 hours | 4 hours (depends on backup frequency) | Restore from Immutable Vault |
| Entire subnet compromise | 8-24 hours | 4 hours | Full recovery to restore subscription |
| Region failure + Cyber attack | 24-48 hours | 4 hours | Cross-Region Restore (paired region) |
| Tier 1 system (core banking, etc.) | Per each LZ's RTO | Per each LZ's RPO | Coordinated with each LZ's DR design |

## Network Design

### Network Isolation by Subscription

Cyber resilience-related subscriptions use **independent VNets** separate from the workload Hub-Spoke network, allowing only the minimum required connectivity.

| Subscription | VNet CIDR | Hub Connection | Internet |
|-------------|-----------|---------------|----------|
| Data Bunker | 10.32.0.0/16 | **None** (fully isolated) | **None** |
| Restore | 10.33.0.0/16 | Peering only when needed | Restricted (patching only) |
| Forensic | 10.34.0.0/16 | **None** (fully isolated) | **None** |

> **Design Rationale**: The data bunker is accessed only via the Azure Backup management plane and does not require data plane network connectivity. The forensic environment is fully isolated to prevent evidence contamination.

### NSG Automated Isolation Rules

Example of isolation rules applied by Sentinel Playbook:

| Priority | Direction | Action | Source | Destination | Port | Purpose |
|----------|-----------|--------|--------|-------------|------|---------|
| 100 | Inbound | Deny | Any | Compromised subnet | Any | Block external access |
| 101 | Outbound | Deny | Compromised subnet | Any | Any | Prevent lateral movement |
| 102 | Inbound | Allow | Forensic VNet | Compromised subnet | 22, 3389 | Allow investigation access only |

## Monitoring and Observability

### Sentinel Detection Rules

| Rule Name | Data Source | Detection Logic | Severity |
|-----------|------------|----------------|----------|
| Ransomware indicator detection | Defender for Cloud | Ransomware signature and behavioral pattern matching | Critical |
| Backup destructive operations | Azure Activity Log | Backup deletion / retention shortening / Soft Delete disabling | Critical |
| Anomalous mass file encryption | Defender for Endpoint | Mass file changes and encryption patterns in a short period | High |
| Privileged account anomalous usage | Entra ID | Privileged operations from outside normal hours / anomalous IPs | High |
| Security tool disabling | Azure Activity Log | Disabling or modifying Defender / Sentinel / NSG | Critical |
| Event Log clearing | Windows Security Log | Clearing of security event logs | High |

### Dashboard and Reporting

| Item | Tool | Frequency |
|------|------|-----------|
| Security score | Defender for Cloud Secure Score | Real-time |
| Backup health | Azure Business Continuity Center | Daily |
| Immutable Vault compliance | Azure Policy | Real-time |
| Incident response time (MTTR) | Sentinel Workbook | Monthly |
| Cyber recovery drill results | Custom Workbook | Quarterly |

## Cyber Recovery Drill

Regular drills verify the effectiveness and required time of recovery procedures.

### Drill Scenarios

| # | Scenario | Frequency | Verification Items |
|---|---------|-----------|-------------------|
| 1 | Single VM ransomware infection → Isolation → Restore | Quarterly | Automated isolation operation verification, restore duration |
| 2 | Backup deletion attempt → MUA block confirmation | Semi-annually | Resource Guard effectiveness, PIM flow |
| 3 | Full Tier 1 system recovery (restore subscription) | Annually | Full procedure: IaC rebuild + data restore + business verification |
| 4 | Cross-Region Restore (paired region recovery) | Annually | Recovery from GRS replica, RPO/RTO achievement confirmation |

> **Drill Environment**: Azure Chaos Studio is used to perform fault injection simulating ransomware infection and verify actual recovery procedures. Drill results are recorded as FISC audit trails.

## Deployment and IaC

| Item | Details |
|------|---------|
| IaC | Infrastructure definition via Bicep / Terraform |
| CI/CD | Automated deployment via GitHub Actions |
| Immutable Vault configuration | Automated application via Azure Policy (enforced on all Recovery Services Vaults) |
| Resource Guard | Deployed via Bicep to a separate tenant, automated PIM role assignment |
| Sentinel Playbook | Managed as Logic Apps ARM templates |
| Recovery environment templates | IaC templates for restore subscription pre-prepared and tested |
| Drill automation | Regular drills via Azure Chaos Studio + Azure DevOps pipelines |

## Governance via Azure Policy

Cyber resilience requirements are enforced via Azure Policy.

| Policy | Effect | Target |
|--------|--------|--------|
| Enforce Immutable Vault on Recovery Services Vault | DeployIfNotExists | All subscriptions |
| Deny disabling Soft Delete | Deny | Recovery Services Vault |
| Enforce GRS / ZRS (deny LRS) | Deny | Recovery Services Vault |
| Detect Vaults without MUA (Resource Guard) configured | Audit | Recovery Services Vault |
| Enforce Defender for Cloud enablement | DeployIfNotExists | All subscriptions |
| Enforce Defender for Servers Plan 2 | DeployIfNotExists | VM subscriptions |
| Enforce NSG flow log enablement | DeployIfNotExists | All NSGs |

## Related Resources

- [Azure Backup: Protection from Ransomware](https://learn.microsoft.com/azure/security/fundamentals/backup-plan-to-protect-against-ransomware)
- [Azure Backup: Immutable Vault](https://learn.microsoft.com/azure/backup/backup-azure-immutable-vault-concept)
- [Azure Backup: Multi-user Authorization (Resource Guard)](https://learn.microsoft.com/azure/backup/multi-user-authorization-concept)
- [Azure Backup: Soft Delete](https://learn.microsoft.com/azure/backup/backup-azure-security-feature-cloud)
- [Azure Backup: Cross Region Restore](https://learn.microsoft.com/azure/backup/backup-azure-arm-restore-vms#cross-region-restore)
- [Defender for Cloud: Ransomware Alert and Azure Backup Integration](https://learn.microsoft.com/azure/backup/backup-azure-integrate-microsoft-defender-using-logic-apps)
- [Defender for Cloud: Backup Threat Detection](https://learn.microsoft.com/azure/backup/threat-detection-overview)
- [Microsoft Sentinel: Automated Threat Response with Playbooks](https://learn.microsoft.com/azure/sentinel/automation/automate-responses-with-playbooks)
- [Microsoft Sentinel: Automation Rules](https://learn.microsoft.com/azure/sentinel/automate-incident-handling-with-automation-rules)
- [Azure Security Benchmark: Incident Response](https://learn.microsoft.com/security/benchmark/azure/mcsb-v2-incident-response)
- [Azure Security Benchmark: Backup and Recovery](https://learn.microsoft.com/security/benchmark/azure/mcsb-v2-backup-recovery)
- [Azure Ransomware Protection Features](https://learn.microsoft.com/azure/security/fundamentals/ransomware-features-resources)
- [Azure Incident Response Overview](https://learn.microsoft.com/azure/security/fundamentals/incident-response-overview)
- [FSA: Guidelines on Cybersecurity in the Financial Sector](https://www.fsa.go.jp/news/r6/sonota/20241004/18.pdf)
- [FISC: Security Standards and Commentary 13th Edition](https://www.fisc.or.jp/)
- [Azure Well-Architected Framework: Incident Response Strategy](https://learn.microsoft.com/azure/well-architected/operational-excellence/incident-response)
- [Azure Reliability: Azure Backup Reliability](https://learn.microsoft.com/azure/reliability/reliability-backup)
- [Microsoft FISC Compliance](https://learn.microsoft.com/compliance/regulatory/offering-fisc-japan)
