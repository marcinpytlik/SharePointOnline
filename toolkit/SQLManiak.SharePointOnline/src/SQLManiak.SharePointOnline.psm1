Set-StrictMode -Version Latest
$script:ToolkitVersion = '0.2.0'
$script:ResultSchemaVersion = 1
. (Join-Path $PSScriptRoot 'Public/Get-SMToolkitInfo.ps1')
. (Join-Path $PSScriptRoot 'Public/New-SMCheckResult.ps1')
. (Join-Path $PSScriptRoot 'Private/Assert-SMConfiguration.ps1')
. (Join-Path $PSScriptRoot 'Public/Import-SMConfiguration.ps1')
. (Join-Path $PSScriptRoot 'Public/Test-SMSiteScope.ps1')
. (Join-Path $PSScriptRoot 'Public/Get-SMProviderPreflight.ps1')
. (Join-Path $PSScriptRoot 'Public/New-SMConnectionPlan.ps1')
Export-ModuleMember -Function Get-SMToolkitInfo,New-SMCheckResult,Import-SMConfiguration,Test-SMSiteScope,Get-SMProviderPreflight,New-SMConnectionPlan
