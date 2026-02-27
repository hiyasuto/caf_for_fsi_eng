# Mainframe Integration & Migration Landing Zone

> Azure design guidance for mainframe integration (data replication / messaging / file transfer) and modernization migration

## Prerequisites

- This reference architecture covers data integration between mainframes (IBM z/OS, Fujitsu MSP, Hitachi VOS3, NEC ACOS-4, etc.) and Azure, as well as migration (modernization) of mainframe applications to Azure.
- It describes both mainframe integration patterns (data replication / messaging / file transfer) and migration patterns (rehost / refactor / replatform).
- Connectivity from the on-premises mainframe environment to Azure is assumed to be via private network connectivity using ExpressRoute.
- Azure does not guarantee the operation of partner products (Precisely, Raincode, HULFT, etc.) mentioned in this document. Please contact the respective vendors for prerequisites and details of each product.

## System Overview

| Item | Details |
|------|---------|
| System Name | Mainframe Integration & Migration Platform |
| Key Functions | Data replication, messaging integration, file transfer, application migration |
| FISC Externality | **Follows the externality of the target system** — Equivalent to Tier 1 for core banking integration |
| Criticality | Depends on the target system (Tier 1–3) |
| Processing Characteristics | Real-time CDC, batch ETL, message queuing |
| Availability Requirements | Follows the SLA of the target system |

## Use Cases

- Replicate core banking and information system data on the mainframe to Azure data lake/DWH in near-real-time for analytics and AI/ML utilization
- Perform messaging integration between mainframe and Azure systems via IBM MQ / Service Bus
- Enable file transfer between mainframe and Azure via HULFT / SFTP
- Refactor COBOL / PL/I applications to Java / .NET and migrate to a cloud-native environment on Azure
- Progress cloud migration while minimizing risk through phased mainframe decommissioning (Strangler Pattern)
- Directly invoke mainframe transactions via Azure Logic Apps built-in connectors (CICS / IMS / IBM MQ / Host Files)

## FISC Standards Positioning

Mainframe integration and migration complies with the FISC standards level of the target system. In particular, integration with core banking requires the highest levels of data integrity, availability, and confidentiality.

**Key applicable standards**:
- C-20 to C-24: Outsourcing management (management related to use of partner products)
- P-1 to P-19: Technical security measures (data encryption and access control)
- P-25 to P-30: Cybersecurity measures (protection of integration paths)
- P-34 to P-45: Operations management and backup (ensuring data consistency)
- P-75 to P-101: Development processes (testing and quality management during migration)
- P-71, P-73: DR and contingency plans (business continuity during integration outages)

---

## Part 1: Mainframe Integration

### 1. Data Replication

Replicate data from mainframe databases (Db2 for z/OS, IMS/DB, VSAM, etc.) to Azure in near-real-time for analytics and service development.

#### Architecture Diagram

