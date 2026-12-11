#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase05F.ps1')
$root=Split-Path $PSScriptRoot -Parent
$module=Import-Module (Join-Path $root 'governance/HistoricalRepository.psm1') -Force -PassThru
$expected=@('New-SMGRepositoryConnection','Test-SMGRepositoryConnection','Invoke-SMGRepositoryLeaseTransition','Write-SMGRepositoryReport','Write-SMGRepositoryAuditEvent','Get-SMGRepositoryAuditChain','Test-SMGRepositoryAuditChain','Get-SMGRepositoryHistory')
if(@($module.ExportedFunctions.Keys).Count -ne 8 -or @(Compare-Object @($expected | Sort-Object) @($module.ExportedFunctions.Keys | Sort-Object)).Count){throw 'Adapter API mismatch.'}
Write-Host 'PASS Phase05F.5 isolated adapter API: 8/8; no connection opened.'
