# Hybrid Configuration Landing Zone

> FISC-compliant design guidance for hybrid architectures combining on-premises and Azure cloud

## Prerequisites

- This reference architecture targets hybrid configurations that combine on-premises environments with Azure cloud. For pure cloud workloads, refer to the respective system-specific landing zones.
- This architecture assumes integrated management based on Azure Local (formerly Azure Stack HCI) and Azure Arc as the core of the hybrid configuration.
- Connectivity between on-premises and Azure assumes **private network connectivity via ExpressRoute**. Connectivity via the internet is out of scope for this architecture.
- In hybrid configurations, note that the **shared responsibility model differs** between cloud and on-premises. Physical security, power, HVAC, and network equipment management on-premises are the customer's responsibility (whereas in pure cloud, these are Microsoft's responsibility).
- The architecture presented in this document assumes the following hybrid requirements for financial institutions:
  - Workloads requiring on-premises placement due to ultra-low latency requirements
  - Cases where data must be stored on-premises domestically due to data residency (data sovereignty) constraints
  - Systems requiring proximity placement with existing infrastructure such as mainframes
  - Hybrid operations during the transitional period of phased cloud migration

## System Overview

| Item | Details |
|------|---------|
| System Name | Hybrid Configuration Platform |
| Main Functions | On-premises computing/storage with Azure integrated management, data residency, low-latency processing |
| FISC Criticality | **Depends on deployed workloads** — Tier 1 equivalent when hosting core banking |
| Importance | Depends on workload (Tier 1–3) |
| Processing Characteristics | Depends on workload (OLTP, batch, real-time processing, etc.) |
| Availability Requirements | Depends on workload (99.9%–99.99%) |

## Use Cases

### 1. Securities Trading Systems (Low-Latency Requirements)

For systems that require **microsecond-to-millisecond ultra-low latency** in connectivity with securities exchanges, on-premises placement in data centers proximate to the exchange is essential.

- Deploy **Azure Local** Bare-Metal VMs in data centers proximate to the exchange to achieve ultra-low latency trade processing
- **Azure Arc** projects on-premises VMs into the Azure control plane, enabling integrated management, monitoring, and policy enforcement
- Front-end components (order entry, risk management dashboards, etc.) are placed on the Azure cloud side to ensure scalability
- Real-time analysis and reporting of trading data is performed on the Azure cloud-side DWH/BI platform

### 2. Mainframe Peripheral Systems

For systems requiring close integration with mainframes, on-premises infrastructure is placed in the same data center as the mainframe.

- **Azure Local** hosts back-end processing (mainframe integration processing)
- Front-end components (web portal, API Gateway, etc.) are placed on the Azure cloud side
- **Azure Arc** provides integrated management of on-premises resources with Azure
- For details on mainframe integration patterns, see [Mainframe Integration and Migration](mainframe-integration.md)

### 3. Data Residency (Data Sovereignty)

This architecture addresses cases where specific data must be stored on-premises due to financial regulations or compliance requirements.

- Data is stored on **Azure Local**, physically retained within the customer's data center
- **Azure Policy** (via Azure Arc) enforces policies restricting data transfer to the cloud
- **Azure Arc** collects only metadata and inventory information; it does not extract business data
- Backups are also completed on-premises (Azure Local stretch cluster)

### 4. Low-Latency Access to On-Premises DB

This is a placement pattern for application tiers requiring low-latency access to on-premises databases of legacy systems.

- The application tier runs on **Azure Local** VMs or AKS (Arc-enabled Kubernetes)
- The database tier uses existing on-premises databases (Oracle, SQL Server, etc.) as-is
- **Azure Arc-enabled SQL Server** provides integrated management of on-premises SQL Server from Azure
- Once DB migration is complete, the application tier can also be gradually migrated to Azure cloud

### 5. ATM and Branch Edge

This architecture covers edge processing at bank branches and ATM locations.

- **Azure Stack Edge** or **Azure Local** small form factor devices are deployed at branch/ATM locations
- In-branch transaction processing and cash management are executed at the edge, enabling continued offline operation during network outages
- Transaction data is synchronized to the Azure cloud side after network recovery
- **Azure Arc** provides centralized management, monitoring, and patching across all edge devices at all locations

## FISC Standards Positioning

In hybrid configurations, the **scope of applicable FISC standards differs** between cloud and on-premises components. For the on-premises portion in particular, customers must implement physical security and facility management that would otherwise be provided by the cloud provider in pure cloud usage.

### Differences in the Shared Responsibility Model