```
┌──────────────────────────────────────────────────────────────────────┐
│                    On-Premises (Mainframe)                            │
│                                                                      │
│  ┌──────────────────┐                                                │
│  │ IBM z/OS          │                                                │
│  │ ┌──────────────┐ │    CDC Agent        ┌────────────────────────┐ │
│  │ │ Db2 for z/OS │─┼──(Log-based)───→   │ Precisely Connect      │ │
│  │ └──────────────┘ │                     │ Publisher Agent        │ │
│  │ ┌──────────────┐ │                     │ (Active/Standby)       │ │
│  │ │ IMS/DB       │─┼──────────────────→  └──────────┬─────────────┘ │
│  │ └──────────────┘ │                                │               │
│  │ ┌──────────────┐ │                                │               │
│  │ │ VSAM         │─┼──────────────────→             │               │
│  │ └──────────────┘ │                                │               │
│  └──────────────────┘                                │               │
└──────────────────────────────────────────────────────┼───────────────┘
                                                       │ ExpressRoute
                                                       │ (Private Network)
┌──────────────────────────────────────────────────────┼───────────────┐
│                    Azure                              │               │
│                                                       ▼               │
│  ┌──────────────────────────────────────────────────────────────────┐│
│  │ Precisely Connect Apply Agent (Azure VM, Multi-AZ)               ││
│  │ ┌──────────────────────────────────────────────────────────────┐ ││
│  │ │ - Throughput scaling via worker process parallelization       │ ││
│  │ │ - EBCDIC → ASCII / data type conversion                      │ ││
│  │ │ - Schema mapping via COBOL copybooks                         │ ││
│  │ └──────────────────────────────────────────────────────────────┘ ││
│  └───────────────┬───────────────────────┬──────────────────────────┘│
│                  │                       │                           │
│                  ▼                       ▼                           │
│  ┌──────────────────────┐  ┌──────────────────────────────────────┐ │
│  │ Azure Event Hubs      │  │ Azure Data Platform                  │ │
│  │ (Streaming)           │  │ ┌──────────┐  ┌──────────────────┐ │ │
│  │                       │  │ │ SQL MI    │  │ Cosmos DB         │ │ │
│  │                       │  │ └──────────┘  └──────────────────┘ │ │
│  │                       │  │ ┌──────────┐  ┌──────────────────┐ │ │
│  └───────────┬───────────┘  │ │ Synapse   │  │ Fabric           │ │ │
│              │              │ │ Analytics │  │ (Lakehouse/DWH)  │ │ │
│              ▼              │ └──────────┘  └──────────────────┘ │ │
│  ┌──────────────────────┐  └──────────────────────────────────────┘ │
│  │ Azure Data Factory /  │                                          │
│  │ Fabric Data Pipeline  │                                          │
│  │ (ETL/ELT Processing) │                                          │
│  └──────────────────────┘                                           │
└─────────────────────────────────────────────────────────────────────┘
```

#### Comparison of Replication Methods

| Method | Tool | Characteristics | Supported Sources | Recommended Use Cases |
|--------|------|-----------------|-------------------|----------------------|
| **CDC (Log-based)** | Precisely Connect | Minimal impact on production DB, near-real-time | Db2, IMS/DB, VSAM | Real-time analytics, event-driven integration |
| **CDC (Log-based)** | RDRS (Rocket Software) | Also supports UDT-based agentless CDC | Db2, IMS/DB, VSAM, Adabas | Direct Fabric integration, diverse targets |
| **Azure Logic Apps** | Host Files Connector | Azure native, schema definition via HIS designer | VSAM, flat files | Small to medium-scale file-level integration |
| **Batch ETL** | Azure Data Factory + HIS | Scheduled execution, large-scale data migration | Db2, VSAM, flat files | Daily batch integration, initial data migration |

> **Design Point**: CDC replication does not modify mainframe applications or data; it captures changes from logs to facilitate data utilization on the Azure side. The load impact on the mainframe is minimal.

### 2. Messaging Integration

Enables asynchronous messaging integration between mainframe and Azure.

#### IBM MQ Integration Architecture

```
┌─────────────────────────┐          ┌─────────────────────────────────┐
│ On-Premises (z/OS)        │          │ Azure                           │
│                         │          │                                 │
│ ┌─────────────────────┐ │          │ ┌─────────────────────────────┐ │
│ │ Application          │ │          │ │ Azure VM (Multi-AZ)         │ │
│ │ (COBOL/CICS)        │ │          │ │ ┌─────────────────────────┐ │ │
│ └────────┬────────────┘ │          │ │ │ IBM MQ                  │ │ │
│          │ PUT           │          │ │ │ Queue Manager QM#2      │ │ │
│          ▼               │          │ │ │ (Multi-instance config)  │ │ │
│ ┌─────────────────────┐ │  MQ Ch.  │ │ │                         │ │ │
│ │ Queue Manager        │─┼─────────┼→│ │ Active ←─ EFS ──→ Standby│ │ │
│ │ QM#1                │ │          │ │ └──────────┬──────────────┘ │ │
│ └─────────────────────┘ │          │ └────────────┼────────────────┘ │
│                         │          │              │ GET              │
│                         │          │              ▼                  │
│                         │          │ ┌─────────────────────────────┐ │
│                         │          │ │ Azure Application           │ │
│                         │          │ │ (AKS / Container Apps)      │ │
│                         │          │ └─────────────────────────────┘ │
└─────────────────────────┘          └─────────────────────────────────┘
```

