Set-StrictMode -Version Latest
$script:ToolkitVersion = '0.1.0'
$script:ResultSchemaVersion = 1
. (Join-Path $PSScriptRoot 'Public/Get-SMToolkitInfo.ps1')
. (Join-Path $PSScriptRoot 'Public/New-SMCheckResult.ps1')
Export-ModuleMember -Function Get-SMToolkitInfo,New-SMCheckResult
