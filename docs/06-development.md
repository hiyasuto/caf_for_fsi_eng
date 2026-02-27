# 06 — Secure Development

> FISC Practical Standards (P-75 to P-101) → Azure DevOps / GitHub / Security in Development

## Overview

This section addresses the development, testing, and quality management requirements in the FISC Practical Standards by leveraging DevSecOps pipelines with Azure DevOps/GitHub and Azure's developer security features.

## 1. Development Process (P-75 to P-76)

### Practical Standard 75 (実75): System Development and Change Procedures

**FISC Requirement**: Clearly define procedures for system development and changes.

| Measure | Azure Service | Description |
|---------|---------------|-------------|
| Source Control | GitHub / Azure Repos | Git-based version control |
| CI/CD | GitHub Actions / Azure Pipelines | Automated build, test, and deployment |
| Change Management | Azure DevOps Boards | Management, tracking, and approval of change requests |
| Environment Separation | Azure Subscriptions / Resource Groups | Separation of development, test, staging, and production environments |
| IaC | Bicep / Terraform | Declarative definition and change management of infrastructure |
| Approval Gates | Azure Pipelines Approvals | Approval process before production deployment |

### P-76: Test Environment Preparation

**FISC Requirement**: Prepare test environments.

| Measure | Azure Service | Description |
|---------|---------------|-------------|
| Test Environment | Azure Dev/Test Subscription | Test environment provisioning at discounted rates |
| Test Data | Azure SQL Data Masking | Test data generation by masking production data |
| Load Testing | Azure Load Testing | JMeter-based load testing |
| Staging | Azure App Service Slots | Staging environments via deployment slots |

## 2. Software Quality Management (P-77 to P-88)

### P-77: Test Plan Development
**FISC Requirement**: Develop test plans.
| Measure | Azure Service | Description |
|---------|---------------|-------------|
| Test Plan Management | Azure DevOps Test Plans | Management of test cases and test suites |
| Automated Testing | GitHub Actions | Automated test execution in CI pipelines |
| Test Coverage | SonarQube / Codecov | Code coverage measurement and visualization |

### P-78: Unit Testing and Integration Testing
**FISC Requirement**: Conduct unit testing and integration testing appropriately.
| Measure | Azure Service | Description |
|---------|---------------|-------------|
| Unit Testing | GitHub Actions (CI) | Automated unit test execution on pull requests |
| Integration Testing | Azure Dev/Test Environment | Integration testing in dedicated test environments |
| Test Result Management | Azure DevOps Test Plans | Recording, tracking, and reporting of test results |

### P-79: System Testing
**FISC Requirement**: Conduct system testing appropriately.
| Measure | Azure Service | Description |
|---------|---------------|-------------|
| E2E Testing | Azure Dev/Test Environment | Production-equivalent system test environment |
| Performance Testing | Azure Load Testing | JMeter-based performance and load testing |
| Security Testing | Microsoft Defender for Cloud | Vulnerability scanning and security assessment |

### P-80: Acceptance Testing
**FISC Requirement**: Conduct acceptance testing appropriately.
**Azure Approach**:
- **Azure App Service Slots** — User acceptance testing in staging environments
- **Azure DevOps Test Plans** — Management, execution, and result recording of acceptance test cases
- **Azure Monitor / Application Insights** — Performance and error monitoring during testing

### P-81: Regression Testing
**FISC Requirement**: Conduct regression testing when changes are made.
**Azure Approach**:
- **GitHub Actions** — Automated regression test execution on changes (CI/CD pipeline)
- **Azure DevOps Test Plans** — Management of regression test suites
- **Azure Load Testing** — Automated performance regression testing

### P-82 to P-88: Test Result Verification and Production Migration Management
| FISC Standard | Requirement | Azure Approach |
|---------------|-------------|----------------|
| P-82 | Test result verification | Azure DevOps Test Plans (test result review and approval workflow) |
| P-83 | Separation of test and production environments | Azure subscription separation + Azure Policy guardrails for environments |
| P-84 | Test data management | Azure SQL Dynamic Data Masking (masking of production data) |
| P-85 | Production migration procedure development | GitHub Actions / Azure Pipelines (Blue-Green / Canary deployment) |
| P-86 | Post-production migration verification | Azure Monitor / Application Insights (health checks after migration) |
| P-87 | Rollback procedure development | Azure App Service slot swap / AKS rollback |
| P-88 | Emergency change management | Microsoft Entra PIM (privileged access during emergencies) + Azure DevOps emergency change workflow |

## 3. Security Feature Implementation (P-89 to P-90)

### P-89: Incorporation of Security Features

**FISC Requirement**: Incorporate necessary security features.

**Azure Approach (DevSecOps)**:

