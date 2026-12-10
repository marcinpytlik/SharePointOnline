#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase04B.ps1')
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
try {
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Inventory.complete.json') -Raw
 $rows=@(ConvertFrom-Json -InputObject $json -AsHashtable)
 $run=[guid]::NewGuid()
 $names=@(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name | Sort-Object)
 if(@('ConvertTo-SMSiteRecord','Get-SMProviderPreflight','Get-SMSiteInventory','Get-SMSiteInventorySummary','Get-SMTenantInventory','Get-SMToolkitInfo','Import-SMConfiguration','New-SMCheckResult','New-SMConnectionPlan','Test-SMSiteScope' | Where-Object { $_ -notin $names }).Count -ne 0){throw 'Unexpected exports.'}
 Write-Host 'PASS Phase04C required public exports: 10/10'
 $i=Get-SMSiteInventory -Configuration $c -RunId $run -Observations $rows
 if($i.Completeness -cne 'Complete' -or $i.ObservedCount -ne 2 -or $i.Records[0].StorageUsedPercent -ne 40 -or $i.Records[1].StorageUsedPercent -ne 90 -or $i.Check.Status -cne 'PASS'){throw 'Inventory mismatch.'}
 $s=Get-SMSiteInventorySummary -Configuration $c -RunId $run -Observations $rows
 if($s.KnownStorageUsageMB -ne 26624 -or $s.KnownStorageQuotaMB -ne 40960 -or $s.ByTemplate.Count -ne 2 -or $s.KnownUsageCount -ne 2){throw 'Summary mismatch.'}
 Write-Host 'PASS Phase04C normalization and aggregation: 2 sites'
 foreach($case in @('Missing','Empty','NullQuota','ZeroQuota','UnknownLock')){
  $data=@(ConvertFrom-Json -InputObject $json -AsHashtable)
  switch($case){
   Missing {$data=@($data[0])}
   Empty {$data=@()}
   NullQuota {$data[0].StorageQuotaMB=$null}
   ZeroQuota {$data[0].StorageQuotaMB=0}
   UnknownLock {$data[0].LockState='FutureState'}
  }
  $partial=Get-SMSiteInventory -Configuration $c -RunId $run -Observations $data
  if($partial.Completeness -cne 'Partial' -or $partial.Check.Status -cne 'UNKNOWN'){throw "False completeness: $case"}
 }
 Write-Host 'PASS Phase04C partial inventory: 5/5'
 foreach($case in @('Duplicate','Foreign','MissingField','Negative','String','Fraction')){
  $data=@(ConvertFrom-Json -InputObject $json -AsHashtable)
  switch($case){
   Duplicate {$data=@($data[0],$data[0])}
   Foreign {$data[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'}
   MissingField {$data[0].Remove('Template')}
   Negative {$data[0].StorageUsageMB=-1}
   String {$data[0].StorageUsageMB='100'}
   Fraction {$data[0].StorageUsageMB=1.5}
  }
  $rejected=$false
  try{$null=Get-SMSiteInventory -Configuration $c -RunId $run -Observations $data}catch{$rejected=$true}
  if(-not $rejected){throw "Invalid inventory accepted: $case"}
 }
 Write-Host 'PASS Phase04C negative observations: 6/6'
 $t=Get-SMTenantInventory -Configuration $c -RunId $run -Observations $rows
 if($t.TenantWide -ne $false -or $t.TenantInventoryStatus -cne 'NOT RUN' -or $t.Check.Status -cne 'NOT RUN'){throw 'False tenant discovery claim.'}
 Write-Host 'PASS Phase04C tenant-wide gate: NOT RUN'
}finally{Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
Write-Host 'PASS Phase04C inventory foundation (offline only); tenant runtime NOT RUN.'
