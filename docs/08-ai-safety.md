# 08 — AI Safety

> FISC Practical Standards (P-150 to P-153, Newly Established in 13th Edition) → Azure AI Governance

## Overview

The AI safety standards (P-150 to P-153) newly established in the 13th edition of the FISC Security Standards address the risks associated with the expanding use of AI and Generative AI in Financial Services Institutions (FSI). This section presents measures based on Azure AI services and Microsoft's Responsible AI principles.

## 1. Practical Standard 150 (実150): Policy Development and Organizational Readiness for AI Usage

**FISC Requirement**: Develop policies and establish organizational readiness for AI usage.

### Azure Approach

| Measure | Azure Service | Description |
|---------|---------------|-------------|
| AI Usage Policy | Azure Policy + Custom Policies | Usage restrictions and guardrails for AI services |
| AI Governance | Azure AI Content Safety | Detection and filtering of harmful content |
| Access Control | Microsoft Entra ID + RBAC | Access permission management for AI services |
| Usage Monitoring | Azure Monitor + AI Service Logs | Audit logs and usage reports for AI utilization |

### Microsoft Responsible AI — 6 Principles

| Principle | Description | FISC Mapping |
|-----------|-------------|--------------|
| Fairness | Minimize bias | P-150 (Policy Development) |
| Reliability and Safety | Build trustworthy AI | P-152 (Safety Measures) |
| Privacy and Security | Protect data | P-152 (Safety Measures) |
| Inclusiveness | Consideration for all users | P-150 (Policy Development) |
| Transparency | Explainability of AI decisions | P-151 (Operations Management) |
| Accountability | Clarification of responsibility | P-150 (Organizational Readiness) |

## 2. P-151: Appropriate Operations Management Methods for AI

**FISC Requirement**: Define appropriate operations management methods for AI.

### Azure Approach

| Measure | Azure Service | Description |
|---------|---------------|-------------|
| Model Management | Azure Machine Learning | Model version management and deployment management |
| Prompt Management | Microsoft Foundry | Prompt template management and testing |
| Monitoring | Microsoft Foundry (Evaluation Features) | Model output quality monitoring and drift detection |
| Audit Logs | Azure OpenAI Diagnostic Logs | Audit logs for API calls and input/output |
| Data Governance | Microsoft Purview | Classification and lineage management of AI training data |

### Generative AI Usage Risk Management

```
┌──────────────────────────────────────────────┐
│       Generative AI Usage Risk Management    │
│                                              │
│  Input Control      Processing Control Output Control │
│  ┌──────┐         ┌──────┐        ┌──────┐  │
│  │Prompt │         │Model  │        │Content│  │
│  │Injec- │         │Selec- │        │Filter-│  │
│  │tion   │         │tion & │        │ing    │  │
│  │Protec-│         │Config │        │       │  │
│  │tion   │         │       │        │       │  │
│  └──────┘         └──────┘        └──────┘  │
│     │                │               │       │
│     ▼                ▼               ▼       │
│  Azure AI           Azure OpenAI    Azure AI  │
│  Content Safety     (API Key        Content   │
│  (Input Filter)      Control)       Safety   │
│                     (Token Limit)  (Output    │
│                                    Filter)    │
└──────────────────────────────────────────────┘
```

## 3. P-152: Safety Measures for AI

**FISC Requirement**: Implement safety measures for AI.

### Azure Approach

| Risk | Measure | Azure Service |
|------|---------|---------------|
| Data Leakage | Control of confidential data input to AI | Azure AI Content Safety, Microsoft Purview DLP |
| Hallucination | Grounding through RAG (Retrieval-Augmented Generation) | Azure AI Search + Azure OpenAI |
| Prompt Injection | Input validation and sanitization | Azure AI Content Safety (Prompt Shields) |
| Model Misuse | Access control and usage restrictions | Microsoft Entra ID, Azure API Management (rate limiting) |
| Bias and Fairness | Model evaluation and testing | Microsoft Foundry (Evaluation Features) |
| Intellectual Property Risk | Copyright filtering | Azure OpenAI (copyright filter) |

### Azure OpenAI Security Features

| Feature | Description |
|---------|-------------|
| Data Privacy | Input data is not used for model training |
| Data Residency | Data processing in Japan region |
| Content Filtering | Automatic filtering of harmful content |
| Abuse Monitoring | Abuse monitoring by Microsoft |
| Customer Lockbox | Customer approval when Microsoft support accesses data |

## 4. P-153: Education and Awareness Raising for AI Usage

**FISC Requirement**: Provide education and raise awareness regarding AI usage.

### Azure Approach

| Measure | Details |
|---------|---------|
| Educational Content | Microsoft Learn - Responsible AI modules |
| Usage Guidelines | Azure OpenAI usage guidelines and best practices |
| Awareness Raising | Communication of obligations to verify Generative AI outputs (hallucination risk) |
| Terms of Use | Internal dissemination of Azure OpenAI terms of use |

## Reference Links

- [Azure AI Services](https://learn.microsoft.com/azure/ai-services/)
- [Azure OpenAI Service](https://learn.microsoft.com/azure/ai-services/openai/)
- [Azure AI Content Safety](https://learn.microsoft.com/azure/ai-services/content-safety/)
- [Microsoft Responsible AI](https://www.microsoft.com/ai/responsible-ai)
- [Microsoft Foundry](https://learn.microsoft.com/azure/ai-studio/)


---

## Next Steps

| # | Next Document | Overview |
|---|---------------|----------|
| → | [09. Audit](09-audit.md) | System audit and cyber security audit |
| → | [Generative AI / Agent Platform Landing Zone](../landing-zone/ai-platform.md) | Detailed AI platform architecture and Microsoft Foundry design |
| → | [FISC Practical Standards Mapping by Workload](../mapping/fisc-workload-mapping.md) | FISC standards application requirements for each Landing Zone |