```
┌─────────────────────────────┬─────────────────────┬─────────────────────┐
│        Responsibility       │  Azure Cloud         │  On-Premises         │
│        Scope                │  (Pure Cloud Usage)  │  (Azure Local, etc.) │
├─────────────────────────────┼─────────────────────┼─────────────────────┤
│ Application                 │  Customer            │  Customer            │
│ Data                        │  Customer            │  Customer            │
│ OS / Middleware              │  Shared (PaaS) /     │  Customer            │
│                             │  Customer (IaaS)     │                     │
│ Virtualization Platform      │  Microsoft           │  Shared (Azure Local)│
│ Physical Servers             │  Microsoft           │  Customer            │
│ Network Equipment            │  Microsoft           │  Customer            │
│ Data Center Facilities       │  Microsoft           │  Customer            │
│ (Power, HVAC, Access Ctrl)  │                     │                     │
└─────────────────────────────┴─────────────────────┴─────────────────────┘
```

### Applicable Key Standards

**Applied to Cloud Components (Azure Integrated Management)**:
- Control 20–Control 24: Governance for cloud service usage — Policy management via Azure Arc
- Practical 7–Practical 12: Network security — ExpressRoute private connectivity, Azure Firewall
- Practical 13–Practical 19: Encryption — Key management via Azure Key Vault / Managed HSM
- Practical 25–Practical 27: Access rights management — Microsoft Entra ID, PIM, RBAC

**Applied to On-Premises Components**:
- Facility 1–Facility 70: Data center facility standards — Physical security, power, HVAC, and access control are **managed directly by the customer**
- Practical 3: Protection of stored data — BitLocker encryption on Azure Local + Azure Key Vault integration
- Practical 7–Practical 12: Network security — Management and firewall configuration of on-premises network equipment
- Practical 14: Unauthorized access prevention — Threat detection via Microsoft Defender for Servers (via Arc)

**Hybrid-Specific Considerations**:
- Practical 34: External connection management — Protection of cloud connectivity paths via ExpressRoute
- Practical 39–Practical 45: Backup — Alignment of on-premises and cloud backup strategies
- Practical 71, Practical 73: DR and contingency planning — DR design spanning the hybrid environment

## Architecture Diagram

### Overall Architecture (Hybrid Configuration)

