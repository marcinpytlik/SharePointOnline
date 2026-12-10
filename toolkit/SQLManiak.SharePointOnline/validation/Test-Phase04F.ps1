#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase04E.ps1')
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
try{
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Metadata.synthetic.json') -Raw
 $d=ConvertFrom-Json -InputObject $json -AsHashtable
 $p=@{Configuration=$c;Snapshot=$d}
 $names=@(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name)
 if($names.Count -ne 23 -or @('Get-SMTaxonomyInventory','Get-SMFieldInventory','Get-SMContentTypeInventory','Get-SMMetadataDependencies','Get-SMMetadataDrift','Get-SMMetadataSummary' | Where-Object {$_ -notin $names}).Count){throw 'Unexpected exports.'}
 Write-Host 'PASS Phase04F public exports: 23/23'
 if((Get-SMTaxonomyInventory @p).TermSets.Count -ne 1 -or @(Get-SMFieldInventory @p).Count -ne 4 -or @(Get-SMContentTypeInventory @p).Count -ne 2){throw 'Inventory mismatch.'}
 Write-Host 'PASS Phase04F inventories: 1 term set, 4 fields, 2 content types'
 $s=Get-SMMetadataSummary @p -RunId ([guid]::NewGuid())
 if($s.Dependencies.Count -ne 8 -or $s.Drift.Count -ne 6 -or $s.StatusCounts.PASS -ne 14 -or $s.StatusCounts.WARN -ne 1 -or $s.Completeness -cne 'Complete' -or $s.TenantWide){throw 'Metadata summary mismatch.'}
 Write-Host 'PASS Phase04F dependencies and drift: 15 checks (14 PASS, 1 WARN)'
 foreach($case in @('MissingTermSet','IncompleteTaxonomy','MissingField','MissingSite','IncompleteBaseline','NullBinding')){
  $d=ConvertFrom-Json -InputObject $json -AsHashtable;$p.Snapshot=$d
  switch($case){
   MissingTermSet {$d.TermSets=@();$expected='FAIL'}
   IncompleteTaxonomy {$d.TermSets=@();$d.TaxonomyComplete=$false;$expected='UNKNOWN'}
   MissingField {$d.Sites[0].Fields=@($d.Sites[0].Fields[0]);$expected='FAIL'}
   MissingSite {$d.Sites=@($d.Sites[0]);$expected='UNKNOWN'}
   IncompleteBaseline {$d.BaselineComplete=$false;$expected='UNKNOWN'}
   NullBinding {$d.Sites[0].Fields[0].TermSetId=$null;$expected='UNKNOWN'}
  }
  $s=Get-SMMetadataSummary @p -RunId ([guid]::NewGuid())
  if($s.StatusCounts[$expected] -lt 1){throw "Missing expected finding: $case"}
  if($expected -eq 'UNKNOWN' -and $s.CoverageCheck.Status -cne 'UNKNOWN'){throw "False coverage: $case"}
 }
 Write-Host 'PASS Phase04F dependency and coverage cases: 6/6'
 foreach($case in @('Duplicate','Foreign','Guid','Flag','CT','Binding')){
  $d=ConvertFrom-Json -InputObject $json -AsHashtable;$p.Snapshot=$d
  switch($case){
   Duplicate {$d.Sites[0].Fields=@($d.Sites[0].Fields[0],$d.Sites[0].Fields[0])}
   Foreign {$d.Sites[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'}
   Guid {$d.TermSets[0].Id='bad'}
   Flag {$d.Sites[0].Complete='true'}
   CT {$d.Sites[0].ContentTypes[0].Id='bad'}
   Binding {$d.Sites[0].Fields[1].TermSetId=$d.TermSets[0].Id}
  }
  $rejected=$false
  try{$null=Get-SMMetadataSummary @p -RunId ([guid]::NewGuid())}catch{$rejected=$true}
  if(-not $rejected){throw "Invalid metadata accepted: $case"}
 }
 Write-Host 'PASS Phase04F negative snapshots: 6/6'
}finally{Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
Write-Host 'PASS Phase04F metadata (offline only); tenant runtime NOT RUN.'
