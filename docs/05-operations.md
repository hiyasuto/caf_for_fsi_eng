# 05 — Operations Management

> FISC Practical Standards (実34–実62) → Azure Operational Excellence

## Overview

This section implements the operations management requirements from the FISC Practical Standards based on the Azure WAF **Operational Excellence Pillar**. It covers system operations, access management, facility management, and external connectivity management.

## 1. External Connectivity Management (P-34)

### P-34: Operations Management of External Connectivity

**FISC Requirement**: Clarify operations management methods for external connectivity.

| Measure | Azure Service | Description |
|------|-------------|------|
| Connection control | Azure ExpressRoute | Secure external connectivity via dedicated circuits |
| VPN management | Azure VPN Gateway | Management of site-to-site VPN and point-to-site VPN |
| API gateway | Azure API Management | Centralized management, authentication, and rate limiting of external API connections |
| Network monitoring | Azure Network Watcher | Monitoring of connection status and traffic |

## 2. Operations Management (P-36)

### P-36: Operation Request and Approval Procedures

**FISC Requirement**: Clarify operation request and approval procedures.

**Azure Implementation**:
- **Microsoft Entra PIM** — Just-In-Time approval workflows for privileged operations
- **Azure DevOps (Approval Gates)** — Pre-deployment approval processes
- **Azure Activity Log** — Audit trails of all management operations
- **Azure Policy (Deny Effect)** — Prevention of unauthorized resource creation

## 3. Circuit Management & Data Transfer (P-35, P-46 to P-47)

### P-35: Network Configuration Management
**FISC Requirement**: Manage network configuration changes.
| Measure | Azure Service | Description |
|------|-------------|------|
| Configuration management | Azure Network Watcher | Network topology visualization and change detection |
| Change management | Azure Activity Log | Audit logs for network configuration changes |
| Configuration as code | Bicep / Terraform | Network configuration management via IaC |
| Policy enforcement | Azure Policy | Network setting guardrails (public IP restrictions, etc.) |

### P-46: Communication Circuit Management
**FISC Requirement**: Manage communication circuits.
| Measure | Azure Service | Description |
|------|-------------|------|
| Circuit monitoring | Azure ExpressRoute Monitoring | Dedicated circuit availability and performance monitoring |
| Redundancy | ExpressRoute dual-circuit configuration | Availability assurance via Active-Active redundancy |
| VPN management | Azure VPN Gateway | Site-to-site VPN monitoring and management |
| Bandwidth monitoring | Azure Monitor (Network Metrics) | Bandwidth utilization monitoring and alerts |

### P-47: Communication Equipment Management
**FISC Requirement**: Manage equipment used for communication.
**Azure Implementation**:
- **Azure Network Watcher** — Monitoring of virtual network appliances (Azure Firewall / VPN GW / Application GW)
- **Azure Arc** — Centralized management of network equipment in hybrid environments
- **Azure Resource Health** — Health monitoring of network equipment
- **Azure Update Manager** — Patch management for NVA (Network Virtual Appliance)

## 4. Backup Management (P-39 to P-45)

→ See [04-reliability.md](04-reliability.md)

## 5. Hardware & Software Management (P-48 to P-53)

### P-48: Hardware and Software Management

**FISC Requirement**: Manage hardware and software.

| Measure | Azure Service | Description |
|------|-------------|------|
| Asset management | Azure Resource Graph | Inventory and querying of all Azure resources |
| Configuration management | Azure Automation / Azure Arc | Configuration management in hybrid environments |
| Patch management | Azure Update Manager | Automated OS and software patch deployment |
| Software inventory | Microsoft Defender for Cloud | Discovery of installed software |

### P-51: Equipment Maintenance

**FISC Requirement**: Clarify equipment maintenance methods.

**Azure Implementation**:
- **Azure Service Health** — Planned maintenance notifications for Azure infrastructure
- **Azure Resource Health** — Health monitoring of individual resources
- **Azure Advisor** — Recommendations for performance and reliability

### P-53: Computer-Related Facility Management

**FISC Requirement**: Clarify computer-related facility management methods.

**Azure Implementation (PaaS/IaaS)**:
- **Azure Monitor** — Integrated monitoring of metrics and logs
- **Azure Dashboards** — Operations dashboard construction
- **Azure Workbooks** — Custom report creation

## 6. Software & Media Management (P-49 to P-50, P-52, P-54 to P-55)

### P-49: Software Installation and Change Management
**FISC Requirement**: Manage software installation and changes.
| Measure | Azure Service | Description |
|------|-------------|------|
| Change management | Azure DevOps / GitHub | Version control and approval workflows for software changes |
| Patch management | Azure Update Manager | Automated OS and middleware patch deployment |
| Configuration management | Azure Automation DSC | Declarative server configuration management and drift detection |
| Testing | Azure Dev/Test Environment | Verification in test environments before applying changes |

### P-50: Software Inventory
**FISC Requirement**: Periodically conduct software inventory.
**Azure Implementation**:
- **Microsoft Defender for Cloud (Software Inventory)** — Automatic discovery of installed software
- **Azure Resource Graph** — Azure resource inventory queries
- **Azure Arc** — Software inventory in hybrid environments

### P-52: Media Management
**FISC Requirement**: Manage media such as magnetic tapes and disks.
**Azure Implementation**:
- **Azure Managed Disks** — Disk lifecycle management and encryption
- **Azure Blob Storage** — Data storage, classification, and access control
- **Microsoft Purview** — Data asset cataloging, classification, and governance
- **Azure Disk Secure Disposal** — NIST 800-88 compliant data erasure

