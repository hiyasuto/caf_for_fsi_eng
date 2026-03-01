# Azure Policy × FISC Security Standards Mapping

## Introduction

This document maps Azure Built-in Policies, Microsoft Cloud Security Benchmark (MCSB), and custom policies to the FISC Security Standards (13th Edition).

Azure Policy provides automated guardrails for Azure environments, supporting continuous compliance with the control and practical standards required for FISC compliance. By leveraging Azure Policy, financial institutions can automatically apply security controls aligned with FISC requirements from the point of resource deployment and visualize compliance status in real time.

> **Reference**: MCSB (formerly Azure Security Benchmark) is provided as the default policy initiative in Microsoft Defender for Cloud and includes over 420 Azure Policy definitions. As a foundation for FISC compliance, it is recommended to assign the MCSB initiative to all subscriptions first.

---

## 1. Microsoft Cloud Security Benchmark (MCSB) and FISC Alignment

MCSB is a cloud security best practices framework based on international standards such as CIS Controls, NIST SP 800-53, and PCI-DSS. By mapping each MCSB control domain to the FISC Security Standards, efficient FISC compliance can be achieved by leveraging existing Azure Policy initiatives.

| MCSB Control | Control Name | FISC Aligned Standards | Overview |
|---|---|---|---|
| NS | Network Security | Practical 7–Practical 12 | Network perimeter defense, communication control, unauthorized access prevention |
| IM | Identity Management | Practical 1–Practical 6 | User authentication, access control, identity management |
| PA | Privileged Access | Practical 1, Practical 3, Practical 4 | Privileged access management, principle of least privilege |
| DP | Data Protection | Practical 13–Practical 19 | Data encryption, key management, data leakage prevention |
| AM | Asset Management | Control 10, Control 11 | IT asset management, configuration management |
| LT | Logging and Threat Detection | Practical 25–Practical 30 | Log management, fraud detection, security monitoring |
| IR | Incident Response | Practical 31–Practical 33 | Incident response, reporting, recovery |
| PV | Posture and Vulnerability Management | Practical 75, Practical 76 | Vulnerability management, security posture management |
| ES | Endpoint Security | Practical 7, Practical 8 | Endpoint protection, anti-malware |
| BR | Backup and Recovery | Practical 39–Practical 45 | Backup, disaster recovery, business continuity |
| DS | DevOps Security | Practical 75–Practical 101 | Development security, code management |
| GS | Governance and Strategy | Control 1–Control 28 | Governance strategy, organizational structure, policy formulation |

> **MCSB v2 Initiative ID**: `/providers/Microsoft.Authorization/policySetDefinitions/1f3afdf9-d0c9-4c3d-847f-89da613e70a8` ([Preview] Microsoft cloud security benchmark v2)

---

## 2. FISC Control Standards × Azure Policy Mapping

The Control Standards are upper-level standards that define the governance structure and management policies for information systems in financial institutions. The following shows the alignment with Azure Policy and governance services.

| FISC Standard | Standard Overview | Azure Policy / Measure | Policy Definition ID / Resource |
|---|---|---|---|
| Control 1 | Information security policy formulation | MCSB initiative assignment, Defender for Cloud regulatory compliance dashboard | `1f3afdf9-d0c9-4c3d-847f-89da613e70a8` |
| Control 2 | Information security management structure | Azure Management Group hierarchy, separation of duties via RBAC | Management Groups + RBAC |
| Control 3 | Information security risk management | Defender for Cloud secure score, continuous monitoring of recommendations | Microsoft Defender for Cloud |
| Control 5 | Information security education and training | Azure AD Identity Protection risk reports | Entra ID + Training management |
| Control 10 | Information asset management | Required resource tags, allowed resource types | `871b6d14-10aa-478d-b590-94f262ecfa99` (required tags), `a08ec900-254a-4555-9bf5-e42af04b5c5c` (allowed resource types) |
| Control 11 | Configuration management | Azure Resource Graph, Change Analysis | Resource Graph + Change Tracking |
| Control 15 | Contingency plan | Azure Site Recovery policies, Backup policies | `013e242c-8828-4970-87b3-ab247555486d` (VM backup) |
| Control 20 | Outsourcing management | Allowed locations (Japan regions only), CMK requirements | `e56962a6-4747-49cd-b67b-bf8b01975c4c` (allowed locations) |
| Control 24 | Cloud service usage policy | Allowed services, resource provider restrictions | `a08ec900-254a-4555-9bf5-e42af04b5c5c` (allowed resource types) |
| Control 25 | Outsource supervision | Multi-tenant management via Azure Lighthouse, activity log auditing | Activity Log + Lighthouse |
| Control 28 | Supply chain security | Defender for DevOps, dependency scanning, SBOM management | Defender for DevOps |

