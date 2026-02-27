# 03 — Security

> FISC Practical Standards (実1–実19, 実25–実30) → Azure Security Services

## Overview

This section maps the technical security standards from the FISC Practical Standards to Azure security services. It comprehensively covers authentication and access control, data protection, encryption, network security, and cyber attack countermeasures.

The content is organized according to the design principles of the Azure WAF **Security Pillar**.

## 1. Data Protection (P-1 to P-4)

### P-1: Protection of PINs and Passwords

**FISC Requirement**: Implement measures to prevent PINs and passwords from being known by others.

| Measure | Azure Service | Description |
|------|-------------|------|
| Passwordless authentication | Microsoft Entra ID | FIDO2, Windows Hello, Microsoft Authenticator |
| Password policy | Microsoft Entra ID | Complexity requirements, banned password list |
| Multi-Factor Authentication (MFA) | Microsoft Entra MFA | SMS, authenticator app, hardware key |
| Conditional access | Microsoft Entra Conditional Access | Risk-based authentication control |
| Secret management | Azure Key Vault | Secure storage of passwords, connection strings, and certificates |

### P-2: Prevention of PIN Interception

**FISC Requirement**: Implement measures to prevent interception of PINs.

| Measure | Azure Service | Description |
|------|-------------|------|
| Communication encryption | TLS 1.2/1.3 | Encryption of authentication credentials in transit |
| Tokenization | Microsoft Entra ID | OAuth 2.0 token-based authentication (avoiding direct password transmission) |
| HSM protection | Azure Key Vault Managed HSM | PIN-related key processing within FIPS 140-2 Level 3 HSM |
| PIN encryption | Azure Payment HSM | PIN block encryption and translation from ATM/POS terminals |

### P-3: Prevention of Stored Data Leakage

**FISC Requirement**: Implement measures to prevent leakage of stored data.

| Measure | Azure Service | Description |
|------|-------------|------|
| Encryption at rest | Azure Storage / SQL Database | TDE (Transparent Data Encryption), Azure Disk Encryption |
| Customer-Managed Keys (CMK) | Azure Key Vault | Data encryption with organization-managed encryption keys |
| Confidential computing | Azure Confidential Computing | Protection of data in use (TEE: Trusted Execution Environment) |
| Data classification & labeling | Microsoft Purview Information Protection | Data classification and protection with sensitivity labels |
| DLP (Data Loss Prevention) | Microsoft Purview DLP | Detection and blocking of sensitive data external transmission |

### P-4: Prevention of Data-in-Transit Leakage

**FISC Requirement**: Implement measures to prevent leakage of data in transit.

| Measure | Azure Service | Description |
|------|-------------|------|
| TLS 1.2/1.3 | All Azure services | Enforced encryption in transit |
| VPN connection | Azure VPN Gateway | Encrypted communication via IPsec/IKE VPN |
| Dedicated connection | Azure ExpressRoute | Private connectivity via dedicated circuit (with encryption option) |
| Private endpoint | Azure Private Link | Private connectivity without traversing the internet |

## 2. Data Integrity & Program Protection (P-5 to P-7)

### P-5: Prevention of Data Destruction and Tampering

**FISC Requirement**: Implement measures to prevent data destruction and tampering.

| Measure | Azure Service | Description |
|------|-------------|------|
| Tampering detection | Azure SQL MI Ledger tables | Tampering detection via cryptographic hash chains |
| Immutable storage | Azure Blob Storage (WORM) | Write Once Read Many to prevent overwriting |
| Digest storage | Azure Confidential Ledger | External storage of Ledger table digests |
| Integrity checking | Microsoft Defender for Cloud | File Integrity Monitoring (FIM) |

### P-6: Prevention of Unauthorized Program Use

**FISC Requirement**: Implement measures to prevent unauthorized use of programs.

| Measure | Azure Service | Description |
|------|-------------|------|
| Execution control | Azure RBAC | Minimization of program execution privileges |
| Application control | Microsoft Defender for Cloud (Adaptive Application Controls) | Allowlist-based application execution control |
| Container security | Microsoft Defender for Containers | Execution restrictions via Pod Security Standards |
| Privilege escalation prevention | Microsoft Entra PIM | JIT approval for administrative operations |

