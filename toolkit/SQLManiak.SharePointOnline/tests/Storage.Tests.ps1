BeforeAll {
 $root=Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Storage.history.json') -Raw
 function Get-History {
  $doc=[System.Text.Json.JsonDocument]::Parse($json)
  try {
   foreach($row in $doc.RootElement.EnumerateArray()){
    @{Url=$row.GetProperty('Url').GetString();CapturedUtc=$row.GetProperty('CapturedUtc').GetString();StorageUsageMB=$row.GetProperty('StorageUsageMB').GetInt64();StorageQuotaMB=$row.GetProperty('StorageQuotaMB').GetInt64()}
   }
  }finally{$doc.Dispose()}
 }
}
Describe 'Phase04E storage' {
 BeforeEach {
  $d=@(Get-History)
  $p=@{Configuration=$c;RunId=[guid]::NewGuid();Observations=$d;AsOfUtc=[datetimeoffset]'2026-12-10T08:00:00Z'}
 }
 It 'evaluates capacity threshold <usage>' -ForEach @(
  @{usage=15999;status='PASS'},@{usage=16000;status='WARN'},@{usage=17999;status='WARN'},@{usage=18000;status='FAIL'},@{usage=20000;status='FAIL'},@{usage=21000;status='FAIL'}
 ){
  $d[3].StorageQuotaMB=20000;$d[3].StorageUsageMB=$usage
  $a=@(Get-SMStorageAnalysis @p)
  $a[0].Check.Status | Should -BeExactly $status
 }
 It 'aggregates fresh capacity' {
  $s=Get-SMStorageSummary @p
  $s.KnownUsageMB | Should -Be 26624
  $s.KnownQuotaMB | Should -Be 40960
  $s.StatusCounts.FAIL | Should -Be 1
 }
 It 'calculates growth and forecast' {
  $g=@(Get-SMStorageGrowth @p)
  $g[1].AverageGrowthMBPerDay | Should -Be 1024
  $f=@(Get-SMStorageForecast @p)
  $f[1].DaysFromLatestSample | Should -Be 2
  $f[1].Check.Status | Should -BeExactly WARN
  $f[0].Check.ReasonCode | Should -BeExactly NONPOSITIVE_GROWTH_NO_ESTIMATE
 }
 It 'withholds forecast after quota change' {
  $d[4].StorageQuotaMB=22000
  $f=@(Get-SMStorageForecast @p)
  $f[1].Check.ReasonCode | Should -BeExactly QUOTA_CHANGED
 }
 It 'withholds forecast on spike' {
  $d[7].StorageUsageMB=20000
  $f=@(Get-SMStorageForecast @p)
  $f[1].Check.ReasonCode | Should -BeExactly FORECAST_WITHHELD_SPIKE
 }
 It 'marks stale capacity unknown' {
  $p.AsOfUtc=[datetimeoffset]'2026-12-13T08:00:00Z'
  $s=Get-SMStorageSummary @p
  $s.KnownCapacityCount | Should -Be 0
  $s.StatusCounts.UNKNOWN | Should -Be 2
 }
 It 'marks missing site unknown' {
  $p.Observations=@($d[0..3])
  $a=@(Get-SMStorageAnalysis @p)
  $a[1].Check.Status | Should -BeExactly UNKNOWN
 }
 It 'rejects duplicate timestamp' {
  $p.Observations=@($d+$d[0])
  {Get-SMStorageAnalysis @p} | Should -Throw
 }
 It 'rejects future timestamp' {
  $d[7].CapturedUtc='2026-12-11T08:00:00Z'
  {Get-SMStorageAnalysis @p} | Should -Throw
 }
 It 'reports reached quota without sufficient history' {
  $d[7].StorageUsageMB=20480;$p.Observations=@($d[7])
  $f=@(Get-SMStorageForecast @p)
  $f[1].DaysFromLatestSample | Should -Be 0
  $f[1].Check.Status | Should -BeExactly FAIL
 }
}
AfterAll {Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
