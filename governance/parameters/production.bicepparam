using '../main.bicep'

// ============================================================================
// Production Environment Parameter File
// FISC Security Guidelines-Compliant Azure Governance Baseline
// ============================================================================

// Organization settings
param organizationPrefix = 'fsi'
param environment = 'prod'

// Region settings (FISC Control 20: Japan domestic regions only)
param primaryLocation = 'japaneast'
param drLocation = 'japanwest'

// Management group settings
param tenantRootGroupId = '<specify-tenant-root-group-id>'

// Subscription settings
param managementSubscriptionId = '<specify-management-subscription-id>'
param managementResourceGroupName = 'rg-fsi-management-prod'

// Log Analytics settings (FISC Practical 25: 730-day retention)
param logAnalyticsWorkspaceName = 'law-fsi-central-prod'
param logRetentionInDays = 730

// Security contact (FISC Practical 25: Incident notification recipient)
param securityContactEmail = '<security-team@example.com>'
param securityContactPhone = '<+81-3-xxxx-xxxx>'

// Application Insights
param appInsightsName = 'appi-fsi-central-prod'

// Archive storage (FISC Practical 26: WORM retention)
param archiveStorageAccountName = 'stfsiauditarchiveprod'

// Common tags
param tags = {
  environment: 'prod'
  managedBy: 'bicep'
  complianceFramework: 'FISC'
  organization: 'fsi'
  costCenter: '<specify-cost-center>'
  owner: '<specify-owner-team>'
}