### P-7: Prevention of Program Tampering

**FISC Requirement**: Implement measures to prevent program tampering.

| Measure | Azure Service | Description |
|------|-------------|------|
| Code signing | GitHub (Signed commits) | Authenticity assurance through GPG/SSH signatures |
| Branch protection | GitHub Branch Protection Rules | Force push prevention and mandatory reviews |
| Container signing | Notation (ORAS) | Container image signing and verification |
| Integrity monitoring | Microsoft Defender for Cloud FIM | Tampering detection of deployed files |

## 3. Authentication & Access Control (P-8 to P-10)

### P-8: Identity Verification

**FISC Requirement**: Implement identity verification functions.

| Measure | Azure Service | Description |
|------|-------------|------|
| Integrated identity management | Microsoft Entra ID | SSO, SAML, OAuth 2.0 / OIDC |
| MFA | Microsoft Entra MFA | Enhanced identity verification through multi-factor authentication |
| Risk-based authentication | Microsoft Entra ID Protection | Dynamic authentication requirements based on sign-in risk |
| External identity | Microsoft Entra External ID | B2C identity verification (eKYC integration capable) |
| Biometric authentication | Windows Hello for Business | Identity verification via fingerprint and facial recognition |

### P-9: Prevention of Unauthorized ID Use

**FISC Requirement**: Implement functions to prevent unauthorized use of IDs.

| Measure | Azure Service | Description |
|------|-------------|------|
| Fraud detection | Microsoft Entra ID Protection | Detection of anomalous sign-in patterns |
| Account lockout | Microsoft Entra ID | Brute force attack countermeasures |
| Session management | Microsoft Entra Conditional Access | Session duration and re-authentication policies |
| Privileged ID management | Microsoft Entra PIM | Just-In-Time (JIT) privileged access |

### P-10: Access History Management

**FISC Requirement**: Manage access history.

| Measure | Azure Service | Description |
|------|-------------|------|
| Authentication logs | Microsoft Entra Sign-in Logs | Recording of all sign-in events |
| Audit logs | Microsoft Entra Audit Logs | Recording of identity-related change operations |
| Activity logs | Azure Activity Log | Recording of Azure resource operations |
| Log integration & analysis | Microsoft Sentinel / Azure Monitor Logs | Integrated log analysis via SIEM/SOAR |
| Long-term retention | Azure Storage (Immutable Storage) | Tamper-proof retention with WORM (Write Once Read Many) |

## 4. Forms & Residual Data Management (P-11 to P-12)

### P-11: Access Management for Output Forms

**FISC Requirement**: Manage access to output forms.

| Measure | Azure Service | Description |
|------|-------------|------|
| Information protection | Microsoft Purview Information Protection | Classification and protection of forms with sensitivity labels |
| Rights management | Microsoft Purview IRM | Restrictions on printing, forwarding, and copying of forms |
| Watermarking | Microsoft 365 Watermark Feature | Tracking watermark insertion when printing |

### P-12: Protection of Residual Data

**FISC Requirement**: Implement measures to protect confidential data remaining in computers.

| Measure | Azure Service | Description |
|------|-------------|------|
| Disk encryption | Azure Disk Encryption | Encryption at rest via BitLocker/DM-Crypt |
| Secure erasure | Azure Disk Secure Disposal | NIST 800-88 compliant data erasure (managed by Microsoft DC) |
| Memory protection | Azure Confidential Computing | Protection of data in use and memory encryption via TEE |
| Temporary data erasure | Azure VM Temporary Disk | Automatic erasure of temporary disk upon VM deallocation |

## 5. Encryption (P-13)

### P-13: Protection of Encryption Keys

**FISC Requirement**: Implement encryption key protection functions for devices, media, or software that store digitized encryption keys.

| Measure | Azure Service | Description |
|------|-------------|------|
| Key management | Azure Key Vault | FIPS 140-2 Level 2 certified HSM backend |
| Managed HSM | Azure Key Vault Managed HSM | FIPS 140-2 Level 3 certified, dedicated HSM |
| Payment HSM | Azure Payment HSM | PCI PTS HSM v3 certified, for payment transactions |
| Confidential computing | Azure Confidential Computing | Key protection during processing via TEE |

## 6. Network Security (P-14 to P-16)

