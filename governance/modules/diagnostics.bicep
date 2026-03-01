// ============================================================================
// Diagnostic Settings Module
// Activity log forwarding and archiving aligned with FISC Security Guidelines
// ============================================================================

targetScope = 'subscription'

metadata fiscReference = {
  standard: 'FISC Security Guidelines 13th Edition'
  controls: [
    'Practical 25: Acquisition, retention, and analysis of access logs'
    'Practical 26: Log tamper prevention (WORM retention)'
    'Control 20: Audit trail for cloud service usage'
  ]
  description: 'Forwards activity logs to Log Analytics and storage, and ensures tamper prevention'
}

// ============================================================================
// Parameters
// ============================================================================

@description('Log Analytics workspace resource ID')
param logAnalyticsWorkspaceId string

@description('Archive storage account resource ID. Used for WORM retention (empty string to skip storage forwarding)')
param archiveStorageAccountId string = ''

@description('Deployment region')
param location string = 'japaneast'

@description('Tags applied to resources')
param tags object = {}

@description('Resource group name for archive storage account creation')
param storageResourceGroupName string = ''

@description('Archive storage account name')
param archiveStorageAccountName string = ''

@description('Immutability policy retention period (in days)')
@minValue(365)
param immutabilityPeriodInDays int = 730

// ============================================================================
// Variables
// ============================================================================

var createArchiveStorage = !empty(archiveStorageAccountName) && !empty(storageResourceGroupName)

// ============================================================================
// Resource: Activity Log Diagnostic Settings
// FISC Practical 25: Forward activity logs to Log Analytics
// ============================================================================
resource activityLogDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'fisc-activity-log-diagnostics'
  properties: {
    workspaceId: logAnalyticsWorkspaceId
    storageAccountId: !empty(archiveStorageAccountId) ? archiveStorageAccountId : null
    logs: [
      {
        // FISC Practical 25: Security-related activity
        category: 'Security'
        enabled: true
      }
      {
        // FISC Practical 25: Administrative operation tracking
        category: 'Administrative'
        enabled: true
      }
      {
        // FISC Practical 25: Service health monitoring
        category: 'ServiceHealth'
        enabled: true
      }
      {
        // FISC Practical 25: Alert recording
        category: 'Alert'
        enabled: true
      }
      {
        // FISC Control 20: Recommendation tracking
        category: 'Recommendation'
        enabled: true
      }
      {
        // FISC Control 20: Policy compliance tracking
        category: 'Policy'
        enabled: true
      }
      {
        // Autoscale recording
        category: 'Autoscale'
        enabled: true
      }
      {
        // Resource health monitoring
        category: 'ResourceHealth'
        enabled: true
      }
    ]
  }
}

// ============================================================================
// Module: Archive Storage Account (WORM retention)
// FISC Practical 26: Log tamper prevention
// Deployed at resource group scope
// ============================================================================
module archiveStorageModule 'audit-storage.bicep' = if (createArchiveStorage) {
  name: 'deploy-audit-storage'
  scope: resourceGroup(storageResourceGroupName)
  params: {
    storageAccountName: archiveStorageAccountName
    location: location
    tags: tags
    immutabilityPeriodInDays: immutabilityPeriodInDays
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('Activity log diagnostic setting resource ID')
output diagnosticSettingId string = activityLogDiagnostics.id

@description('Archive storage account resource ID')
output archiveStorageId string = createArchiveStorage ? archiveStorageModule.outputs.storageAccountId! : ''

@description('List of forwarded categories')
output enabledCategories array = [
  'Security'
  'Administrative'
  'ServiceHealth'
  'Alert'
  'Recommendation'
  'Policy'
  'Autoscale'
  'ResourceHealth'
]
