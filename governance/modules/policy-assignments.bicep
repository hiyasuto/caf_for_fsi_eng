// ============================================================================
// Azure Policy Assignments Module
// Assigns policies at management group level aligned with FISC Security Guidelines
// ============================================================================

targetScope = 'managementGroup'

metadata fiscReference = {
  standard: 'FISC Security Guidelines 13th Edition'
  controls: [
    'Practical 1: Access Control'
    'Practical 7: Network Security'
    'Practical 13: Encryption'
    'Practical 25: Log Management'
    'Practical 39: Backup'
    'Practical 150: AI Governance'
    'Control 20: Cloud Governance'
  ]
  description: 'Azure Policy assignments based on FISC Security Guidelines'
}

// ============================================================================
// Parameters
// ============================================================================

@description('Management group name to assign policies to')
param targetManagementGroupName string

@description('List of allowed Azure regions')
param allowedLocations array = [
  'japaneast'
  'japanwest'
]

@description('Log Analytics workspace resource ID (log forwarding destination)')
param logAnalyticsWorkspaceId string

// ============================================================================
// Variables: Built-in Policy Definition IDs
// ============================================================================

// Microsoft Cloud Security Benchmark (MCSB) initiative
var mcsbInitiativeId = tenantResourceId('Microsoft.Authorization/policySetDefinitions', '1f3afdf9-d0c9-4c3d-847f-89da613e70a8')

// FISC Control 20: Allowed location restriction (Japan regions only)
var allowedLocationsDefinitionId = tenantResourceId('Microsoft.Authorization/policyDefinitions', 'e56962a6-4747-49cd-b67b-bf8b01975c4c')

// FISC Practical 7: Associate NSG with subnets
var nsgOnSubnetsDefinitionId = tenantResourceId('Microsoft.Authorization/policyDefinitions', 'e71308d3-144b-4262-b144-efdc3cc90517')

// FISC Practical 7: Restrict storage account network access
var storageNetworkAccessDefinitionId = tenantResourceId('Microsoft.Authorization/policyDefinitions', '34c877ad-507e-4c82-993e-3452a6e0ad3c')

// FISC Practical 13: Storage account encryption (CMK)
var storageCmkDefinitionId = tenantResourceId('Microsoft.Authorization/policyDefinitions', '6fac406b-40ca-413b-bf8e-0bf964659c25')

// FISC Practical 13: SQL Database transparent data encryption
var sqlTdeDefinitionId = tenantResourceId('Microsoft.Authorization/policyDefinitions', '86a912f6-9a06-4e26-b447-11b16ba8659f')

// FISC Practical 25: Activity log retention of 365 days or more
var activityLogRetentionDefinitionId = tenantResourceId('Microsoft.Authorization/policyDefinitions', 'b02aacc0-b073-424e-8298-42b22829ee0a')

// FISC Practical 25: Enable resource logs (Key Vault)
var keyVaultDiagnosticsDefinitionId = tenantResourceId('Microsoft.Authorization/policyDefinitions', 'cf820ca0-f99e-4f3e-84fb-66e913812d21')

// FISC Practical 39: Enable Azure Backup for virtual machines
var vmBackupDefinitionId = tenantResourceId('Microsoft.Authorization/policyDefinitions', '013e242c-8828-4970-87b3-ab247555486d')

// FISC Practical 150: Restrict network access for Azure AI services
var aiNetworkAccessDefinitionId = tenantResourceId('Microsoft.Authorization/policyDefinitions', '037eea7a-bd0a-46c5-9a66-03bbe78381d1')

// Management group scope
var managementGroupScope = tenantResourceId(
  'Microsoft.Management/managementGroups',
  targetManagementGroupName
)

// ============================================================================
// Resource: Microsoft Cloud Security Benchmark (MCSB) Initiative Assignment
// FISC General: Microsoft-recommended security baseline
// ============================================================================
resource mcsbAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'mcsb-baseline'
  properties: {
    displayName: 'Microsoft Cloud Security Benchmark (FISC Baseline)'
    description: 'Microsoft Cloud Security Benchmark initiative aligned with FISC Security Guidelines'
    policyDefinitionId: mcsbInitiativeId
    enforcementMode: 'Default'
    metadata: {
      fiscControls: ['Practical-1', 'Practical-7', 'Practical-13', 'Practical-25', 'Control-20']
      category: 'Security'
    }
  }
}

// ============================================================================
// Resource: FISC Control 20 - Allowed Location Restriction
// Restrict data residency to Japan for cloud usage
// ============================================================================
resource allowedLocationsAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'fisc-c20-locations'
  properties: {
    displayName: 'FISC Control 20: Allowed Location Restriction (Japan regions only)'
    description: 'Restricts resource deployment to Japan regions based on FISC Control 20'
    policyDefinitionId: allowedLocationsDefinitionId
    enforcementMode: 'Default'
    parameters: {
      listOfAllowedLocations: {
        value: allowedLocations
      }
    }
    metadata: {
      fiscControls: ['Control-20']
      category: 'General'
    }
  }
}

