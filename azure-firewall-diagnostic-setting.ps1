<#
.SYNOPSIS
Creates a diagnostic setting for Azure Firewall and sends logs to Log Analytics.

.DESCRIPTION
This script configures Azure Firewall to stream diagnostic logs
(Application Rule, Network Rule, DNS Proxy logs) to a specified
Log Analytics Workspace for monitoring and Sentinel ingestion.

.REQUIREMENTS
- Azure CLI installed
- Logged into Azure (az login)
- Contributor or higher permissions on the firewall resource

.AUTHOR
<jayymmanuel>

.DATE
<27/02/2026>
#>

# ===============================
# ====== USER VARIABLES =========
# ===============================

$SubscriptionId = "<SUBSCRIPTION_ID>"
$ResourceGroup = "<RESOURCE_GROUP_NAME>"
$FirewallName = "<AZURE_FIREWALL_NAME>"
$WorkspaceName = "<LOG_ANALYTICS_WORKSPACE_NAME>"
$DiagnosticName = "diag-azfw-to-law"

# ===============================
# ====== RESOURCE IDS ===========
# ===============================

$FirewallResourceId = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/azureFirewalls/$FirewallName"

$WorkspaceResourceId = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.OperationalInsights/workspaces/$WorkspaceName"

# ===============================
# ===== CREATE DIAGNOSTIC =======
# ===============================

az monitor diagnostic-settings create `
    --name $DiagnosticName `
    --resource $FirewallResourceId `
    --workspace $WorkspaceResourceId `
    --logs '[{"category":"AzureFirewallApplicationRule","enabled":true},
             {"category":"AzureFirewallNetworkRule","enabled":true},
             {"category":"AzureFirewallDnsProxy","enabled":true}]'

Write-Host "Diagnostic setting created successfully." -ForegroundColor Green

# ===============================
# ===== VERIFICATION ============
# ===============================

az monitor diagnostic-settings list `
    --resource $FirewallResourceId `
    --output table