---

## 3. FISC Practical Standards × Azure Policy Mapping (Detailed)

The Practical Standards define specific technical and operational security measures. The following shows detailed mappings by category.

### 3.1 Access Management (Practical 1–Practical 6)

| FISC Standard | Standard Overview | Azure Policy (Built-in) | Policy Definition ID | Scope | Effect |
|---|---|---|---|---|---|
| Practical 1 | Access control | Accounts with owner permissions on Azure resources should be MFA enabled | `e3e008c3-56b9-4133-8fd7-d3347377402a` | Subscription | AuditIfNotExists |
| Practical 1 | Access control | Azure RBAC should be used for Kubernetes authorization | `b2093030-a8b5-4b62-8559-3e3e0e5a0702` | Resource Group | Audit |
| Practical 1 | Access control | Management ports should be closed on your virtual machines | `22730e10-96f6-4aac-ad84-9383d35b5917` | Subscription | AuditIfNotExists |
| Practical 2 | User authentication | MFA should be enabled on accounts with write permissions | `9297c21d-2ed6-4474-b48f-163f75654ce3` | Subscription | AuditIfNotExists |
| Practical 2 | User authentication | Service Fabric clusters should only use Azure Active Directory for client authentication | `b54ed75b-3e1a-44ac-a333-05ba39b99ff0` | Resource Group | Audit |
| Practical 3 | Privileged access management | There should be more than one owner assigned to your subscription | `09024ccc-0c5f-474e-9509-f1ccfbe64c3c` | Subscription | AuditIfNotExists |
| Practical 3 | Privileged access management | A maximum of 3 owners should be designated for your subscription | `4f11b553-d42e-4e3a-89be-32ca364cad4c` | Subscription | AuditIfNotExists |
| Practical 3 | Privileged access management | Blocked accounts with owner permissions on Azure resources should be removed | `0cfea604-3201-4e14-88fc-fae4c427a6c5` | Subscription | AuditIfNotExists |
| Practical 4 | Access rights management | Role-Based Access Control (RBAC) should be used on Kubernetes Services | `ac4a19c2-fa67-49b4-8ae5-0b2e78c49457` | Resource Group | Audit |
| Practical 4 | Access rights management | Azure Key Vault should use RBAC permission model | `12d4fa5e-1f9f-4c21-97a9-b99b3c6611b5` | Resource Group | Audit |
| Practical 5 | User ID management | Guest accounts with owner permissions on Azure resources should be removed | `339353f6-2387-4a45-abe4-7f529d121046` | Subscription | AuditIfNotExists |
| Practical 5 | User ID management | External accounts with write permissions should be removed from your subscription | `5c607a2e-c700-4744-8254-d77e7c9eb5e4` | Subscription | AuditIfNotExists |
| Practical 6 | Authentication credential management | Key Vault secrets should have an expiration date | `98728c90-32c7-4049-8429-847dc0f4fe37` | Resource Group | Audit |
| Practical 6 | Authentication credential management | Key Vault keys should have an expiration date | `152b15f7-8e1f-4c1f-ab71-8c010ba5dbc0` | Resource Group | Audit |
| Practical 6 | Authentication credential management | Key vaults should have soft delete enabled | `1e66c121-a66a-4b1f-9b83-0fd99bf0fc2d` | Resource Group | Audit |
| Practical 6 | Authentication credential management | Key vaults should have deletion protection enabled | `0b60c0b2-2dc2-4e1c-b5c9-abbed971de53` | Resource Group | Audit |

