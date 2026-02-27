# 04 — Reliability & Business Continuity

> FISC Practical Standards (実39–実45, 実71–実73-1) + Contingency Plan Guidelines → Azure Reliability

## Overview

This section implements the FISC standards requirements for failure response, disaster recovery, backup, and contingency planning based on the Azure WAF **Reliability Pillar**. The processes from the FISC Contingency Plan Development Guidelines (5th Edition) are also mapped to Azure capabilities.

## 1. Backup (P-39 to P-45)

### P-39: Data File Backup

**FISC Requirement**: Ensure backup of data files.

| Measure | Azure Service | Description |
|------|-------------|------|
| Integrated backup | Azure Backup | Integrated backup for VMs, SQL, files, and blobs |
| Geo-redundancy | GRS/RA-GRS | Data replication to paired regions |
| Immutable backup | Immutable Vault | Ransomware protection: tamper-proof backups |
| Long-term retention | Azure Backup Long-Term Retention | Backup retention for up to 10 years |
| Database backup | Azure SQL Automatic Backup | PITR (Point-in-Time Restore) up to 35 days |

### P-40: System File Backup

**FISC Requirement**: Ensure backup of system files.

| Measure | Azure Service | Description |
|------|-------------|------|
| OS image | Azure VM Image | Golden image management via Shared Image Gallery |
| Configuration backup | Azure Automation State Configuration | OS and middleware configuration as code with version control |
| IaC | Bicep / Terraform | Infrastructure definition as code management (GitHub / Azure Repos) |
| Container image | Azure Container Registry (Geo-replication) | Container image retention across multiple regions |

### P-41: Program File Backup

**FISC Requirement**: Ensure backup of program files.

**Azure Implementation**:
- **Azure DevOps / GitHub** — Source code version control and geo-replication
- **Azure Container Registry (Geo-replication)** — Container image retention across multiple regions
- **Infrastructure as Code (IaC)** — Infrastructure definition as code management with Bicep/Terraform

### P-42: Management of Important Documents

**FISC Requirement**: Manage important documents.

| Measure | Azure Service | Description |
|------|-------------|------|
| Document management | SharePoint Online | Version control, access control, and audit logs |
| Confidentiality protection | Microsoft Purview Information Protection | Document classification and encryption with sensitivity labels |
| Backup | Microsoft 365 Backup | Backup and restoration of SharePoint / OneDrive |

### P-43: Backup Data Storage Management

**FISC Requirement**: Properly manage backup data storage.

| Measure | Azure Service | Description |
|------|-------------|------|
| Remote storage | Azure Backup (GRS) | Automatic replication to paired regions |
| Tamper prevention | Immutable Vault | Irreversible lock for backup tamper prevention |
| Access control | Azure RBAC + Resource Guard | Separation of backup administrator privileges (MUA) |
| Encryption | CMK (Customer-Managed Keys) | Encryption of backup data |

### P-44: Backup Restore Testing

**FISC Requirement**: Periodically conduct restore testing from backups.

| Measure | Azure Service | Description |
|------|-------------|------|
| Restore testing | Azure Backup Restore Test | Periodic restore verification (quarterly recommended) |
| DR testing | Azure Site Recovery Test Failover | DR drills without production impact |
| Chaos testing | Azure Chaos Studio | Resilience verification through fault injection testing |
| Automated verification | Azure Automation Runbook | Automated data integrity verification after restore |

### P-45: Document Backup

**FISC Requirement**: Ensure backup of documents necessary for disaster recovery response.

**Azure Implementation**:
- **SharePoint Online / OneDrive** — Cloud backup and version control of documents
- **Azure Blob Storage (GRS)** — Disaster protection via geo-redundant storage
- **IaC Repository** — Recovery procedure documentation as code with version control

## 2. Failure & Disaster Response (P-71 to P-73-1)

### P-71: Failure and Disaster Recovery Procedures

**FISC Requirement**: Clarify failure and disaster recovery procedures.

| Measure | Azure Service | Description |
|------|-------------|------|
| DR automation | Azure Site Recovery (ASR) | DR replication for VMs and physical servers |
| Availability Zones | Azure Availability Zones | Three independent zones within a single region (99.99% SLA) |
| Availability Sets | Azure Availability Sets | Redundancy via fault domains and update domains |
| Region pairs | Azure Region Pairs | East Japan ⇔ West Japan paired regions |
| Automatic failover | Azure SQL Auto-failover Groups | Automatic database failover |
| Global load balancing | Azure Front Door / Traffic Manager | Traffic switching between regions |

### P-72: Failure Recovery Testing

**FISC Requirement**: Periodically conduct failure recovery testing.

| Measure | Azure Service | Description |
|------|-------------|------|
| Failover testing | Azure Site Recovery Test Failover | Inter-region switchover verification (no production impact) |
| Chaos engineering | Azure Chaos Studio | CPU/memory/network fault injection testing |
| DB switchover testing | SQL MI Failover Group Forced Failover | Database failover verification |
| Drill records | Azure DevOps / SharePoint | Recording and improvement management of DR drill results |

### P-73: Contingency Plan Development

**FISC Requirement**: Develop a contingency plan.

#### FISC Contingency Plan Development Process and Azure

