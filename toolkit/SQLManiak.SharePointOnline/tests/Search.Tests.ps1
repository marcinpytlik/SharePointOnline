BeforeAll {
 $root=Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Search.synthetic.json') -Raw
}
Describe 'Phase04G search diagnostics' {
 BeforeEach {$d=@(ConvertFrom-Json -InputObject $json -AsHashtable);$p=@{Configuration=$c;Observations=$d}}
 It 'reports fixture and incomplete controls' {
  $s=Get-SMSearchSummary @p -RunId ([guid]::NewGuid())
  $s.StatusCounts.PASS | Should -Be 8
  $s.StatusCounts.WARN | Should -Be 1
  $s.StatusCounts.UNKNOWN | Should -Be 2
  $s.Completeness | Should -BeExactly Partial
 }
 It 'passes controlled matrix when positive control is restored' {
  $d[1].Probes[2].PropertyQuery='FOUND'
  $s=Get-SMSearchSummary @p -RunId ([guid]::NewGuid())
  $s.StatusCounts.PASS | Should -Be 11
  $s.Completeness | Should -BeExactly Complete
 }
 It 'preserves security finding despite incomplete probe' {
  $d[0].Probes[3].FileQuery='FOUND';$d[0].Probes[3].Complete=$false
  $a=@(Get-SMSearchDiagnostics @p)
  $a[3].ReasonCode | Should -BeExactly SEARCH_RESULT_WITH_DIRECT_DENIAL
  $a[3].Status | Should -BeExactly FAIL
 }
 It 'does not infer trimming from truncated query' {
  $d[0].Probes[3].Complete=$false
  @(Get-SMSearchDiagnostics @p)[3].Status | Should -BeExactly UNKNOWN
 }
 It 'requires public control for restricted actor' {
  $d[0].Probes[1].FileQuery='NOT_FOUND'
  @(Get-SMSearchDiagnostics @p)[3].ReasonCode | Should -BeExactly POSITIVE_CONTROL_MISSING
 }
 It 'distinguishes filename and mapping misses' {
  $d[0].Probes[0].FileQuery='NOT_FOUND'
  @(Get-SMSearchDiagnostics @p)[0].ReasonCode | Should -BeExactly CHECK_INDEX_QUERY_AND_SCOPE
  @(Get-SMSearchDiagnostics @p)[6].ReasonCode | Should -BeExactly CHECK_MAPPING_AND_INDEX
 }
 It 'reports mapping disabled and unknown' {
  $d[0].Schema[0].Mapped=$false;$d[1].Schema[0].Queryable=$null
  $a=@(Get-SMSearchSchemaAnalysis @p)
  $a[0].Status | Should -BeExactly FAIL
  $a[1].Status | Should -BeExactly UNKNOWN
 }
 It 'rejects malformed probe or scope' -ForEach @(@{kind='Foreign'},@{kind='Duplicate'},@{kind='State'},@{kind='Contract'},@{kind='Flag'}){
  switch($kind){
   Foreign {$d[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'}
   Duplicate {$d[0].Probes=@($d[0].Probes[0],$d[0].Probes[0])}
   State {$d[0].Probes[0].Direct='ERROR'}
   Contract {$d[0].Probes[3].ExpectedAccess='ALLOW'}
   Flag {$d[0].Schema[0].Mapped='true'}
  }
  {Get-SMSearchSummary @p -RunId ([guid]::NewGuid())} | Should -Throw
 }
}
AfterAll {Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