### 3.2 Network Security (Practical 7–Practical 12)

| FISC Standard | Standard Overview | Azure Policy (Built-in) | Policy Definition ID | Scope | Effect |
|---|---|---|---|---|---|
| Practical 7 | Communication control | Subnets should be associated with a Network Security Group | `e71308d3-144b-4262-b144-efdc3cc90517` | Resource Group | AuditIfNotExists |
| Practical 7 | Communication control | Storage accounts should restrict network access | `34c877ad-507e-4c82-993e-3452a6e0ad3c` | Resource Group | Audit |
| Practical 7 | Communication control | Azure Key Vaults should use private link | `a6abeaec-4d90-4a02-805f-6b26c4d3fbe9` | Resource Group | Audit |
| Practical 7 | Communication control | Storage accounts should use private link | `6edd7eda-6dd8-40f7-810d-67160c639cd9` | Resource Group | AuditIfNotExists |
| Practical 8 | Unauthorized access prevention | Web Application Firewall (WAF) should be enabled for Application Gateway | `564feb30-bf6a-4854-b4bb-0d2d2d1e6c66` | Resource Group | Audit |
| Practical 8 | Unauthorized access prevention | Azure DDoS Protection should be enabled | `a7aca53f-2ed4-4466-a25e-0b45ade68efd` | Subscription | AuditIfNotExists |
| Practical 8 | Unauthorized access prevention | Network Watcher flow logs should have traffic analytics enabled | `2f080164-9f4d-497e-9db6-416dc9f7b48a` | Resource Group | Audit |
| Practical 9 | Perimeter defense | All Internet traffic should be routed via your deployed Azure Firewall | `fc5e4038-4584-4632-8c85-c0448d374b2c` | Resource Group | AuditIfNotExists |
| Practical 9 | Perimeter defense | Virtual machines should not have public IPs directly attached | Custom policy recommended | Resource Group | Deny |
| Practical 10 | Wireless LAN management | Not directly applicable in cloud environments (address separately for office networks) | — | — | — |
| Practical 11 | Remote access management | Management ports of virtual machines should be protected with just-in-time network access control | `b0f33259-77d7-4c9e-aac6-3aabcfae693c` | Subscription | AuditIfNotExists |
| Practical 11 | Remote access management | RDP access from the Internet should be blocked | `e372f825-a257-4fb8-9175-797a8a8627d6` | Resource Group | Audit |
| Practical 11 | Remote access management | SSH access from the Internet should be blocked | `2c89a2e5-7285-40fe-afe0-ae8654b92fab` | Resource Group | Audit |
| Practical 12 | Internet connection management | Network interfaces should not have public IPs | `83a86a26-fd1f-447c-b59d-e51f44264114` | Resource Group | Deny |
| Practical 12 | Internet connection management | Public network access should be disabled for PaaS services | Per-service policies (described below) | Resource Group | Audit/Deny |

### 3.3 Encryption (Practical 13–Practical 19)

