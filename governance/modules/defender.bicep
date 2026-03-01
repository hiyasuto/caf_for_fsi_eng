// ============================================================================
// Microsoft Defender for Cloud Configuration Module
// Enables threat detection and defense capabilities aligned with FISC Security Guidelines
// ============================================================================

targetScope = 'subscription'

metadata fiscReference = {
  standard: 'FISC Security Guidelines 13th Edition'
  controls: [
    'Practical 7: Network security (intrusion detection)'
    'Practical 14: Anti-malware measures'
    'Practical 25: Security event monitoring and detection'
    'Control 20: Security measures for cloud service usage'
  ]
  description: 'Enables all Microsoft Defender for Cloud plans and establishes a threat detection framework'
}

// ============================================================================
// Parameters
// ============================================================================

@description('Security contact email address')
param securityContactEmail string

@description('Security contact phone number')
param securityContactPhone string = ''

// ============================================================================
// Resource: Defender for Servers
// FISC Practical 14: Server threat detection and anti-malware
// ============================================================================
resource defenderServers 'Microsoft.Security/pricings@2024-01-01' = {
  name: 'VirtualMachines'
  properties: {
    pricingTier: 'Standard'
    subPlan: 'P2'
  }
}

// ============================================================================
// Resource: Defender for Storage
// FISC Practical 13/Practical 14: Storage threat detection
// ============================================================================
resource defenderStorage 'Microsoft.Security/pricings@2024-01-01' = {
  name: 'StorageAccounts'
  properties: {
    pricingTier: 'Standard'
    subPlan: 'DefenderForStorageV2'
  }
}

// ============================================================================
// Resource: Defender for SQL
// FISC Practical 13: Database threat detection
// ============================================================================
resource defenderSql 'Microsoft.Security/pricings@2024-01-01' = {
  name: 'SqlServers'
  properties: {
    pricingTier: 'Standard'
  }
}

// ============================================================================
// Resource: Defender for SQL on VMs
// ============================================================================
resource defenderSqlVm 'Microsoft.Security/pricings@2024-01-01' = {
  name: 'SqlServerVirtualMachines'
  properties: {
    pricingTier: 'Standard'
  }
}

// ============================================================================
// Resource: Defender for App Service
// FISC Practical 7: Web application threat detection
// ============================================================================
resource defenderAppService 'Microsoft.Security/pricings@2024-01-01' = {
  name: 'AppServices'
  properties: {
    pricingTier: 'Standard'
  }
}

// ============================================================================
// Resource: Defender for Key Vault
// FISC Practical 13: Cryptographic key management threat detection
// ============================================================================
resource defenderKeyVault 'Microsoft.Security/pricings@2024-01-01' = {
  name: 'KeyVaults'
  properties: {
    pricingTier: 'Standard'
  }
}

// ============================================================================
// Resource: Defender for ARM
// FISC Control 20: Management plane threat detection
// ============================================================================
resource defenderArm 'Microsoft.Security/pricings@2024-01-01' = {
  name: 'Arm'
  properties: {
    pricingTier: 'Standard'
  }
}

// ============================================================================
// Resource: Defender for DNS
// FISC Practical 7: DNS-related threat detection
// ============================================================================
resource defenderDns 'Microsoft.Security/pricings@2024-01-01' = {
  name: 'Dns'
  properties: {
    pricingTier: 'Standard'
  }
}

// ============================================================================
// Resource: Defender for Containers
// FISC Practical 14: Container workload threat detection
// ============================================================================
resource defenderContainers 'Microsoft.Security/pricings@2024-01-01' = {
  name: 'Containers'
  properties: {
    pricingTier: 'Standard'
  }
}

// ============================================================================
// Resource: Defender for AI
// FISC Practical 150: AI service threat detection
// ============================================================================
resource defenderAi 'Microsoft.Security/pricings@2024-01-01' = {
  name: 'AI'
  properties: {
    pricingTier: 'Standard'
  }
}

// ============================================================================
// Resource: Security Contact
// FISC Practical 25: Security incident notification recipient
// ============================================================================
resource securityContact 'Microsoft.Security/securityContacts@2023-12-01-preview' = {
  name: 'default'
  properties: {
    emails: securityContactEmail
    phone: securityContactPhone
    isEnabled: true
    notificationsSources: [
      {
        sourceType: 'Alert'
        minimalSeverity: 'Medium'
      }
      {
        sourceType: 'AttackPath'
        minimalRiskLevel: 'High'
      }
    ]
    notificationsByRole: {
      state: 'On'
      roles: [
        'Owner'
        'ServiceAdmin'
      ]
    }
  }
}

// ============================================================================
// Resource: Auto-provisioning to Log Analytics
// FISC Practical 25: Automated log collection
// ============================================================================
resource autoProvisionLogAnalytics 'Microsoft.Security/autoProvisioningSettings@2017-08-01-preview' = {
  name: 'default'
  properties: {
    autoProvision: 'On'
  }
}

// ============================================================================
// Note: Continuous export settings (Microsoft.Security/automations)
// require deployment at resource group scope.
// Deploy as a separate module from main.bicep, or configure via
// Azure Portal > Defender for Cloud > Environment Settings > Continuous Export.
// ============================================================================

// ============================================================================
// Outputs
// ============================================================================

@description('List of enabled Defender plans')
output enabledPlans array = [
  'VirtualMachines (P2)'
  'StorageAccounts (DefenderForStorageV2)'
  'SqlServers'
  'SqlServerVirtualMachines'
  'AppServices'
  'KeyVaults'
  'Arm'
  'Dns'
  'Containers'
  'AI'
]
