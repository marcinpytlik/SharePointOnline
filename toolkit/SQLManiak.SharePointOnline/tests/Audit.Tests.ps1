BeforeAll {
 $root=Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Audit.synthetic.json') -Raw
 function Read-AuditFixture {
  $doc=[System.Text.Json.JsonDocument]::Parse($json)
  try {
   foreach($site in $doc.RootElement.EnumerateArray()){
    $events=@(foreach($e in $site.GetProperty('Events').EnumerateArray()){
     @{Id=$e.GetProperty('Id').GetString();Utc=$e.GetProperty('Utc').GetString();Actor=$e.GetProperty('Actor').GetString();Operation=$e.GetProperty('Operation').GetString();Resource=$e.GetProperty('Resource').GetString()}
    })
    @{Url=$site.GetProperty('Url').GetString();Complete=$site.GetProperty('Complete').GetBoolean();LimitReached=$site.GetProperty('LimitReached').GetBoolean();ControlEventId=$site.GetProperty('ControlEventId').GetString();Events=$events}
   }
  }finally{$doc.Dispose()}
 }
}
Describe 'Phase04H audit' {
 BeforeEach {
  $d=@(Read-AuditFixture)
  $p=@{Configuration=$c;RunId=[guid]::NewGuid();Observations=$d;StartUtc=[datetimeoffset]'2026-12-10T08:00:00Z';EndUtc=[datetimeoffset]'2026-12-10T12:00:00Z'}
 }
 It 'deduplicates and preserves partial coverage' {
  $s=Get-SMAuditSummary @p
  $s.RawCount | Should -Be 8
  $s.UniqueCount | Should -Be 6
  $s.DuplicateCount | Should -Be 2
  $s.StatusCounts.PASS | Should -Be 1
  $s.StatusCounts.WARN | Should -Be 2
  $s.StatusCounts.UNKNOWN | Should -Be 1
  $s.Completeness | Should -BeExactly Partial
 }
 It 'does not infer absence from incomplete evidence' {
  $p.DeleteWarningCount=2
  $s=Get-SMAuditSummary @p
  $s.StatusCounts.PASS | Should -Be 2
  $s.StatusCounts.UNKNOWN | Should -Be 2
 }
 It 'recognizes full declared coverage' {
  $d[1].Complete=$true;$d[1].LimitReached=$false
  (Get-SMAuditSummary @p).Completeness | Should -BeExactly Complete
 }
 It 'marks missing control unknown' {
  $d[0].ControlEventId='Missing'
  $s=Get-SMAuditSummary @p
  $s.Sites[0].Checks[0].ReasonCode | Should -BeExactly AUDIT_CONTROL_MISSING
 }
 It 'marks unknown operation incomplete' {
  $d[0].Events[0].Operation='FutureOperation'
  (Get-SMAuditSummary @p).Sites[0].UnknownOperationCount | Should -Be 1
  (Get-SMAuditSummary @p).Sites[0].Complete | Should -BeFalse
 }
 It 'marks missing site unknown' {
  $p.Observations=@($d[0])
  (Get-SMAuditSummary @p).Sites[1].Observed | Should -BeFalse
 }
 It 'rejects invalid input' -ForEach @(@{kind='Conflict'},@{kind='CrossSite'},@{kind='EndBoundary'},@{kind='Foreign'},@{kind='Flag'},@{kind='Window'}){
  switch($kind){
   Conflict {$d[0].Events[3].Actor='LAB-C'}
   CrossSite {$d[1].Events[0].Id=$d[0].Events[0].Id}
   EndBoundary {$d[0].Events[0].Utc='2026-12-10T12:00:00Z'}
   Foreign {$d[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'}
   Flag {$d[0].Complete='true'}
   Window {$p.EndUtc=$p.StartUtc.AddHours(25)}
  }
  {Get-SMAuditSummary @p} | Should -Throw
 }
}
AfterAll {Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
