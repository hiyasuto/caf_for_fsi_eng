# Engineering Platform Landing Zone

> Azure + GitHub design guidance for the Engineering Platform that supports the entire software development lifecycle

## Prerequisites

- This reference architecture targets the Engineering Platform required for FSI application development, including source code management, CI/CD, developer workstations, container registry, security scanning, and more.
- For application architectures of individual business systems (core banking, channel systems, etc.), refer to the respective system Landing Zones. This document defines the **common platform** for developing and deploying those systems.
- The Engineering Platform is centered on [GitHub Enterprise Cloud with data residency](https://docs.github.com/enterprise-cloud@latest/admin/data-residency/about-github-enterprise-cloud-with-data-residency) (**Japan region**) and is designed to integrate with Azure services. The data residency edition is hosted on `GHE.com`, and key data such as repositories, Actions logs, and user content are **stored within the Japan region**.
- The data residency edition requires **Enterprise Managed Users (EMU)**, and all user accounts are accessed exclusively through SAML/OIDC authentication via IdP (Entra ID).
- Developer work environments are provided through [Azure Virtual Desktop](https://learn.microsoft.com/azure/virtual-desktop/overview) / [Windows 365](https://learn.microsoft.com/windows-365/overview) / [GitHub Codespaces](https://docs.github.com/codespaces), either individually or in combination, to prevent source code from remaining on local devices. Note that GitHub Codespaces is in Public Preview on the data residency edition (GHE.com), so please verify availability before use.
- This architecture is designed in compliance with best practices from the [Secure Software Development Lifecycle (SSDLC)](https://learn.microsoft.com/security/zero-trust/develop/embed-zero-trust-dev-workflow).

## System Overview

| Item | Details |
|------|---------|
| System Name | Engineering Platform |
| Key Functions | Source code management, CI/CD, code review, security scanning, developer workstations, container registry, AI-assisted development |
| FISC Externality | None (indirectly impacts all systems) |
| Criticality | **Tier 3-4** (however, CI/CD pipeline outages affect deployments across all systems) |
| Processing Characteristics | Batch processing (build/test), interactive (development work) |
| Availability Requirements | 99.9% or higher (per GitHub Enterprise Cloud SLA) |

## Use Cases

- **Source Code Management / InnerSource**: Repository management on GitHub Enterprise Cloud. Cross-organizational InnerSource promotes reuse of shared libraries and frameworks. FISC-compliant branch protection rules (mandatory reviews, signed commits, etc.) are applied to all repositories.
- **AI-Assisted Development (GitHub Copilot)**: Efficiency improvements in code generation, code review, and documentation generation through GitHub Copilot Enterprise. FSI-specific coding standards and security policies are applied as custom instructions (Organization Rulesets).
- **Secure CI/CD**: Automated build, test, and deploy through GitHub Actions. Self-hosted Runners are placed within Azure VNet to execute builds and deployments within a closed network. Promotion to each environment (development → staging → production) is controlled through approval workflows.
- **Security Scanning (Shift Left)**: GitHub Advanced Security (GHAS) integrates Code Scanning (CodeQL), Secret Scanning (Push Protection), and Dependabot (dependency vulnerability management) into the CI/CD pipeline for early detection and remediation of vulnerabilities.
- **Developer Workstations**: Virtualized development environments through AVD / Windows 365 / GitHub Codespaces. Source code does not remain on developers' local devices, eliminating data leakage risks during resignation or transfers.
- **Container Image Management**: Centralized management of internal container images through Azure Container Registry (ACR). Software supply chain security is ensured through image signing (Notation), SBOM attachment, and vulnerability scanning (Defender for Containers).
- **Infrastructure as Code**: Infrastructure definitions through Bicep / Terraform. Quality and audit trails for infrastructure changes are ensured through the workflow of code review → automated testing → plan review → automated application.

## FISC Standards Positioning

The Engineering Platform is not a system that directly processes customer transactions, but it has indirectly extremely high importance as it manages source code, builds, and deployments for all production systems. Source code leakage or CI/CD pipeline tampering directly impacts the security of all production systems.

**Key applicable standards**:
- C-1 to C-3: Security policy and planning (basic standards applied)
- P-1 to P-19: Technical security measures (authentication, encryption, access control)
- P-25 to P-28: Access rights management (least privilege for source code access)
- P-39 to P-45: Backup (protection of source code and configuration information)
- P-150 to P-153: Development and test environment management (separation from production environment)
- P-154 to P-155: Outsourcing management (access control for development contractors)

**Engineering Platform-specific FISC standards compliance**:

| FISC Standard | Requirement | Implementation |
|--------------|-------------|----------------|
| P-25 | Access rights management | GitHub EMU + Entra ID OIDC authentication + SCIM provisioning |
| P-26 | Privileged ID management | Organization Owner / Repository Admin managed through Entra PIM |
| P-39 | Backup | GitHub Enterprise backup + ACR Geo-Replication |
| P-150 | Development environment management | Complete separation from production environment (separate subscription, separate VNet) |
| P-151 | Test data management | Production data masking mandatory, dedicated test data generation |
| P-152 | Development and test results management | GitHub Actions log retention + Log Analytics long-term storage |
| P-153 | Source code management | GitHub repositories (signed commits, branch protection, CODEOWNERS) |
| P-154 | Outsourcing management | EMU guest accounts + Conditional Access + per-repository permissions |

## Architecture Highlights

### GitHub Enterprise Cloud with Data Residency — Japan (Source Code Management Platform)

FSI development organizations are centrally managed through **GitHub Enterprise Cloud with data residency (Japan region)**. The data residency edition is hosted on **`GHE.com`** rather than the conventional `github.com`, and key data such as repositories, source code, Actions logs, PRs/Issues are **stored within the Japan region**. **Enterprise Managed Users (EMU)** is required, enabling centralized management of all user accounts through Entra ID and immediate access revocation upon resignation or transfer.

| Feature | Design |
|---------|--------|
| Hosting | `{subdomain}.ghe.com` (Data Residency: Japan) |
| Authentication | Entra ID **OIDC** authentication (recommended) or SAML SSO — secretless authentication |
| Provisioning | SCIM auto-provisioning — automatic addition/removal based on Entra ID groups |
| API Endpoint | `api.{subdomain}.ghe.com` (differs from the standard `api.github.com`) |
| Organization Structure | Separated by system (core banking, channel systems, etc.) |
| Repository Visibility | Internal (Enterprise-wide visibility) as default to promote InnerSource |
| Branch Protection | main branch: PR required, 2+ reviewers, signed commits, status checks required |
| CODEOWNERS | Mandatory reviewer designation for critical files (Dockerfile, IaC, security configs, etc.) |
| Audit Log | Enterprise Audit Log forwarded to Log Analytics (retained for 90+ days) |
| IP Restriction | Enterprise-level IP Allow List to restrict connection sources |
| Billing | Linked to Azure subscription (via Azure Marketplace) |

#### Data Residency — Data Stored Within Japan Region

| Data Type | Storage Location |
|-----------|-----------------|
| Repositories (source code, repository names) | **Within Japan region** |
| User-generated content (PRs, comments, Issues, etc.) | **Within Japan region** |
| GitHub Actions data and logs | **Within Japan region** |
| BCDR (Business Continuity / Disaster Recovery) data | **Within Japan region** |
| Email addresses, usernames, IP addresses | **Within Japan region** |

#### Data Residency — Data Stored Outside the Region

The following data is stored outside the Japan region in accordance with GitHub's [Data Protection Agreement](https://docs.github.com/enterprise-cloud@latest/admin/data-residency/about-github-enterprise-cloud-with-data-residency).

| Data Type | Notes |
|-----------|-------|
| GitHub Copilot data | Outside region for AI model processing |
| Secret Scanning data | Global pattern matching infrastructure |
| Telemetry/logs (non-personally identifiable) | Operational monitoring |
| Billing, licensing, contact information | Commercial management |
| Support and feedback data | Support infrastructure |

#### GHE.com Feature Limitations

The data residency edition (GHE.com) has some feature limitations compared to the standard edition (github.com). Please consider these during design.

| Limited Feature | Status | Alternative |
|----------------|--------|-------------|
| GitHub Codespaces | Public Preview | Use AVD / Windows 365 as alternative |
| Copilot Metrics API | Public Preview | Track via Enterprise Audit Log |
| GitHub Marketplace | Not available | Actions can be referenced directly |
| GitHub Models | Not available | Use Microsoft Foundry as alternative |
| macOS Runner (GitHub Actions) | Not available | Use Self-hosted macOS Runner |
| GitHub Packages (Maven/Gradle) | Not available | Use Azure Artifacts / ACR as alternative |

> **Reference**: [GitHub Enterprise Cloud with data residency](https://docs.github.com/enterprise-cloud@latest/admin/data-residency/about-github-enterprise-cloud-with-data-residency)
> **Reference**: [Feature overview for GHE.com](https://docs.github.com/enterprise-cloud@latest/admin/data-residency/feature-overview-for-github-enterprise-cloud-with-data-residency)

### GitHub Copilot Enterprise (AI-Assisted Development)

> **Note**: GitHub Copilot data (prompts, completion results, etc.) is not covered by data residency and is processed outside the Japan region. Based on FSI data handling policies, control the scope of Copilot usage for highly confidential code at the Organization level.

**GitHub Copilot Enterprise** improves developer productivity while applying FSI-specific governance.

| Feature | Design |
|---------|--------|
| Code Completion | Real-time code suggestions in IDE (VS Code / Visual Studio) |
| Copilot Chat | Code explanation, refactoring, test generation, documentation generation |
| PR Review | Automated PR summary and review comment generation by Copilot |
| Knowledge Base | Indexing Organization repositories for suggestions based on internal codebase |
| Policy Control | Per-Organization Copilot enable/disable settings |
| Content Exclusion | Exclude sensitive files (keys, configs, production data) from Copilot learning and suggestions |
| Suggestions Matching | Enable public code match detection (license risk mitigation) |
| Audit Log | Track Copilot usage (adoption rate, usage by language) via Enterprise Audit Log |

**Copilot Governance Policies**:
- Block suggestions matching public code (Suggestions Matching Filter: Block)
- Disable Copilot for sensitive repositories (production configs, cryptographic key management, etc.)
- Instruct custom coding standards and FISC-compliant patterns via Organization Rulesets

### Developer Workstations (AVD / Windows 365 / Codespaces)

FSI developers are provided with **virtualized development environments** to prevent source code from remaining on local devices. Three options are available depending on the use case.

| Environment | Use Case | Characteristics |
|------------|----------|-----------------|
| **Azure Virtual Desktop** | Heavy development (IDE + build + test) | GPU support, custom images, VNet integration, multi-session |
| **Windows 365** | Standard development and daily operations | Always-on Cloud PC, fixed resources, Intune management, integrated developer features (Dev Box successor) |
| **GitHub Codespaces** | Lightweight development, code review, pair programming | Browser-based, devcontainer definition, prebuilds, instant startup |

**AVD Configuration Details**:

| Item | Design |
|------|--------|
| Host Pool | Development (Standard_D8s_v5) + AI/ML development (Standard_NC24ads_A100_v4) |
| OS Image | Custom Golden Image (VS Code, SDK, development tools pre-installed) |
| Profile | FSLogix profile container (Azure Files Premium) |
| Network | Integrated into development VNet (Hub-Spoke, internet access via Firewall) |
| Security | Conditional Access (MFA + compliant device required) + Screen Capture Protection |
| Clipboard | Bidirectional clipboard redirection restriction (copy-paste control) |
| USB | USB redirection disabled (data exfiltration prevention) |
| Watermark | Screen watermark display (screenshot deterrent) |

> **Reference**: [Azure Virtual Desktop](https://learn.microsoft.com/azure/virtual-desktop/overview) — Enterprise VDI solution

> **Windows 365 Latest Updates (September 2025)**: Developer features have been integrated into Windows 365, positioning it as the successor to Microsoft Dev Box. Additionally, **Windows 365 Link** (dedicated device) for secure access, **Windows 365 Reserve** (instant recovery for device loss/failure), **Windows 365 Cloud Apps** (individual app delivery without a full Cloud PC), and **Cross-region Disaster Recovery** (Cloud PC recovery during region outages) are available. For endpoint management, **Security Copilot in Intune** has reached GA, enabling AI-driven analysis of Cloud PC connection trends and identification of performance issues. For details, see the [Windows 365 blog](https://blogs.windows.com/windowsexperience/2025/09/17/windows-365-brings-resilient-ai-driven-cloud-productivity-to-more-users/).

### GitHub Advanced Security (Security Scanning)

**GitHub Advanced Security (GHAS)** implements security scanning across the entire development lifecycle (Shift Left Security).

| Feature | Description | Application Timing |
|---------|-------------|-------------------|
| **Code Scanning (CodeQL)** | Vulnerability detection through semantic analysis (SQL Injection, XSS, authentication bypass, etc.) | PR creation + main merge + weekly schedule |
| **Secret Scanning** | Detection of secrets in source code (API keys, passwords, certificates, etc.) | Push time (real-time) |
| **Push Protection** | Pre-blocks pushes of commits containing secrets | Push time (preventive) |
| **Dependabot** | Known vulnerability detection in dependent libraries + automated PR generation | Daily + upon advisory publication |
| **Dependency Review** | Security impact assessment of dependency changes in PRs | PR creation |
| **Security Overview** | Security status dashboard across Enterprise / Organization | Always |

**GHAS Governance Policies**:
- Code Scanning: Block PR merge upon Critical / High detection
- Secret Scanning: Force-enable Push Protection across all repositories
- Dependabot: Mandatory same-day review of automated PRs for Critical vulnerabilities
- Security Overview: Weekly report submission to CISO / security team

> **Reference**: [Embed Zero Trust security into your developer workflow](https://learn.microsoft.com/security/zero-trust/develop/embed-zero-trust-dev-workflow)

### GitHub Actions (CI/CD Pipeline)

Build CI/CD pipelines with GitHub Actions, placing **Self-hosted Runners** within Azure VNet to enable builds and deployments within a closed network.

| Component | Design |
|-----------|--------|
| Runner Infrastructure | Azure Container Apps Jobs (event-driven Self-hosted Runner) |
| Runner Network | Placed in subnet within development VNet (access Azure services via Private Endpoint) |
| Runner Scaling | Auto-scaling based on workflow queue (0→N, zero cost when idle) |
| Secret Management | GitHub Actions Secrets + Azure Key Vault (OIDC Federated Credential) |
| Environment Management | GitHub Environments (dev / staging / production) + approval workflows |
| Protection Rules | production environment: manual approval (2+ persons) + IP restriction + wait timer |
| Artifact Management | Azure Container Registry (built images) + GitHub Packages (libraries) |
| OIDC Authentication | Azure AD Workload Identity Federation (no PAT / Service Principal password required) |

**CI/CD Pipeline Design (Standard Template)**:

```
┌──────────────────────────────────────────────────────┐
│  Developer → PR Creation                              │
│    ↓                                                  │
│  CI Pipeline (Auto-execution)                         │
│  ├── 1. Code Scanning (CodeQL)                        │
│  ├── 2. Secret Scanning                               │
│  ├── 3. Dependency Review                             │
│  ├── 4. Unit Test + Integration Test                  │
│  ├── 5. Container Image Build                         │
│  ├── 6. Image Vulnerability Scan (Defender)           │
│  ├── 7. SBOM Generation (sbom-tool)                   │
│  ├── 8. Image Signing (Notation)                      │
│  └── 9. Push to ACR (dev tag)                         │
│    ↓                                                  │
│  Code Review (CODEOWNERS + Copilot PR Review)         │
│    ↓                                                  │
│  Merge to main                                        │
│    ↓                                                  │
│  CD Pipeline                                          │
│  ├── 10. Deploy to Staging (auto)                     │
│  ├── 11. E2E Test + Load Test                         │
│  ├── 12. Staging Approval (1 person)                  │
│  ├── 13. Deploy to Production (after approval)        │
│  │   └── Production Approval (2 persons + wait timer) │
│  └── 14. Post-deploy Health Check                     │
└──────────────────────────────────────────────────────┘
```

> **Reference**: [Self-hosted CI/CD runners with Azure Container Apps jobs](https://learn.microsoft.com/azure/container-apps/tutorial-ci-cd-runners-jobs)

### Azure Container Registry (Container Image Management)

**Azure Container Registry (ACR) Premium** centrally manages container images for all systems. Image signing, verification, and SBOM management are built in to ensure software supply chain security.

| Feature | Design |
|---------|--------|
| SKU | Premium (Geo-Replication + Private Link + zone redundancy) |
| Geo-Replication | East Japan (primary) + West Japan (DR) |
| Private Endpoint | Access via Private Endpoint from each system's Spoke VNet |
| Image Signing | Image signing and verification with Notation (Notary Project) |
| SBOM | SBOM generation with sbom-tool + attachment to ACR via ORAS |
| Vulnerability Scanning | Continuous image scanning with Defender for Containers |
| Admission Control | Signature verification with AKS + Ratify + Gatekeeper (reject unsigned image deployment) |
| Image Retention Policy | Tagged images: 90-day retention, untagged: auto-delete after 7 days |
| Quarantine | External images are verified in quarantine registry before promotion to internal registry |

**Supply Chain Security Flow**:

```
External image acquisition:
  External Registry → ACR Quarantine → Vulnerability Scan → SBOM Generation
    → Signature Verification → Promotion to Internal ACR → Available for each system

Internal image build:
  Source Code → CI Build → Vulnerability Scan → SBOM Generation
    → Notation Signing → ACR Push → AKS Ratify Verification → Deploy
```

> **Reference**: [Container Secure Supply Chain (CSSC)](https://learn.microsoft.com/azure/security/container-secure-supply-chain/articles/container-secure-supply-chain-implementation/acquire-overview) — Microsoft's container supply chain security framework

### Network Isolation and Environment Separation

The Engineering Platform is **completely separated** from the production environment based on FISC P-150 (development and test environment management).

| Separation Layer | Design |
|-----------------|--------|
| Subscription | Dedicated subscription for the Engineering Platform (separate from production subscription) |
| VNet | Development Spoke VNet (connected via Hub VNet, but no direct communication to production Spoke VNet) |
| Entra ID | Within the same tenant, but Conditional Access policies restrict access to production resources |
| Data | Production data import to development environment prohibited (only masked test data allowed) |
| Deployment Permissions | GitHub Environments approval workflow required for production deployment |
| Credentials | OIDC Federated Credential (different Azure Service Principals per environment) |

## Architecture Diagram

### Overall Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│  Developers                                                       │
│  ┌──────────────┐  ┌──────────────┐  ┌───────────────────────┐   │
│  │ Corporate     │  │ Remote       │  │ BYOD (Browser only)   │   │
│  │ Device        │  │ Device       │  │                       │   │
│  │ (Intune-      │  │ (Intune-     │  │                       │   │
│  │  managed)     │  │  managed)    │  │                       │   │
│  └──────┬───────┘  └──────┬───────┘  └──────────┬────────────┘   │
│         │                 │                      │                │
│         │ RDP/RDWeb       │ RDP/RDWeb            │ HTTPS          │
│         │ (Conditional    │ (MFA+Compliant       │ (Codespaces)   │
│         │  Access)        │  Device)             │                │
└─────────┼─────────────────┼──────────────────────┼────────────────┘
          │                 │                      │
┌─────────▼─────────────────▼──────────────────────▼────────────────┐
│  GitHub Cloud (GHE.com — Data Residency: Japan)                    │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │ GitHub Enterprise Cloud (EMU) — {subdomain}.ghe.com          │  │
│  │ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌────────────────┐   │  │
│  │ │ Repos    │ │ Actions  │ │ Copilot  │ │ Advanced       │   │  │
│  │ │ (Git)    │ │ (CI/CD)  │ │ Enterprise│ │ Security(GHAS)│   │  │
│  │ └──────────┘ └──────────┘ └──────────┘ └────────────────┘   │  │
│  │ ┌──────────┐ ┌──────────┐ ┌──────────────────────────────┐  │  │
│  │ │ Packages │ │ Codespaces│ │ Security Overview            │  │  │
│  │ └──────────┘ │(Preview) │ └──────────────────────────────┘  │  │
│  │              └──────────┘                                    │  │
│  └──────────────────────────────────────────────────────────────┘  │
│  └──────────────────────────────────────────────────────────────┘  │
│         │ OIDC Federation                                          │
│         │ (Workload Identity)                                      │
└─────────┼─────────────────────────────────────────────────────────┘
          │
┌─────────▼─────────────────────────────────────────────────────────┐
│ Azure                                                              │
│  ┌───────────────────────────────────────────────────────────┐    │
│  │  Hub VNet (10.0.0.0/16)                                   │    │
│  │  Azure Firewall / ExpressRoute GW                         │    │
│  └──────┬────────────────────────────────────────────────────┘    │
│         │ Peering                                                  │
│         ▼                                                          │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │ Engineering Platform Spoke VNet (10.28.0.0/16) — East Japan │  │
│  │                                                             │  │
│  │ ┌─────────────────────┐  ┌────────────────────────────────┐ │  │
│  │ │ AVD Host Pool       │  │ GitHub Actions Self-hosted     │ │  │
│  │ │ ┌──────┐ ┌──────┐  │  │ Runner (Container Apps Jobs)   │ │  │
│  │ │ │Dev   │ │AI/ML │  │  │ ┌──────┐ ┌──────┐ ┌──────┐   │ │  │
│  │ │ │D8s_v5│ │NC24  │  │  │ │Build │ │Test  │ │Deploy│   │ │  │
│  │ │ └──────┘ └──────┘  │  │ │Runner│ │Runner│ │Runner│   │ │  │
│  │ └─────────────────────┘  │ └──────┘ └──────┘ └──────┘   │ │  │
│  │                          └────────────────────────────────┘ │  │
│  │ ┌─────────────────────┐  ┌────────────────────────────────┐ │  │
│  │ │ Azure Container     │  │ Azure Key Vault (Premium)      │ │  │
│  │ │ Registry (Premium)  │  │ Build secrets and certificates │ │  │
│  │ │ Geo-Rep: East+West  │  │                                │ │  │
│  │ │ Japan               │  │                                │ │  │
│  │ │ Notation signing    │  │                                │ │  │
│  │ └─────────────────────┘  └────────────────────────────────┘ │  │
│  │                                                             │  │
│  │ ┌─────────────────────┐  ┌────────────────────────────────┐ │  │
│  │ │ Azure Files Premium │  │ Log Analytics Workspace        │ │  │
│  │ │ (FSLogix Profile)   │  │ + Microsoft Sentinel           │ │  │
│  │ └─────────────────────┘  └────────────────────────────────┘ │  │
│  │                                                             │  │
│  │ ┌─────────────────────────────────────────────────────────┐ │  │
│  │ │ Defender for Cloud / Defender for Containers             │ │  │
│  │ │ → ACR Image Scan + AKS Runtime Protection               │ │  │
│  │ └─────────────────────────────────────────────────────────┘ │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                    │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │ Production Spoke VNet (10.x.0.0/16)                          │  │
│  │ * Only ACR Pull + AKS Deploy allowed from Runner             │  │
│  │ * Direct developer access not permitted (no bastion)         │  │
│  └─────────────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────────────┘
```

## Azure Service Configuration

### Developer Workstations

| Component | Azure Service | SKU/Configuration | Purpose |
|-----------|--------------|-------------------|---------|
| Virtual Desktop | Azure Virtual Desktop | Standard_D8s_v5 (Pooled) | Standard development environment (VS Code + SDK) |
| AI/ML Development | Azure Virtual Desktop | Standard_NC24ads_A100_v4 | AI/ML model development requiring GPU |
| Cloud PC | Windows 365 Enterprise | 8 vCPU / 32GB RAM | Always-on personal development environment (integrated developer features) |
| Cloud IDE | GitHub Codespaces | 8-core / 16GB | Lightweight development, code review, pair programming |
| Profile | Azure Files Premium | FSLogix profile container | User profile roaming |

### CI/CD and Build

| Component | Azure Service | SKU/Configuration | Purpose |
|-----------|--------------|-------------------|---------|
| Self-hosted Runner | Azure Container Apps Jobs | Event-driven (0→N scaling) | GitHub Actions workflow execution |
| Container Registry | Azure Container Registry | Premium (Geo-Rep + Zone redundancy) | Image management, signing, SBOM |
| Package Management | GitHub Packages | — | npm / NuGet / Maven library management |
| Test Infrastructure | Azure Load Testing | — | Load testing, performance gates |

### Security and Governance

| Component | Service | Purpose |
|-----------|---------|---------|
| Code Scanning | GitHub Code Scanning (CodeQL) | Vulnerability detection through static analysis |
| Secret Scanning | GitHub Secret Scanning + Push Protection | Secret leakage prevention |
| Dependency Management | GitHub Dependabot | Detection and auto-update of vulnerable dependent libraries |
| Image Scanning | Defender for Containers | Vulnerability scanning of images in ACR |
| CSPM | Defender for Cloud | Security posture management |
| Secret Management | Azure Key Vault Premium | Build certificates, API keys, signing keys |
| Admission Control | Ratify + Gatekeeper (AKS) | Reject unsigned image deployment |
| SIEM | Microsoft Sentinel | Correlation analysis and anomaly detection of GitHub Audit Log |

### Identity and Access Management

| Component | Service | Purpose |
|-----------|---------|---------|
| Developer Authentication | Entra ID + GitHub EMU (OIDC recommended) | Single sign-on and auto-provisioning (GHE.com) |
| Privileged Management | Entra PIM | Just-in-Time elevation for Organization Owner / Admin |
| Conditional Access | Entra Conditional Access | MFA + compliant device + location restriction |
| Workload Identity | Entra Workload Identity Federation | OIDC authentication between GitHub Actions and Azure |
| Device Management | Microsoft Intune | Compliance enforcement on developer devices |

## Availability and DR Design

### Target Values

| Item | Target | Rationale |
|------|--------|-----------|
| **RTO** | < 4 hours (GitHub Cloud), < 1 hour (ACR / AVD) | Development business continuity |
| **RPO** | ≈ 0 (Git distributed nature), < 1 hour (AVD profile) | Git is distributed so each developer holds a full copy |
| **Availability** | 99.9% (GitHub SLA), 99.95% (AVD / ACR) | Guarantee availability during business hours |

### Response by Failure Level

| Failure Level | Impact | Response |
|--------------|--------|----------|
| GitHub temporary outage | Temporary CI/CD suspension | GitHub Status monitoring + developers continue working with local Git |
| AVD host failure | Session disconnection for some developers | Host pool auto-scaling + FSLogix profile reconnection |
| ACR region failure | Image Pull/Push unavailable | Auto-routing to West Japan replica via Geo-Replication |
| Self-hosted Runner failure | Temporary build/deploy suspension | Container Apps Jobs auto-restart + fallback to GitHub-hosted Runner |
| AZ failure | Partial AVD / ACR resource loss | Zone-redundant configuration continues on other zones |
| Region failure | Full Engineering Platform outage in East Japan | AVD: West Japan host pool (Warm Standby) + ACR: West Japan replica |

### Backup

| Target | Design |
|--------|--------|
| Source Code | Git distributed nature (full copy on each developer + Runner) + GitHub Enterprise Backup API |
| CI/CD Configuration | GitHub Actions workflow YAML managed via Git in repository |
| IaC Templates | Managed via Git in repository (backup as code) |
| AVD Profile | Azure Files Premium (ZRS) + Azure Backup |
| ACR Images | Geo-Replication (East Japan + West Japan) |
| Key Vault | Soft Delete + Purge Protection (90-day retention) |
| Audit Log | Log Analytics Workspace (180 days online + Blob Archive 7-year retention) |

## Network Design

```
Hub VNet (10.0.0.0/16) ← ExpressRoute Gateway + Azure Firewall
│
├── Peering ──▶ Spoke VNet: Engineering Platform East Japan (10.28.0.0/16)
│               ├── snet-avd       (10.28.0.0/23)  — AVD Host Pool (/23 for up to 512 hosts)
│               ├── snet-runner    (10.28.2.0/24)  — GitHub Actions Self-hosted Runner
│               ├── snet-acr       (10.28.3.0/24)  — ACR Private Endpoint
│               ├── snet-kv        (10.28.4.0/24)  — Key Vault Private Endpoint
│               ├── snet-files     (10.28.5.0/24)  — Azure Files Private Endpoint (FSLogix)
│               ├── snet-monitor   (10.28.6.0/24)  — Log Analytics / Sentinel PE
│               └── snet-pe        (10.28.7.0/24)  — Other Private Endpoints
│
└── Peering ──▶ Spoke VNet: Engineering Platform West Japan (10.29.0.0/16)
                ├── snet-avd       (10.29.0.0/23)  — AVD Host Pool (DR)
                ├── snet-acr       (10.29.3.0/24)  — ACR Private Endpoint (Geo-Rep)
                └── ...

NSG Rules:
- Inbound: Allow only from Hub Firewall
- Outbound: Via Hub Firewall (explicitly allow access to GHE.com / Copilot API)
- AVD Subnet: RDP (3389) allowed only from Azure Virtual Desktop service tag
- Runner Subnet: Allow only Private Endpoint communication to ACR / Key Vault / Production AKS API
- Communication to Production Spoke VNet: Runner → ACR Pull + AKS Deploy only (Firewall rules)
- Developer AVD → Production Spoke VNet: Direct communication not permitted (bastion access via separate Bastion)
```

### GHE.com Network Allow List (Azure Firewall / Proxy Configuration)

The data residency edition (GHE.com) has different hostnames and IP addresses from the standard edition (github.com). Configure Azure Firewall or proxy Allow Lists appropriately.

#### Required Hostnames (FQDN Allow List)

| Hostname Pattern | Purpose |
|-----------------|---------|
| `*.{subdomain}.ghe.com` | GitHub Enterprise general |
| `{subdomain}.ghe.com` | Enterprise portal |
| `auth.ghe.com` | Authentication service |
| `*.githubassets.com` | Static assets (CSS/JS/images) |
| `*.githubusercontent.com` | User content (avatars, raw files, etc.) |
| `*.blob.core.windows.net` | Storage (can be narrowed as below) |
| `github.com` | OAuth callback (when linking Azure subscription) |

> **Narrowed Configuration**: For the Japan region, `*.blob.core.windows.net` can be limited to the following 4 hosts:
> - `prodjpw01resultssa0.blob.core.windows.net`
> - `prodjpw01resultssa1.blob.core.windows.net`
> - `prodjpw01resultssa2.blob.core.windows.net`
> - `prodjpw01resultssa3.blob.core.windows.net`

#### GitHub Actions (Azure Private Networking) Allow List

When using Azure Private Networking with GitHub-hosted Runners, allow the following IPs / domains.

**Japan Region IP Addresses (Egress)**:

| Purpose | IP Range |
|---------|----------|
| GHE.com Egress | `74.226.88.192/28` |
| GHE.com Egress | `40.81.180.112/28` |
| GHE.com Egress | `4.190.169.192/28` |

**Japan Region IP Addresses (Ingress)**:

| Purpose | IP Range |
|---------|----------|
| GHE.com Ingress | `74.226.88.240/28` |
| GHE.com Ingress | `40.81.176.224/28` |
| GHE.com Ingress | `4.190.169.240/28` |

**Actions Private Networking IP (Japan)**:

| Purpose | IP Address |
|---------|-----------|
| Actions IP | `20.63.233.164` |
| Actions IP | `172.192.153.164` |

**All Regions Common (github.com Communication Requirements)**:

| IP Range | Purpose |
|----------|---------|
| `192.30.252.0/22` | GitHub API / Web |
| `185.199.108.0/22` | GitHub Pages / CDN |
| `140.82.112.0/20` | GitHub API / Web |
| `143.55.64.0/20` | GitHub API / Web |

**Actions Runner Supported Regions (Azure Private Networking)**:

| Runner Type | Supported Regions |
|------------|-------------------|
| x64 | `japaneast`, `japanwest` |
| arm64 | `japaneast`, `japanwest` |
| GPU | `japaneast` only |

> **Reference**: [Network details for GHE.com](https://docs.github.com/enterprise-cloud@latest/admin/data-residency/network-details-for-ghecom)

## Monitoring and Observability

### Engineering Platform Monitoring

| Monitoring Item | Tool | Purpose |
|----------------|------|---------|
| GitHub Status | GitHub Status API + Logic Apps | Alerts and Slack/Teams notifications during GitHub outages |
| CI/CD Metrics | GitHub Actions API + Power BI | Visualization of build success rate, duration, queue wait time |
| AVD Sessions | Azure Monitor + AVD Insights | Active session count, latency, logon time |
| ACR Usage | Azure Monitor | Storage usage, Pull/Push count, Geo-Replication lag |
| Runner Status | Container Apps Metrics | Runner launch count, execution time, error rate |

### Security Monitoring

| Monitoring Item | Tool | Alert Condition |
|----------------|------|-----------------|
| Secret Leakage | GitHub Secret Scanning | Immediate notification on Push Protection bypass |
| Vulnerability Detection | Code Scanning + Dependabot | Immediate notification on Critical / High detection |
| ACR Image Vulnerability | Defender for Containers | Detection of images with Critical vulnerabilities |
| Suspicious Repository Access | GitHub Audit Log + Sentinel | Access from unusual hours or unusual IPs |
| Organization Setting Changes | GitHub Audit Log + Sentinel | Admin privilege operations, branch protection changes |
| Bulk Code Download | GitHub Audit Log + Sentinel | Mass git clone / download in short time |
| AVD Suspicious Logon | Entra ID Sign-in Logs + Sentinel | Impossible Travel detection |

### Developer Experience (DevEx) Metrics

| Metric | Measurement Method | Target |
|--------|-------------------|--------|
| PR Lead Time | GitHub API (PR creation → merge) | < 24 hours |
| CI Build Time | GitHub Actions (workflow execution time) | < 10 minutes |
| Deploy Frequency | GitHub Actions (production deploys/week) | 1+ per week |
| Change Failure Rate | GitHub Actions (production deploy failure rate) | < 5% |
| MTTR | GitHub Issues (failure detection → fix merge) | < 4 hours |
| Copilot Adoption Rate | GitHub Copilot Metrics API | > 80% |

> **Design Point**: DORA metrics (deploy frequency, lead time, change failure rate, MTTR) are continuously measured to quantitatively evaluate development organization performance.

## Deployment and IaC

| Item | Details |
|------|---------|
| IaC | Bicep (Azure resources) + Terraform (when multi-cloud support is needed) |
| CI/CD | GitHub Actions (Self-hosted Runner on Azure Container Apps) |
| Environment Strategy | Development → Staging → Production (GitHub Environments + approval workflows) |
| Golden Image | Azure Image Builder + Packer for automated AVD custom image builds |
| devcontainer | Standardized development environment definitions for GitHub Codespaces / VS Code Dev Containers |
| GitOps | AKS + Flux v2 for declarative deployment (for production systems) |
| Policy | Azure Policy (FISC-compliant) + GitHub Organization Rulesets (repository rules) |

## Related Resources

### GitHub Enterprise Cloud with Data Residency
- [About GitHub Enterprise Cloud with data residency](https://docs.github.com/enterprise-cloud@latest/admin/data-residency/about-github-enterprise-cloud-with-data-residency)
- [Feature overview for GHE.com](https://docs.github.com/enterprise-cloud@latest/admin/data-residency/feature-overview-for-github-enterprise-cloud-with-data-residency)
- [Network details for GHE.com](https://docs.github.com/enterprise-cloud@latest/admin/data-residency/network-details-for-ghecom)
- [GitHub Enterprise Managed Users (EMU)](https://docs.github.com/enterprise-cloud@latest/admin/identity-and-access-management/using-enterprise-managed-users-for-iam/about-enterprise-managed-users)
- [Configuring OIDC for EMU](https://docs.github.com/enterprise-cloud@latest/admin/managing-iam/configuring-authentication-for-enterprise-managed-users/configuring-oidc-for-enterprise-managed-users)
- [Configuring SAML SSO for EMU](https://docs.github.com/enterprise-cloud@latest/admin/managing-iam/configuring-authentication-for-enterprise-managed-users/configuring-saml-single-sign-on-for-enterprise-managed-users)
- [SCIM provisioning with Entra ID (OIDC)](https://learn.microsoft.com/entra/identity/saas-apps/github-enterprise-managed-user-oidc-provisioning-tutorial)

### GitHub Security & DevSecOps
- [GitHub Advanced Security Overview](https://docs.github.com/code-security/getting-started/github-security-features)
- [GitHub Copilot for Business](https://docs.github.com/copilot/overview-of-github-copilot/about-github-copilot-business)
- [Embed Zero Trust security into your developer workflow](https://learn.microsoft.com/security/zero-trust/develop/embed-zero-trust-dev-workflow)
- [GitHub Actions: OIDC with Azure](https://docs.github.com/actions/security-for-github-actions/security-hardening-your-deployments/configuring-openid-connect-in-azure)

### Azure Services
- [Azure Virtual Desktop Overview](https://learn.microsoft.com/azure/virtual-desktop/overview)
- [Windows 365 Overview](https://learn.microsoft.com/windows-365/overview)
- [Windows 365: Resilient AI-driven Cloud Productivity](https://blogs.windows.com/windowsexperience/2025/09/17/windows-365-brings-resilient-ai-driven-cloud-productivity-to-more-users/)
- [Windows 365 Link](https://www.microsoft.com/windows-365/link)
- [Windows 365 Cross-region Disaster Recovery](https://techcommunity.microsoft.com/blog/windows-itpro-blog/windows-365-cross-region-disaster-recovery-generally-available/4178771)
- [Self-hosted CI/CD runners with Azure Container Apps jobs](https://learn.microsoft.com/azure/container-apps/tutorial-ci-cd-runners-jobs)
- [Azure Container Registry: Best practices](https://learn.microsoft.com/azure/container-registry/container-registry-best-practices)
- [Azure Container Registry: Geo-replication](https://learn.microsoft.com/azure/container-registry/container-registry-geo-replication)
- [Azure Container Registry: Private Link](https://learn.microsoft.com/azure/container-registry/container-registry-private-link)
- [Entra Workload Identity Federation](https://learn.microsoft.com/entra/workload-id/workload-identity-federation)

### Supply Chain Security
- [Container Secure Supply Chain (CSSC)](https://learn.microsoft.com/azure/security/container-secure-supply-chain/articles/container-secure-supply-chain-implementation/acquire-overview)
- [Notary Project: Container image signing](https://notaryproject.dev/)
- [SBOM tool](https://github.com/microsoft/sbom-tool)
- [Ratify: Artifact verification for Kubernetes](https://ratify.dev/)