### P-54: Power Facility Management
**FISC Requirement**: Manage power facilities.
**Azure Implementation**:
- Azure data center power facilities are managed by Microsoft (UPS / emergency generators / redundant power supplies)
- **Azure Service Health** — Incident notifications related to data center power
- Adequacy of power facility management demonstrated through ISO 27001 / SOC 2 certifications

### P-55: HVAC Facility Management
**FISC Requirement**: Manage HVAC facilities.
**Azure Implementation**:
- Azure data center HVAC facilities are managed by Microsoft (redundant cooling systems / temperature and humidity management)
- **Azure Service Health** — Incident notifications related to data center HVAC
- Adequacy of HVAC facility management demonstrated through ISO 27001 / SOC 2 certifications

## 7. Entry/Exit Management & Physical Security (P-56 to P-57)

### P-56: Building/Room Access Authorization and Key Management

**FISC Requirement**: Manage building/room access authorization and keys.

**Azure Implementation**:
- **Azure Data Center Physical Security** — Multi-layered physical security managed by Microsoft
  - Biometric authentication, multi-factor authentication, mantraps, 24/7 staffed monitoring
- **Azure Dedicated Host** — Dedicated physical host usage (hardware isolation)

### P-57: Data Center Entry/Exit Management

**FISC Requirement**: Manage data center entry and exit.

**Azure Implementation**:
- Azure data centers have obtained ISO 27001, SOC 1/2/3 certifications
- Physical access is managed by Microsoft (direct customer access is not permitted)
- Audit reports can be reviewed on the **Microsoft Service Trust Portal**

## 8. Operations Monitoring & Reporting (P-58 to P-62)

### P-58: Recording and Reporting of Operational Status
**FISC Requirement**: Record and report operational status.
| Measure | Azure Service | Description |
|------|-------------|------|
| Operations logs | Azure Activity Log | Automatic recording of all management operations |
| Operations reports | Azure Monitor Workbooks | Automatic generation of periodic operations reports |
| SLA reporting | Azure Service Health + Monitor | SLA achievement dashboards |

### P-59: Recording and Reporting of Failures
**FISC Requirement**: Record and report failures.
| Measure | Azure Service | Description |
|------|-------------|------|
| Failure records | Azure Service Health | Recording and root cause analysis (RCA) of Azure-side failures |
| Incident management | Microsoft Sentinel Incidents | Recording and tracking of security incidents |
| Failure notification | Azure Monitor Alerts | Automatic notification upon failure occurrence (Teams / Email / SMS) |
| Post-mortem analysis | Azure Monitor (Change Analysis) | Change tracking and analysis of failure causes |

### P-60: Verification of Processing Results
**FISC Requirement**: Verify processing results.
**Azure Implementation**:
- **Azure Monitor / Application Insights** — Monitoring of success rates for batch and transaction processing
- **Azure Data Factory (Data Quality Rules)** — Automated verification of ETL processing results
- **Azure Logic Apps** — Automated processing result verification workflows

### P-61: Management of Output Results
**FISC Requirement**: Manage output results.
**Azure Implementation**:
- **Microsoft Purview Information Protection** — Sensitivity labeling of output forms
- **Azure Blob Storage** — Secure storage of output results (encryption + access control)
- **Audit logs** — Recording of access logs to output results

### P-62: Management of Input/Output Information
**FISC Requirement**: Manage input/output information.
**Azure Implementation**:
- **Azure API Management** — API input/output logging and validation
- **Application Insights** — Request/response tracing
- **Azure Monitor** — Monitoring of input/output data volumes

## 9. Comprehensive Operations Monitoring

### Comprehensive Operations Monitoring Framework

```
┌─────────────────────────────────────────────┐
│              Azure Monitor                   │
│                                             │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  │
│  │ Metrics    │  │  Logs     │  │ Alerts    │  │
│  │           │  │           │  │           │  │
│  │ VM/DB/App │  │ Activity  │  │ Action    │  │
│  │ Perfor-   │  │ Diagnostic│  │ Groups    │  │
│  │  mance    │  │ Custom    │  │           │  │
│  └──────────┘  └──────────┘  └──────────┘  │
│        │            │            │          │
│        ▼            ▼            ▼          │
│  ┌──────────────────────────────────┐       │
│  │    Log Analytics Workspace       │       │
│  │    (Query & Analysis with KQL)   │       │
│  └──────────────────────────────────┘       │
│        │                                    │
│   ┌────┴────┐                               │
│   ▼         ▼                               │
│ Dashboards  Workbooks                       │
│ (Real-time) (Reports)                       │
└─────────────────────────────────────────────┘
```

## Reference Links

- [Azure Well-Architected Framework — Operational Excellence](https://learn.microsoft.com/azure/well-architected/operational-excellence/)
- [Azure Monitor](https://learn.microsoft.com/azure/azure-monitor/)
- [Azure Automation](https://learn.microsoft.com/azure/automation/)
- [Azure Update Manager](https://learn.microsoft.com/azure/update-manager/)
- [Azure Service Health](https://learn.microsoft.com/azure/service-health/)


---

## Next Steps

| # | Next Document | Overview |
|---|----------------|------|
| → | [06. Secure Development](06-development.md) | Development process, testing, and quality management design |
| → | [09. Audit](09-audit.md) | System audit and cybersecurity audit |
| → | [FISC Practical Standards Mapping by Workload](../mapping/fisc-workload-mapping.md) | FISC standard application requirements for each Landing Zone |