| FISC Standard | Standard Overview | Azure Policy (Built-in) | Policy Definition ID | Scope | Effect |
|---|---|---|---|---|---|
| Practical 13 | Data encryption | Storage accounts should use customer-managed key for encryption | `6fac406b-40ca-413b-bf8e-0bf964659c25` | Resource Group | Audit |
| Practical 13 | Data encryption | Transparent Data Encryption on SQL databases should be enabled | `17k78e20-9358-41c9-923c-fb736d382a4d` | Resource Group | AuditIfNotExists |
| Practical 13 | Data encryption | Azure Cosmos DB accounts should use customer-managed keys to encrypt data at rest | `1f905d99-2ab7-462c-a6b0-f709acca6c8f` | Resource Group | Audit |
| Practical 13 | Data encryption | Managed disks should use a specific set of disk encryption sets | `d461a302-a187-421a-89ac-84acdb4edc04` | Resource Group | Audit |
| Practical 14 | Encryption key management | Key Vault keys should have an expiration date | `152b15f7-8e1f-4c1f-ab71-8c010ba5dbc0` | Resource Group | Audit |
| Practical 14 | Encryption key management | Azure Key Vault Managed HSM should have purge protection enabled | `c39ba22d-4428-4149-b981-70acb31fc383` | Resource Group | Audit |
| Practical 14 | Encryption key management | Keys should be backed by a hardware security module (HSM) | `587c79fe-dd04-4a5e-9d0b-f89598c7261b` | Resource Group | Audit |
| Practical 15 | Digital signatures | Certificates should use allowed key types | `1151cede-290b-4ba0-8b38-0ad145ac888f` | Resource Group | Audit |
| Practical 15 | Digital signatures | Certificates should have the specified maximum validity period | `0a075868-4c26-42ef-914c-5bc007359560` | Resource Group | Audit |
| Practical 16 | Encrypted communications | Latest TLS version should be used in your API App | `8cb6aa8b-9e41-4f4e-aa25-089a7ac2581e` | Resource Group | AuditIfNotExists |
| Practical 16 | Encrypted communications | Secure transfer to storage accounts should be enabled | `404c3081-a854-4457-ae30-26a93ef643f9` | Resource Group | Audit |
| Practical 17 | Encryption scope | Storage account encryption scopes should use CMK | `b5ec538c-daa0-4006-8596-35468b9148e8` | Resource Group | Audit |
| Practical 18 | Encryption policy management | SQL servers should use customer-managed keys to encrypt data at rest | `0a370ff3-6cab-4e85-8995-295fd854c5b8` | Resource Group | Audit |
| Practical 19 | Encryption algorithms | Keys using RSA cryptography should have a specified minimum key size | `82067dbb-e53b-4e06-b631-546d197452d9` | Resource Group | Audit |
| Practical 19 | Encryption algorithms | Keys using elliptic curve cryptography should have the specified curve names | `ff25f3c8-b739-4538-9d07-3d6d25cfb255` | Resource Group | Audit |

### 3.4 Monitoring and Log Management (Practical 25–Practical 30)

| FISC Standard | Standard Overview | Azure Policy (Built-in) | Policy Definition ID | Scope | Effect |
|---|---|---|---|---|---|
| Practical 25 | Log collection | Resource logs in Azure Key Vault Managed HSM should be enabled | `a2a5b911-5617-447e-a49e-59dbe0e0571b` | Resource Group | AuditIfNotExists |
| Practical 25 | Log collection | Resource logs in Search services should be enabled | `b4330a05-a843-4bc8-bf4a-cedc1a3f2caa` | Resource Group | AuditIfNotExists |
| Practical 25 | Log collection | Auditing on SQL server should be enabled | `a6fb4358-5bf4-4ad7-ba82-2cd2f41ce5e9` | Resource Group | AuditIfNotExists |
| Practical 25 | Log collection | Activity log should be retained for at least one year | `b02aacc0-b073-424e-8298-42b22829ee0a` | Subscription | AuditIfNotExists |
| Practical 26 | Log integrity | Storage accounts should have infrastructure encryption | `4733ea7b-a883-42fe-8cac-97e672e8ce77` | Resource Group | Audit |
| Practical 26 | Log integrity | Application of immutable storage (WORM policy) | Custom policy recommended | Resource Group | Audit |
| Practical 27 | Fraud detection | Microsoft Defender for Cloud should be enabled | Per-service (described below) | Subscription | AuditIfNotExists |
| Practical 27 | Fraud detection | Azure Defender for SQL servers on machines should be enabled | `6581d072-105e-4418-827f-bd446d56421b` | Subscription | AuditIfNotExists |
| Practical 27 | Fraud detection | Microsoft Defender for Storage should be enabled | `640d2586-54d2-465f-877f-9ffc1d2109f4` | Subscription | AuditIfNotExists |
| Practical 28 | Monitoring | Azure Monitor log profile should collect logs for categories 'write,' 'delete,' and 'action' | `1a4e592a-6a6e-44a5-9814-e36264ca96e7` | Subscription | AuditIfNotExists |
| Practical 28 | Monitoring | Azure Monitor should collect activity logs from all regions | `41388f1c-2db0-4c25-95b2-35d7f5ccbfa9` | Subscription | AuditIfNotExists |
| Practical 29 | Alert management | An activity log alert should exist for specific Security operations | `3b980d31-7904-4bb7-8575-5665739a8052` | Subscription | AuditIfNotExists |
| Practical 29 | Alert management | An activity log alert should exist for specific Administrative operations | `b954148f-4c11-4c38-8221-be76711e194a` | Subscription | AuditIfNotExists |
| Practical 30 | Security monitoring | Enable Microsoft Defender for Cloud (all plans) | Defender for Cloud plans | Subscription | AuditIfNotExists |
| Practical 30 | Security monitoring | Microsoft Sentinel configuration and log integration | Sentinel workspace | Subscription | — |

