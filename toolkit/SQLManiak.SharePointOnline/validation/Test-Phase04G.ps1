#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase04F.ps1')
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
try{
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Search.synthetic.json') -Raw
 $d=@(ConvertFrom-Json -InputObject $json -AsHashtable)
 $p=@{Configuration=$c;Observations=$d;RunId=[guid]::NewGuid()}
 $names=@(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name)
 if($names.Count -ne 26 -or @('Get-SMSearchSchemaAnalysis','Get-SMSearchDiagnostics','Get-SMSearchSummary' | Where-Object {$_ -notin $names}).Count){throw 'Unexpected exports.'}
 Write-Host 'PASS Phase04G public exports: 26/26'
 $s=Get-SMSearchSummary @p
 if($s.Checks.Count -ne 11 -or $s.StatusCounts.PASS -ne 8 -or $s.StatusCounts.WARN -ne 1 -or $s.StatusCounts.UNKNOWN -ne 2 -or $s.Completeness -cne 'Partial' -or $s.TenantWide){throw 'Search fixture mismatch.'}
 Write-Host 'PASS Phase04G synthetic checks: 11 (8 PASS, 1 WARN, 2 UNKNOWN)'
 $d[1].Probes[2].PropertyQuery='FOUND'
 $s=Get-SMSearchSummary @p
 if($s.StatusCounts.PASS -ne 11 -or $s.Completeness -cne 'Complete'){throw 'Positive controls not recognized.'}
 Write-Host 'PASS Phase04G complete controlled matrix'
 foreach($case in @('Leak','Truncated','PublicControl','Filename','Mapping','MissingSite','Empty')){
  $d=@(ConvertFrom-Json -InputObject $json -AsHashtable);$p.Observations=$d
  switch($case){
   Leak {$d[0].Probes[3].FileQuery='FOUND';$d[0].Probes[3].Complete=$false;$expected='SEARCH_RESULT_WITH_DIRECT_DENIAL'}
   Truncated {$d[0].Probes[3].Complete=$false;$expected='PROBE_EVIDENCE_INCOMPLETE'}
   PublicControl {$d[0].Probes[1].FileQuery='NOT_FOUND';$expected='POSITIVE_CONTROL_MISSING'}
   Filename {$d[0].Probes[0].FileQuery='NOT_FOUND';$expected='CHECK_INDEX_QUERY_AND_SCOPE'}
   Mapping {$d[0].Schema[0].Mapped=$false;$expected='MAPPING_OR_QUERYABILITY_DISABLED'}
   MissingSite {$p.Observations=@($d[0]);$expected='SEARCH_EVIDENCE_INCOMPLETE'}
   Empty {$p.Observations=@();$expected='SEARCH_EVIDENCE_INCOMPLETE'}
  }
  $s=Get-SMSearchSummary @p
  if($expected -notin @($s.Checks | ForEach-Object {$_.ReasonCode})){throw "Missing diagnosis: $case"}
 }
 Write-Host 'PASS Phase04G diagnostic cases: 7/7'
 foreach($case in @('Foreign','Duplicate','State','Contract','Flag')){
  $d=@(ConvertFrom-Json -InputObject $json -AsHashtable);$p.Observations=$d
  switch($case){
   Foreign {$d[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'}
   Duplicate {$d[0].Probes=@($d[0].Probes[0],$d[0].Probes[0])}
   State {$d[0].Probes[0].Direct='ERROR'}
   Contract {$d[0].Probes[3].ExpectedAccess='ALLOW'}
   Flag {$d[0].Schema[0].Mapped='true'}
  }
  $rejected=$false
  try{$null=Get-SMSearchSummary @p}catch{$rejected=$true}
  if(-not $rejected){throw "Invalid search observation accepted: $case"}
 }
 Write-Host 'PASS Phase04G negative observations: 5/5'
}finally{Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
Write-Host 'PASS Phase04G search diagnostics (offline only); tenant runtime NOT RUN.'
