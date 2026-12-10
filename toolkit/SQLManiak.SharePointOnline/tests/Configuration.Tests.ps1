BeforeAll {
 $root = Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 $example = Join-Path $root 'config/lab.example.json'
}
Describe 'Phase04B configuration and plans' {
 It 'reads synthetic config and accepts exact scope' {
  $c = Import-SMConfiguration -Path $example
  Test-SMSiteScope -Configuration $c -SiteUrl $c.ApprovedSites[0] | Should -BeTrue
 }
 It 'rejects scope expansion' -ForEach @(
  @{suffix='/child'},@{suffix='/'},@{suffix='?x=1'},@{suffix='#x'}
 ) {
  $c = Import-SMConfiguration -Path $example
  Test-SMSiteScope -Configuration $c -SiteUrl ($c.ApprovedSites[0]+$suffix) | Should -BeFalse
 }
 It 'rejects changed configuration' {
  $c = Import-SMConfiguration -Path $example
  $c.Environment='Production'
  { Test-SMSiteScope -Configuration $c -SiteUrl 'https://other.sharepoint.com/sites/LAB55238-X' } | Should -Throw
 }
 It 'rejects duplicate JSON keys' {
  $path = Join-Path $TestDrive 'duplicate.json'
  Set-Content -LiteralPath $path -Value '{"SchemaVersion":1,"SchemaVersion":1}'
  { Import-SMConfiguration -Path $path } | Should -Throw
 }
 It 'creates offline plan for each provider' -ForEach @(
  @{provider='PnP'},@{provider='SPO'},@{provider='Graph'},@{provider='EXO'}
 ) {
  $c = Import-SMConfiguration -Path $example
  $params = @{Configuration=$c;Provider=$provider;RunId=[guid]::NewGuid();IdentityAlias='LAB-A'}
  if ($provider -eq 'PnP') {$params.SiteUrl=$c.ApprovedSites[0]}
  $p = New-SMConnectionPlan @params
  $p.Status | Should -BeExactly 'NOT RUN'
  $p.RuntimeEnabled | Should -BeFalse
  $p.TenantId | Should -BeExactly $c.TenantId
 }
 It 'rejects PnP without approved target' {
  $c = Import-SMConfiguration -Path $example
  { New-SMConnectionPlan -Configuration $c -Provider PnP -RunId ([guid]::NewGuid()) -IdentityAlias LAB-A -SiteUrl 'https://other.sharepoint.com/sites/LAB55238-X' } | Should -Throw
 }
 It 'does not claim provider readiness from installed version' {
  $p = Get-SMProviderPreflight -Provider Graph -MinimumVersion ([version]'999.0')
  $p.Status | Should -BeExactly 'BLOCKED'
 }
}
AfterAll { Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue }
