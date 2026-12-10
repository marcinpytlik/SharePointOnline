Set-StrictMode -Version Latest
$script:ToolkitVersion = '0.3.0'
$script:ResultSchemaVersion = 1
. (Join-Path $PSScriptRoot 'Public/Get-SMToolkitInfo.ps1')
. (Join-Path $PSScriptRoot 'Public/New-SMCheckResult.ps1')
. (Join-Path $PSScriptRoot 'Private/Assert-SMConfiguration.ps1')
. (Join-Path $PSScriptRoot 'Public/Import-SMConfiguration.ps1')
. (Join-Path $PSScriptRoot 'Public/Test-SMSiteScope.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMProviderPreflight.ps1')
. (Join-Path $PSScriptRoot 'Public/New-SMConnectionPlan.ps1')
. (Join-Path $PSScriptRoot 'Public/ConvertTo-SMSiteRecord.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMSiteInventory.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMSiteInventorySummary.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMTenantInventory.ps1')
Export-ModuleMember -Function Get-SMToolkitInfo,New-SMCheckResult,Import-SMConfiguration,Test-SMSiteScope,Get-SMProviderPreflight,New-SMConnectionPlan,ConvertTo-SMSiteRecord,Get-SMSiteInventory,Get-SMSiteInventorySummary,Get-SMTenantInventory