```
┌─ Azure Cloud ─────────────────────────────────────────────┐  ┌─ Customer Data Center ─────────────────────────────────┐
│                                                           │  │                                                        │
│  ┌── Hub VNet (10.0.0.0/16) ──────────────────────┐       │  │  ┌── Azure Local Cluster ─────────────────────────────┐ │
│  │  ExpressRoute Gateway                          │       │  │  │                                                    │ │
│  │  Azure Firewall                                │       │  │  │  Azure Arc Agent (Azure connectivity)              │ │
│  │  Azure Bastion                                 │       │  │  │  ┌────────────┐ ┌────────────┐ ┌──────────────┐   │ │
│  │  Azure Monitor (collection)                    │       │  │  │  │ VM Work-   │ │ AKS        │ │ SQL Server   │   │ │
│  └───────────────┬────────────────────────────────┘       │  │  │  │ loads      │ │ (Arc-      │ │ (Arc-        │   │ │
│                  │ Peering                                │  │  │  │            │ │ enabled)   │ │ enabled)     │   │ │
│  ┌───────────────▼──────────────────────────────┐         │  │  │  └────────────┘ └────────────┘ └──────────────┘   │ │
│  │  Spoke VNet: Hybrid Azure Side (10.37.0.0/16)│         │  │  │  Azure Policy (enforced via Arc)                   │ │
│  │  ┌─────────────────┐ ┌─────────────────────┐ │         │  │  │  Microsoft Defender for Cloud (via Arc)              │ │
│  │  │ Frontend        │ │ Azure SQL           │ │         │  │  │  Azure Monitor Agent (via Arc)                      │ │
│  │  │ (App Service)   │ │ (DR replica)        │ │         │  │  └────────────────────────────────────────────────────┘ │
│  │  └─────────────────┘ └─────────────────────┘ │         │  │                                                        │
│  │  ┌─────────────────┐ ┌─────────────────────┐ │         │  │  ┌── Azure Stack Edge ────────────────────────────────┐ │
│  │  │ Azure Monitor   │ │ Key Vault           │ │         │  │  │  Branch/ATM Edge Processing                        │ │
│  │  │ Agent           │ │ (Managed HSM)       │ │         │  │  │  Local Computing + IoT Hub Edge                    │ │
│  │  └─────────────────┘ └─────────────────────┘ │         │  │  └────────────────────────────────────────────────────┘ │
│  └──────────────────────────────────────────────┘         │  │                                                        │
│                  │                                         │  │  ┌── Mainframe ─────────────────────────────────────┐ │
│                  │ ExpressRoute (redundant 2 circuits)     │  │  │  COBOL / PL-I Applications                       │ │
│                  │ * Different peering locations            │  │  │  Existing Databases (Oracle / DB2, etc.)          │ │
│                  │◄───────────────────────────────────────►│  │  └────────────────────────────────────────────────────┘ │
│                                                           │  │                                                        │
│  ┌── Azure Arc Control Plane ─────────────────────┐       │  │  ┌── Existing Network ──────────────────────────────┐ │
│  │  Azure Resource Manager (ARM)                  │       │  │  │  L3 Switches / Firewalls                          │ │
│  │  Azure Policy (hybrid policies)                │       │  │  │  ExpressRoute Connection Routers                   │ │
│  │  Microsoft Defender for Cloud                  │       │  │  │  DNS Servers                                       │ │
│  │  Azure Monitor / Log Analytics                 │       │  │  └────────────────────────────────────────────────────┘ │
│  └────────────────────────────────────────────────┘       │  │                                                        │
└───────────────────────────────────────────────────────────┘  └────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Hybrid Infrastructure

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| On-premises HCI platform | Azure Local (formerly Azure Stack HCI) | 2–16 node cluster, Azure Arc connected | Provides Azure-compatible computing and storage on-premises. Integration with Azure management plane |
| On-premises server management | Azure Arc-enabled Servers | All on-premises servers projected into Arc | Integrated management of on-premises servers as targets for Azure Policy, Defender, and Monitor |
| On-premises SQL management | Azure Arc-enabled SQL Server | Existing SQL Server instances registered in Arc | Centralized vulnerability assessment, patch management, and monitoring of on-premises SQL Server from Azure |
| On-premises Kubernetes | Azure Arc-enabled Kubernetes / AKS on Azure Local | AKS clusters deployed on Azure Local | On-premises execution of container workloads. Declarative deployment via GitOps |
| Edge computing | Azure Stack Edge | Edge devices deployed at branch/ATM locations | Local computing and data processing at branches and ATM locations |
| VM lifecycle management | Azure Arc VM management | Azure Local VMs managed from Azure portal | Unified VM creation, deletion, and resizing from Azure portal/API/IaC |

### Network

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Private connectivity (primary) | ExpressRoute | Redundant 2 circuits, Private Peering, different peering locations | FISC Practical 7–Practical 12 compliant private network connectivity. Elimination of single points of failure |
| Private connectivity (backup) | Azure VPN Gateway | Site-to-Site VPN, redundant configuration | Backup connectivity path in case of ExpressRoute failure |
| Network security | Azure Firewall Premium | Placed in Hub VNet, TLS inspection | Centralized filtering and logging of east-west and north-south traffic |
| Private connectivity | Azure Private Link / Private Endpoint | Private Endpoints applied to all PaaS services | Restricts PaaS service access within the VNet, eliminating internet exposure |
| DNS | Azure Private DNS Zone | Linked to Hub VNet | Name resolution for Private Endpoints. Conditional forwarding with on-premises DNS |

### Management and Monitoring

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| Integrated monitoring | Azure Monitor | Metrics and log collection from on-premises via Arc agent | Unified monitoring dashboard across cloud and on-premises |
| Log analysis | Azure Log Analytics Workspace | 730-day retention period, data export configured | FISC Practical 45 compliant long-term log retention. Cross-cutting analysis via KQL |
| Patch management | Azure Update Manager | Patching of on-premises servers via Arc | Centralized patch compliance management for Windows/Linux servers |
| Automation | Azure Automation | Hybrid Runbook Worker deployed on-premises | Operational automation for on-premises environments (backups, maintenance, etc.) |
| Configuration management | Azure Automanage Machine Configuration | OS configuration compliance checks via Arc | Continuous assessment of FISC-compliant OS configurations (password policies, audit settings, etc.) |

### Security

| Component | Azure Service | FISC Standard | Rationale |
|-----------|--------------|---------------|-----------|
| Integrated security | Microsoft Defender for Cloud | Practical 14 (unauthorized access prevention) | Threat detection and security posture management across the hybrid environment including Arc-enabled resources |
| Policy management | Azure Policy (via Arc) | Control 20–Control 24 (governance) | Enforcement of FISC-compliant policies on on-premises resources |
| Encryption key management | Azure Key Vault Managed HSM | Practical 13 (FIPS 140-2 Level 3) | Centralized management of Azure Local BitLocker encryption keys, TDE keys, etc. |
| Identity management | Microsoft Entra ID | Practical 25–Practical 27 (access management) | Hybrid identity platform. Synchronization with on-premises AD DS (Entra Connect) |
| Privileged identity management | Microsoft Entra PIM | Practical 25 (least privilege) | JIT management of privileged access across both Azure and on-premises |
| Server protection | Microsoft Defender for Servers | Practical 14 (intrusion prevention) | EDR and vulnerability assessment for on-premises servers via Arc |
| SIEM | Microsoft Sentinel | Practical 14 (security monitoring) | Security event correlation analysis and anomaly detection across the hybrid environment |

### Backup and DR

| Component | Azure Service | Configuration | Rationale |
|-----------|--------------|---------------|-----------|
| On-premises backup | Azure Backup (MARS Agent) | MARS Agent deployed on on-premises servers | Backup of on-premises files and system state |
| DR (On-premises → Azure) | Azure Site Recovery | Replication of on-premises VMs to Azure | Failover to Azure cloud in the event of an on-premises disaster |
| Azure Local HA | Azure Local stretch cluster | Storage replication between 2 sites | High availability through synchronous/asynchronous replication between data centers |
| Immutable backup | Azure Backup Immutable Vault | Vault lock in compliance mode | Prevention of tampering and deletion of backup data as a ransomware countermeasure |

## Security Design

### Shared Responsibility Model for Hybrid Environments

In hybrid configurations, physical security and facility management for the on-premises portion are the customer's responsibility. Based on FISC Facility standards (Facility 1–Facility 70), the following management is required.

| Security Domain | Cloud (Azure) | On-Premises (Azure Local, etc.) |
|----------------|---------------|--------------------------------|
| Physical access control | Microsoft (DC entry/exit) | **Customer** (DC entry/exit management, Facility 5–Facility 10) |
| Power management | Microsoft (redundant power) | **Customer** (UPS, backup generators, Facility 21–Facility 25) |
| HVAC / Environmental management | Microsoft | **Customer** (temperature/humidity management, Facility 26–Facility 30) |
| Network equipment management | Microsoft | **Customer** (switches, FW, Facility 45–Facility 50) |
| Hypervisor | Microsoft | **Shared** (Azure Local is a Microsoft-provided Hyper-V platform) |
| OS patching | Shared (PaaS: Microsoft / IaaS: Customer) | **Customer** (supported by Azure Update Manager) |

### On-Premises Governance via Azure Policy (via Arc)

Azure Policy is applied to on-premises resources projected into Azure Arc to achieve FISC-compliant governance.

**Example policies applied**:

| Policy | Target | FISC Standard |
|--------|--------|---------------|
| Enforce Azure Monitor Agent installation | Arc-enabled Servers | Practical 45 (log recording) |
| Require disk encryption | Azure Local VM | Practical 3 (stored data protection) |
| Enable vulnerability assessment | Arc-enabled Servers | Practical 14 (vulnerability management) |
| Guest configuration policy (password complexity, etc.) | Arc-enabled Servers | Practical 25 (access management) |
| Enforce tagging (system classification, FISC importance) | All Arc resources | Control 3 (asset management) |

### Network Security

- **ExpressRoute Private Peering**: Private network connectivity that does not traverse the internet. BGP sessions with Microsoft Enterprise Edge (MSEE) routers
- **MACsec encryption**: L2-level encryption applied when using ExpressRoute Direct (Practical 13 compliant)
- **IPsec over ExpressRoute**: IPsec tunnels overlaid on ExpressRoute as needed to achieve end-to-end encryption
- **Azure Firewall Premium**: TLS inspection and IDPS (intrusion detection and prevention) enabled
- **NSG / ASG**: Minimal inter-subnet communication control

### Encryption Design

| Encryption Target | Method | Management Approach |
|-------------------|--------|---------------------|
| Azure Local volumes | BitLocker (drive encryption) | Encryption keys stored in Azure Key Vault |
| Azure Local VM disks | Azure Disk Encryption (ADE) | Key Vault CMK |
| On-premises SQL Server | TDE + CMK | Azure Key Vault Managed HSM |
| ExpressRoute circuits | MACsec (L2) / IPsec (L3) | Practical 13 compliant |
| Azure PaaS data | Service-side encryption + CMK | Key Vault Managed HSM |

## Data Residency Design

### Design Principles

When data residency requirements exist, data storage locations are controlled based on the following principles.

1. **Business data**: Stored on Azure Local. Physically retained within the customer's data center
2. **Metadata**: Only inventory information (server names, OS information, tags, etc.) is sent to Azure via Azure Arc
3. **Backup data**: On-premises backup via Azure Local stretch cluster, or when using Azure Backup, limited to domestic regions (Japan East / Japan West)
4. **Log data**: Log Analytics Workspace region fixed to Japan East

### Data Transfer Restrictions via Azure Policy

Azure Policy is used to control data so that it is not transferred or stored in locations other than those permitted.

```json
{
  "mode": "All",
  "policyRule": {
    "if": {
      "allOf": [
        {
          "field": "location",
          "notIn": [
            "japaneast",
            "japanwest"
          ]
        },
        {
          "field": "location",
          "notEquals": "global"
        }
      ]
    },
    "then": {
      "effect": "deny"
    }
  },
  "parameters": {},
  "displayName": "FISC: Restrict resource creation to Japan regions",
  "description": "Based on data residency requirements, restricts Azure resource creation to Japan East and Japan West regions."
}
```

> **Note**: The above policy restricts resource creation on the Azure cloud side. Data on Azure Local physically exists within the customer's data center, so physical data sovereignty is ensured independently of policy restrictions.

### Azure Arc and Data Boundaries

Azure Arc "projects" on-premises resources into Azure but does not send business data itself to the cloud. Information sent to Azure via Arc is limited to the following:

| Data Sent | Content | Sensitivity |
|-----------|---------|-------------|
| Inventory metadata | Machine name, OS, IP address, installed software | Low |
| Policy compliance status | Policy evaluation results (compliant/non-compliant) | Low |
| Monitoring data (optional) | Performance metrics, logs (via Azure Monitor Agent) | Medium |
| Security alerts (optional) | Alert information from Defender for Cloud | Medium |

## Availability and DR Design

### Target Values

| Workload Tier | RTO | RPO | Configuration |
|--------------|-----|-----|---------------|
| Tier 1 (core banking equivalent) | < 5 min | ≈ 0 (synchronous replication) | Azure Local stretch cluster + Azure Site Recovery |
| Tier 2 (information systems equivalent) | < 30 min | < 5 min | Azure Local standard cluster + Azure Site Recovery |
| Tier 3 (internal management) | < 4 hours | < 1 hour | Restore from Azure Backup |

### Response by Failure Level

| Failure Level | Response Method | RTO | RPO |
|--------------|----------------|-----|-----|
| Single node failure | Azure Local cluster automatic failover (Storage Spaces Direct) | < 1 min | 0 |
| Storage failure | Automatic repair by Storage Spaces Direct (3-way mirroring) | < 5 min | 0 |
| Site failure (DC failure) | Automatic switchover to another site via Azure Local stretch cluster | < 5 min | ≈ 0 (during synchronous replication) |
| Regional disaster | Failover to Azure cloud via Azure Site Recovery | < 30 min | Depends on replication interval |
| Ransomware / data destruction | Restore from immutable backup | Business decision | Depends on backup generation |

### Azure Local Stretch Cluster

Azure Local stretch cluster provides synchronous/asynchronous storage replication between two physical sites and enables automatic failover in the event of a site failure.

```
┌─ Site A (Primary DC) ──────────────┐     ┌─ Site B (Secondary DC) ─────────────┐
│                                   │     │                                   │
│  Azure Local Nodes x 2–8         │     │  Azure Local Nodes x 2–8         │
│  ┌─────┐ ┌─────┐ ┌─────┐        │     │  ┌─────┐ ┌─────┐ ┌─────┐        │
│  │Node1│ │Node2│ │Node3│ ...    │     │  │Node5│ │Node6│ │Node7│ ...    │
│  └──┬──┘ └──┬──┘ └──┬──┘        │     │  └──┬──┘ └──┬──┘ └──┬──┘        │
│     └───────┴───────┘            │     │     └───────┴───────┘            │
│        Storage Spaces Direct     │◄───►│        Storage Spaces Direct     │
│        (local mirroring)         │Sync │        (local mirroring)         │
│                                   │Repli│                                   │
│  Witness: Azure Cloud Witness    │cati-│                                   │
└───────────────────────────────────┘ on  └───────────────────────────────────┘
```

### DR via Azure Site Recovery

This is a DR configuration that replicates on-premises VMs to Azure cloud and starts VMs on Azure in the event of a disaster.

| Item | Design |
|------|--------|
| Replication target | VMs on Azure Local / Hyper-V |
| Replication destination | Azure Japan East region (Managed Disks) |
| Replication interval | 30 seconds (near real-time) |
| Recovery point retention | Up to 72 hours (application-consistent points up to 24 hours) |
| Failover testing | Conducted quarterly (no production impact) |
| Network switchover | Routing changes via ExpressRoute |

### Backup Design

| Item | Design |
|------|--------|
| On-premises VMs | Azure Backup (MARS Agent) + Azure Local native snapshots |
| On-premises SQL | Azure Backup for SQL Server (via Arc) + native backups |
| Immutable vault | Azure Backup Immutable Vault (compliance mode) |
| Long-term retention | Azure Blob Storage (RA-GRS) + immutable (WORM) policy (7-year retention) |
| Data residency compliance | Backup destination limited to Japan East region. Or completed on-premises |
| Restore testing | Monthly restore tests to a separate environment |

### DR Drills

| Item | Details |
|------|---------|
| Fault injection testing | Monthly execution using Azure Chaos Studio (Arc-enabled) |
| Failover drills | Azure Site Recovery test failover conducted quarterly |
| Stretch cluster switchover drills | Inter-site failover conducted semi-annually |
| Drill environment | Conducted in a production-equivalent validation environment (avoiding production risk) |
| Drill records | Documentation of drill records and improvement items per FISC Practical 71 |

## Network Design

### Network Topology

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: Hybrid Azure Side (10.37.0.0/16)
│               ├── snet-frontend    (10.37.1.0/24)  — Frontend (App Service / AKS)
│               ├── snet-backend     (10.37.2.0/24)  — Backend Services
│               ├── snet-db-pe       (10.37.3.0/24)  — DB Private Endpoint (Azure SQL, etc.)
│               ├── snet-mgmt        (10.37.4.0/24)  — Management (Bastion, Jumpbox)
│               ├── snet-monitor     (10.37.5.0/24)  — Monitoring (Log Analytics PE)
│               └── snet-pe          (10.37.6.0/24)  — Other Private Endpoints
│
├── Peering ──▶ Spoke VNet: Hybrid DR/Azure Side (10.38.0.0/16)
│               ├── snet-dr-compute  (10.38.1.0/24)  — DR Compute (ASR recovery target)
│               ├── snet-dr-db       (10.38.2.0/24)  — DR Database
│               └── snet-dr-mgmt    (10.38.3.0/24)  — DR Management
│
└── ExpressRoute (Private Peering) ──▶ Customer Data Center
    │
    ├── Azure Local Cluster
    │   ├── Management Network    (192.168.1.0/24)  — Cluster management & Azure Arc communication
    │   ├── Storage Network       (192.168.2.0/24)  — Storage Spaces Direct (RDMA)
    │   ├── VM Network            (172.16.0.0/16)   — VM Workloads
    │   └── Live Migration        (192.168.3.0/24)  — VM Live Migration
    │
    ├── Mainframe
    │   └── Host Connection Network (172.17.0.0/16) — SNA/TCP-IP
    │
    └── Existing Network
        └── Corporate LAN (10.x.x.x / 172.x.x.x)
```