### P-14: Prevention of Unauthorized Intrusion

**FISC Requirement**: Implement measures to prevent unauthorized intrusion from external networks.

| Measure | Azure Service | Description |
|------|-------------|------|
| Firewall | Azure Firewall (Premium) | L3-L7 network filtering, IDS/IPS |
| WAF | Azure Web Application Firewall | OWASP Top 10 protection, custom rules |
| DDoS protection | Azure DDoS Protection | Automatic mitigation of L3/L4 DDoS attacks |
| Network isolation | Azure Virtual Network (VNet) | Microsegmentation |
| NSG | Network Security Group | Access control at subnet and NIC level |

### P-14-1: Cyber Attack Detection and Monitoring (Newly Added in 13th Edition)

**FISC Requirement**: Implement monitoring and analysis measures to detect signs of cyber attacks.

| Measure | Azure Service | Description |
|------|-------------|------|
| SIEM | Microsoft Sentinel | AI-powered threat detection, investigation, and response |
| XDR | Microsoft Defender XDR | Integrated threat detection across endpoint, email, identity, and cloud |
| NDR | Azure Network Watcher + NSG Flow Logs | Network traffic anomaly detection |
| Threat intelligence | Microsoft Defender Threat Intelligence | Proactive defense with latest threat information |

### P-14-2: Vulnerability Assessment and Penetration Testing (Newly Added in 13th Edition)

**FISC Requirement**: Conduct vulnerability assessments and penetration testing.

| Measure | Azure Service | Description |
|------|-------------|------|
| Vulnerability scanning | Microsoft Defender Vulnerability Management | OS and application vulnerability scanning |
| Container scanning | Microsoft Defender for Containers | Container image vulnerability scanning |
| Web app scanning | Microsoft Defender for App Service | Web application vulnerability detection |
| Penetration testing | Azure Penetration Testing Rules | Azure permits penetration testing (no prior notification required) |

### P-15: Minimization of Connected Devices

**FISC Requirement**: Minimize devices accessible from external networks.

**Azure Implementation**:
- **Azure Private Link / Private Endpoint** — Private access to PaaS services (no public IP required)
- **Azure Bastion** — Secure RDP/SSH access to VMs (no public IP required)
- **Azure API Management** — Centralized access point through API gateway

### P-16: Unauthorized Access Monitoring

**FISC Requirement**: Implement unauthorized access monitoring functions.

**Azure Implementation**:
- **Microsoft Sentinel** — Correlation analysis, anomaly detection, and incident management
- **Microsoft Defender for Cloud** — Security alerts and recommendations
- **Azure Monitor (Alerts)** — Custom alert rules

## 7. Anomalous Transaction Detection & Unauthorized Access Response (P-17 to P-19)

### P-17: Detection of Anomalous Transaction Activity

**FISC Requirement**: Implement measures to detect anomalous transaction activity.

| Measure | Azure Service | Description |
|------|-------------|------|
| Real-time detection | Azure Stream Analytics | Anomaly detection in transaction patterns (time-series analysis) |
| SIEM correlation analysis | Microsoft Sentinel | Anomaly detection through correlation analysis of multiple data sources |
| ML detection | Microsoft Sentinel ML | Machine learning-based anomalous behavior detection |
| Dashboard | Azure Monitor Workbooks | Real-time visualization of transaction status |

### P-18: Monitoring of Unusual Transactions

**FISC Requirement**: Monitor unusual transactions.

| Measure | Azure Service | Description |
|------|-------------|------|
| Custom rules | Microsoft Sentinel Analytics Rules | Threshold-based and pattern-based unusual transaction detection |
| Alerts | Azure Monitor Alerts | Automatic notification upon unusual transaction occurrence (Teams / Email) |
| Investigation | Microsoft Sentinel Incidents | Investigation and escalation workflows for unusual transactions |

### P-19: Unauthorized Access Response and Recovery Measures

**FISC Requirement**: Implement response and recovery measures for unauthorized access.

| Measure | Azure Service | Description |
|------|-------------|------|
| Automated response | Microsoft Sentinel SOAR | Logic Apps-based automated incident response playbooks |
| Isolation | NSG / Azure Firewall | Automatic network isolation upon unauthorized access detection |
| Forensics | Azure Disk Snapshot | Disk snapshots for evidence preservation |
| Recovery | Azure Backup / Azure Site Recovery | Rapid recovery from backups |