#### Comparison of Messaging Methods

| Method | Implementation | Characteristics | Recommended Use Cases |
|--------|---------------|-----------------|----------------------|
| **IBM MQ on Azure VM** | Multi-instance QM (Azure Files/EFS shared) | Leverage existing MQ assets, failover support | Extension of existing MQ channel configurations |
| **Azure Logic Apps MQ Connector** | Logic Apps built-in connector | Azure native, low-code | MQ message routing and transformation |
| **Azure Logic Apps CICS Connector** | HIS Designer + CICS Connector | Direct invocation of CICS transactions | Online transaction integration |
| **Azure Logic Apps IMS Connector** | HIS Designer + IMS Program Call | Direct invocation of IMS transactions | IMS/DC integration |
| **Azure Service Bus Bridge** | MQ → Service Bus transformation | Cloud-native messaging | Integration with newly developed applications |

> **Azure Logic Apps Advantage**: Microsoft has provided mainframe integration technology through Host Integration Server (HIS) since the 1990s, and Azure Logic Apps integrates this technology as built-in connectors. Connections to CICS, IMS, IBM MQ, and Host Files can be executed directly from Azure-native workflows, eliminating the need to develop custom integration programs.

### 3. File Transfer

Enables file transfer between mainframe and Azure.

#### Comparison of File Transfer Methods

| Method | Tool | Characteristics | Recommended Use Cases |
|--------|------|-----------------|----------------------|
| **HULFT** | HULFT on Azure VM | EBCDIC↔ASCII conversion, job coordination, clustering support | Leverage existing HULFT assets, standard in Japanese FSI |
| **FTP/SFTP** | Azure Storage SFTP / Azure VM | Direct transfer from JCL, low cost | Simple file transfer |
| **Azure Data Factory** | FTP/SFTP Connector + Self-hosted IR | ETL pipeline integration, scheduled execution | Large-scale batch transfer and transformation |
| **AzCopy** | Azure CLI Tool | High-speed large-volume transfer | Initial data migration |

#### HULFT Integration Architecture

```
┌─────────────────────────┐          ┌─────────────────────────────────┐
│ On-Premises (z/OS)        │          │ Azure                           │
│                         │          │                                 │
│ ┌─────────────────────┐ │          │ ┌─────────────────────────────┐ │
│ │ HULFT for z/OS       │ │  HULFT   │ │ HULFT on Azure VM           │ │
│ │ - Pre/post send jobs │─┼─────────┼→│ - Active/Standby config     │ │
│ │ - EBCDIC → ASCII conv│ │(Encrypted)│ │ - Clustering SW            │ │
│ │ - Binary transfer    │ │          │ │ - S3 on Outposts equiv.:   │ │
│ └─────────────────────┘ │          │ │   Azure Blob Storage        │ │
│                         │          │ └──────────────┬──────────────┘ │
│                         │          │                │                │
│                         │          │                ▼                │
│                         │          │ ┌─────────────────────────────┐ │
│                         │          │ │ Azure Blob Storage / ADLS   │ │
│                         │          │ │ - GRS replication            │ │
│                         │          │ │ - Storage class optimization │ │
│                         │          │ └─────────────────────────────┘ │
└─────────────────────────┘          └─────────────────────────────────┘
```

### Azure Service Configuration for Mainframe Integration