```
Code        → Build    → Test     → Deploy       → Operations
  │            │          │          │               │
  ▼            ▼          ▼          ▼               ▼
GitHub       SAST       DAST     Approval Gate    Defender
Advanced    (CodeQL)   (OWASP)  (PIM)            for Cloud
Security                                        (Continuous
                                                 Monitoring)
```

| Phase | Tool | Description |
|-------|------|-------------|
| Coding | GitHub Advanced Security | Secret scanning and dependency review |
| Static Analysis | CodeQL / Microsoft Security DevOps | SAST (Static Application Security Testing) |
| Dependencies | Dependabot / GitHub Advisory Database | Vulnerability detection in third-party libraries |
| Containers | Microsoft Defender for Containers | Container image vulnerability scanning |
| IaC | Checkov / Microsoft Defender for DevOps | Security validation of IaC templates |
| Dynamic Analysis | Microsoft Defender for App Service | DAST (Dynamic Application Security Testing) |

### P-90: Software Quality Assurance at Design Stage

**FISC Requirement**: Ensure software quality at the design stage.

**Azure Approach**:
- **Azure DevOps Boards** — Requirements definition and design review management
- **Azure DevOps Wiki** — Design document management
- **Pull Request Reviews** — Mandatory code reviews (branch policies)
- **Quality Gates** — Quality metrics management through integration with SonarQube, etc.

### P-91 to P-93: Design and Development Document Management
| FISC Standard | Requirement | Azure Approach |
|---------------|-------------|----------------|
| P-91 | Design document management | Azure DevOps Wiki / SharePoint (version control and access control for design documents) |
| P-92 | Development standards formulation | GitHub repository templates + CODEOWNERS (enforcement of development standards) |
| P-93 | Source code management | GitHub (signed commits + branch protection + CODEOWNERS) |

## 4. Package and OSS Management (P-94)

### P-94: Quality Assurance for Package Adoption

**FISC Requirement**: Ensure software quality when adopting packages.

| Measure | Azure Service | Description |
|---------|---------------|-------------|
| OSS Vulnerability Management | Dependabot / GitHub Advisory | Automatic vulnerability detection and PR creation for OSS dependencies |
| License Management | GitHub Advanced Security | Automatic detection of OSS licenses |
| Package Management | Azure Artifacts / GitHub Packages | Private package registry |
| SBOM | GitHub SBOM Generation | Automated Software Bill of Materials generation |

## 5. Operational Testing and Quality Assurance (P-95 to P-100)

### P-95 to P-100: Operational Testing and Quality Assurance
| FISC Standard | Requirement | Azure Approach |
|---------------|-------------|----------------|
| P-95 | Operational testing | Azure Chaos Studio (fault injection testing in production environments) |
| P-96 | Performance criteria definition | Azure Monitor (SLI/SLO definition and monitoring), Application Insights |
| P-97 | Quality metrics management | SonarQube / Azure DevOps (quality gates + code coverage) |
| P-98 | Defect management | GitHub Issues / Azure DevOps Boards (bug tracking and priority management) |
| P-99 | Release management | GitHub Releases / Azure Pipelines (automated release note generation) |
| P-100 | Change impact analysis | Azure Monitor Change Analysis (impact analysis of configuration changes) |

## 6. Performance Management (P-101)

### P-101: Load Monitoring and Control

**FISC Requirement**: Enhance load monitoring and control capabilities.

| Measure | Azure Service | Description |
|---------|---------------|-------------|
| Performance Monitoring | Azure Monitor / Application Insights | Application performance monitoring |
| Auto Scaling | Azure Autoscale / VMSS | Automatic scale-out/in based on load |
| Load Testing | Azure Load Testing | Production-equivalent load testing |
| CDN | Azure Front Door / Azure CDN | Content delivery optimization |
| Cache | Azure Cache for Redis | Reduction of database load |

## Reference Links

- [Azure DevOps](https://learn.microsoft.com/azure/devops/)
- [GitHub Advanced Security](https://docs.github.com/code-security)
- [Microsoft Security DevOps](https://learn.microsoft.com/azure/defender-for-cloud/azure-devops-extension)
- [Azure Load Testing](https://learn.microsoft.com/azure/load-testing/)


---

## Next Steps

| # | Next Document | Overview |
|---|---------------|----------|
| → | [07. Cloud Governance](07-cloud-governance.md) | Cloud-specific risks, shared responsibility, outsourcing management |
| → | [Engineering Platform Landing Zone](../landing-zone/engineering-platform.md) | Detailed design of development platform leveraging GitHub / GitHub Copilot / AVD |
| → | [FISC Practical Standards Mapping by Workload](../mapping/fisc-workload-mapping.md) | FISC standards application requirements for each Landing Zone |
