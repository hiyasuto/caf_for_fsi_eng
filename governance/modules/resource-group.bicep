// ============================================================================
// Resource Group Creation Module (Helper)
// ============================================================================

targetScope = 'subscription'

@description('Resource group name')
param resourceGroupName string

@description('Deployment region')
param location string

@description('Tags applied to resources')
param tags object = {}

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
  tags: tags
}

@description('Resource group resource ID')
output resourceGroupId string = rg.id

@description('Resource group name')
output resourceGroupName string = rg.name
