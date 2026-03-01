// ============================================================================
// Management Group Hierarchy Module
// Defines the management group hierarchy for Azure Landing Zones for financial institutions
// FISC Control 20: Establishing cloud governance structure
// ============================================================================

targetScope = 'tenant'

metadata fiscReference = {
  standard: 'FISC Security Guidelines 13th Edition'
  controls: [
    'Control 20: Governance for cloud service usage'
    'Control 21: Management structure for cloud service usage'
  ]
  description: 'Builds a management group hierarchy for financial institutions and establishes a governance structure'
}

// ============================================================================
// Parameters
// ============================================================================

@description('Organization prefix (e.g., fsi)')
param organizationPrefix string

@description('Parent management group ID')
param parentManagementGroupId string

// ============================================================================
// Variables
// ============================================================================

// Management group name definitions
var managementGroups = {
  root: {
    name: '${organizationPrefix}-root'
    displayName: '${organizationPrefix}-root (Financial Institution Root)'
  }
  platform: {
    name: '${organizationPrefix}-platform'
    displayName: '${organizationPrefix}-platform (Platform)'
  }
  connectivity: {
    name: '${organizationPrefix}-connectivity'
    displayName: '${organizationPrefix}-connectivity (Networking)'
  }
  identity: {
    name: '${organizationPrefix}-identity'
    displayName: '${organizationPrefix}-identity (Identity Management)'
  }
  management: {
    name: '${organizationPrefix}-management'
    displayName: '${organizationPrefix}-management (Management)'
  }
  workloads: {
    name: '${organizationPrefix}-workloads'
    displayName: '${organizationPrefix}-workloads (Workloads)'
  }
  tier1: {
    name: '${organizationPrefix}-tier1'
    displayName: '${organizationPrefix}-tier1 (Tier1: Core Banking & Payment Systems)'
  }
  tier2: {
    name: '${organizationPrefix}-tier2'
    displayName: '${organizationPrefix}-tier2 (Tier2: Channel & Information Systems)'
  }
  tier3: {
    name: '${organizationPrefix}-tier3'
    displayName: '${organizationPrefix}-tier3 (Tier3: Development & Testing)'
  }
  sandbox: {
    name: '${organizationPrefix}-sandbox'
    displayName: '${organizationPrefix}-sandbox (Sandbox)'
  }
}

// ============================================================================
// Resources: Management Group Hierarchy
// ============================================================================

// Level 1: Root Management Group
resource mgRoot 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: managementGroups.root.name
  properties: {
    displayName: managementGroups.root.displayName
    details: {
      parent: {
        id: tenantResourceId('Microsoft.Management/managementGroups', parentManagementGroupId)
      }
    }
  }
}

// Level 2: Platform Management Group
resource mgPlatform 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: managementGroups.platform.name
  properties: {
    displayName: managementGroups.platform.displayName
    details: {
      parent: {
        id: mgRoot.id
      }
    }
  }
}

// Level 2: Workloads Management Group
resource mgWorkloads 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: managementGroups.workloads.name
  properties: {
    displayName: managementGroups.workloads.displayName
    details: {
      parent: {
        id: mgRoot.id
      }
    }
  }
}

// Level 2: Sandbox Management Group
resource mgSandbox 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: managementGroups.sandbox.name
  properties: {
    displayName: managementGroups.sandbox.displayName
    details: {
      parent: {
        id: mgRoot.id
      }
    }
  }
}

// Level 3: Connectivity Management Group (under Platform)
resource mgConnectivity 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: managementGroups.connectivity.name
  properties: {
    displayName: managementGroups.connectivity.displayName
    details: {
      parent: {
        id: mgPlatform.id
      }
    }
  }
}

// Level 3: Identity Management Group (under Platform)
resource mgIdentity 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: managementGroups.identity.name
  properties: {
    displayName: managementGroups.identity.displayName
    details: {
      parent: {
        id: mgPlatform.id
      }
    }
  }
}

// Level 3: Management Group (under Platform)
resource mgManagement 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: managementGroups.management.name
  properties: {
    displayName: managementGroups.management.displayName
    details: {
      parent: {
        id: mgPlatform.id
      }
    }
  }
}

// Level 3: Tier1 Management Group (under Workloads) - Core Banking & Payment Systems
resource mgTier1 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: managementGroups.tier1.name
  properties: {
    displayName: managementGroups.tier1.displayName
    details: {
      parent: {
        id: mgWorkloads.id
      }
    }
  }
}

// Level 3: Tier2 Management Group (under Workloads) - Channel & Information Systems
resource mgTier2 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: managementGroups.tier2.name
  properties: {
    displayName: managementGroups.tier2.displayName
    details: {
      parent: {
        id: mgWorkloads.id
      }
    }
  }
}

// Level 3: Tier3 Management Group (under Workloads) - Development & Testing
resource mgTier3 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: managementGroups.tier3.name
  properties: {
    displayName: managementGroups.tier3.displayName
    details: {
      parent: {
        id: mgWorkloads.id
      }
    }
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('Root management group resource ID')
output rootManagementGroupId string = mgRoot.id

@description('Platform management group resource ID')
output platformManagementGroupId string = mgPlatform.id

@description('Connectivity management group resource ID')
output connectivityManagementGroupId string = mgConnectivity.id

@description('Identity management group resource ID')
output identityManagementGroupId string = mgIdentity.id

@description('Management management group resource ID')
output managementManagementGroupId string = mgManagement.id

@description('Workloads management group resource ID')
output workloadsManagementGroupId string = mgWorkloads.id

@description('Tier1 management group resource ID')
output tier1ManagementGroupId string = mgTier1.id

@description('Tier2 management group resource ID')
output tier2ManagementGroupId string = mgTier2.id

@description('Tier3 management group resource ID')
output tier3ManagementGroupId string = mgTier3.id

@description('Sandbox management group resource ID')
output sandboxManagementGroupId string = mgSandbox.id

@description('Root management group name')
output rootManagementGroupName string = mgRoot.name