### NSG Rules

```
NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Via Hub Firewall only (no direct internet access)
- Inter-subnet: Allow only minimum required ports
- ExpressRoute traffic: Source restricted to on-premises CIDRs

Azure Local Network Requirements:
- Management network: Azure Arc agent requires HTTPS (443) outbound communication to Azure
- Storage network: Dedicated RDMA-capable network (SMB Direct)
- Azure Local → Azure communication: Limited to ExpressRoute (internet fallback is configurable but not recommended)
```

### ExpressRoute Design

| Item | Design |
|------|--------|
| Circuit configuration | Redundant 2 circuits (different peering locations) |
| Peering | Private Peering only (Microsoft Peering added as needed) |
| Bandwidth | 1 Gbps or higher (selected based on workload requirements) |
| Encryption | ExpressRoute Direct + MACsec (L2 encryption) |
| BFD | Bidirectional Forwarding Detection enabled (accelerated fault detection) |
| VPN backup | Site-to-Site VPN Gateway configured as fallback for ExpressRoute failure |
| Global Reach | Not used (domestic inter-DC connectivity uses dedicated lines) |

## Monitoring and Observability

### Hybrid Integrated Monitoring

| Component | Tool | Target |
|-----------|------|--------|
| Metrics collection | Azure Monitor (Arc Agent) | On-premises servers and Azure Local VMs |
| Log collection | Azure Monitor Agent → Log Analytics | All components (cloud + on-premises) |
| Azure Local monitoring | Azure Monitor Insights for Azure Local | Cluster health, performance, and capacity |
| Application monitoring | Application Insights | Frontend and backend applications |
| Network monitoring | Network Watcher / ExpressRoute Monitor | ExpressRoute circuits and VNet communication |
| SIEM | Microsoft Sentinel | Security event analysis across the hybrid environment |

