BeforeAll {
 $root=Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 $config=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 . (Join-Path $PSScriptRoot 'Drift.Cases.ps1')
}
Describe 'Phase04I configuration drift' {
 BeforeEach {
  $b=Read-SMSnapshotFixture (Join-Path $root 'fixtures/Configuration.baseline.json')
  $c=Read-SMSnapshotFixture (Join-Path $root 'fixtures/Configuration.current.json')
  $p=@{Configuration=$config;RunId=[guid]::NewGuid();Baseline=$b;Current=$c}
 }
 It 'reports expected findings and coverage' {
  $s=Compare-SMConfigurationBaseline @p
  $s.StatusCounts.PASS | Should -Be 7
  $s.StatusCounts.WARN | Should -Be 2
  $s.StatusCounts.FAIL | Should -Be 1
  $s.Completeness | Should -BeExactly Complete
 }
 It 'hash ignores time and ordering' {
  $h=Get-SMConfigurationFingerprint -Configuration $config -Snapshot $b
  $b.CapturedUtc='2026-12-11T08:00:00Z'
  $b.Sites=@($b.Sites[1],$b.Sites[0])
  $b.Settings=[ordered]@{DefaultSharingLinkType='Direct';DefaultLinkPermission='View';SharingCapability='ExternalUserSharingOnly'}
  (Get-SMConfigurationFingerprint -Configuration $config -Snapshot $b) | Should -BeExactly $h
 }
 It 'hash detects change' {
  (Get-SMConfigurationFingerprint -Configuration $config -Snapshot $b) | Should -Not -BeExactly (Get-SMConfigurationFingerprint -Configuration $config -Snapshot $c)
 }
 It 'evaluates coverage and rejects invalid snapshots' {
  foreach($case in Get-SM04ITestCases){
   $b=Read-SMSnapshotFixture (Join-Path $root 'fixtures/Configuration.baseline.json')
   $c=Read-SMSnapshotFixture (Join-Path $root 'fixtures/Configuration.current.json')
   $null=& $case.Mutate $b $c
   $p.Baseline=$b;$p.Current=$c
   if($case.Status -eq 'REJECT'){{Compare-SMConfigurationBaseline @p} | Should -Throw}
   else{
    $s=Compare-SMConfigurationBaseline @p
    $s.StatusCounts[$case.Status] | Should -BeGreaterThan 0
    if($case.Status -eq 'UNKNOWN'){$s.CoverageCheck.Status | Should -BeExactly UNKNOWN}
   }
  }
 }
}
AfterAll {Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
