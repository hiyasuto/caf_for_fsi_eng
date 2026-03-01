// ============================================================================
// FISC-Compliant Azure Governance Baseline - Main Orchestration
// Builds the governance foundation for Azure Landing Zones for financial institutions
//
// This template deploys Azure governance configurations at management group
// scope, aligned with the FISC Security Guidelines (13th Edition).
// ============================================================================

targetScope = 'managementGroup'

metadata fiscReference = {
  standard: 'FISC Security Guidelines 13th Edition'
  version: '1.0.0'
  description: 'Azure governance baseline for financial institutions'
  controls: [
    'Practical 1: Access Control'
    'Practical 7: Network Security'
    'Practical 13: Encryption'
    'Practical 25: Log Management'
    'Practical 26: Log Tamper Prevention'
    'Practical 39: Backup'
    'Practical 150: AI Governance'
    'Control 20: Cloud Governance'
  ]
}

// ============================================================================
// Parameters
// ============================================================================

@description('Organization prefix. Used in naming conventions for management groups and resources')
@minLength(2)
@maxLength(10)
param organizationPrefix string = 'fsi'

@description('Environment name (prod / staging / dev)')
@allowed([
  'prod'
  'staging'
  'dev'
])
param environment string = 'prod'

@description('Primary region (Japan East)')
param primaryLocation string = 'japaneast'

@description('DR region (Japan West)')
param drLocation string = 'japanwest'

@description('Management group ID of the tenant root group')
param tenantRootGroupId string

@description('Management subscription ID (deployment target for Log Analytics, Defender, etc.)')
param managementSubscriptionId string

@description('Management resource group name')
param managementResourceGroupName string = 'rg-${organizationPrefix}-management-${environment}'

@description('Log Analytics workspace name')
param logAnalyticsWorkspaceName string = 'law-${organizationPrefix}-central-${environment}'

@description('Log retention period (in days). FISC Practical 25: 730 days recommended')
@minValue(365)
@maxValue(730)
param logRetentionInDays int = 730

@description('Security contact email address')
param securityContactEmail string

@description('Security contact phone number')
param securityContactPhone string = ''

@description('Application Insights name (empty string to skip creation)')
param appInsightsName string = 'appi-${organizationPrefix}-central-${environment}'

@description('Archive storage account name (for WORM retention)')
@minLength(3)
@maxLength(24)
param archiveStorageAccountName string

@description('Deployment timestamp (for uniqueness)')
param deploymentTimestamp string = utcNow()

@description('Common tags applied to resources')
param tags object = {
  environment: environment
  managedBy: 'bicep'
  complianceFramework: 'FISC'
  organization: organizationPrefix
}

// ============================================================================
// Module: Management Group Hierarchy
// FISC Control 20: Establishing cloud governance structure
// ============================================================================
module managementGroups 'modules/management-groups.bicep' = {
  name: 'deploy-management-groups-${deploymentTimestamp}'
  scope: tenant()
  params: {
    organizationPrefix: organizationPrefix
    parentManagementGroupId: tenantRootGroupId
  }
}

// ============================================================================
// Module: Azure Policy Assignments
// FISC Practical 1/Practical 7/Practical 13/Practical 25/Practical 39/Practical 150/Control 20
// ============================================================================
module policyAssignments 'modules/policy-assignments.bicep' = {
  name: 'deploy-policy-assignments-${deploymentTimestamp}'
  scope: managementGroup()
  params: {
    targetManagementGroupName: managementGroups.outputs.rootManagementGroupName
    allowedLocations: [
      primaryLocation
      drLocation
    ]
    logAnalyticsWorkspaceId: logAnalytics.outputs.workspaceId
  }
}

// ============================================================================
// Module: Management Resource Group Creation
// Deployment target for Log Analytics and storage accounts
// ============================================================================
module managementResourceGroup 'modules/resource-group.bicep' = {
  name: 'deploy-mgmt-rg-${deploymentTimestamp}'
  scope: subscription(managementSubscriptionId)
  params: {
    resourceGroupName: managementResourceGroupName
    location: primaryLocation
    tags: tags
  }
}

// ============================================================================
// Module: Central Log Analytics Workspace
// FISC Practical 25: Log aggregation and long-term retention
// ============================================================================
module logAnalytics 'modules/log-analytics.bicep' = {
  name: 'deploy-log-analytics-${deploymentTimestamp}'
  scope: resourceGroup(managementSubscriptionId, managementResourceGroupName)
  dependsOn: [
    managementResourceGroup
  ]
  params: {
    location: primaryLocation
    workspaceName: logAnalyticsWorkspaceName
    retentionInDays: logRetentionInDays
    tags: tags
    appInsightsName: appInsightsName
  }
}

// ============================================================================
// Module: Microsoft Defender for Cloud
// FISC Practical 7/Practical 14/Practical 25/Control 20: Threat detection and defense
// ============================================================================
module defender 'modules/defender.bicep' = {
  name: 'deploy-defender-${deploymentTimestamp}'
  scope: subscription(managementSubscriptionId)
  params: {
    securityContactEmail: securityContactEmail
    securityContactPhone: securityContactPhone
  }
}

// ============================================================================
// Module: Diagnostic Settings
// FISC Practical 25/Practical 26: Activity log forwarding and archiving
// ============================================================================
module diagnostics 'modules/diagnostics.bicep' = {
  name: 'deploy-diagnostics-${deploymentTimestamp}'
  scope: subscription(managementSubscriptionId)
  dependsOn: [
    managementResourceGroup
  ]
  params: {
    logAnalyticsWorkspaceId: logAnalytics.outputs.workspaceId
    location: primaryLocation
    tags: tags
    storageResourceGroupName: managementResourceGroupName
    archiveStorageAccountName: archiveStorageAccountName
    immutabilityPeriodInDays: logRetentionInDays
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('Root management group ID')
output rootManagementGroupId string = managementGroups.outputs.rootManagementGroupId

@description('Log Analytics workspace ID')
output logAnalyticsWorkspaceId string = logAnalytics.outputs.workspaceId

@description('Enabled Defender plans')
output defenderPlans array = defender.outputs.enabledPlans

@description('Diagnostic setting ID')
output diagnosticSettingId string = diagnostics.outputs.diagnosticSettingId

@description('Deployed management group IDs')
output managementGroupIds object = {
  root: managementGroups.outputs.rootManagementGroupId
  platform: managementGroups.outputs.platformManagementGroupId
  connectivity: managementGroups.outputs.connectivityManagementGroupId
  identity: managementGroups.outputs.identityManagementGroupId
  management: managementGroups.outputs.managementManagementGroupId
  workloads: managementGroups.outputs.workloadsManagementGroupId
  tier1: managementGroups.outputs.tier1ManagementGroupId
  tier2: managementGroups.outputs.tier2ManagementGroupId
  tier3: managementGroups.outputs.tier3ManagementGroupId
  sandbox: managementGroups.outputs.sandboxManagementGroupId
}