### Alerts

| Monitoring Item | Tool | Alert Condition |
|----------------|------|----------------|
| Azure Local cluster health | Azure Monitor | Node failure, storage degradation |
| ExpressRoute circuit status | Azure Monitor | BGP session down, bandwidth utilization > 80% |
| Arc agent connection status | Azure Monitor | Agent disconnected > 5 min |
| On-premises server CPU/memory | Azure Monitor (Arc) | CPU > 80%, memory > 85% |
| Storage capacity | Azure Monitor | Azure Local capacity > 80% |
| Security alerts | Microsoft Defender for Cloud | High, medium, and low severity alerts |
| Policy compliance | Azure Policy | Detection of non-compliant resources |
| DR replication status | Azure Site Recovery | Replication delay > 30 min |

## Operations Design

### Patch Management

| Target | Tool | Operational Method |
|--------|------|--------------------|
| Azure Local OS | Azure Update Manager | Monthly scheduled patching (cluster-aware rolling update) |
| Azure Local solution updates | Azure Local Lifecycle Manager | Integrated updates including firmware and drivers |
| Arc-enabled Servers (Windows/Linux) | Azure Update Manager | Monthly scheduled patching, emergency patches as needed |
| Arc-enabled SQL Server | Azure Update Manager | Planned application of cumulative updates |
| Azure Stack Edge | Azure Stack Edge management portal | Microsoft-managed update application |