## 8. Access Rights Management (P-25 to P-27)

### P-25: Clarification of Access Rights

**FISC Requirement**: Clarify access rights to various resources and systems.

| Measure | Azure Service | Description |
|------|-------------|------|
| RBAC | Azure RBAC | Role-Based Access Control (principle of least privilege) |
| Custom roles | Azure Custom Roles | Custom role definitions based on business requirements |
| PIM | Microsoft Entra PIM | Just-In-Time privileged access provisioning |
| Access reviews | Microsoft Entra Access Reviews | Periodic access rights review |

### P-26: Password Protection

**FISC Requirement**: Implement measures to prevent passwords from being known by others.

**Azure Implementation**:
- **Microsoft Entra ID** — Password protection policies (banned password list, complexity requirements)
- **Azure Key Vault** — Secure storage of service account credentials and connection strings
- **Managed Identity** — Passwordless service-to-service authentication

### P-27: Access Rights Provisioning and Review

**FISC Requirement**: Clarify procedures for provisioning and reviewing access rights to various resources and systems.

**Azure Implementation**:
- **Microsoft Entra Access Reviews** — Periodic access rights reviews
- **Microsoft Entra Entitlement Management** — Access request and approval workflows via access packages
- **Microsoft Entra ID Governance** — Identity lifecycle management (onboarding, transfers, offboarding)

### P-28: Data File Transfer and Management

**FISC Requirement**: Clarify matters related to data file transfer and management.

| Measure | Azure Service | Description |
|------|-------------|------|
| File transfer | Azure Storage (SFTP / FTPS) | Encrypted file transfer |
| Transfer management | Azure Blob Storage + SAS Token | Secure file sharing with expiration |
| Tampering detection | Hash verification | SHA-256 hash verification during file transfer |
| Audit logs | Azure Storage Diagnostic Logs | Full operation logs for file access |

### P-29: External Storage of Magnetic Tapes

**FISC Requirement**: Implement security management measures for external storage of magnetic tapes and similar media.

**Azure Implementation**:
- **Azure Blob Storage (GRS / RA-GRS)** — Protection equivalent to off-site storage via geo-redundancy
- **Azure Blob Storage (Immutable Storage)** — Tamper prevention with WORM policy
- **Azure Blob Storage Access Tiers** — Long-term retention with Archive tier (cost optimization)
- **Encryption** — Encryption of stored data with CMK (Customer-Managed Keys)

## 9. Encryption Key Operations Management (P-30)

### P-30: Encryption Key Operations Management

**FISC Requirement**: Clarify encryption key operations management methods.

**Azure Implementation**:
- **Azure Key Vault** — Key rotation, version management, and access policies
- **Azure Key Vault Managed HSM** — FIPS 140-2 Level 3 compliant dedicated HSM
- **Azure Payment HSM** — HSM for payment transactions (Thales payShield 10K)
- **Audit logs** — Recording of all access through Azure Key Vault diagnostic logs

## Reference Links

- [Azure Well-Architected Framework — Security](https://learn.microsoft.com/azure/well-architected/security/)
- [Azure Security Fundamentals](https://learn.microsoft.com/azure/security/fundamentals/)
- [Microsoft Entra ID Documentation](https://learn.microsoft.com/entra/identity/)
- [Azure Key Vault](https://learn.microsoft.com/azure/key-vault/)
- [Azure Payment HSM](https://learn.microsoft.com/azure/payment-hsm/)
- [Azure Confidential Computing](https://learn.microsoft.com/azure/confidential-computing/)
- [Microsoft Sentinel](https://learn.microsoft.com/azure/sentinel/)


---

## Next Steps

| # | Next Document | Overview |
|---|----------------|------|
| → | [04. Reliability & Business Continuity](04-reliability.md) | DR, backup, and contingency plan design |
| → | [08. AI Safety Measures](08-ai-safety.md) | AI/Generative AI usage policy and risk management (Newly added in 13th Edition) |
| → | [FISC Practical Standards Mapping by Workload](../mapping/fisc-workload-mapping.md) | FISC standard application requirements for each Landing Zone |