| Category | Service | SKU / Configuration | Purpose |
|----------|---------|---------------------|---------|
| Data Replication | Azure VM (Apply Agent) | D-series, Multi-AZ | Precisely / RDRS Agent operation |
| Streaming | Azure Event Hubs | Premium / Dedicated | CDC event stream |
| ETL/ELT | Azure Data Factory | Managed VNet IR | Batch data integration and transformation |
| Messaging | Azure VM (IBM MQ) | D-series, Multi-AZ | IBM MQ queue manager |
| Messaging | Azure Logic Apps | Standard | CICS/IMS/MQ/Host Files connectors |
| File Transfer | Azure VM (HULFT) | D-series, Active/Standby | HULFT operation |
| File Transfer | Azure Storage | SFTP enabled / Blob | File reception and storage |
| Data Store | SQL MI / Cosmos DB / Synapse | Selected based on use case | Replication target |
| Analytics Platform | Microsoft Fabric | Lakehouse / Warehouse | Analytics and BI utilization |
| Code Conversion | Host Integration Server | — | EBCDIC↔ASCII, copybook parsing |

---

## Part 2: Mainframe Migration (Modernization)

### Migration Strategy Selection

There are multiple approaches for migrating mainframe applications to Azure, selected based on the balance of risk, cost, and speed.

#### Migration Pattern Comparison

| Pattern | Overview | Risk | Cost | Duration | Recommended Cases |
|---------|----------|------|------|----------|-------------------|
| **Rehost** | Recompile and run COBOL/PL/I code as-is on Azure VMs | Low | Low | Short | Rapid mainframe decommissioning, no business logic changes needed |
| **Refactor** | Auto-convert COBOL → Java / .NET for cloud-native deployment | Medium | Medium | Medium | DevOps adoption, cloud service utilization, phased modernization |
| **Replatform** | Replace middleware with Azure managed services | Medium | Medium | Medium | DB migration (Db2 → SQL MI), batch platform modernization |
| **Rebuild** | Redesign and redevelop from business requirements | High | High | Long | Complete legacy technology elimination, microservices adoption |

### Rehost (Lift & Shift)

Recompile and run COBOL/PL/I source code without modification on compatible runtimes on Azure VMs.

#### Rehost Partner Solutions

| Partner | Product | Supported Languages | Execution Environment | Characteristics |
|---------|---------|--------------------|-----------------------|-----------------|
| Micro Focus (OpenText) | Enterprise Server | COBOL, PL/I, JCL | Azure VM / AKS | CICS/IMS/JES compatible, .NET integration |
| Raincode | Raincode Compiler | COBOL, PL/I, ASM | Azure VM / AKS (.NET) | Zero source code changes, .NET Core support |
| Astadia | — | COBOL | Azure VM | Unisys mainframe migration |

### Refactor (Automated Code Conversion)

Automatically convert COBOL/PL/I source code to Java or .NET and run on a cloud-native environment on Azure.

#### Refactor Architecture

