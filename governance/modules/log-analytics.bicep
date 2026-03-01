// ============================================================================
// Central Log Analytics Workspace Module
// Builds a log aggregation and analysis platform aligned with FISC Security Guidelines
// ============================================================================

targetScope = 'resourceGroup'

metadata fiscReference = {
  standard: 'FISC Security Guidelines 13th Edition'
  controls: [
    'Practical 25: Acquisition, retention, and analysis of access logs'
    'Practical 26: Log tamper prevention'
    'Control 20: Monitoring framework for cloud service usage'
  ]
  description: 'Provides a central logging platform with 730-day log retention and Sentinel integration'
}

// ============================================================================
// Parameters
// ============================================================================

@description('Deployment region')
param location string = 'japaneast'

@description('Log Analytics workspace name')
param workspaceName string

@description('Log retention period (in days). FISC Practical 25 requires long-term retention')
@minValue(365)
@maxValue(730)
param retentionInDays int = 730

@description('Tags applied to resources')
param tags object = {}

@description('Private Link Scope name')
param privateLinkScopeName string = 'ampls-fsi-logs'

@description('Application Insights name')
param appInsightsName string = ''

// ============================================================================
// Resource: Log Analytics Workspace
// FISC Practical 25: Log aggregation and long-term retention
// ============================================================================
resource logAnalyticsWorkspace 'Microsoft.OperationalInsights/workspaces@2025-02-01' = {
  name: workspaceName
  location: location
  tags: union(tags, {
    'fisc-control': 'Practical-25'
    purpose: 'central-logging'
  })
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: retentionInDays
    publicNetworkAccessForIngestion: 'Disabled'
    publicNetworkAccessForQuery: 'Disabled'
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      disableLocalAuth: true
    }
  }
}

// ============================================================================
// Resource: SecurityInsights (Microsoft Sentinel) Solution
// FISC Practical 25: Advanced security event analysis
// ============================================================================
resource sentinelSolution 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  name: 'SecurityInsights(${logAnalyticsWorkspace.name})'
  location: location
  tags: tags
  plan: {
    name: 'SecurityInsights(${logAnalyticsWorkspace.name})'
    publisher: 'Microsoft'
    product: 'OMSGallery/SecurityInsights'
    promotionCode: ''
  }
  properties: {
    workspaceResourceId: logAnalyticsWorkspace.id
  }
}

// ============================================================================
// Resource: SecurityCenterFree Solution
// Integration with Defender for Cloud free tier
// ============================================================================
resource securityCenterFreeSolution 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  name: 'SecurityCenterFree(${logAnalyticsWorkspace.name})'
  location: location
  tags: tags
  plan: {
    name: 'SecurityCenterFree(${logAnalyticsWorkspace.name})'
    publisher: 'Microsoft'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
  }
  properties: {
    workspaceResourceId: logAnalyticsWorkspace.id
  }
}

// ============================================================================
// Resource: Azure Monitor Private Link Scope (AMPLS)
// FISC Practical 7: Log collection over private network
// ============================================================================
resource privateLinkScope 'Microsoft.Insights/privateLinkScopes@2021-09-01' = {
  name: privateLinkScopeName
  location: 'global'
  tags: union(tags, {
    'fisc-control': 'Practical-7'
    purpose: 'private-link-logging'
  })
  properties: {
    accessModeSettings: {
      ingestionAccessMode: 'PrivateOnly'
      queryAccessMode: 'PrivateOnly'
    }
  }
}

// ============================================================================
// Resource: AMPLS and Log Analytics Workspace Association
// ============================================================================
resource privateLinkScopeConnection 'Microsoft.Insights/privateLinkScopes/scopedResources@2021-09-01' = {
  parent: privateLinkScope
  name: '${workspaceName}-connection'
  properties: {
    linkedResourceId: logAnalyticsWorkspace.id
  }
}

// ============================================================================
// Resource: Workspace-based Application Insights
// FISC Practical 25: Application-level logs and telemetry
// ============================================================================
resource appInsights 'Microsoft.Insights/components@2020-02-02' = if (!empty(appInsightsName)) {
  name: !empty(appInsightsName) ? appInsightsName : 'appi-placeholder'
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: logAnalyticsWorkspace.id
    publicNetworkAccessForIngestion: 'Disabled'
    publicNetworkAccessForQuery: 'Disabled'
    RetentionInDays: 90
  }
}

// ============================================================================
// Resource: Data Collection Rule - Windows Security Events
// FISC Practical 25: Security event collection
// ============================================================================
resource dcrWindowsSecurity 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  name: 'dcr-${workspaceName}-security'
  location: location
  tags: union(tags, {
    'fisc-control': 'Practical-25'
    purpose: 'security-event-collection'
  })
  properties: {
    description: 'FISC Practical 25: Data collection rule for Windows security events'
    dataSources: {
      windowsEventLogs: [
        {
          streams: [
            'Microsoft-SecurityEvent'
          ]
          xPathQueries: [
            'Security!*[System[(EventID=4624 or EventID=4625 or EventID=4648 or EventID=4672 or EventID=4688 or EventID=4698 or EventID=4720 or EventID=4726 or EventID=4732 or EventID=4756)]]'
          ]
          name: 'securityEvents'
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          workspaceResourceId: logAnalyticsWorkspace.id
          name: 'centralWorkspace'
        }
      ]
    }
    dataFlows: [
      {
        streams: [
          'Microsoft-SecurityEvent'
        ]
        destinations: [
          'centralWorkspace'
        ]
      }
    ]
  }
}

// ============================================================================
// Resource: Data Collection Rule - Syslog
// FISC Practical 25: Linux system log collection
// ============================================================================
resource dcrSyslog 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  name: 'dcr-${workspaceName}-syslog'
  location: location
  tags: union(tags, {
    'fisc-control': 'Practical-25'
    purpose: 'syslog-collection'
  })
  properties: {
    description: 'FISC Practical 25: Data collection rule for Syslog'
    dataSources: {
      syslog: [
        {
          streams: [
            'Microsoft-Syslog'
          ]
          facilityNames: [
            'auth'
            'authpriv'
            'daemon'
            'kern'
            'syslog'
          ]
          logLevels: [
            'Warning'
            'Error'
            'Critical'
            'Alert'
            'Emergency'
          ]
          name: 'syslogDataSource'
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          workspaceResourceId: logAnalyticsWorkspace.id
          name: 'centralWorkspace'
        }
      ]
    }
    dataFlows: [
      {
        streams: [
          'Microsoft-Syslog'
        ]
        destinations: [
          'centralWorkspace'
        ]
      }
    ]
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('Log Analytics workspace resource ID')
output workspaceId string = logAnalyticsWorkspace.id

@description('Log Analytics workspace customer ID')
output workspaceCustomerId string = logAnalyticsWorkspace.properties.customerId

@description('Log Analytics workspace name')
output workspaceName string = logAnalyticsWorkspace.name

@description('Private Link Scope resource ID')
output privateLinkScopeId string = privateLinkScope.id

@description('Application Insights resource ID (if created)')
output appInsightsId string = !empty(appInsightsName) ? appInsights.id : ''

@description('Security event DCR resource ID')
output securityDcrId string = dcrWindowsSecurity.id

@description('Syslog DCR resource ID')
output syslogDcrId string = dcrSyslog.id