### 3.5 Backup and DR (Practical 39–Practical 45)

| FISC Standard | Standard Overview | Azure Policy (Built-in) | Policy Definition ID | Scope | Effect |
|---|---|---|---|---|---|
| Practical 39 | Backup execution | Azure Backup should be enabled for Virtual Machines | `013e242c-8828-4970-87b3-ab247555486d` | Resource Group | AuditIfNotExists |
| Practical 39 | Backup execution | Geo-redundant backup should be enabled for Azure Database for MySQL | `82339799-d096-41ae-8538-b108eb31ad36` | Resource Group | Audit |
| Practical 39 | Backup execution | Geo-redundant backup should be enabled for Azure Database for PostgreSQL | `48af4db5-9b8b-401a-882f-b385c5c876e8` | Resource Group | Audit |
| Practical 40 | Backup management | Azure Recovery Services vaults should use private link | `11e3da8c-1d68-4392-badd-0ff3c43ab5b0` | Resource Group | Audit |
| Practical 40 | Backup management | Enable immutable vault (Recovery Services) | Custom policy recommended | Resource Group | Audit |
| Practical 41 | Restore | Establish restore test procedures (implemented as operational measures) | Operational procedures | — | — |
| Practical 42 | Backup media management | Long-term geo-redundant backup should be enabled for Azure SQL Databases | `d38fc420-0735-4ef3-ac11-c806f651a570` | Resource Group | AuditIfNotExists |
| Practical 43 | Data integrity | Soft delete should be enabled for Backup Vaults | `9798d31d-6028-4dee-8643-46102185c3e3` | Resource Group | Audit |
| Practical 44 | DR planning | Azure Site Recovery configuration, RTO/RPO requirements definition | Azure Site Recovery | — | — |
| Practical 45 | Business continuity management | Multi-region redundancy configuration audit | Custom policy recommended | Subscription | Audit |

### 3.6 Vulnerability Management and Development Security (Practical 75–Practical 101)

| FISC Standard | Standard Overview | Azure Policy (Built-in) | Policy Definition ID | Scope | Effect |
|---|---|---|---|---|---|
| Practical 75 | Vulnerability management | Vulnerability assessment should be enabled on SQL Managed Instance | `1b7aa243-30e4-4c9e-bca8-d0d3022b634a` | Resource Group | AuditIfNotExists |
| Practical 75 | Vulnerability management | A vulnerability assessment solution should be enabled on your virtual machines | `501541f7-f7e7-4cd6-868c-4190fdad3ac9` | Subscription | AuditIfNotExists |
| Practical 76 | Patch management | System updates should be installed on your machines | `86b3d65f-7626-441e-b690-81a8b71cff60` | Subscription | AuditIfNotExists |
| Practical 76 | Patch management | Machines should be configured to periodically check for missing system updates | `bd876905-5b84-4f73-ab2d-2e7a7c4568d9` | Subscription | AuditIfNotExists |
| Practical 80 | Secure development | Container images should be deployed from trusted registries only | Custom policy recommended | Resource Group | Deny |
| Practical 85 | Test environment management | Separation of test and production environments (Management Group structure) | Management Group | — | — |
| Practical 90 | Change management | Azure DevOps branch policies, approval workflows | Azure DevOps | — | — |

