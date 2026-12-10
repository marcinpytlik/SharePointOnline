Set-StrictMode -Version Latest
$script:ToolkitVersion = '0.5.0'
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
. (Join-Path $PSScriptRoot 'Public/ConvertTo-SMPermissionRecord.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMPermissionsAnalysis.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMSecuritySummary.ps1')
. (Join-Path $PSScriptRoot 'Private/ConvertTo-SMStorageSample.ps1')
. (Join-Path $PSScriptRoot 'Private/Get-SMStorageSeries.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMStorageAnalysis.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMStorageGrowth.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMStorageForecast.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMStorageSummary.ps1')
Export-ModuleMember -Function Get-SMToolkitInfo,New-SMCheckResult,Import-SMConfiguration,Test-SMSiteScope,Get-SMProviderPreflight,New-SMConnectionPlan,ConvertTo-SMSiteRecord,Get-SMSiteInventory,Get-SMSiteInventorySummary,Get-SMTenantInventory,ConvertTo-SMPermissionRecord,Get-SMPermissionsAnalysis,Get-SMSecuritySummary,Get-SMStorageAnalysis,Get-SMStorageGrowth,Get-SMStorageForecast,Get-SMStorageSummary
