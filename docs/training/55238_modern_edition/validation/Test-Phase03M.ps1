#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase03Regression.ps1')
& (Join-Path $PSScriptRoot 'Test-Phase03L.ps1')
$root=Split-Path $PSScriptRoot -Parent
$dir=Join-Path $root 'student/labs'
$names=@('LAB00_Preflight','LAB01_Microsoft365_Administration','LAB02_Sites_Hubs_Permissions','LAB03_UserProfiles_OneDrive','LAB04_DataIntegration_Automation','LAB05_Taxonomy_ManagedMetadata','LAB06_MicrosoftSearch','LAB07_SPFx_AppManagement','LAB08_Purview_InformationGovernance','LAB09_OperationalAdministration','CAPSTONE_EnterpriseITPortal')
foreach($name in $names){
 $raw=Get-Content -LiteralPath (Join-Path $dir ($name+'.md')) -Raw
 $marker='## Instrukcja wykonawcza krok po kroku – Phase 03M'
 $idx=$raw.IndexOf($marker,[StringComparison]::Ordinal)
 if($idx -lt 0){throw "Missing manual: $name"}
 $manual=$raw.Substring($idx)
 if([regex]::Matches($manual,'(?m)^### Exercise \d+').Count -lt 2 -or [regex]::Matches($manual,'(?m)^\d+\. ').Count -lt 8 -or [regex]::Matches($manual,'(?m)^\*\*Expected result:\*\*').Count -lt 2 -or $manual -notmatch 'Runtime NOT RUN' -or $manual -notmatch 'cleanup|zakończ|Rollback'){throw "Incomplete manual: $name"}
 Write-Host "PASS Phase03M manual: $name"
}
Write-Host 'PASS Phase03M manuals: 11/11; structural checks only; runtime NOT RUN.'
