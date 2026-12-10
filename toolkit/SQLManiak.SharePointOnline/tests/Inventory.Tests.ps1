BeforeAll {
 $root=Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 $config=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $fixture=Get-Content -LiteralPath (Join-Path $root 'fixtures/Inventory.complete.json') -Raw
}
Describe 'Phase04C inventory' {
 BeforeEach {
  $rows=@(ConvertFrom-Json -InputObject $fixture -AsHashtable)
  $run=[guid]::NewGuid()
 }
 It 'normalizes both records and preserves ratios' {
  $r=Get-SMSiteInventory -Configuration $config -RunId $run -Observations $rows
  $r.Completeness | Should -BeExactly Complete
  $r.Records[0].StorageUsedPercent | Should -Be 40
  $r.Records[1].StorageUsedPercent | Should -Be 90
  $r.TenantWide | Should -BeFalse
 }
 It 'aggregates known values' {
  $s=Get-SMSiteInventorySummary -Configuration $config -RunId $run -Observations $rows
  $s.KnownStorageUsageMB | Should -Be 26624
  $s.KnownStorageQuotaMB | Should -Be 40960
  $s.ByTemplate.Count | Should -Be 2
 }
 It 'marks missing site partial' {
  $r=Get-SMSiteInventory -Configuration $config -RunId $run -Observations @($rows[0])
  $r.Completeness | Should -BeExactly Partial
  $r.Check.Status | Should -BeExactly UNKNOWN
  $r.MissingSites.Count | Should -Be 1
 }
 It 'marks empty inventory partial' {
  $r=Get-SMSiteInventory -Configuration $config -RunId $run -Observations @()
  $r.MissingSites.Count | Should -Be 2
  $r.Check.Status | Should -BeExactly UNKNOWN
 }
 It 'does not treat unknown quota as zero capacity' {
  $rows[0].StorageQuotaMB=$null
  $r=Get-SMSiteInventory -Configuration $config -RunId $run -Observations $rows
  $r.Records[0].StorageUsedPercent | Should -BeNullOrEmpty
  $r.Check.Status | Should -BeExactly UNKNOWN
 }
 It 'marks zero quota unknown' {
  $rows[0].StorageQuotaMB=0
  $r=Get-SMSiteInventory -Configuration $config -RunId $run -Observations $rows
  $r.Records[0].UnknownFields | Should -Contain StorageQuotaMB
 }
 It 'marks unknown enum unknown' {
  $rows[0].LockState='FutureState'
  (Get-SMSiteInventory -Configuration $config -RunId $run -Observations $rows).Check.Status | Should -BeExactly UNKNOWN
 }
 It 'rejects duplicates' {
  {Get-SMSiteInventory -Configuration $config -RunId $run -Observations @($rows[0],$rows[0])} | Should -Throw
 }
 It 'rejects foreign URL' {
  $rows[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'
  {Get-SMSiteInventory -Configuration $config -RunId $run -Observations $rows} | Should -Throw
 }
 It 'rejects missing required field' {
  $rows[0].Remove('Template')
  {Get-SMSiteInventory -Configuration $config -RunId $run -Observations $rows} | Should -Throw
 }
 It 'rejects invalid storage' -ForEach @(@{value=-1},@{value='100'},@{value=1.5}) {
  $rows[0].StorageUsageMB=$value
  {Get-SMSiteInventory -Configuration $config -RunId $run -Observations $rows} | Should -Throw
 }
 It 'never claims tenant discovery' {
  $r=Get-SMTenantInventory -Configuration $config -RunId $run -Observations $rows
  $r.TenantInventoryStatus | Should -BeExactly 'NOT RUN'
  $r.TenantWide | Should -BeFalse
 }
}
AfterAll {Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
