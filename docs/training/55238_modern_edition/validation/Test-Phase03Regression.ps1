#Requires -Version 5.1
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'Test-Phase02Syntax.ps1')
& (Join-Path $PSScriptRoot 'Test-Phase03A.ps1')
$root = Split-Path $PSScriptRoot -Parent
$student = Join-Path $root 'student'
$required = @('labs/LAB01_Microsoft365_Administration.md','scenarios/LAB01_Offline.md','data/LAB01_ServiceHealth.csv','data/LAB01_SiteInventory.csv')
foreach ($p in $required) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB01 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $required[0]) -Raw -Encoding UTF8
foreach ($marker in @('30 min','Get-M01ServiceHealth.ps1','Get-M01SiteInventory.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB01 marker: $marker" }
}
$health = @(Import-Csv -LiteralPath (Join-Path $student $required[2]))
if ($health.Count -ne 3 -or ($health[0].PSObject.Properties.Name -join ',') -ne 'Service,Status' -or ($health.Service -join '|') -ne 'Exchange Online|Microsoft Teams|SharePoint Online' -or @($health | Where-Object Status -ne 'serviceOperational').Count -ne 0) { throw 'Invalid LAB01 health fixture.' }
$inv = @(Import-Csv -LiteralPath (Join-Path $student $required[3]))
if ($inv.Count -ne 3 -or ($inv[0].PSObject.Properties.Name -join ',') -ne 'Template,SiteCount,StorageUsageMB' -or ($inv.Template -join '|') -ne 'GROUP#0|SITEPAGEPUBLISHING#0|STS#3' -or ($inv.SiteCount -join ',') -ne '8,3,4' -or ($inv.StorageUsageMB -join ',') -ne '40960,6144,8192') { throw 'Invalid LAB01 inventory fixture.' }
if (($inv | Measure-Object SiteCount -Sum).Sum -ne 15 -or ($inv | Measure-Object StorageUsageMB -Sum).Sum -ne 55296) { throw 'Invalid LAB01 fixture totals.' }
foreach ($name in @('Test-Phase03A.ps1','Test-Phase03Regression.ps1')) {
 $tokens = $null; $errors = $null
 [void][System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot $name),[ref]$tokens,[ref]$errors)
 if ($errors.Count) { throw "Validation parser failed: $name" }
}
Write-Host 'PASS LAB01 files: 4/4'
Write-Host 'PASS LAB01 fixture schemas and values'
Write-Host 'PASS Student Edition regression: LAB00-LAB01; runtime not assessed.'