Azure utilization aligned with the FISC Contingency Plan Development Guidelines (5th Edition) process:

```
Phase                                 Azure Utilization
─────────────────────────────────────────────
Phase 1: Recognition of Need &    → Azure Advisor / Defender for Cloud
         Organization Formation      Leveraging risk assessment reports
Phase 2: Preliminary Survey &     → Azure region & Availability Zone design
         Basic Policy Decision       Setting RTO/RPO targets
Phase 3: Detailed Plan Development→ Azure Site Recovery design
                                     Chaos engineering with Azure Chaos Studio
Phase 4: Plan Finalization        → Plan document management in Azure DevOps
Phase 5: Maintenance Management   → Regular DR drill execution
                                     Periodic testing with Azure Chaos Studio
```

#### RTO/RPO Design Guidance

| Criticality | FISC Classification | RTO Target | RPO Target | Azure Configuration Example |
|-------|---------|---------|---------|------------|
| Highest | Systems with significant externalities | < 1 hour | Near zero | Availability Zones + Region Pairs + Synchronous Replication |
| High | Core business systems | < 4 hours | < 1 hour | Availability Zones + ASR (inter-region) |
| Medium | Non-core (important) systems | < 24 hours | < 4 hours | Availability Sets + Azure Backup (GRS) |
| Standard | General business systems | < 72 hours | < 24 hours | Azure Backup (LRS/GRS) |

#### Response to Assumed Risks

##### Natural Disaster Response
| Risk | Azure Response |
|-------|----------|
| Earthquake (Nankai Trough, etc.) | Use of East Japan and West Japan regions, DR via region pairs |
| Typhoon / Flooding | Redundancy via Availability Zones (3 zones within a single region) |
| Wide-area disaster | Multi-region configuration, automatic switchover via Azure Front Door |

##### Large-Scale System Failure Response
| Risk | Azure Response |
|-------|----------|
| Hardware failure | Automatic failover via Availability Sets and Availability Zones |
| Software failure | Blue-Green deployment, rollback capability |
| Data corruption | PITR (Point-in-Time Restore), immutable backups |

##### Cyber Attack Response
| Risk | Azure Response |
|-------|----------|
| Ransomware | Immutable backups, Azure Backup soft delete |
| DDoS attacks | Azure DDoS Protection, Azure Front Door |
| Data leakage | Microsoft Purview DLP, encryption |

### P-73-1: Incident Response Plan Assuming Cyber Attacks (Newly Added in 13th Edition)

**FISC Requirement**: Develop an incident response plan and contingency plan assuming cyber attacks.

**Azure Implementation**:
| Measure | Azure Service | Description |
|------|-------------|------|
| Incident response | Microsoft Sentinel | SOAR (Security Orchestration, Automation and Response) |
| Automated response | Microsoft Sentinel Playbook | Logic Apps-based automated incident response |
| Forensics | Azure Disk Snapshot | Disk snapshot preservation at time of incident |
| Chaos testing | Azure Chaos Studio | Resilience verification through fault injection testing |
| DR drills | Azure Site Recovery Test Failover | DR drills without production impact |

## 3. Operational Resilience

The 13th Edition of the FISC standards reflects the Financial Services Agency's "Basic Concept for Ensuring Operational Resilience."

### Achieving Operational Resilience on Azure

```
┌──────────────────────────────────────────────────────┐
│              Operational Resilience                    │
│                                                      │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐      │
│  │ Prevention  │  │ Detection   │  │ Recovery    │      │
│  │             │  │             │  │             │      │
│  │ Azure Policy│  │ Sentinel    │  │ Site Recovery│     │
│  │ Defender    │  │ Monitor     │  │ Backup       │     │
│  │ WAF/FW      │  │ Defender XDR│  │ Chaos Studio │     │
│  └────────────┘  └────────────┘  └────────────┘      │
│                                                      │
│  ┌─────────────────────────────────────────────┐      │
│  │ Continuous Improvement: Azure Advisor /       │      │
│  │ Well-Architected Assessment /                 │     │
│  │ Defender for Cloud Secure Score               │     │
│  └─────────────────────────────────────────────┘      │
└──────────────────────────────────────────────────────┘
```

## Reference Links

- [Azure Well-Architected Framework — Reliability](https://learn.microsoft.com/azure/well-architected/reliability/)
- [Azure Site Recovery](https://learn.microsoft.com/azure/site-recovery/)
- [Azure Backup](https://learn.microsoft.com/azure/backup/)
- [Azure Chaos Studio](https://learn.microsoft.com/azure/chaos-studio/)
- [Azure Regions and Availability Zones](https://learn.microsoft.com/azure/reliability/availability-zones-overview)
- [Azure for Financial Services](https://learn.microsoft.com/industry/financial-services/)


---

## Next Steps

| # | Next Document | Overview |
|---|----------------|------|
| → | [05. Operations Management](05-operations.md) | System operations, monitoring, and change management design |
| → | [Cyber Resilience Landing Zone](../landing-zone/cyber-resilience.md) | Detailed design for defense, detection, and recovery from cyber attacks |
| → | [FISC Practical Standards Mapping by Workload](../mapping/fisc-workload-mapping.md) | FISC standard application requirements for each Landing Zone |
