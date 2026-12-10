#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase04G.ps1')
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
try{
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Audit.synthetic.json') -Raw
 function Read-AuditFixture {
  $doc=[System.Text.Json.JsonDocument]::Parse($json)
  try{
   foreach($site in $doc.RootElement.EnumerateArray()){
    $events=@(foreach($e in $site.GetProperty('Events').EnumerateArray()){
     @{Id=$e.GetProperty('Id').GetString();Utc=$e.GetProperty('Utc').GetString();Actor=$e.GetProperty('Actor').GetString();Operation=$e.GetProperty('Operation').GetString();Resource=$e.GetProperty('Resource').GetString()}
    })
    @{Url=$site.GetProperty('Url').GetString();Complete=$site.GetProperty('Complete').GetBoolean();LimitReached=$site.GetProperty('LimitReached').GetBoolean();ControlEventId=$site.GetProperty('ControlEventId').GetString();Events=$events}
   }
  }finally{$doc.Dispose()}
 }
 $d=@(Read-AuditFixture)
 $p=@{Configuration=$c;RunId=[guid]::NewGuid();Observations=$d;StartUtc=[datetimeoffset]'2026-12-10T08:00:00Z';EndUtc=[datetimeoffset]'2026-12-10T12:00:00Z'}
 $names=@(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name)
 if($names.Count -ne 28 -or @('Get-SMAuditAnalysis','Get-SMAuditSummary' | Where-Object {$_ -notin $names}).Count){throw 'Unexpected exports.'}
 Write-Host 'PASS Phase04H public exports: 28/28'
 $s=Get-SMAuditSummary @p
 if($s.RawCount -ne 8 -or $s.UniqueCount -ne 6 -or $s.DuplicateCount -ne 2 -or $s.StatusCounts.PASS -ne 1 -or $s.StatusCounts.WARN -ne 2 -or $s.StatusCounts.UNKNOWN -ne 1 -or $s.Completeness -cne 'Partial' -or $s.TenantWide){throw 'Audit fixture mismatch.'}
 Write-Host 'PASS Phase04H deduplication: 8 raw, 6 unique, 2 duplicates'
 Write-Host 'PASS Phase04H synthetic checks: 4 (1 PASS, 2 WARN, 1 UNKNOWN)'
 foreach($case in @('Control','UnknownOperation','MissingSite','Empty','Threshold','Complete')){
  $d=@(Read-AuditFixture);$p.Observations=$d;$p.DeleteWarningCount=1
  switch($case){
   Control {$d[0].ControlEventId='Missing'}
   UnknownOperation {$d[0].Events[0].Operation='FutureOperation'}
   MissingSite {$p.Observations=@($d[0])}
   Empty {$p.Observations=@()}
   Threshold {$p.DeleteWarningCount=2}
   Complete {$d[1].Complete=$true;$d[1].LimitReached=$false}
  }
  $s=Get-SMAuditSummary @p
  switch($case){
   Control {if($s.Sites[0].Checks[0].ReasonCode -cne 'AUDIT_CONTROL_MISSING'){throw 'Missing control not detected.'}}
   UnknownOperation {if($s.Sites[0].UnknownOperationCount -ne 1 -or $s.Sites[0].Complete){throw 'Unknown operation not detected.'}}
   MissingSite {if($s.ObservedCount -ne 1 -or $s.Sites[1].Observed){throw 'Missing site not detected.'}}
   Empty {if($s.ObservedCount -ne 0 -or $s.StatusCounts.UNKNOWN -ne 4){throw 'Empty observation incorrectly classified.'}}
   Threshold {if($s.StatusCounts.PASS -ne 2 -or $s.StatusCounts.UNKNOWN -ne 2){throw 'False negative PASS.'}}
   Complete {if($s.Completeness -cne 'Complete' -or $s.StatusCounts.PASS -ne 2){throw 'Full coverage not recognized.'}}
  }
 }
 Write-Host 'PASS Phase04H coverage and activity cases: 6/6'
 foreach($case in @('Conflict','CrossSite','EndBoundary','Foreign','Flag','Window','BeforeStart','NonUtc','DuplicateSite')){
  $d=@(Read-AuditFixture);$p.Observations=$d;$p.EndUtc=[datetimeoffset]'2026-12-10T12:00:00Z'
  switch($case){
   Conflict {$d[0].Events[3].Actor='LAB-C'}
   CrossSite {$d[1].Events[0].Id=$d[0].Events[0].Id}
   EndBoundary {$d[0].Events[0].Utc='2026-12-10T12:00:00Z'}
   Foreign {$d[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'}
   Flag {$d[0].Complete='true'}
   Window {$p.EndUtc=$p.StartUtc.AddHours(25)}
   BeforeStart {$d[0].Events[0].Utc='2026-12-10T07:59:59Z'}
   NonUtc {$d[0].Events[0].Utc='2026-12-10T09:10:00+01:00'}
   DuplicateSite {$p.Observations=@($d[0],$d[0])}
  }
  $rejected=$false
  try{$null=Get-SMAuditSummary @p}catch{$rejected=$true}
  if(-not $rejected){throw "Invalid audit observation accepted: $case"}
 }
 Write-Host 'PASS Phase04H negative observations: 9/9'
}finally{Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
Write-Host 'PASS Phase04H audit reporting (offline only); tenant runtime NOT RUN.'
