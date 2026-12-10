BeforeAll {
 $root=Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 $config=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 . (Join-Path $PSScriptRoot 'DailyHealthCheck.Fixture.ps1')
}
Describe 'Phase04J daily health check' {
 BeforeEach {
  $e=Read-SMDhcEvidence $root
  $p=@{Configuration=$config;RunId=[guid]::NewGuid();Evidence=$e;AsOfUtc=[datetimeoffset]'2026-12-10T12:00:00Z';AuditStartUtc=[datetimeoffset]'2026-12-10T08:00:00Z';AuditEndUtc=[datetimeoffset]'2026-12-10T12:00:00Z'}
 }
 It 'orchestrates seven sections with expected counts' {
  $s=Invoke-SMDailyHealthCheck @p
  $s.Sections.Count | Should -Be 7
  $s.Checks.Count | Should -Be 58
  $s.StatusCounts.PASS | Should -Be 37
  $s.StatusCounts.WARN | Should -Be 14
  $s.StatusCounts.FAIL | Should -Be 3
  $s.StatusCounts.UNKNOWN | Should -Be 4
  $s.Execution | Should -BeExactly Complete
  $s.Completeness | Should -BeExactly Partial
  $s.OverallStatus | Should -BeExactly FAIL
 }
 It 'preserves RunId and unique check IDs' {
  $s=Invoke-SMDailyHealthCheck @p
  @($s.Checks | Where-Object RunId -ne $p.RunId.ToString('D')).Count | Should -Be 0
  @($s.Checks.CheckId | Sort-Object -Unique).Count | Should -Be $s.Checks.Count
 }
 It 'isolates malformed section and preserves subsequent sections' {
  $e.Security[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'
  $s=Invoke-SMDailyHealthCheck @p
  $s.Sections[1].Execution | Should -BeExactly Error
  $s.Sections[1].Checks[0].ReasonCode | Should -BeExactly SECTION_EXECUTION_ERROR
  $s.Sections[6].Execution | Should -BeExactly Completed
  $s.Execution | Should -BeExactly Partial
  $s.OverallStatus | Should -BeExactly FAIL
 }
 It 'reports omitted section as not run' {
  $e.Remove('Audit')
  $s=Invoke-SMDailyHealthCheck @p
  $s.Sections[5].Execution | Should -BeExactly NotRun
  $s.StatusCounts['NOT RUN'] | Should -Be 1
 }
 It 'does not report healthy when no evidence supplied' {
  $p.Evidence=@{}
  $s=Invoke-SMDailyHealthCheck @p
  $s.StatusCounts['NOT RUN'] | Should -Be 7
  $s.OverallStatus | Should -BeExactly UNKNOWN
 }
 It 'treats explicitly empty observations as executed' {
  $e.Inventory=@()
  $s=Invoke-SMDailyHealthCheck @p
  $s.Sections[0].Execution | Should -BeExactly Completed
  $s.Sections[0].Checks[0].Status | Should -BeExactly UNKNOWN
 }
 It 'rejects invalid global input' -ForEach @(@{kind='Key'},@{kind='Run'},@{kind='Window'}){
  switch($kind){
   Key {$e['Unexpected']=@()}
   Run {$p.RunId=[guid]::Empty}
   Window {$p.AuditEndUtc=$p.AsOfUtc.AddHours(1)}
  }
  {Invoke-SMDailyHealthCheck @p} | Should -Throw
 }
}
AfterAll {Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