### Azure Automation Hybrid Runbook Worker

To automate on-premises environment operations, Azure Automation Hybrid Runbook Workers are deployed on on-premises servers.

| Automation Task | Execution Environment | Frequency |
|----------------|----------------------|-----------|
| Backup verification | Hybrid Runbook Worker | Daily |
| Log rotation | Hybrid Runbook Worker | Daily |
| Certificate expiration check | Hybrid Runbook Worker | Weekly |
| Compliance report generation | Azure Automation (cloud) | Monthly |
| DR consistency check | Azure Automation (cloud) | Weekly |

### Azure Local Lifecycle Management

| Operation | Method | Frequency |
|-----------|--------|-----------|
| Cluster update | Azure Local Lifecycle Manager | Monthly to quarterly |
| Node addition / scale-out | Azure portal / ARM API | As needed (based on capacity planning) |
| Node decommissioning | Azure Local management tools | Planned execution |
| Hardware replacement | OEM vendor coordination | Upon failure |
| Capacity planning review | Azure Monitor Insights | Quarterly |

## Cost Optimization

### Cost Structure

| Cost Element | Details | Notes |
|-------------|---------|-------|
| Azure Local license | Azure subscription billing (per core) | Hardware purchased separately from OEM |
| Azure Arc | Management features are free | Add-on services such as Defender and Update Manager are paid |
| ExpressRoute | Circuit costs + data transfer costs | Account for redundant 2 circuits |
| Azure cloud resources | Standard Azure billing | VMs, PaaS, storage, etc. |
| On-premises hardware | Servers, network equipment, storage | Depreciation (5 years) |
| Data center facilities | Power, HVAC, racks, circuit installation | Monthly fixed costs |

