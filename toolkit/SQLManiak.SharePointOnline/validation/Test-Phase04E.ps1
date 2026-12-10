#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase04D.ps1')
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
try{
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Storage.history.json') -Raw
 function Read-History {
  $doc=[System.Text.Json.JsonDocument]::Parse($json)
  try{
   foreach($row in $doc.RootElement.EnumerateArray()){
    @{Url=$row.GetProperty('Url').GetString();CapturedUtc=$row.GetProperty('CapturedUtc').GetString();StorageUsageMB=$row.GetProperty('StorageUsageMB').GetInt64();StorageQuotaMB=$row.GetProperty('StorageQuotaMB').GetInt64()}
   }
  }finally{$doc.Dispose()}
 }
 $d=@(Read-History)
 $p=@{Configuration=$c;RunId=[guid]::NewGuid();Observations=$d;AsOfUtc=[datetimeoffset]'2026-12-10T08:00:00Z'}
 $names=@(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name | Sort-Object)
 if($names.Count -ne 17 -or @('Get-SMStorageAnalysis','Get-SMStorageGrowth','Get-SMStorageForecast','Get-SMStorageSummary' | Where-Object {$_ -notin $names}).Count){throw 'Unexpected exports.'}
 Write-Host 'PASS Phase04E public exports: 17/17'
 $a=@(Get-SMStorageAnalysis @p);$s=Get-SMStorageSummary @p
 if($a[0].UsedPercent -ne 40 -or $a[1].UsedPercent -ne 90 -or $a[0].Check.Status -cne 'PASS' -or $a[1].Check.Status -cne 'FAIL' -or $s.KnownUsageMB -ne 26624 -or $s.KnownQuotaMB -ne 40960){throw 'Capacity mismatch.'}
 Write-Host 'PASS Phase04E capacity and summary: 2 sites'
 foreach($case in @(@{v=15999;s='PASS'},@{v=16000;s='WARN'},@{v=17999;s='WARN'},@{v=18000;s='FAIL'},@{v=20000;s='FAIL'},@{v=21000;s='FAIL'})){
  $d=@(Read-History);$d[3].StorageQuotaMB=20000;$d[3].StorageUsageMB=$case.v;$p.Observations=$d
  if(@(Get-SMStorageAnalysis @p)[0].Check.Status -cne $case.s){throw 'Threshold mismatch.'}
 }
 Write-Host 'PASS Phase04E threshold boundaries: 6/6'
 $d=@(Read-History);$p.Observations=$d
 $g=@(Get-SMStorageGrowth @p);$f=@(Get-SMStorageForecast @p)
 if($g[0].AverageGrowthMBPerDay -ne 0 -or $g[1].AverageGrowthMBPerDay -ne 1024 -or $f[1].DaysFromLatestSample -ne 2 -or $f[1].Check.Status -cne 'WARN' -or $f[0].Check.ReasonCode -cne 'NONPOSITIVE_GROWTH_NO_ESTIMATE'){throw 'Growth or forecast mismatch.'}
 Write-Host 'PASS Phase04E growth and forecast: 2 sites'
 foreach($case in @('QuotaChange','Spike','Gap','Null','Stale','Missing','Decline')){
  $d=@(Read-History);$p.Observations=$d;$p.AsOfUtc=[datetimeoffset]'2026-12-10T08:00:00Z'
  switch($case){
   QuotaChange {$d[4].StorageQuotaMB=22000;$reason='QUOTA_CHANGED'}
   Spike {$d[7].StorageUsageMB=20000;$reason='FORECAST_WITHHELD_SPIKE'}
   Gap {$d[4].CapturedUtc='2026-12-05T08:00:00Z';$reason='HISTORY_INTERVAL_UNSUITABLE'}
   Null {$d[5].StorageUsageMB=$null;$reason='HISTORY_VALUE_UNKNOWN'}
   Stale {$p.AsOfUtc=[datetimeoffset]'2026-12-13T08:00:00Z';$reason='STORAGE_OBSERVATION_STALE'}
   Missing {$p.Observations=@($d[0..3]);$reason='INSUFFICIENT_HISTORY'}
   Decline {$d[7].StorageUsageMB=14000;$reason='NONPOSITIVE_GROWTH_NO_ESTIMATE'}
  }
  $f=@(Get-SMStorageForecast @p)
  if($f[1].Check.Status -cne 'UNKNOWN' -or $f[1].Check.ReasonCode -cne $reason -or $null -ne $f[1].EstimatedQuotaUtc){throw "False forecast: $case"}
 }
 Write-Host 'PASS Phase04E withheld forecasts: 7/7'
 foreach($case in @('Duplicate','Future','Foreign','Negative','NonUtc','ThresholdOrder')){
  $d=@(Read-History);$p.Observations=$d;$p.AsOfUtc=[datetimeoffset]'2026-12-10T08:00:00Z'
  switch($case){
   Duplicate {$p.Observations=@($d+$d[0])}
   Future {$d[7].CapturedUtc='2026-12-11T08:00:00Z'}
   Foreign {$d[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'}
   Negative {$d[0].StorageUsageMB=-1}
   NonUtc {$d[0].CapturedUtc='2026-12-07T09:00:00+01:00'}
   ThresholdOrder {$p.WarningPercent=90;$p.CriticalPercent=80}
  }
  $rejected=$false
  try{$null=Get-SMStorageAnalysis @p}catch{$rejected=$true}
  if(-not $rejected){throw "Invalid history accepted: $case"}
 }
 $p.Remove('WarningPercent');$p.Remove('CriticalPercent')
 Write-Host 'PASS Phase04E negative observations: 6/6'
 $d=@(Read-History);$d[7].StorageUsageMB=20480;$p.Observations=@($d[7])
 $f=@(Get-SMStorageForecast @p)
 if($f[1].Check.Status -cne 'FAIL' -or $f[1].DaysFromLatestSample -ne 0){throw 'Reached quota not detected.'}
 Write-Host 'PASS Phase04E reached quota gate'
}finally{Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
Write-Host 'PASS Phase04E storage capacity (offline only); tenant runtime NOT RUN.'
