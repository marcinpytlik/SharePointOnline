#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase04I.ps1')
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
try{
 . (Join-Path $root 'tests/DailyHealthCheck.Fixture.ps1')
 $config=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $e=Read-SMDhcEvidence $root
 $p=@{Configuration=$config;RunId=[guid]::NewGuid();Evidence=$e;AsOfUtc=[datetimeoffset]'2026-12-10T12:00:00Z';AuditStartUtc=[datetimeoffset]'2026-12-10T08:00:00Z';AuditEndUtc=[datetimeoffset]'2026-12-10T12:00:00Z'}
 $names=@(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name)
 if($names.Count -ne 31 -or 'Invoke-SMDailyHealthCheck' -notin $names){throw 'Unexpected exports.'}
 Write-Host 'PASS Phase04J public exports: 31/31'
 $s=Invoke-SMDailyHealthCheck @p
 if($s.Sections.Count -ne 7 -or $s.Checks.Count -ne 58 -or $s.StatusCounts.PASS -ne 37 -or $s.StatusCounts.WARN -ne 14 -or $s.StatusCounts.FAIL -ne 3 -or $s.StatusCounts.UNKNOWN -ne 4 -or $s.Execution -cne 'Complete' -or $s.Completeness -cne 'Partial' -or $s.OverallStatus -cne 'FAIL' -or $s.RuntimeEnabled){throw 'Integrated fixture mismatch.'}
 Write-Host 'PASS Phase04J integration: 7 sections, 58 checks (37 PASS, 14 WARN, 3 FAIL, 4 UNKNOWN)'
 if(@($s.Checks | Where-Object RunId -ne $p.RunId.ToString('D')).Count -or @($s.Checks.CheckId | Sort-Object -Unique).Count -ne 58){throw 'Invalid RunId or duplicate check ID.'}
 Write-Host 'PASS Phase04J common RunId and unique check IDs'
 $e.Security[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'
 $s=Invoke-SMDailyHealthCheck @p
 if($s.Sections[1].Execution -cne 'Error' -or $s.Sections[1].Checks[0].ReasonCode -cne 'SECTION_EXECUTION_ERROR' -or $s.Sections[6].Execution -cne 'Completed' -or $s.Execution -cne 'Partial' -or $s.OverallStatus -cne 'FAIL'){throw 'Error isolation failed.'}
 Write-Host 'PASS Phase04J section error isolation'
 $e=Read-SMDhcEvidence $root;$p.Evidence=$e;$e.Remove('Audit')
 $s=Invoke-SMDailyHealthCheck @p
 if($s.Sections[5].Execution -cne 'NotRun' -or $s.StatusCounts['NOT RUN'] -ne 1){throw 'Missing section not detected.'}
 $p.Evidence=@{}
 $s=Invoke-SMDailyHealthCheck @p
 if($s.StatusCounts['NOT RUN'] -ne 7 -or $s.OverallStatus -cne 'UNKNOWN'){throw 'False overall PASS.'}
 $e=Read-SMDhcEvidence $root;$p.Evidence=$e;$e.Inventory=@()
 $s=Invoke-SMDailyHealthCheck @p
 if($s.Sections[0].Execution -cne 'Completed' -or $s.Sections[0].Checks[0].Status -cne 'UNKNOWN'){throw 'Empty observation confused with missing input.'}
 Write-Host 'PASS Phase04J missing and empty evidence: 3/3'
 foreach($kind in @('Key','Run','Window')){
  $p.Evidence=Read-SMDhcEvidence $root;$p.RunId=[guid]::NewGuid();$p.AuditEndUtc=$p.AsOfUtc
  switch($kind){Key {$p.Evidence['Unexpected']=@()} Run {$p.RunId=[guid]::Empty} Window {$p.AuditEndUtc=$p.AsOfUtc.AddHours(1)}}
  $rejected=$false
  try{$null=Invoke-SMDailyHealthCheck @p}catch{$rejected=$true}
  if(-not $rejected){throw "Invalid global input accepted: $kind"}
 }
 Write-Host 'PASS Phase04J negative global inputs: 3/3'
}finally{Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
Write-Host 'PASS Phase04J daily health check (offline only); tenant runtime NOT RUN.'