### Cost Comparison: Full Cloud vs. Hybrid

| Item | Full Cloud | Hybrid (Azure Local) |
|------|-----------|---------------------|
| Initial investment | Low (OPEX-centric) | High (hardware purchase) |
| Monthly operational costs | Pay-as-you-go | Fixed costs (HW) + pay-as-you-go (Azure) |
| Low-latency requirements | Difficult to address | **Optimal** (on-premises placement) |
| Data residency | Region restriction only | **Optimal** (physically within DC) |
| Scalability | **Optimal** (instant scaling) | Limited (requires HW additions) |
| Operational burden | Low (managed) | Medium (HW management added) |

### Cost Optimization Methods

- **Azure Hybrid Benefit**: Reuse on-premises Windows Server / SQL Server licenses in Azure
- **Azure Reserved Instances**: Discounts through long-term commitment for Azure Local
- **Leverage Azure Arc free management features**: Inventory management, policy enforcement, and tag management are free
- **Appropriate workload placement**: Place workloads that don't require low latency/data residency in the cloud to optimize Azure Local resources

## Deployment and IaC

### IaC for Azure-Side Resources

| Item | Details |
|------|---------|
| IaC | Infrastructure definition using Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Environment strategy | Development → Staging → Production (promotion model) |
| State management | Terraform State in Azure Blob Storage (encrypted + RBAC) |

