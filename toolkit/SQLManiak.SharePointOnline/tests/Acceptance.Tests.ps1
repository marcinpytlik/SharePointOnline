BeforeAll {
 $root=Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 . (Join-Path $root 'tests/DailyHealthCheck.Fixture.ps1')
 $config=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
}
Describe 'Phase04L technical acceptance' {
 BeforeEach {
  $p=@{Configuration=$config;RunId=[guid]::NewGuid();Evidence=(Read-SMDhcEvidence $root);AsOfUtc=[datetimeoffset]'2026-12-10T12:00:00Z';AuditStartUtc=[datetimeoffset]'2026-12-10T08:00:00Z';AuditEndUtc=[datetimeoffset]'2026-12-10T12:00:00Z'}
  $dir=Join-Path ([IO.Path]::GetTempPath()) ('SM-Acceptance-'+[guid]::NewGuid().ToString('N'))
  $null=[IO.Directory]::CreateDirectory($dir)
 }
 AfterEach {if([IO.Directory]::Exists($dir)){[IO.Directory]::Delete($dir,$true)}}
 It 'rejects lowercase reason code' {
  {New-SMCheckResult -RunId $p.RunId -CheckId Acceptance.Test -Status PASS -ReasonCode lowercase} | Should -Throw
 }
 It 'rejects contradictory execution or status counts' -ForEach @(@{kind='NotRun'},@{kind='Error'},@{kind='ExtraCount'},@{kind='StringCount'}){
  $h=Invoke-SMDailyHealthCheck @p
  switch($kind){
   NotRun {$h.Sections[2].Execution='NotRun';$h.Execution='Partial'}
   Error {$h.Sections[2].Execution='Error';$h.Execution='Partial'}
   ExtraCount {$h.StatusCounts['EXTRA']=0}
   StringCount {$h.StatusCounts.PASS='37'}
  }
  {ConvertTo-SMHealthReport $h} | Should -Throw
 }
 It 'exports an empty-evidence run without false PASS' {
  $p.Evidence=@{}
  $h=Invoke-SMDailyHealthCheck @p
  $s=ConvertTo-SMHealthReport $h
  $s.OverallStatus | Should -BeExactly UNKNOWN
  $s.StatusCounts['NOT RUN'] | Should -Be 7
  $files=@(Export-SMHealthReport $h -OutputDirectory $dir)
  $files.Count | Should -Be 3
  @(Import-Csv -LiteralPath ($files | Where-Object Format -eq CSV).Path).Count | Should -Be 7
 }
 It 'exports an isolated section failure without raw details' {
  $p.Evidence.Security[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'
  $h=Invoke-SMDailyHealthCheck @p
  $s=ConvertTo-SMHealthReport $h
  $s.Sections[1].Execution | Should -BeExactly Error
  ($s | ConvertTo-Json -Depth 10) | Should -Not -Match 'sharepoint\.com'
 }
 It 'rejects empty or repeated export formats' {
  $h=Invoke-SMDailyHealthCheck @p
  {Export-SMHealthReport $h -OutputDirectory $dir -Format @()} | Should -Throw
  {Export-SMHealthReport $h -OutputDirectory $dir -Format JSON,JSON} | Should -Throw
  @(Get-ChildItem -LiteralPath $dir).Count | Should -Be 0
 }
}
AfterAll {Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