### 3.7 AI Security Measures (Practical 150–Practical 153)

| FISC Standard | Standard Overview | Azure Policy (Built-in) | Policy Definition ID | Scope | Effect |
|---|---|---|---|---|---|
| Practical 150 | AI governance | Azure AI Services resources should restrict network access | `037eea7a-7571-4b54-ab1d-cedc7436f47e` | Resource Group | Audit |
| Practical 150 | AI governance | Azure AI services should have key access disabled | `71ef260a-8f18-47b7-abcb-62d0673d94dc` | Resource Group | Audit |
| Practical 150 | AI governance | Cognitive Services accounts should disable public network access | `0725b4dd-7e76-479c-a735-68e7ee23d5ca` | Resource Group | Audit |
| Practical 151 | AI usage policy | Enable Azure AI Content Safety | Azure AI Content Safety | Resource Group | — |
| Practical 151 | AI usage policy | Cognitive Services accounts should use private link | `cddd188c-4b82-4c48-a19d-ddf74ee66a01` | Resource Group | Audit |
| Practical 152 | AI risk management | Enable Defender for AI (AI-SPM) | Microsoft Defender for Cloud | Subscription | — |
| Practical 152 | AI risk management | Prompt injection countermeasures (Azure AI Content Safety Prompt Shields) | Azure AI Content Safety | — | — |
| Practical 153 | AI audit | Enable diagnostic logs for Azure AI services | Custom policy recommended | Resource Group | AuditIfNotExists |
| Practical 153 | AI audit | Azure Machine Learning workspace model registry management | `e413671e-09f5-4779-baf7-051e5914b0d5` | Resource Group | Audit |

---

## 4. Recommended Custom Policies

For requirements necessary for FISC compliance that are not provided as Azure built-in policies, creating custom policies is recommended.

### 4.1 Recommended Custom Policy List

| Custom Policy Name | Corresponding FISC Standard | Effect | Overview |
|---|---|---|---|
| Japan region-only deployment | Control 20 | Deny | Deny deployments to regions other than japaneast / japanwest |
| Require Private Endpoint for PaaS services | Practical 7, Practical 9 | Deny | Require Private Endpoint for Storage / SQL / Cosmos DB / Key Vault, etc. |
| Enforce TLS 1.2 minimum version | Practical 16 | Deny | Deny communications below TLS 1.2 |
| Require diagnostic settings for all resources | Practical 25 | DeployIfNotExists | Automatically apply diagnostic settings to target resources |
| Deny public access for PaaS services | Practical 9, Practical 12 | Deny | Deny public network access for Storage / SQL / Cosmos DB |
| Require resource tags (classification/owner) | Control 10 | Deny | Deny resource creation without classification and owner tags |
| Require managed disk encryption | Practical 13 | Deny | Deny creation of unencrypted managed disks |

### 4.2 Custom Policy Definition Examples

#### Example 1: Japan Region-Only Deployment

```json
{
  "properties": {
    "displayName": "FISC: Allow Japan regions only",
    "description": "FISC Control 20 compliance - Deny resource deployments to regions other than japaneast and japanwest.",
    "mode": "Indexed",
    "metadata": {
      "category": "FISC Compliance",
      "version": "1.0.0"
    },
    "parameters": {
      "effect": {
        "type": "String",
        "defaultValue": "Deny",
        "allowedValues": ["Audit", "Deny", "Disabled"],
        "metadata": {
          "displayName": "Effect",
          "description": "Specify the effect of the policy"
        }
      }
    },
    "policyRule": {
      "if": {
        "allOf": [
          {
            "field": "location",
            "notIn": ["japaneast", "japanwest", "global"]
          },
          {
            "field": "location",
            "notEquals": ""
          }
        ]
      },
      "then": {
        "effect": "[parameters('effect')]"
      }
    }
  }
}
```

#### Example 2: Deny Public Network Access for Storage Account