```
┌────────────────────────────────────────────────────────────────────┐
│                    Azure (Post-Refactor)                            │
│                                                                    │
│  ┌──────────────┐    ┌──────────────────────────────────────────┐  │
│  │ ExpressRoute  │    │ Azure Load Balancer                      │  │
│  │ / VPN GW      │───→│ (L4/L7 Load Balancing)                  │  │
│  └──────────────┘    └───────────┬──────────────────────────────┘  │
│                                  │                                  │
│                    ┌─────────────┼─────────────┐                   │
│                    ▼                           ▼                   │
│  ┌──────────────────────────┐  ┌──────────────────────────────┐   │
│  │ AKS Cluster              │  │ Azure VM (Alternative Config) │   │
│  │ ┌──────────────────────┐ │  │ ┌──────────────────────────┐ │   │
│  │ │ Java App Server       │ │  │ │ Refactored App Server    │ │   │
│  │ │ (Quarkus / Spring)    │ │  │ │ (Micro Focus / Raincode)  │ │   │
│  │ ├──────────────────────┤ │  │ ├──────────────────────────┤ │   │
│  │ │ Converted Java Service│ │  │ │ COBOL → .NET Conversion  │ │   │
│  │ │ (COBOL → Java Conv.)  │ │  │ │                          │ │   │
│  │ └──────────────────────┘ │  │ └──────────────────────────┘ │   │
│  └──────────────────────────┘  └──────────────────────────────┘   │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │ Data Layer                                                    │  │
│  │ ┌──────────┐  ┌──────────────┐  ┌──────────────────────────┐│  │
│  │ │ SQL MI    │  │ SQL Database  │  │ Azure Blob Storage       ││  │
│  │ │ (Db2 Mig.)│  │ (New)        │  │ (VSAM/Flat Files)        ││  │
│  │ └──────────┘  └──────────────┘  └──────────────────────────┘│  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │ Shared Services                                               │  │
│  │ ┌──────────┐  ┌──────────────┐  ┌──────────────────────────┐│  │
│  │ │ Key Vault │  │ Entra ID      │  │ Azure Monitor / App     ││  │
│  │ │          │  │ (AuthN/AuthZ) │  │ Insights                ││  │
│  │ └──────────┘  └──────────────┘  └──────────────────────────┘│  │
│  └──────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────┘
```

### AI-Assisted Migration Support

#### Code Understanding and Conversion Support with GitHub Copilot

GitHub Copilot can be utilized in the following scenarios during mainframe migration.

| Use Case | Description |
|----------|-------------|
| **Code to Doc** | Read COBOL source code and auto-generate natural language documentation of business logic. Makes explicit the tacit knowledge accumulated over decades |
| **Doc to Code** | Generate modern code in Java / C# / Python based on the generated business logic documentation |
| **Test Case Generation** | Auto-generate test cases from COBOL program input/output specifications, streamlining regression testing after migration |
| **Code Review** | GitHub Copilot reviews converted code and detects performance and security issues |

#### Legacy Modernization Agents (Open-Source Framework)

