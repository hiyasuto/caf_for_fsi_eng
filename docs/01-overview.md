# 01 — Framework Overview

## Purpose and Background

This framework provides integrated guidance for Financial Services Institutions (FSI) to achieve compliance with the FISC Security Standards and Commentary (13th Edition) when building and operating systems on the Microsoft Azure cloud.

It leverages the Azure Cloud Adoption Framework (CAF) cloud adoption methodology and the Well-Architected Framework (WAF) architecture design principles to demonstrate how to implement FISC standard requirements in a cloud-native manner.

## FISC Framework Structure

The FISC Security Standards consist of the following four standards:

### Control Standards (36 items)
Standards for IT governance and IT management that executives and managers should fulfill. Includes controls for policy development, organizational structure, outsourcing management, and cloud service usage.

| Category | Content | Standard Numbers |
|-----|------|---------|
| Internal Controls | Policies & Plans | Control Standards 1–3 (統1–統3) |
| Internal Controls | Organizational Structure | C-4 to C-19 |
| External Controls | Outsourcing | C-20 to C-23 |
| External Controls | Cloud Services | C-24 |
| External Controls | FinTech Integration | C-25 to C-27 |
| External Controls | Supply Chain | C-28 |

### Practical Standards (152 items)
Practical security standards for system development and operations.

| Category | Content | Standard Numbers |
|-----|------|---------|
| Technical Security Measures | Data Protection & Authentication | Practical Standards 1–19 (実1–実19) |
| Operations Management | Access Management & Key Management | P-25 to P-34 |
| Operations Management | System Operations | P-36 to P-62 |
| Failure & Disaster Response | Recovery & Contingency | P-71 to P-73-1 |
| Development & Change | Development Process & Quality | P-75 to P-101 |
| Electronic Payments | Cards, ATM, Internet | P-107 to P-121 |
| AI Safety Measures | AI Usage Policy & Operations | P-150 to P-153 |

### Facility Standards (134 items)
Physical security standards for data centers, branch offices, etc.

### Audit Standards (2 items)
Standards for system audits and cybersecurity audits.

## FISC Standards Application Approach

### Risk-Based Approach

The 13th Edition of the FISC standards adopts a risk-based approach:

1. **Setting security objectives according to the risk characteristics of information systems**
2. **Determining resource allocation with overall management resources in view**
3. **Applying higher security measures to systems with significant externalities or sensitivity**

### Standard Classification

Each standard item is classified as follows:

- **Basic Standards**: Required for all Financial Services Institutions
- **Supplementary Standards**: Applied based on risk characteristics

### Application Categories

| Category | Description |
|-----|------|
| Common | Applied regardless of building or channel |
| Data Center | Applied to data centers |
| Headquarters & Branch Offices | Applied to headquarters and branch offices |
| Partner Channels | Retail and distribution stores, etc. |
| Direct Channels | Internet, mobile, etc. |

## Integration with Azure CAF

FISC requirements are mapped to each phase of the Azure Cloud Adoption Framework:

```
FISC Requirements                  Azure CAF Phases
─────────────────────────────────────────────
C-1 to C-3 Policies & Plans     → Strategy / Plan
C-4 to C-19 Org Structure       → Govern
C-20 to C-28 Outsourcing/Cloud  → Ready / Govern
P-1 to P-19 Technical Security  → Ready / Adopt
P-25 to P-62 Ops Management     → Manage
P-71 to P-73 Failure/Disaster   → Manage
P-75 to P-101 Dev & Change      → Adopt
Audit Standard 1 (監1) Audit    → Govern
```

## Alignment with Azure WAF Five Pillars

| WAF Pillar | FISC Coverage Area | Key Standards |
|---------|-------------|---------|
| **Reliability** | Failure Response, Disaster Response, Backup | P-39 to P-45, P-71 to P-73, Facility Standards 1–18 (設1–設18) |
| **Security** | Authentication, Encryption, Access Control, Cyber Defense | P-1 to P-19, P-25 to P-30, C-4 to C-5, C-1-1 to C-5-5 |
| **Cost Optimization** | Appropriate Allocation of Management Resources | C-2, C-3 |
| **Operational Excellence** | Operations Management, Change Management, Monitoring | P-34 to P-62, P-75 to P-101 |
| **Performance Efficiency** | Load Management, Capacity Management | P-101 |

## New and Major Revised Standards in the 13th Edition

### Cybersecurity Enhancement (Newly Added)
- **C-1-1**: Development of basic policies for cybersecurity measures
- **C-1-2**: Development of regulations and business processes for cybersecurity measures
- **C-4-1**: Management resources and human resource planning for cybersecurity management
- **C-4-2**: Monitoring and oversight of cybersecurity management posture
- **C-5-1**: Appropriate management of information assets
- **C-5-2**: Identification and assessment of cybersecurity risks and risk response planning
- **C-5-3**: Development of vulnerability management procedures
- **C-5-4**: Cybersecurity exercises and drills
- **C-5-5**: Cybersecurity education and training
- **C-28**: Cybersecurity risk management considering supply chain
- **P-14-1**: Monitoring and analysis for detecting signs of cyber attacks
- **P-14-2**: Vulnerability assessment and penetration testing
- **P-73-1**: Incident response plan and contingency plan assuming cyber attacks
- **Audit Standard 1-1 (監1-1)**: Internal audit targeting cybersecurity

### AI Safety Measures (Newly Added)
- **P-150**: Development of policies and organizational structures for AI usage
- **P-151**: Development of appropriate AI operational management methods
- **P-152**: Safety measures for AI
- **P-153**: Education and awareness regarding AI usage

## Next Steps

| # | Next Document | Overview |
|---|----------------|------|
| → | [02. IT Governance & Controls](02-governance.md) | Organizational structure and governance design |