```json
{
  "properties": {
    "displayName": "FISC: Deny public network access for Storage Account",
    "description": "FISC Practical 9/Practical 12 compliance - Disable public network access for Storage Accounts.",
    "mode": "Indexed",
    "metadata": {
      "category": "FISC Compliance",
      "version": "1.0.0"
    },
    "parameters": {
      "effect": {
        "type": "String",
        "defaultValue": "Deny",
        "allowedValues": ["Audit", "Deny", "Disabled"],
        "metadata": {
          "displayName": "Effect",
          "description": "Specify the effect of the policy"
        }
      }
    },
    "policyRule": {
      "if": {
        "allOf": [
          {
            "field": "type",
            "equals": "Microsoft.Storage/storageAccounts"
          },
          {
            "anyOf": [
              {
                "field": "Microsoft.Storage/storageAccounts/publicNetworkAccess",
                "notEquals": "Disabled"
              },
              {
                "field": "Microsoft.Storage/storageAccounts/networkAcls.defaultAction",
                "notEquals": "Deny"
              }
            ]
          }
        ]
      },
      "then": {
        "effect": "[parameters('effect')]"
      }
    }
  }
}
```

#### Example 3: Enforce TLS 1.2 Minimum Version (Storage Account)

```json
{
  "properties": {
    "displayName": "FISC: Enforce minimum TLS version 1.2 for Storage Account",
    "description": "FISC Practical 16 compliance - Deny deployment if the Storage Account minimum TLS version is below 1.2.",
    "mode": "Indexed",
    "metadata": {
      "category": "FISC Compliance",
      "version": "1.0.0"
    },
    "parameters": {
      "effect": {
        "type": "String",
        "defaultValue": "Deny",
        "allowedValues": ["Audit", "Deny", "Disabled"],
        "metadata": {
          "displayName": "Effect",
          "description": "Specify the effect of the policy"
        }
      }
    },
    "policyRule": {
      "if": {
        "allOf": [
          {
            "field": "type",
            "equals": "Microsoft.Storage/storageAccounts"
          },
          {
            "field": "Microsoft.Storage/storageAccounts/minimumTlsVersion",
            "notEquals": "TLS1_2"
          }
        ]
      },
      "then": {
        "effect": "[parameters('effect')]"
      }
    }
  }
}
```

---

## 5. Policy Application Architecture

### 5.1 Management Group Hierarchy and Policy Assignment

Azure Policy is inherited along the Management Group hierarchy. The following hierarchical structure for policy application is recommended for financial institutions.

```
Tenant Root Group
└── fsi-root (MCSB initiative + FISC common policies)
    │   ├── Japan region-only (Deny)
    │   ├── TLS 1.2 required (Deny)
    │   └── Resource tags required (Deny)
    │
    ├── fsi-platform (Platform management policies)
    │   ├── Hub network NSG required
    │   ├── Azure Firewall required
    │   └── Log Analytics workspace required
    │
    ├── fsi-workloads (Workload policies)
    │   ├── fsi-tier1 (Strictest: Core banking and payment systems)
    │   │   ├── Deny all public access (Deny)
    │   │   ├── CMK encryption required (Deny)
    │   │   ├── Private Endpoint required (Deny)
    │   │   └── All Defender for Cloud plans enabled (DeployIfNotExists)
    │   │
    │   ├── fsi-tier2 (Standard: Information and channel systems)
    │   │   ├── Private Endpoint required (Deny)
    │   │   ├── Public access restrictions (Audit)
    │   │   └── Diagnostic settings required (DeployIfNotExists)
    │   │
    │   └── fsi-tier3 (Relaxed: Internal tools, non-customer data)
    │       ├── Public access restrictions (Audit)
    │       └── Diagnostic settings recommended (Audit)
    │
    └── fsi-sandbox (Audit only: Development and testing environments)
        └── All policies in Audit mode
```

### 5.2 Policy Application Priority

1. **Deny policies**: Place the most restrictive policies at the upper Management Group level, making them non-relaxable at lower levels
2. **DeployIfNotExists policies**: Policies requiring automatic remediation (diagnostic settings, Defender enablement, etc.)
3. **Audit policies**: Compliance status visibility only (used during phased rollout)
4. **Append policies**: Automatic addition of resource properties (tag inheritance, etc.)

