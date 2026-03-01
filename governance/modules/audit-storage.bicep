// ============================================================================
// Audit Log Archive Storage Account Module
// FISC Practical 26: Log tamper prevention (WORM retention)
// ============================================================================

targetScope = 'resourceGroup'

metadata fiscReference = {
  standard: 'FISC Security Guidelines 13th Edition'
  controls: [
    'Practical 26: Log tamper prevention'
  ]
  description: 'Provides WORM retention of audit logs using immutable storage'
}

// ============================================================================
// Parameters
// ============================================================================

@description('Storage account name')
@minLength(3)
@maxLength(24)
param storageAccountName string

@description('Deployment region')
param location string = 'japaneast'

@description('Tags applied to resources')
param tags object = {}

@description('Immutability policy retention period (in days)')
@minValue(365)
param immutabilityPeriodInDays int = 730

// ============================================================================
// Resource: Archive Storage Account (WORM retention)
// ============================================================================
resource archiveStorage 'Microsoft.Storage/storageAccounts@2025-01-01' = {
  name: storageAccountName
  location: location
  tags: union(tags, {
    'fisc-control': 'Practical-26'
    purpose: 'audit-log-archive'
  })
  kind: 'StorageV2'
  sku: {
    name: 'Standard_GRS'
  }
  properties: {
    accessTier: 'Cool'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
    }
    encryption: {
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
      }
      keySource: 'Microsoft.Storage'
    }
  }
}

// ============================================================================
// Resource: Blob Service Configuration
// ============================================================================
resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2025-01-01' = {
  parent: archiveStorage
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: 365
    }
    containerDeleteRetentionPolicy: {
      enabled: true
      days: 365
    }
  }
}

// ============================================================================
// Resource: Audit Log Container (Immutable Storage)
// FISC Practical 26: Tamper prevention via WORM (Write Once Read Many)
// ============================================================================
resource auditLogContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2025-01-01' = {
  parent: blobService
  name: 'audit-logs'
  properties: {
    publicAccess: 'None'
    immutableStorageWithVersioning: {
      enabled: true
    }
  }
}

// ============================================================================
// Resource: Immutability Policy
// FISC Practical 26: Log tamper prevention policy (with retention period)
// ============================================================================
resource immutabilityPolicy 'Microsoft.Storage/storageAccounts/blobServices/containers/immutabilityPolicies@2025-01-01' = {
  parent: auditLogContainer
  name: 'default'
  properties: {
    immutabilityPeriodSinceCreationInDays: immutabilityPeriodInDays
    allowProtectedAppendWrites: true
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('Storage account resource ID')
output storageAccountId string = archiveStorage.id

@description('Audit log container name')
output auditLogContainerName string = auditLogContainer.name
