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
$lab02 = @('labs/LAB02_Sites_Hubs_Permissions.md','scenarios/LAB02_Offline.md','data/LAB02_AccessMatrix.csv','data/LAB02_SharingCases.csv')
foreach ($p in $lab02) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB02 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $lab02[0]) -Raw -Encoding UTF8
foreach ($marker in @('55 min','Get-M02SitePolicy.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB02 marker: $marker" }
}
$matrix = @(Import-Csv -LiteralPath (Join-Path $student $lab02[2]))
if ($matrix.Count -ne 18 -or ($matrix[0].PSObject.Properties.Name -join ',') -ne 'Phase,Resource,Actor,Expected') { throw 'Invalid LAB02 access matrix schema.' }
foreach ($phase in @('Before','After','Rollback')) {
 foreach ($resource in @('HR','ACL-Site','ACL-Document')) {
  foreach ($actor in @('A','B')) {
   $rows = @($matrix | Where-Object { $_.Phase -ceq $phase -and $_.Resource -ceq $resource -and $_.Actor -ceq $actor })
   $expected = if ($actor -eq 'B' -and ($resource -eq 'HR' -or ($phase -eq 'After' -and $resource -eq 'ACL-Document'))) { 'DENY' } else { 'ALLOW' }
   if ($rows.Count -ne 1 -or $rows[0].Expected -cne $expected) { throw "Invalid LAB02 access matrix: $phase/$resource/$actor" }
  }
 }
}
$sharing = @(Import-Csv -LiteralPath (Join-Path $student $lab02[3]))
if ($sharing.Count -ne 4 -or ($sharing[0].PSObject.Properties.Name -join ',') -ne 'CaseId,TenantSharingCapability,SiteSharingCapability') { throw 'Invalid LAB02 sharing schema.' }
$expectedSharing = @(
 'S01|ExternalUserAndGuestSharing|ExternalUserSharingOnly',
 'S02|ExternalUserSharingOnly|Disabled',
 'S03|ExistingExternalUserSharingOnly|ExistingExternalUserSharingOnly',
 'S04|Disabled|Disabled'
)
for ($i=0; $i -lt $sharing.Count; $i++) {
 $row = $sharing[$i]
 if (('{0}|{1}|{2}' -f $row.CaseId,$row.TenantSharingCapability,$row.SiteSharingCapability) -cne $expectedSharing[$i]) { throw "Invalid LAB02 sharing case: $i" }
}
Write-Host 'PASS LAB02 files: 4/4'
Write-Host 'PASS LAB02 access matrix: 18/18'
Write-Host 'PASS LAB02 sharing cases: 4/4'
$lab03 = @('labs/LAB03_UserProfiles_OneDrive.md','scenarios/LAB03_Offline.md','scenarios/LAB03_Offboarding.md','data/LAB03_OneDriveStorage.csv','data/LAB03_AccessMatrix.csv')
foreach ($p in $lab03) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB03 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $lab03[0]) -Raw -Encoding UTF8
foreach ($marker in @('35 min','Get-M03OneDriveStorage.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB03 marker: $marker" }
}
$offboarding = Get-Content -LiteralPath (Join-Path $student $lab03[2]) -Raw -Encoding UTF8
foreach ($id in @('O01','O02','O03')) {
 if (-not $offboarding.Contains($id)) { throw "Missing offboarding case: $id" }
}
$storage = @(Import-Csv -LiteralPath (Join-Path $student $lab03[3]))
if ($storage.Count -ne 3 -or ($storage[0].PSObject.Properties.Name -join ',') -cne 'Report Refresh Date,Site Type,Storage Used (Byte),Report Date,Report Period') { throw 'Invalid LAB03 storage schema.' }
$dates = @('2026-12-06','2026-12-07','2026-12-08')
$expectedBytes = @(107374182400L,110058536960L,112742891520L)
$expectedGiB = @(100,102.5,105)
for ($i=0; $i -lt $storage.Count; $i++) {
 $row = $storage[$i]
 $bytes = 0L
 if (-not [long]::TryParse([string]$row.'Storage Used (Byte)', [ref]$bytes) -or $bytes -ne $expectedBytes[$i] -or $row.'Report Date' -cne $dates[$i] -or $row.'Report Refresh Date' -cne '2026-12-09' -or $row.'Site Type' -cne 'All' -or $row.'Report Period' -cne '30' -or [math]::Round($bytes / 1GB,3) -ne $expectedGiB[$i]) { throw "Invalid LAB03 storage observation: $i" }
}
$access = @(Import-Csv -LiteralPath (Join-Path $student $lab03[4]))
if ($access.Count -ne 10 -or ($access[0].PSObject.Properties.Name -join ',') -cne 'Phase,Resource,Actor,Expected') { throw 'Invalid LAB03 access schema.' }
$expectedAccess = @(
 'Prepared|TargetedLink|A|VISIBLE',
 'Prepared|TargetedLink|B|HIDDEN',
 'Prepared|TargetPage|A|ALLOW',
 'Prepared|TargetPage|B|ALLOW',
 'Before|OneDriveFile|A|ALLOW',
 'Before|OneDriveFile|B|DENY',
 'Shared|OneDriveFile|A|ALLOW',
 'Shared|OneDriveFile|B|ALLOW',
 'Rollback|OneDriveFile|A|ALLOW',
 'Rollback|OneDriveFile|B|DENY'
)
$actualAccess = @($access | ForEach-Object { '{0}|{1}|{2}|{3}' -f $_.Phase,$_.Resource,$_.Actor,$_.Expected })
if (($actualAccess -join ';') -cne ($expectedAccess -join ';')) { throw 'Invalid LAB03 access observations.' }
Write-Host 'PASS LAB03 files: 5/5'
Write-Host 'PASS LAB03 storage observations: 3/3'
Write-Host 'PASS LAB03 access matrix: 10/10'
Write-Host 'PASS LAB03 offboarding cases: 3/3'
Write-Host 'PASS Student Edition regression: LAB00-LAB03; runtime not assessed.'