// ============================================================================
// Resource: FISC Practical 7 - Associate NSG with Subnets
// Enforce network perimeter defense
// ============================================================================
resource nsgOnSubnetsAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'fisc-p7-nsg'
  properties: {
    displayName: 'FISC Practical 7: Associate NSG with Subnets'
    description: 'Enforces NSG association on all subnets based on FISC Practical 7'
    policyDefinitionId: nsgOnSubnetsDefinitionId
    enforcementMode: 'Default'
    metadata: {
      fiscControls: ['Practical-7']
      category: 'Network'
    }
  }
}

// ============================================================================
// Resource: FISC Practical 7 - Restrict Storage Account Network Access
// ============================================================================
resource storageNetworkAccessAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'fisc-p7-storage-net'
  properties: {
    displayName: 'FISC Practical 7: Restrict Storage Account Network Access'
    description: 'Restricts storage account network access based on FISC Practical 7'
    policyDefinitionId: storageNetworkAccessDefinitionId
    enforcementMode: 'Default'
    metadata: {
      fiscControls: ['Practical-7']
      category: 'Storage'
    }
  }
}

// ============================================================================
// Resource: FISC Practical 13 - Storage Account CMK Encryption
// Encrypt data at rest using customer-managed keys
// ============================================================================
resource storageCmkAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'fisc-p13-storage-cmk'
  properties: {
    displayName: 'FISC Practical 13: Storage Account CMK Encryption'
    description: 'Requires customer-managed key encryption for storage accounts based on FISC Practical 13'
    policyDefinitionId: storageCmkDefinitionId
    enforcementMode: 'Default'
    metadata: {
      fiscControls: ['Practical-13']
      category: 'Encryption'
    }
  }
}

// ============================================================================
// Resource: FISC Practical 13 - SQL Database TDE
// Enable transparent data encryption on SQL Database
// ============================================================================
resource sqlTdeAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'fisc-p13-sql-tde'
  properties: {
    displayName: 'FISC Practical 13: SQL Database Transparent Data Encryption'
    description: 'Enables transparent data encryption on SQL Database based on FISC Practical 13'
    policyDefinitionId: sqlTdeDefinitionId
    enforcementMode: 'Default'
    metadata: {
      fiscControls: ['Practical-13']
      category: 'SQL'
    }
  }
}

// ============================================================================
// Resource: FISC Practical 25 - Activity Log Retention Period
// Enforce log retention of 365 days or more
// ============================================================================
resource activityLogRetentionAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'fisc-p25-log-retain'
  properties: {
    displayName: 'FISC Practical 25: Activity Log Retention of 365 Days or More'
    description: 'Enforces activity log retention of 365 days or more based on FISC Practical 25'
    policyDefinitionId: activityLogRetentionDefinitionId
    enforcementMode: 'Default'
    metadata: {
      fiscControls: ['Practical-25']
      category: 'Monitoring'
    }
  }
}

// ============================================================================
// Resource: FISC Practical 25 - Enable Key Vault Resource Logs
// ============================================================================
resource keyVaultDiagnosticsAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'fisc-p25-kv-diag'
  properties: {
    displayName: 'FISC Practical 25: Enable Key Vault Resource Logs'
    description: 'Enables Key Vault resource logs based on FISC Practical 25'
    policyDefinitionId: keyVaultDiagnosticsDefinitionId
    enforcementMode: 'Default'
    parameters: {
      effect: {
        value: 'AuditIfNotExists'
      }
    }
    metadata: {
      fiscControls: ['Practical-25']
      category: 'Monitoring'
    }
  }
}

// ============================================================================
// Resource: FISC Practical 39 - Azure Backup for Virtual Machines
// Ensure data backup framework
// ============================================================================
resource vmBackupAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'fisc-p39-vm-backup'
  properties: {
    displayName: 'FISC Practical 39: Enable Azure Backup for Virtual Machines'
    description: 'Enables Azure Backup for virtual machines based on FISC Practical 39'
    policyDefinitionId: vmBackupDefinitionId
    enforcementMode: 'Default'
    metadata: {
      fiscControls: ['Practical-39']
      category: 'Backup'
    }
  }
}

// ============================================================================
// Resource: FISC Practical 150 - Restrict Azure AI Service Network Access
// Strengthen governance for AI usage
// ============================================================================
resource aiNetworkAccessAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'fisc-p150-ai-net'
  properties: {
    displayName: 'FISC Practical 150: Restrict Azure AI Service Network Access'
    description: 'Restricts network access for Azure AI services based on FISC Practical 150'
    policyDefinitionId: aiNetworkAccessDefinitionId
    enforcementMode: 'Default'
    metadata: {
      fiscControls: ['Practical-150']
      category: 'AI'
    }
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('MCSB policy assignment ID')
output mcsbAssignmentId string = mcsbAssignment.id

@description('Allowed locations policy assignment ID')
output allowedLocationsAssignmentId string = allowedLocationsAssignment.id

@description('Total number of assigned policies')
output totalPolicyAssignments int = 10

@description('Log Analytics workspace ID (reference)')
output logAnalyticsWorkspaceIdRef string = logAnalyticsWorkspaceId

@description('Target management group scope')
output targetScope string = managementGroupScope
