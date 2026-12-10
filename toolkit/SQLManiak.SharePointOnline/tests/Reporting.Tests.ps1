BeforeAll {
 $root=Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 . (Join-Path $root 'tests/DailyHealthCheck.Fixture.ps1')
 $config=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
}
Describe 'Phase04K reporting' {
 BeforeEach {
  $h=Invoke-SMDailyHealthCheck -Configuration $config -RunId ([guid]::NewGuid()) -Evidence (Read-SMDhcEvidence $root) -AsOfUtc ([datetimeoffset]'2026-12-10T12:00:00Z') -AuditStartUtc ([datetimeoffset]'2026-12-10T08:00:00Z') -AuditEndUtc ([datetimeoffset]'2026-12-10T12:00:00Z')
  $dir=Join-Path ([IO.Path]::GetTempPath()) ('SM-DHC-'+[guid]::NewGuid().ToString('N'))
  $null=[IO.Directory]::CreateDirectory($dir)
 }
 AfterEach {if([IO.Directory]::Exists($dir)){[IO.Directory]::Delete($dir,$true)}}
 It 'projects a minimized report' {
  $s=ConvertTo-SMHealthReport $h
  $s.Checks.Count | Should -Be 58
  $s.OverallStatus | Should -BeExactly FAIL
  $s.Completeness | Should -BeExactly Partial
  $s.Sections[0].PSObject.Properties.Name | Should -Not -Contain Detail
  ($s | ConvertTo-Json -Depth 10) | Should -Not -Match 'sharepoint\.com'
 }
 It 'exports three formats with verified hashes' {
  $files=@(Export-SMHealthReport $h -OutputDirectory $dir)
  $files.Count | Should -Be 3
  foreach($f in $files){(Get-FileHash -LiteralPath $f.Path).Hash.ToLowerInvariant() | Should -BeExactly $f.SHA256}
  $csv=($files | Where-Object Format -eq CSV).Path
  @(Import-Csv -LiteralPath $csv).Count | Should -Be 58
  $json=($files | Where-Object Format -eq JSON).Path
  (Get-Content -LiteralPath $json -Raw | ConvertFrom-Json).Checks.Count | Should -Be 58
  $html=($files | Where-Object Format -eq HTML).Path
  (Get-Content -LiteralPath $html -Raw) | Should -Match 'Tenant runtime NOT RUN'
 }
 It 'never overwrites existing output' {
  $null=Export-SMHealthReport $h -OutputDirectory $dir -Format JSON
  {Export-SMHealthReport $h -OutputDirectory $dir} | Should -Throw
  @(Get-ChildItem -LiteralPath $dir).Count | Should -Be 1
 }
 It 'supports WhatIf without writing' {
  $null=Export-SMHealthReport $h -OutputDirectory $dir -WhatIf
  @(Get-ChildItem -LiteralPath $dir).Count | Should -Be 0
 }
 It 'rejects Git directories' {
  $null=[IO.Directory]::CreateDirectory((Join-Path $dir '.git'))
  {Export-SMHealthReport $h -OutputDirectory $dir} | Should -Throw
 }
 It 'rejects tampered report' -ForEach @(@{kind='Counts'},@{kind='RunId'},@{kind='Status'},@{kind='Duplicate'},@{kind='Formula'},@{kind='Runtime'}){
  switch($kind){
   Counts {$h.StatusCounts.PASS++}
   RunId {$h.Sections[0].Checks[0].RunId=[guid]::NewGuid().ToString('D')}
   Status {$h.OverallStatus='PASS'}
   Duplicate {$h.Sections[1].Checks[0].CheckId=$h.Sections[0].Checks[0].CheckId}
   Formula {$h.Sections[0].Checks[0].ReasonCode='=1+1'}
   Runtime {$h.RuntimeEnabled=$true}
  }
  {ConvertTo-SMHealthReport $h} | Should -Throw
 }
}
AfterAll {Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