### IaC for On-Premises Resources

| Item | Details |
|------|---------|
| Azure Local deployment | Azure Resource Manager templates / Bicep |
| VM provisioning | Azure Arc VM management API / Bicep |
| Kubernetes | Azure Arc-enabled Kubernetes + GitOps (Flux v2) |
| Configuration management | Azure Automanage Machine Configuration |
| Self-hosted runners | Self-hosted agents for Azure DevOps / GitHub Actions deployed on-premises |

### Kubernetes Management via GitOps

For Azure Arc-enabled Kubernetes, declarative application deployment via GitOps (Flux v2) is recommended.

```
┌─ Git Repository ──────────────────┐
│  ├── clusters/                │
│  │   ├── production/          │
│  │   │   ├── kustomization.yaml│
│  │   │   └── apps/            │
│  │   └── staging/             │
│  └── base/                    │
│      ├── deployment.yaml      │
│      └── service.yaml         │
└──────────────┬────────────────┘
               │ Flux v2 (auto-sync)
               ▼
┌─ Azure Arc-enabled Kubernetes ─┐
│  AKS on Azure Local             │
│  (on-premises)                   │
└─────────────────────────────────┘
```

## Next Steps

- [Reference Architecture Overview](reference-architecture.md) — Overall landing zone structure and management group design
- [Mainframe Integration and Migration](mainframe-integration.md) — Mainframe integration patterns (data replication / messaging / file transfer)
- [Core Banking System](core-banking.md) — Design guidance for running core banking on hybrid configurations
- [Cyber Resilience](cyber-resilience.md) — DR and ransomware countermeasures for hybrid environments
- [Governance Foundation](../governance/README.md) — Azure Policy and management group foundation deployment
- [FISC Standards Mapping](../mapping/azure-policy-fisc-mapping.md) — Mapping between Azure Policy and FISC standards

## Related Resources

- [Azure Local documentation](https://learn.microsoft.com/azure/azure-local/)
- [Azure Arc overview](https://learn.microsoft.com/azure/azure-arc/overview)
- [Azure hybrid and multicloud landing zone accelerator (CAF)](https://learn.microsoft.com/azure/cloud-adoption-framework/scenarios/hybrid/enterprise-scale-landing-zone)
- [ExpressRoute documentation](https://learn.microsoft.com/azure/expressroute/)
- [Azure Stack Edge documentation](https://learn.microsoft.com/azure/databox-online/)
- [Azure Arc-enabled servers](https://learn.microsoft.com/azure/azure-arc/servers/overview)
- [Azure Arc-enabled SQL Server](https://learn.microsoft.com/azure/azure-arc/data-services/overview)
- [Azure Arc-enabled Kubernetes](https://learn.microsoft.com/azure/azure-arc/kubernetes/overview)
- [AKS enabled by Azure Arc on Azure Local](https://learn.microsoft.com/azure/aks/hybrid/)
- [Azure Site Recovery for Hyper-V](https://learn.microsoft.com/azure/site-recovery/hyper-v-azure-architecture)
- [Azure Backup MARS agent](https://learn.microsoft.com/azure/backup/backup-architecture#architecture-direct-backup-of-on-premises-windows-server-machines-or-azure-vm-files-or-folders)
- [Azure Update Manager](https://learn.microsoft.com/azure/update-manager/overview)
- [Azure Automation Hybrid Runbook Worker](https://learn.microsoft.com/azure/automation/automation-hybrid-runbook-worker)
- [Azure Policy guest configuration](https://learn.microsoft.com/azure/governance/machine-configuration/overview)
- [Microsoft Defender for Cloud — hybrid and multicloud](https://learn.microsoft.com/azure/defender-for-cloud/plan-multicloud-security-get-started)
- [ExpressRoute encryption — MACsec and IPsec](https://learn.microsoft.com/azure/expressroute/expressroute-about-encryption)
- [Architecture strategies for availability zones and regions](https://learn.microsoft.com/azure/well-architected/design-guides/regions-availability-zones)