### 5.3 Initiative Configuration

The following configuration is recommended as custom initiatives specialized for FISC compliance.

| Initiative Name | Number of Policies Included | Target Standards |
|---|---|---|
| FISC-Access-Control | 16 | Practical 1–Practical 6 |
| FISC-Network-Security | 12 | Practical 7–Practical 12 |
| FISC-Data-Protection | 14 | Practical 13–Practical 19 |
| FISC-Monitoring | 10 | Practical 25–Practical 30 |
| FISC-Backup-DR | 8 | Practical 39–Practical 45 |
| FISC-AI-Security | 6 | Practical 150–Practical 153 |
| FISC-Governance | 10 | Control 1–Control 28 |

---

## 6. Integration with Defender for Cloud

### 6.1 Regulatory Compliance Dashboard

You can monitor FISC compliance status in real time using the Microsoft Defender for Cloud regulatory compliance dashboard. By adding custom initiatives on top of the MCSB initiative as a foundation, a comprehensive compliance view that includes FISC-specific requirements can be achieved.

### 6.2 FISC Alignment by Defender Plan

| Defender Plan | FISC Aligned Standards | Policy Definition ID |
|---|---|---|
| Defender for Servers | Practical 75, Practical 76, Practical 8 | `8e7da0a5-0a0e-4bbc-bfc0-7773c018b616` |
| Defender for SQL | Practical 25, Practical 27, Practical 75 | `6581d072-105e-4418-827f-bd446d56421b` |
| Defender for Storage | Practical 27, Practical 13 | `640d2586-54d2-465f-877f-9ffc1d2109f4` |
| Defender for Key Vault | Practical 6, Practical 14, Practical 27 | `1f725891-01c0-420a-9059-4fa46cb770b7` |
| Defender for Containers | Practical 80, Practical 75 | `c9ddb292-b203-4738-aead-18e2716e858f` |
| Defender for AI | Practical 150, Practical 152 | Defender for Cloud settings |

---

## 7. Next Steps

### 7.1 Related Documents

Please refer to the following related materials in conjunction with this mapping document.

| Document | Path | Overview |
|---|---|---|
| Azure Services × FISC Mapping | `mapping/fisc-to-azure-services.md` | FISC compliance list by Azure service |
| Security Architecture | `docs/03-security.md` | Overall zero trust security design |
| Cloud Governance | `docs/07-cloud-governance.md` | Overall Azure governance design and operations |
| Governance Bicep Templates | `governance/` | IaC templates for policy definitions and initiatives |
| Landing Zone Design | `docs/02-landing-zone.md` | Management Group hierarchy and subscription design |

### 7.2 Implementation Steps

1. **Assign MCSB initiative**: Assign the MCSB v2 initiative to Tenant Root Group in Audit mode
2. **Verify compliance baseline**: Check compliance status in Defender for Cloud
3. **Create FISC custom initiatives**: Create FISC-specific custom initiatives based on this document
4. **Phased migration to Deny mode**: Phased migration from Audit → Deny (fsi-sandbox → fsi-tier3 → fsi-tier2 → fsi-tier1)
5. **Continuous monitoring**: Continuous compliance monitoring with Defender for Cloud + Sentinel

### 7.3 Reference Links

- [Microsoft Cloud Security Benchmark v2](https://learn.microsoft.com/security/benchmark/azure/overview)
- [Azure Policy built-in definitions list](https://learn.microsoft.com/azure/governance/policy/samples/built-in-policies)
- [Azure Policy built-in initiatives list](https://learn.microsoft.com/azure/governance/policy/samples/built-in-initiatives)
- [Defender for Cloud regulatory compliance](https://learn.microsoft.com/azure/defender-for-cloud/regulatory-compliance-dashboard)
- [Azure landing zone security control mapping](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/control-mapping/security-control-mapping)
- [FISC Security Standards (Center for Financial Industry Information Systems)](https://www.fisc.or.jp/)