[Legacy Modernization Agents](https://github.com/Azure-Samples/Legacy-Modernization-Agents) is an open-source migration framework published by Microsoft. It enables COBOL → Java / C# .NET conversion using AI agents.

> **Note**: This framework is an open-source demo/framework and is not guaranteed for production use. Please use it as a reference implementation for migration projects.

| Feature | Description |
|---------|-------------|
| **Multi-Agent Conversion** | Multiple AI agents coordinate to analyze and convert COBOL using the Microsoft Agent Framework |
| **Reverse Engineering** | Auto-generates dependency graphs (Neo4j) of COBOL code to visualize program structure |
| **Smart Chunking** | Splits large COBOL files into semantically meaningful units for parallel conversion |
| **Target Selection** | Choose conversion to Java (Quarkus) or C# .NET |
| **Migration Report** | Auto-generates detailed reports of conversion results and quality metrics |
| **Interactive Portal** | Visualization of migration progress, dependency graphs, and AI chat for Q&A on the codebase |

### Phased Migration Approach (Strangler Pattern)

Rather than a full mainframe migration, the **Strangler Fig Pattern** is recommended for phased migration to the cloud on a function-by-function basis.

```
Phase 1: Coexistence (Integration Platform Construction)
┌──────────────────┐     ┌──────────────────────────────────┐
│ Mainframe         │ CDC │ Azure                            │
│ ┌──────────────┐ │────→│ ┌──────────────────────────────┐ │
│ │ Core Banking  │ │     │ │ DWH/BI (New)                 │ │
│ │ (Existing)    │ │     │ │ AI/ML Platform (New)         │ │
│ │ Info Systems  │ │ MQ  │ │ New Channel (New)            │ │
│ │ (Existing)    │ │←───→│ │                              │ │
│ │ Channel       │ │     │ └──────────────────────────────┘ │
│ │ (Existing)    │ │     │                                  │
│ └──────────────┘ │     │                                  │
└──────────────────┘     └──────────────────────────────────┘

Phase 2: Phased Migration (Strangler Pattern)
┌──────────────────┐     ┌──────────────────────────────────┐
│ Mainframe         │     │ Azure                            │
│ ┌──────────────┐ │ API │ ┌──────────────────────────────┐ │
│ │ Core Banking  │ │←───→│ │ Info Systems (Migrated)      │ │
│ │ (Existing)    │ │     │ │ Channel (Migrated)           │ │
│ └──────────────┘ │     │ │ DWH/BI                       │ │
│                  │     │ │ AI/ML Platform                │ │
└──────────────────┘     └──────────────────────────────────┘

Phase 3: Full Migration (Optional)
                         ┌──────────────────────────────────┐
                         │ Azure                            │
                         │ ┌──────────────────────────────┐ │
                         │ │ Core Banking (Migrated/Rebuilt)│ │
                         │ │ Info Systems                  │ │
                         │ │ Channel                       │ │
                         │ │ DWH/BI                        │ │
                         │ │ AI/ML Platform                │ │
                         │ └──────────────────────────────┘ │
                         └──────────────────────────────────┘
```

| Phase | Estimated Duration | Details | Risk |
|-------|-------------------|---------|------|
| Phase 1 | 6-12 months | Build integration platform via CDC/MQ/HULFT, build new systems on Azure | Low |
| Phase 2 | 1-3 years | Phased migration starting from information systems and channel systems, routing via API gateway | Medium |
| Phase 3 | 3-5 years | Rebuild/refactor core banking (optional, business decision) | High |

---

## Availability & DR Design

### Integration Platform Availability

| Component | Availability Configuration | Behavior During Failure |
|-----------|---------------------------|------------------------|
| Precisely Apply Agent | Multi-AZ (2+ instances) | Failover between workers |
| IBM MQ on Azure | Multi-instance QM + Azure Files shared | Automatic failover, MQ client auto-reconnect |
| HULFT on Azure | Active/Standby + clustering SW | Failover, transfer retry |
| Azure Logic Apps | Standard plan (Zone Redundant) | Platform-level HA |
| Event Hubs | Premium / Dedicated (Zone Redundant) | Automatic failover |

### DR Design

| Scenario | RTO | RPO | Method |
|----------|-----|-----|--------|
| Apply Agent failure | Minutes | Resume from CDC log position (no data loss) | Multi-AZ failover |
| Azure region failure | 4-8 hours | Depends on CDC log position | Agent rebuild in paired region |
| Mainframe-side failure | Depends on MF recovery | — | Degraded operation using cached data on Azure side |

## Network Design

| Component | VNet CIDR | Connectivity Method |
|-----------|-----------|---------------------|
| Mainframe Integration Spoke (Japan East) | 10.35.0.0/16 | Hub Peering + ExpressRoute |
| Mainframe Integration Spoke (Japan West) | 10.36.0.0/16 | Hub Peering + ExpressRoute |

### Subnet Design

| Subnet | CIDR | Purpose |
|--------|------|---------|
| snet-replication | 10.35.1.0/24 | Precisely / RDRS Apply Agent |
| snet-messaging | 10.35.2.0/24 | IBM MQ on Azure VM |
| snet-filetransfer | 10.35.3.0/24 | HULFT on Azure VM |
| snet-logicapps | 10.35.4.0/24 | Logic Apps VNet integration |
| snet-private-endpoints | 10.35.5.0/24 | Event Hubs / Storage / SQL MI Private Endpoint |

## Monitoring & Observability

| Monitoring Item | Tool | Alert Condition |
|-----------------|------|-----------------|
| CDC replication lag | Azure Monitor + custom metrics | Lag > threshold (set according to target system SLA) |
| MQ queue depth | Azure Monitor + MQ exporter | Queue depth > threshold (message backlog) |
| HULFT transfer errors | HULFT management console + Azure Monitor | Transfer failure / retry exceeded |
| Apply Agent operational status | Azure Monitor (VM metrics) | CPU > 80% / Agent process stopped |
| Data consistency | Azure Data Factory data quality rules | Source-target record count/hash mismatch |
| Logic Apps execution status | Azure Monitor (Logic Apps metrics) | Execution failure / delay |

## Deployment & IaC

| Item | Details |
|------|---------|
| IaC | Infrastructure definition via Bicep / Terraform |
| CI/CD | Automated deployment via GitHub Actions |
| Integration Agent | Precisely / RDRS Agent on Azure VM managed via Ansible / Chef |
| IBM MQ | MQ on Azure VM managed via container (AKS) or clustering SW |
| HULFT | HULFT on Azure VM via manual setup + configuration backup |
| Logic Apps | Workflow definition via Bicep, HIS metadata (HIDX) managed as artifacts |
| Migration Testing | Performance validation via Azure Load Testing, consistency verification via data comparison tools |

## Related Resources

### Mainframe Integration

- [Azure Logic Apps: Mainframe and midrange modernization](https://learn.microsoft.com/azure/logic-apps/mainframe-modernization-overview)
- [Azure Logic Apps: CICS connector](https://learn.microsoft.com/azure/connectors/integrate-cics-apps-ibm-mainframe)
- [Azure Logic Apps: IMS connector](https://learn.microsoft.com/azure/connectors/integrate-ims-apps-ibm-mainframe)
- [Azure Logic Apps: IBM MQ connector](https://learn.microsoft.com/azure/connectors/connectors-create-api-mq)
- [Azure Logic Apps: Host Files connector](https://learn.microsoft.com/azure/logic-apps/mainframe-modernization-overview)
- [Microsoft Host Integration Server (HIS)](https://learn.microsoft.com/host-integration-server/what-is-his)
- [Mainframe modernization tools for financial services](https://learn.microsoft.com/industry/financial-services/modernization-tools-mainframe)
- [Mainframe file replication and sync](https://learn.microsoft.com/azure/architecture/solution-ideas/articles/mainframe-azure-file-replication)
- [Mainframe data replication to Azure using Precisely Connect](https://learn.microsoft.com/azure/architecture/example-scenario/mainframe/mainframe-data-replication-azure-precisely)
- [Mainframe data replication to Azure using RDRS (Rocket Software)](https://learn.microsoft.com/azure/architecture/example-scenario/mainframe/mainframe-data-replication-azure-rdrs)

### Mainframe Migration

- [General mainframe refactor](https://learn.microsoft.com/azure/architecture/example-scenario/mainframe/general-mainframe-refactor)
- [General mainframe rehost](https://learn.microsoft.com/azure/architecture/example-scenario/mainframe/mainframe-rehost-architecture-azure)
- [Rehost using Raincode compilers](https://learn.microsoft.com/azure/architecture/reference-architectures/app-modernization/raincode-reference-architecture)
- [Azure Migrate: Application and code assessment](https://learn.microsoft.com/azure/migrate/appcat/dotnet)

### AI-Assisted Migration Support

- [Legacy Modernization Agents (Open-Source Framework)](https://github.com/Azure-Samples/Legacy-Modernization-Agents) — AI agent-based COBOL → Java / C# conversion framework
- [GitHub Copilot](https://github.com/features/copilot) — Legacy code understanding and conversion support via Code to Doc / Doc to Code
- [Azure Migrate application and code assessment with GitHub Copilot](https://devblogs.microsoft.com/dotnet/azure-migrate-application-and-code-assessment-march-2024-update/)

### Partner Case Studies

- [How a US bank modernized its mainframe applications with IBM Consulting and Microsoft Azure](https://www.ibm.com/blog/how-a-us-bank-modernized-its-mainframe-applications-with-ibm-consulting-and-microsoft-azure/)
- [Accelerate mainframe application modernization with IBM and Microsoft](https://techcommunity.microsoft.com/blog/azuremigrationblog/accelerate-mainframe-application-modernization-with-ibm-and-microsoft/3691322)
