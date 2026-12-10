BeforeAll {
 $root=Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Metadata.synthetic.json') -Raw
}
Describe 'Phase04F metadata' {
 BeforeEach {$d=ConvertFrom-Json -InputObject $json -AsHashtable;$p=@{Configuration=$c;Snapshot=$d}}
 It 'normalizes inventories' {
  (Get-SMTaxonomyInventory @p).TermSets.Count | Should -Be 1
  @(Get-SMFieldInventory @p).Count | Should -Be 4
  @(Get-SMContentTypeInventory @p).Count | Should -Be 2
 }
 It 'reports expected drift and dependencies' {
  $s=Get-SMMetadataSummary @p -RunId ([guid]::NewGuid())
  $s.Dependencies.Count | Should -Be 8
  $s.Drift.Count | Should -Be 6
  $s.StatusCounts.PASS | Should -Be 14
  $s.StatusCounts.WARN | Should -Be 1
  $s.TenantWide | Should -BeFalse
 }
 It 'distinguishes absent dependency from incomplete observation' -ForEach @(@{complete=$true;expected='FAIL'},@{complete=$false;expected='UNKNOWN'}){
  $d.TermSets=@();$d.TaxonomyComplete=$complete
  $deps=@(Get-SMMetadataDependencies @p | Where-Object Kind -eq FieldToTermSet)
  @($deps | Where-Object Status -eq $expected).Count | Should -Be 2
 }
 It 'reports missing site as incomplete' {
  $d.Sites=@($d.Sites[0])
  (Get-SMMetadataSummary @p -RunId ([guid]::NewGuid())).CoverageCheck.Status | Should -BeExactly UNKNOWN
 }
 It 'detects missing content type field' {
  $d.Sites[0].Fields=@($d.Sites[0].Fields[0])
  @(Get-SMMetadataDependencies @p | Where-Object Status -eq FAIL).Count | Should -Be 1
 }
 It 'rejects malformed or out-of-scope data' -ForEach @(@{kind='Duplicate'},@{kind='Foreign'},@{kind='Guid'},@{kind='Flag'},@{kind='CT'},@{kind='Binding'}){
  switch($kind){
   Duplicate {$d.Sites[0].Fields=@($d.Sites[0].Fields[0],$d.Sites[0].Fields[0])}
   Foreign {$d.Sites[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'}
   Guid {$d.TermSets[0].Id='bad'}
   Flag {$d.Sites[0].Complete='true'}
   CT {$d.Sites[0].ContentTypes[0].Id='bad'}
   Binding {$d.Sites[0].Fields[1].TermSetId=$d.TermSets[0].Id}
  }
  {Get-SMMetadataSummary @p -RunId ([guid]::NewGuid())} | Should -Throw
 }
}
AfterAll {Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
