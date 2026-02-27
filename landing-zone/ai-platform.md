# Generative AI/Agent Platform Landing Zone

> Azure Design Guidance for AI/Generative AI/AI Agent Platform for Financial Services Institutions

## Prerequisites

- This reference architecture targets generative AI platforms and AI agent platforms for Financial Services Institutions. For AI features in individual business systems (AML/KYC, loan assessment, etc.), please refer to the respective system-specific Landing Zones.
- This architecture is built on [Microsoft Foundry](https://learn.microsoft.com/azure/ai-foundry/what-is-foundry) as the core platform, with [Foundry Agent Service](https://learn.microsoft.com/azure/ai-foundry/agents/overview) providing the agent operations infrastructure.
- [Microsoft Entra Agent ID](https://learn.microsoft.com/entra/agent-id/identity-platform/what-is-agent-id) is assumed for AI agent identity management and governance.
- The design combines multi-layer guardrails with [Azure AI Content Safety](https://learn.microsoft.com/azure/ai-services/content-safety/) and security monitoring with [Microsoft Defender for Cloud AI Threat Protection](https://learn.microsoft.com/azure/defender-for-cloud/ai-threat-protection).
- All services are accessed via Private Endpoints, and on-premises connectivity assumes Private Network connectivity via ExpressRoute through the Hub VNet.

## System Overview

| Item | Details |
|------|------|
| System Name | Generative AI/Agent Platform |
| Primary Functions | Internal document search (RAG), customer service support, loan assessment support, report generation, AI agents (autonomous task execution), code generation support |
| FISC External Impact | Varies by use case (no external impact for internal use; requires assessment when providing customer-facing services) |
| Criticality | **Tier 3** (overall platform) / **Tier 2** (when providing customer-facing services) |
| Processing Characteristics | Inference API (real-time), agent orchestration (asynchronous), fine-tuning (batch) |
| Availability Requirements | 99.9% or higher (overall platform) / 99.95% or higher (customer-facing services) |
| Applicable FISC Standards | **P-150 to P-153 (13th Edition New: AI Safety Management)** |

## Use Cases

### Generative AI Applications

| Use Case | Azure Configuration | FSI-Specific Considerations |
|------------|----------|-------------------|
| Internal Document Search/Q&A (RAG) | Azure OpenAI + AI Search | Access control for confidential documents, index separation by classification level |
| Customer Service Chatbot | Foundry Agent Service + OpenAI | Response accuracy verification (Groundedness Detection), Human-in-the-Loop |
| Loan Assessment Support | Azure ML + OpenAI | Fairness and explainability (P-150), final credit decisions made by humans |
| Report/Minutes Auto-Generation | Azure OpenAI + Power BI | Hallucination prevention, copyright filter, Protected Material Detection |
| Fraud Detection Support | Azure ML + Stream Analytics | Model drift monitoring, Responsible AI Dashboard |
| Code Generation Support | GitHub Copilot Enterprise | Code security scanning, license compliance |
| No-Code/Low-Code AI App Development | Microsoft Copilot Studio | Power Platform integration, embedding into existing business flows, Entra ID authentication |

### AI Agents

| Use Case | Configuration | FSI-Specific Considerations |
|------------|------|-------------------|
| Approval Workflow Automation | Foundry Agent Service + MCP (SharePoint/SAP integration) | Agent permission scope restrictions, audit trails, final approval by humans |
| Contract Review/Key Point Extraction | Foundry Agent + Document Intelligence + AI Search | Confidentiality protection for legal documents, DLP integration |
| Regulatory Report Auto-Generation | Foundry Agent + A2A (Data Retrieval Agent + Document Generation Agent) | Accuracy assurance for regulatory reporting requirements, Human Review mandatory |
| Customer Onboarding Support | Foundry Agent + Entra External ID + Document Intelligence | Integration with KYC processes, explainability of agent actions |
| Multi-Agent Workflows | A2A Protocol + MCP + Foundry Agent Service | Permission separation between agents, least privilege principle application |

## Positioning Under FISC Security Standards

The generative AI/agent platform is classified as Tier 2–3 depending on use case, and the **AI Safety Management Standards (P-150 to P-153)** newly established in the FISC 13th Edition are fully applicable. When deploying AI agents, governance and audit mechanisms for agents that autonomously make business decisions are required.

**Primary applicable standards**:
- C-1 to C-3: Safety policy and planning (including AI usage policies)
- P-1 to P-19: Technical safety measures (network and access control)
- P-3: **Stored data protection** — Encryption of RAG data and training data (Private Endpoint + CMK)
- P-14: **Unauthorized intrusion prevention** — AI endpoint protection (WAF / API authentication / rate limiting)
- P-39 to P-45: Backup
- **P-150: AI Usage Policy Development and Organizational Readiness** — AI usage policy, responsible officer designation, risk assessment
- **P-151: AI Operations Management** — Model lifecycle management, version management, monitoring and log management
- **P-152: AI Safety Measures** — Input/output filtering, data protection, bias mitigation, prompt injection prevention
- **P-153: AI Education and Awareness** — User training, guideline dissemination, AI literacy improvement

### Design Response to FISC P-150 to P-153

| Standard | Requirement | Design Implementation |
|------|------|------------|
| P-150 | Policy development and organizational readiness | AI usage policy development, AI safety management officer under CISO/CDO, risk visualization via Responsible AI Dashboard |
| P-151 | Operations management methods | Model version management, evaluation, and deployment management via Microsoft Foundry, model drift monitoring, A/B testing |
| P-152 | Safety measures | Content Safety (Prompt Shields + Groundedness Detection + PII detection), Defender for AI threat protection, DLP integration |
| P-153 | Education and awareness | AI usage guideline development, hallucination risk dissemination, audit trail verification procedures for agent usage |

## Architecture Characteristics

### Agent Platform Centered on Microsoft Foundry

**Microsoft Foundry** serves as the unified platform, with **Foundry Agent Service** providing centralized management for agent development, deployment, and operations. Agent Service integrates models, tools, frameworks, and governance into a single runtime, handling conversation management, tool orchestration, content safety enforcement, and integration with identity, networking, and observability.

The Microsoft Foundry (new) portal offers the following extended capabilities:

| Feature | Description |
|------|------|
| **Foundry IQ (Knowledge Integration)** | Connects agents to knowledge bases, generating cited responses based on enterprise and web content. Complements Azure AI Search RAG |
| **Agent Memory** | Enables agents to retain and recall context information across conversations. Eliminates repeated input and delivers personalized responses |
| **Foundry Tool Catalog** | Catalog for discovering, configuring, and managing 1,400+ tools (including MCP Servers). Supports public/private catalogs |
| **Model Router** | Routing capability that automatically selects the optimal model based on the prompt (GA). Quality/cost optimization profile configuration available |
| **Multi-Agent Workflows** | Agent coordination and complex workflow execution via C# / Python SDK |
| **M365/Teams/BizChat Publishing** | Publish agents directly from Foundry to Microsoft 365, Teams, and BizChat. Also supports containerized deployment |
| **Centralized AI Asset Management (Operate)** | Centralized management of 100% of agents, models, and tools. Register agents from other clouds, alerts, fleet management |

> **Reference**: [What is Microsoft Foundry?](https://learn.microsoft.com/azure/ai-foundry/what-is-foundry) / [What is Foundry Agent Service?](https://learn.microsoft.com/azure/ai-foundry/agents/overview)

### Agent Integration via MCP / A2A / Tool Catalog

Two open protocols, **Model Context Protocol (MCP)** and **Agent-to-Agent (A2A) Protocol**, are leveraged to enable agent external tool connectivity and multi-agent coordination. **Foundry Tool Catalog** allows searching, configuring, and managing 1,400+ tools (including MCP Servers), supporting both public and private catalogs.

| Protocol / Feature | Role | FSI Use Cases |
|-----------|------|---------------|
| **MCP** | Standard connectivity between agents and external tools/data sources | Secure access to internal SharePoint/SAP/core system APIs, data retrieval via MCP Server |
| **A2A** | Secure communication and task delegation between agents | Investigation agent → Analysis agent → Reporting agent workflow coordination |
| **Tool Catalog** | Discovery, configuration, and management of 1,400+ tools | Approved tool management in private catalog, making internal APIs available as tools for company-wide sharing |
| **Microsoft Fabric Tool** | Agent integration with Fabric data | Agent access to core data warehouses and lakehouses |

MCP Servers authenticate with Agent Identity Tokens (Entra Agent ID), ensuring each agent accesses only the minimum required resources.

> **Reference**: [Model Context Protocol (MCP)](https://learn.microsoft.com/azure/ai-foundry/agents/how-to/tools/model-context-protocol) / [Agent-to-Agent (A2A)](https://learn.microsoft.com/azure/ai-foundry/agents/how-to/tools/agent-to-agent) / [Tool Catalog](https://learn.microsoft.com/azure/ai-foundry/agents/concepts/tool-catalog) / [Fabric Tool](https://learn.microsoft.com/azure/ai-foundry/agents/how-to/tools/fabric)

### Foundry IQ (Knowledge Integration)

**Foundry IQ** connects agents to enterprise knowledge bases, generating cited responses based on enterprise data and web content. It complements the Azure AI Search RAG pipeline, enabling simple configuration to integrate knowledge sources such as financial regulatory documents, internal manuals, and FAQs into agents.

| Feature | Description |
|------|------|
| **Enterprise Knowledge** | Connect SharePoint, OneDrive, and internal documents as knowledge sources |
| **Web Knowledge** | Leverage public website information in agent responses |
| **Cited Responses** | Present sources as citations for response grounding (hallucination suppression) |
| **RAG Differentiation** | Large-scale advanced vector search uses Azure AI Search RAG; simple knowledge integration uses Foundry IQ |

> **Reference**: [What is Foundry IQ?](https://learn.microsoft.com/azure/ai-foundry/agents/concepts/what-is-foundry-iq)

### Agent Memory

**Agent Memory** enables agents to retain and recall context information across conversations. It eliminates the need for repeated input and delivers personalized responses for each user.

| Memory Type | Description | FSI Use Case Examples |
|-----------|------|----------------|
| **User Memory** | Remembers individual user's past conversations and settings | Remembering customer transaction trends and preferred currency pairs |
| **Shared Memory** | Accumulates knowledge shared across the organization | Accumulating internal business procedures and regulatory interpretations |

> **Reference**: [What is Agent Memory?](https://learn.microsoft.com/azure/ai-foundry/agents/concepts/what-is-memory)

### Agent ID Management via Entra Agent ID

**Microsoft Entra Agent ID** assigns unique digital IDs to all AI agents, applying governance with the same Zero Trust principles as human users.

| Feature | Description |
|------|------|
| **Unique ID Assignment** | Assigns a unique Agent Identity (extension of service principals) to each agent |
| **Least Privilege Access** | Minimum required permissions granted through Conditional Access policies and scope restrictions |
| **Lifecycle Management** | Agent creation, enablement, disablement, and deletion managed by sponsors (humans) |
| **Audit Trail** | All agent actions logged and linked to Agent ID |
| **Privileged Role Restriction** | Privileged administrator roles cannot be assigned to agents (security boundary) |

> **Reference**: [What are agent identities?](https://learn.microsoft.com/entra/agent-id/identity-platform/what-is-agent-id) / [Governing Agent Identities](https://learn.microsoft.com/entra/id-governance/agent-id-governance-overview)

### Enterprise Agent Governance via Agent365

**Microsoft Agent 365** is used as the enterprise-wide AI agent governance plane (control plane), centrally managing all agents created with Copilot Studio, Microsoft Foundry, and third-party tools.

- **Agent Registry**: Integrated with Entra, managing all agents in a registry. Immediate detection and isolation of unauthorized agents (shadow AI)
- **Access Control**: Adaptive risk-based access policies applied per agent
- **Visualization Dashboard**: Centralized visibility into agent usage, security risks, compliance status, and ROI metrics
- **Interoperability**: Integration with Microsoft 365 apps (Word, Excel, Teams, SharePoint) and third-party tools
- **M365/Teams/BizChat Publishing**: Agents can be published directly from Foundry Agent Service to Microsoft 365, Teams, and Business Chat (also supports containerized deployment)
- **Centralized Operate**: Centralized fleet management of all agents, models, and tools in the Microsoft Foundry (new) Operate section, including registration of agents from other clouds and alert configuration

> **Reference**: [Publish agents to Microsoft 365](https://learn.microsoft.com/azure/ai-foundry/agents/how-to/publish-copilot)

### Private Network Configuration

To meet the network security requirements of Financial Services Institutions, the **Bring Your Own VNet (BYO VNet)** model of Microsoft Foundry is adopted, establishing an end-to-end Private Network configuration.

- Public network access disabled for all services
- Azure OpenAI Service, AI Search, Cosmos DB, and Storage all accessed via Private Endpoints
- Agent Service compute is delegated to a dedicated subnet (`Microsoft.App/environments`)
- DNS resolution is completed within private DNS zones

### Azure OpenAI Data Privacy

| Item | Azure OpenAI Guarantee |
|------|-------------------|
| Use of Input Data for Training | **Not used** (customer data is not used for model improvement) |
| Data Residency | Japan region specifiable (Japan East) |
| Abuse Filter | Deleted within 30 days (opt-out request can exempt the filter itself) |
| Encryption | Encryption at rest (AES-256) and in transit (TLS 1.2+) |
| Access Control | Azure RBAC + Private Endpoint + Entra ID Authentication |
| Compliance | SOC 2 Type 2, ISO 27001, ISO 27018, FISC compliant |

### Multi-Model Support (Microsoft Foundry Model Catalog)

Microsoft Foundry is a **multi-model platform**, allowing selection of the optimal model for each use case. Using **Model Router** (GA), the optimal model is automatically selected per prompt, optimizing the balance between quality and cost. The following models are available directly from Azure.

| Provider | Key Models | Features |
|------------|----------|------|
| **OpenAI** | GPT-5.3-codex, GPT-5.2, GPT-5.1, GPT-5, GPT-4.1, GPT-4o, o-series | Provided as Azure OpenAI Service. Japan region support. Deployment options: Global Standard / Data Zone Standard / Provisioned, etc. |
| **xAI** | Grok-4, Grok-4-fast, Grok-3, Grok-3-mini, Grok-code-fast | Advanced reasoning and coding capabilities. Data Zone Standard deployment |
| **DeepSeek** | DeepSeek-R1-0528, DeepSeek-V3.2, DeepSeek-V3.1 | Open-weight reasoning models. Japan East support |
| **Anthropic** | Claude Opus 4.6, Claude Sonnet 4.6/4.5, Claude Haiku 4.5 | Via Marketplace (partner provided). Entra ID authentication support |
| **Meta** | Llama-4-Maverick, Llama-3.3-70B-Instruct | Open-weight. Global Provisioned Managed deployment |
| **Mistral** | Mistral-Large-3, Mistral-Document-AI | Strong document understanding. Japan East support |
| **Cohere** | Command-A, Embed-v4, Rerank-v4 | Optimal for embeddings and reranking |
| **Moonshot AI** | Kimi-K2.5, Kimi-K2-Thinking | High context-length reasoning |
| **Microsoft** | Model Router (mai-model-router) | Automatic optimal model selection based on prompt. Quality/cost optimization profile support |

> **Reference**: [Foundry Models Sold Directly by Azure](https://learn.microsoft.com/azure/ai-foundry/foundry-models/concepts/models-sold-directly-by-azure) / [Partner and Community Foundry Models](https://learn.microsoft.com/azure/ai-foundry/foundry-models/concepts/models-from-partners) / [Model Router](https://learn.microsoft.com/azure/ai-foundry/openai/concepts/model-router)

Model selection guidelines for FSI use cases:

| Use Case | Recommended Model | Rationale |
|------------|----------|------|
| General Document Generation/Q&A | GPT-5.2 / GPT-5.1 | High quality, multilingual support, Azure SLA |
| Coding/IaC Generation | GPT-5.3-codex / Grok-code-fast | Code-specialized optimization |
| Advanced Reasoning/Analysis | o-series / Grok-4 / DeepSeek-R1 | Reasoning chains, mathematical accuracy |
| Document Understanding/OCR | Mistral-Document-AI | Specialized in structured document analysis |
| Embeddings/Search | Cohere Embed-v4 / text-embedding-3 | RAG pipeline accuracy improvement |
| Multimodal Analysis | GPT-5.2 / Claude Sonnet 4.6 | Image-text integrated analysis |

### Microsoft Copilot Studio

**Microsoft Copilot Studio** is a platform for building and managing AI agents with no-code/low-code. Business department users can create their own agents, and integration with Power Platform makes it easy to embed into existing business flows.

| Feature | Description |
|------|------|
| **No-Code Agent Building** | Define agent topics, actions, and knowledge via GUI |
| **Knowledge Integration** | Automatic response generation from SharePoint, Dataverse, websites, etc. (using generative AI) |
| **Power Platform Integration** | Integration with Power Automate flows, Dataverse, Power BI |
| **Multi-Channel Publishing** | Publishing to Teams, Web, mobile apps, phone, etc. |
| **Entra ID Authentication** | Enterprise authentication and Conditional Access policy compliance |
| **DLP Policies** | Connector restrictions and data flow control via Power Platform DLP |
| **Financial Insights Template** | Agent templates for Financial Services Institutions (document analysis skill integration) |

Use cases for Financial Services Institutions:
- **Internal Help Desk**: Employee Q&A agent based on policies and manuals
- **Customer Inquiry Response**: Chatbot based on FAQs and product information (with Human-in-the-Loop)
- **Business Flow Automation**: Application/approval process automation agent (Power Automate integration)

> **Reference**: [Microsoft Copilot Studio Overview](https://learn.microsoft.com/microsoft-copilot-studio/fundamentals-what-is-copilot-studio) / [Financial Insights Agent Template](https://learn.microsoft.com/microsoft-copilot-studio/template-financial-insights)

## Architecture Diagram

### Overall Architecture (Multi-Location x Multi-Region)

```
┌──────────────────────┐
│  On-Premises DC        │
│  ┌────────────────┐   │
│  │ Legacy/Internal │   │
│  │ Network         │   │
│  └───────┬────────┘   │
└──────────┼────────────┘
           │ ExpressRoute (Redundant 2 circuits)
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
│  │ Japan East (Primary)           │  │ Japan West (DR)              │ │
│  │                               │  │                              │ │
│  │ ┌───────────────────────────┐ │  │ ┌──────────────────────────┐ │ │
│  │ │ APIM (Premium)            │ │  │ │ APIM (Premium)           │ │ │
│  │ │ Internal VNet Integration  │ │  │ │ (Standby)                │ │ │
│  │ │ ・Rate limiting/usage mgmt│ │  │ └──────────┬───────────────┘ │ │
│  │ │ ・API version management   │ │  │            │                │ │
│  │ └──────────┬────────────────┘ │  │ ┌──────────▼───────────────┐ │ │
│  │            │                   │  │ │ Microsoft Foundry        │ │ │
│  │ ┌──────────▼────────────────┐ │  │ │ (Standby Project)        │ │ │
│  │ │ Microsoft Foundry          │ │  │ │                          │ │ │
│  │ │ ┌──────────────────────┐  │ │  │ │ ┌──────────────────────┐ │ │ │
│  │ │ │ Foundry Agent Service │  │ │  │ │ │ Foundry Agent Service│ │ │ │
│  │ │ │ ・Agent Runtime       │  │ │  │ │ │ (Warm Standby)       │ │ │ │
│  │ │ │ ・MCP / A2A Integ.   │  │ │  │ │ └──────────────────────┘ │ │ │
│  │ │ │ ・Content Safety Integ│  │ │  │ │                          │ │ │
│  │ │ └──────────────────────┘  │ │  │ │ ┌──────────────────────┐ │ │ │
│  │ │ ┌──────────────────────┐  │ │  │ │ │ Azure OpenAI Service │ │ │ │
│  │ │ │ Azure OpenAI Service  │  │ │  │ │ │ (Secondary Deploy)   │ │ │ │
│  │ │ │ ・GPT-5.x / Grok /   │  │ │  │ │ └──────────────────────┘ │ │ │
│  │ │ │  Claude / DeepSeek etc│  │ │  │ │                          │ │ │
│  │ │ │ (Private Endpoint)   │  │ │  │ │ ┌──────────────────────┐ │ │ │
│  │ │ └──────────────────────┘  │ │  │ │ │ Azure AI Search      │ │ │ │
│  │ │ ┌──────────────────────┐  │ │  │ │ │ (Replica)            │ │ │ │
│  │ │ │ Azure AI Search       │  │ │  │ │ └──────────────────────┘ │ │ │
│  │ │ │ ・Vector + Hybrid     │  │ │  │ └──────────────────────────┘ │ │
│  │ │ │  Search               │  │ │  │                              │ │
│  │ │ │ ・Semantic Ranker     │  │ │  │ ┌──────────────────────────┐ │ │
│  │ │ │ (Private Endpoint)    │  │ │  │ │ Cosmos DB               │ │ │
│  │ │ └──────────────────────┘  │ │  │ │ (Global Tables)         │ │ │
│  │ └───────────────────────────┘ │  │ └──────────────────────────┘ │ │
│  │                               │  └──────────────────────────────┘ │
│  │ ┌───────────────────────────┐ │                                  │
│  │ │ Guardrail Layer            │ │                                  │
│  │ │ ┌───────────────────────┐ │ │                                  │
│  │ │ │ AI Content Safety     │ │ │                                  │
│  │ │ │ ・Prompt Shields      │ │ │                                  │
│  │ │ │ ・Groundedness Det.   │ │ │                                  │
│  │ │ │ ・PII Detection       │ │ │                                  │
│  │ │ │ ・Protected Material  │ │ │                                  │
│  │ │ └───────────────────────┘ │ │                                  │
│  │ └───────────────────────────┘ │                                  │
│  │                               │                                  │
│  │ ┌───────────────────────────┐ │                                  │
│  │ │ ML Infrastructure Layer   │ │                                  │
│  │ │ ┌──────────┐ ┌──────────┐│ │                                  │
│  │ │ │ Azure ML  │ │Databricks││ │                                  │
│  │ │ │ ・Model   │ │・Feature  ││ │                                  │
│  │ │ │  Mgmt    │ │ Engine.  ││ │                                  │
│  │ │ │ ・RAI     │ │          ││ │                                  │
│  │ │ └──────────┘ └──────────┘│ │                                  │
│  │ └───────────────────────────┘ │                                  │
│  │                               │                                  │
│  │ ┌───────────────────────────┐ │                                  │
│  │ │ Cosmos DB (Conversation/  │ │                                  │
│  │ │ State Management)         │ │                                  │
│  │ │ (Global Tables)           │ │                                  │
│  │ └───────────────────────────┘ │                                  │
│  └───────────────────────────────┘                                  │
│                                                                      │
│  ┌────────────────────────────────────────────────────────────────┐  │
│  │               Security/Governance (Global)                      │  │
│  │  Entra Agent ID | Agent365 | Defender for AI                   │  │
│  │  Purview AI Hub (DLP/Classification) | Key Vault (API Key/CMK) │  │
│  └────────────────────────────────────────────────────────────────┘  │
│  ┌────────────────────────────────────────────────────────────────┐  │
│  │               Monitoring/Automation (Global)                    │  │
│  │  Log Analytics | Application Insights | Microsoft Sentinel      │  │
│  │  Azure Monitor (Synthetic Monitoring) | Azure Automation (FO)   │  │
│  └────────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Compute

| Component | Azure Service | Configuration | Rationale |
|-------------|-------------|------|------|
| Agent Runtime | Foundry Agent Service | BYO VNet, Private Endpoint | Agent execution platform, MCP/A2A support, Content Safety integration |
| Application Platform | Azure Container Apps / AKS | Availability Zones, dedicated subnet delegation | Custom UI apps, MCP Server hosting |
| API Gateway | Azure API Management (Premium) | Internal VNet integration, Availability Zones | Rate limiting, authentication, usage management, API version management |
| Batch Processing | Azure Batch / AKS Job | GPU-enabled node pools | Fine-tuning, large-scale batch inference |

### AI / Generative AI Services

| Component | Azure Service | Configuration | Rationale |
|-------------|-------------|------|------|
| Generative AI | Azure OpenAI Service | Private Endpoint, Japan East, multiple deployments (GPT-5.x / o-series / Embedding) | Inference API, RAG, agent reasoning engine |
| Model Router | Model Router (mai-model-router) | Quality/cost optimization profiles, custom model subsets | Automatic optimal model selection per prompt (GA) |
| Multi-Model | Microsoft Foundry Model Catalog | Grok / DeepSeek / Claude / Llama / Mistral, etc. (including Marketplace) | Optimal model selection per use case |
| No-Code AI | Microsoft Copilot Studio | Entra ID authentication, Power Platform DLP | Business department-led agent building and business flow automation |
| Project Management | Microsoft Foundry | Hub + Project configuration, BYO VNet | Model evaluation, A/B testing, Red Teaming, deployment management |
| Knowledge Integration | Foundry IQ | Enterprise/Web knowledge source connectivity | Simple knowledge integration complementing Azure AI Search RAG |
| RAG Search | Azure AI Search (Standard S2) | Vector Search + Hybrid Search + Semantic Ranker, Private Endpoint | Index for internal documents, policies, and manuals |
| Data Integration | Microsoft Fabric Tool | Agent Service ↔ Fabric integration | Agent access to data warehouses and lakehouses |
| ML Platform | Azure Machine Learning | Managed VNet, Responsible AI Dashboard | Traditional ML model management, fairness and explainability evaluation |
| Feature Engineering Platform | Azure Databricks | Unity Catalog, VNet Injection | Feature engineering, model training, MLflow integration |

### Databases & Storage

| Component | Azure Service | Configuration | Rationale |
|-------------|-------------|------|------|
| Conversation/State Management | Azure Cosmos DB (NoSQL) | Global Tables (Multi-Region) | Agent Service conversation history and state management. No DB switchover needed during region failover |
| Document Store | Azure Blob Storage (ZRS) | Private Endpoint, WORM Policy | RAG source documents, training data, long-term audit log storage |
| Cache | Azure Cache for Redis Enterprise | Active Geo-Replication | Prompt cache, session management |

### Security & Governance

| Component | Azure Service | Applicable Standard |
|-------------|-------------|---------|
| Content Safety | Azure AI Content Safety | P-152 (Prompt Shields / Groundedness / PII / Protected Material) |
| AI Threat Protection | Microsoft Defender for Cloud (AI workloads) | P-152 (Prompt injection, data leakage, jailbreak detection) |
| AI Security Posture Management | Defender for Cloud AI-SPM | P-150 (AI asset vulnerability and attack path analysis) |
| Agent ID Management | Microsoft Entra Agent ID | P-150 (Agent authentication, authorization, lifecycle management) |
| Agent Governance | Microsoft Agent 365 | P-150 (Agent registry, shadow AI detection) |
| Data Governance | Microsoft Purview AI Hub | P-152 (DLP for AI usage, sensitive data classification, lineage) |
| Encryption Key Management | Azure Key Vault (Premium) | P-13 (API key and CMK management, FIPS 140-2 Level 2) |

## Security Design (P-152 Compliance)

### Multi-Layer Guardrail Architecture

```
User/Agent
    │
    ▼
┌──────────────────────────────────────────────────────────────────┐
│ Layer 1: Identity/Authentication (Entra ID / Entra Agent ID)      │
│  ├─ Human Users: MFA + Conditional Access                         │
│  ├─ AI Agents: Agent Identity + Scope Restrictions                │
│  └─ Privileged Role Assignment Prohibited for Agents              │
├──────────────────────────────────────────────────────────────────┤
│ Layer 2: API Management (API Management)                          │
│  ├─ Rate Limiting (per user/agent)                                │
│  ├─ Usage Quota Management (token cap/month)                      │
│  ├─ API Version Management/Routing                                │
│  └─ Audit Logging of All API Calls                                │
├──────────────────────────────────────────────────────────────────┤
│ Layer 3: Input Filter (Content Safety)                            │
│  ├─ Prompt Shields (Jailbreak / Indirect Attack Detection)       │
│  ├─ PII Detection/Masking (account numbers, national IDs, etc.)  │
│  ├─ Custom Category Filters (financial product solicitation,      │
│  │   investment advice restrictions)                              │
│  └─ Purview DLP Integration (block sensitive document input)     │
├──────────────────────────────────────────────────────────────────┤
│ Layer 4: LLM Inference (Azure OpenAI / Foundry Model Catalog)     │
│  ├─ Behavioral Constraints via System Prompt                      │
│  ├─ RAG Grounding (Azure AI Search)                              │
│  ├─ Multi-Model Selection (GPT-5.x / Grok / Claude / DeepSeek)  │
│  └─ Controlled External Access via Function Calling / MCP        │
├──────────────────────────────────────────────────────────────────┤
│ Layer 5: Output Filter (Content Safety)                           │
│  ├─ Groundedness Detection (hallucination detection)             │
│  ├─ Protected Material Detection (copyright content detection)   │
│  ├─ PII Output Filter                                            │
│  └─ Custom Output Filters (financial regulatory compliance)      │
├──────────────────────────────────────────────────────────────────┤
│ Layer 6: AI Threat Protection (Defender for AI)                   │
│  ├─ Real-Time Threat Detection (prompt injection, data leakage)  │
│  ├─ AI-SPM (vulnerability/attack path analysis across AI pipeline)│
│  ├─ Shadow AI Detection (detect/block unauthorized AI usage)     │
│  └─ Integrated Alerts/Incident Response with Defender XDR        │
├──────────────────────────────────────────────────────────────────┤
│ Layer 7: Data Governance (Purview AI Hub)                         │
│  ├─ Sensitive Data Flow Monitoring During AI Usage                │
│  ├─ Access Control Based on Classification Labels                │
│  ├─ Training Data Lineage and Classification                     │
│  └─ Audit, eDiscovery, Compliance Reporting                      │
└──────────────────────────────────────────────────────────────────┘
```

### AI Agent-Specific Security Measures

| Risk | Measure | Azure Implementation |
|-------|------|----------|
| Agent Sprawl (Rogue AI) | Agent registry and centralized management | Agent365 + Entra Agent ID |
| Agent Over-Privileging | Least privilege + privileged role prohibition | Entra Agent ID (Conditional Access + Scope Restrictions) |
| Unauthorized Inter-Agent Communication | A2A authentication + network isolation | A2A Protocol (Entra ID Authentication) + NSG |
| Unauthorized Access via MCP | Agent Identity Token authentication | MCP Server Authentication (AgenticIdentityToken) |
| Prompt Injection | Multi-layer input validation | Content Safety Prompt Shields + Defender for AI |
| Hallucination | RAG + output validation | AI Search + Groundedness Detection |
| Sensitive Data Leakage | DLP + PII detection | Purview AI Hub + Content Safety PII |
| Model Drift | Continuous evaluation | AI Foundry Evaluation Pipeline + Responsible AI Dashboard |
| Shadow AI Usage | Detection and blocking | Defender for Cloud Apps + Agent365 |

## Responsible AI (P-150 Compliance)

Fairness, explainability, and transparency are essential for AI usage in Financial Services Institutions.

### Fairness

| Measure | Implementation |
|------|------|
| Bias Detection | Fairness metrics evaluation via Azure ML Responsible AI Dashboard |
| Bias Monitoring | Output quality monitoring by demographic attributes (gender, age, region) |
| Periodic Review | Quarterly bias assessment report creation and remediation |

### Explainability

| Measure | Implementation |
|------|------|
| RAG Citation Display | Present AI Search results (source documents, page numbers) to users |
| Groundedness Verification | Explain grounding via Content Safety Groundedness Detection (Reasoning Mode) |
| Decision Recording | Log all agent reasoning processes (tool calls, intermediate results) |

### Human-in-the-Loop

| Measure | Implementation |
|------|------|
| Final Responsibility for Financial Decisions | AI assists in loan assessments, investment advice, etc.; humans make final decisions |
| Escalation | Escalate to humans when agent confidence falls below threshold |
| Approval Flows | Human approval required for agent external transmissions and contract-related actions |

## Availability & DR Design

### Target Values

| Requirement | Design |
|------|------|
| **RTO** | < 30 min (agent platform) / < 1 hour (ML platform) |
| **RPO** | < 5 min (conversation history/state) / < 1 hour (training data/models) |

### Response by Failure Level

| Failure Level | Response Method | RTO | RPO |
|-----------|---------|-----|-----|
| Single Node Failure | Container Apps / AKS Self-Healing | < 1 min | 0 |
| Availability Zone Failure | Automatic failover across AZs | < 5 min | 0 |
| Azure OpenAI Capacity Limits | Automatic routing across multiple deployments (APIM) | Immediate | 0 |
| Region Failure | Automatic switchover to Japan West (described below) | < 30 min | < 5 min |
| Complete AI Platform Outage | Fallback to manual procedures | Business decision | N/A |

### Region Switchover Automation Flow

```
┌─ Synthetic Monitoring (from Japan East + Japan West + Southeast Asia) ─┐
│  Application Insights Availability Tests                                │
│  (Synthetic AI API inference requests)                                  │
└──────────────────┬──────────────────────────────────────────────────────┘
                   │ Anomaly detection (multiple location failures)
                   ▼
┌──────────────────────────────────────────┐
│  Azure Monitor Alert → Action Group      │
│  *Fires on 2+ location monitoring failures│
└──────────────────┬───────────────────────┘
                   │
                   ▼
┌──────────────────────────────────────────┐
│  Azure Automation Runbook (runs in       │
│  Japan West)                             │
│                                          │
│  Step 1: Application Quiescing           │
│    → Block inbound requests via APIM     │
│    → Wait for in-progress agent tasks    │
│      to complete                         │
│                                          │
│  Step 2: State Verification              │
│    → Verify Cosmos DB Global Table sync  │
│    → Verify AI Search index sync         │
│                                          │
│  Step 3: Promote Japan West Environment  │
│    → Enable Foundry Agent Service in     │
│      Japan West                          │
│    → Switch to Japan West OpenAI Service │
│      deployment                          │
│                                          │
│  Step 4: Traffic Switchover              │
│    → Release APIM quiescing (Japan West) │
│    → Change DNS / Front Door backend     │
│                                          │
│  Step 5: Health Verification             │
│    → Execute AI API inference tests      │
│    → Agent health checks                 │
│    → Switchover completion notification  │
└──────────────────────────────────────────┘
```

### Backup & Ransomware Protection

| Item | Design |
|------|------|
| RAG Data | Azure Blob Storage (RA-GRS) + Immutable (WORM) Policy |
| Conversation History | Cosmos DB Continuous Backup (PITR 30 days) |
| Models/Configuration | AI Foundry project configuration managed as IaC (Git managed) |
| AI Search Index | Index definition managed as IaC + rebuild procedures from source data |
| Immutable Backup | Azure Backup Immutable Vault (Compliance Mode) |
| Agent Service DR | Recovery procedures based on official Foundry Agent Service DR documentation |

> **Reference**: [Agent Service Disaster Recovery](https://learn.microsoft.com/azure/ai-foundry/agents/concepts/agent-service-disaster-recovery) / [Operator DR](https://learn.microsoft.com/azure/ai-foundry/agents/concepts/agent-service-operator-disaster-recovery) / [Platform DR](https://learn.microsoft.com/azure/ai-foundry/agents/concepts/agent-service-platform-disaster-recovery)

### DR Drills

| Item | Details |
|------|------|
| Fault Injection Testing | Azure Chaos Studio (OpenAI endpoint fault injection) monthly execution |
| Region Switchover Drills | Planned failover to Japan West executed quarterly |
| AI-Specific Testing | Prompt injection Red Team testing executed quarterly |
| Fallback Drills | Manual procedure drills for AI platform outage executed semi-annually |

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: AI Platform Japan East (10.20.0.0/16)
│               ├── snet-apim         (10.20.0.0/24)  — API Management
│               ├── snet-agent        (10.20.1.0/24)  — Foundry Agent Service (subnet delegation)
│               ├── snet-app          (10.20.2.0/24)  — Container Apps / AKS (MCP Server, etc.)
│               ├── snet-openai-pe    (10.20.3.0/24)  — Azure OpenAI Private Endpoint
│               ├── snet-search-pe    (10.20.4.0/24)  — AI Search Private Endpoint
│               ├── snet-cosmos-pe    (10.20.5.0/24)  — Cosmos DB Private Endpoint
│               ├── snet-storage-pe   (10.20.6.0/24)  — Storage Private Endpoint
│               ├── snet-ml           (10.20.7.0/24)  — Azure ML Managed VNet
│               ├── snet-databricks   (10.20.8.0/23)  — Databricks VNet Injection (/23)
│               ├── snet-pe           (10.20.10.0/24) — Other Private Endpoints
│               └── snet-batch        (10.20.11.0/24) — GPU Batch Processing Nodes
│
└── Peering ──▶ Spoke VNet: AI Platform Japan West (10.21.0.0/16)
                ├── (Same subnet configuration)
                └── ...

NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Only via Hub Firewall (no direct internet access)
- Inter-subnet: Allow only minimum required ports
- Agent Service Subnet: Microsoft.App/environments delegation, dedicated NSG
- OpenAI / AI Search: Private Endpoint only (public access disabled)
```

## Monitoring & Observability

### Synthetic Monitoring

| Item | Details |
|------|------|
| Monitoring Method | Application Insights Availability Tests (Standard Test) |
| Monitoring Locations | 3+ locations: Japan East, Japan West, Southeast Asia (3rd region) |
| Test Content | Synthetic requests to AI inference API (test prompt submission → response verification) |
| Test Frequency | 1–5 minute intervals |
| Alert Condition | Alert fires on consecutive failures from 2+ locations |

### AI Workload-Specific Monitoring

| Monitoring Item | Tool | Details |
|---------|-------|------|
| Token Usage | Azure Monitor + APIM Analytics | Input/output token counts, per-model/per-user aggregation, cost visualization |
| Rate Limit Hits | APIM Metrics | 429 error (TPM/RPM exceeded) occurrence frequency and trends |
| Inference Latency | Application Insights | P50/P95/P99 latency, per-model and per-prompt-length |
| Content Safety Blocks | Azure Monitor | Block counts by input/output filters, per-category aggregation |
| Groundedness Score | Content Safety Metrics | Hallucination detection rate and trends |
| Agent Execution State | Foundry Agent Service Metrics | Task success/failure rate, tool call counts, average execution time |
| Model Drift | Azure ML Monitor | Input data distribution changes, output quality metric trends |
| Shadow AI Detection | Defender for Cloud Apps | Detection of unauthorized AI service usage |

### Alerts

| Monitoring Item | Tool | Alert Condition |
|---------|-------|------------|
| Inference Response Time | Application Insights | P99 > 10 sec |
| Token Usage | APIM + Azure Monitor | Monthly quota > 80% exceeded |
| Content Safety Block Surge | Azure Monitor | Block count > 3x normal levels |
| Defender for AI Alert | Defender for Cloud | Prompt injection/data leakage detected |
| Agent Abnormal Termination | Foundry Agent Service | Failure rate > 5% |
| Synthetic Monitoring Failure | Application Insights Availability Tests | Failure from 2+ locations |
| Groundedness Decline | Content Safety | Ungrounded rate > 10% (investigation threshold) |

### Audit Logs

| Item | Details |
|------|------|
| All API Calls | APIM diagnostic logs (request/response headers, token counts) |
| Prompts/Responses | Log Analytics (after sensitive data masking, 7-year retention period) |
| Agent Actions | All tool calls and MCP/A2A communication logs linked to Agent ID |
| Security Events | Microsoft Sentinel (AI threat alert integrated analysis) |
| Data Access | Purview AI Hub (sensitive data flow tracking) |

## Deployment & IaC

| Item | Details |
|------|------|
| IaC | Infrastructure definition with Bicep / Terraform |
| CI/CD | Azure DevOps Pipelines or GitHub Actions |
| Environment Strategy | Development → Staging → Production (promotion approach) |
| AI Foundry Configuration | Hub/Project/Connection/Model Deployment managed as IaC |
| Model Deployment | Microsoft Foundry model deployments (Blue-Green support) |
| RAG Index | AI Search index definition managed as IaC + automatic updates via CI/CD pipeline |
| Guardrails | Content Safety filter settings managed as IaC |
| Red Teaming | Periodic vulnerability testing with AI Foundry Red Teaming tools |
| Container Images | Azure Container Registry (Premium, Geo-Replication) |
| Test Integration | Groundedness evaluation tests integrated into CI/CD pipeline |

## Related Resources

- [What is Microsoft Foundry?](https://learn.microsoft.com/azure/ai-foundry/what-is-foundry)
- [Foundry Agent Service overview](https://learn.microsoft.com/azure/ai-foundry/agents/overview)
- [Baseline Foundry chat reference architecture](https://learn.microsoft.com/azure/architecture/ai-ml/architecture/baseline-microsoft-foundry-chat)
- [Model Context Protocol (MCP) tool](https://learn.microsoft.com/azure/ai-foundry/agents/how-to/tools/model-context-protocol)
- [Agent-to-Agent (A2A) tool](https://learn.microsoft.com/azure/ai-foundry/agents/how-to/tools/agent-to-agent)
- [Agent identity concepts in Microsoft Foundry](https://learn.microsoft.com/azure/ai-foundry/agents/concepts/agent-identity)
- [What are agent identities? — Microsoft Entra Agent ID](https://learn.microsoft.com/entra/agent-id/identity-platform/what-is-agent-id)
- [Governing Agent Identities (Preview)](https://learn.microsoft.com/entra/id-governance/agent-id-governance-overview)
- [Set up private networking for Foundry Agent Service](https://learn.microsoft.com/azure/ai-foundry/agents/how-to/virtual-networks)
- [Azure AI Content Safety overview](https://learn.microsoft.com/azure/ai-services/content-safety/)
- [Prompt Shields](https://learn.microsoft.com/azure/ai-services/content-safety/concepts/jailbreak-detection)
- [Groundedness detection](https://learn.microsoft.com/azure/ai-services/content-safety/concepts/groundedness)
- [AI threat protection — Microsoft Defender for Cloud](https://learn.microsoft.com/azure/defender-for-cloud/ai-threat-protection)
- [AI security posture management](https://learn.microsoft.com/azure/defender-for-cloud/ai-security-posture)
- [Microsoft Purview AI Hub](https://learn.microsoft.com/purview/ai-microsoft-purview)
- [Azure OpenAI Service data privacy](https://learn.microsoft.com/legal/cognitive-services/openai/data-privacy)
- [Azure ML Responsible AI dashboard](https://learn.microsoft.com/azure/machine-learning/concept-responsible-ai-dashboard)
- [Foundry Models — Models Sold Directly by Azure](https://learn.microsoft.com/azure/ai-foundry/foundry-models/concepts/models-sold-directly-by-azure)
- [Foundry Models — Partner and Community Models](https://learn.microsoft.com/azure/ai-foundry/foundry-models/concepts/models-from-partners)
- [Claude models in Microsoft Foundry](https://learn.microsoft.com/azure/ai-foundry/foundry-models/how-to/use-foundry-models-claude)
- [Microsoft Copilot Studio Overview](https://learn.microsoft.com/microsoft-copilot-studio/fundamentals-what-is-copilot-studio)
- [Financial Insights Agent Template](https://learn.microsoft.com/microsoft-copilot-studio/template-financial-insights)
