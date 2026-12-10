BeforeAll {
 $manifest = Join-Path (Split-Path $PSScriptRoot -Parent) 'src/SQLManiak.SharePointOnline.psd1'
 Import-Module $manifest -Force
}
Describe 'Phase04A foundation' {
 It 'retains two foundation commands' {
  $actual = @(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name | Sort-Object)
  $actual | Should -Contain 'Get-SMToolkitInfo'
  $actual | Should -Contain 'New-SMCheckResult'
 }
 It 'reports offline foundation' {
  $info = Get-SMToolkitInfo
  $info.ResultSchemaVersion | Should -Be 1
  $info.RuntimeEnabled | Should -BeFalse
  ([version]$info.Version -ge [version]'0.1.0') | Should -BeTrue
 }
 It 'preserves run identity and all statuses' -ForEach @(
  @{state='PASS'},@{state='WARN'},@{state='FAIL'},@{state='UNKNOWN'},@{state='BLOCKED'},@{state='NOT RUN'}
 ) {
  $run = [guid]::NewGuid()
  $r = New-SMCheckResult -RunId $run -CheckId Foundation.Test -Status $state -ReasonCode SYNTHETIC -DurationMs 7
  $r.RunId | Should -BeExactly $run.ToString('D')
  $r.Status | Should -BeExactly $state
  $r.DurationMs | Should -Be 7
  $r.SchemaVersion | Should -Be 1
  ([datetimeoffset]::Parse($r.CapturedUtc)).Offset.TotalMinutes | Should -Be 0
 }
 It 'rejects invalid input' {
  { New-SMCheckResult -RunId ([guid]::Empty) -CheckId X -Status PASS -ReasonCode TEST } | Should -Throw
  { New-SMCheckResult -RunId ([guid]::NewGuid()) -CheckId 'bad id' -Status PASS -ReasonCode TEST } | Should -Throw
  { New-SMCheckResult -RunId ([guid]::NewGuid()) -CheckId X -Status OK -ReasonCode TEST } | Should -Throw
  { New-SMCheckResult -RunId ([guid]::NewGuid()) -CheckId X -Status PASS -ReasonCode TEST -DurationMs -1 } | Should -Throw
  { New-SMCheckResult -RunId ([guid]::NewGuid()) -CheckId X -Status PASS -ReasonCode 'bad code' } | Should -Throw
 }
}
AfterAll { Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue }
