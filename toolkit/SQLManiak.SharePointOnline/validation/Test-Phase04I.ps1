#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase04H.ps1')
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
try{
 . (Join-Path $root 'tests/Drift.Cases.ps1')
 $config=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $bp=Join-Path $root 'fixtures/Configuration.baseline.json'
 $cp=Join-Path $root 'fixtures/Configuration.current.json'
 $b=Read-SMSnapshotFixture $bp
 $c=Read-SMSnapshotFixture $cp
 $p=@{Configuration=$config;RunId=[guid]::NewGuid();Baseline=$b;Current=$c}
 $names=@(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name)
 if($names.Count -ne 30 -or @('Get-SMConfigurationFingerprint','Compare-SMConfigurationBaseline' | Where-Object {$_ -notin $names}).Count){throw 'Unexpected exports.'}
 Write-Host 'PASS Phase04I public exports: 30/30'
 $s=Compare-SMConfigurationBaseline @p
 if($s.Rows.Count -ne 9 -or $s.Checks.Count -ne 10 -or $s.StatusCounts.PASS -ne 7 -or $s.StatusCounts.WARN -ne 2 -or $s.StatusCounts.FAIL -ne 1 -or $s.Completeness -cne 'Complete'){throw 'Drift fixture mismatch.'}
 if(@($s.Rows | Where-Object {$_.Check.Status -eq 'FAIL' -and $_.Property -eq 'DefaultLinkPermission'}).Count -ne 1){throw 'Missing security finding.'}
 Write-Host 'PASS Phase04I synthetic checks: 10 (7 PASS, 2 WARN, 1 FAIL)'
 $h=Get-SMConfigurationFingerprint -Configuration $config -Snapshot $b
 if($h -cnotmatch '^[0-9a-f]{64}$' -or $h -ceq $s.CurrentFingerprint){throw 'Invalid fingerprint.'}
 $b.CapturedUtc='2026-12-11T08:00:00Z';$b.Sites=@($b.Sites[1],$b.Sites[0])
 $b.Settings=[ordered]@{DefaultSharingLinkType='Direct';DefaultLinkPermission='View';SharingCapability='ExternalUserSharingOnly'}
 if((Get-SMConfigurationFingerprint -Configuration $config -Snapshot $b) -cne $h){throw 'Fingerprint ordering or timestamp instability.'}
 Write-Host 'PASS Phase04I fingerprint invariance and change detection'
 $negative=0;$coverage=0
 foreach($case in Get-SM04ITestCases){
  $b=Read-SMSnapshotFixture $bp;$c=Read-SMSnapshotFixture $cp
  $null=& $case.Mutate $b $c
  $p.Baseline=$b;$p.Current=$c
  if($case.Status -eq 'REJECT'){
   $rejected=$false
   try{$null=Compare-SMConfigurationBaseline @p}catch{$rejected=$true}
   if(-not $rejected){throw "Invalid snapshot accepted: $($case.Name)"}
   $negative++
  }else{
   $s=Compare-SMConfigurationBaseline @p
   if($s.StatusCounts[$case.Status] -lt 1){throw "Expected finding missing: $($case.Name)"}
   if($case.Status -eq 'UNKNOWN' -and $s.CoverageCheck.Status -cne 'UNKNOWN'){throw 'False coverage.'}
   if($case.Name -eq 'MissingComplete' -and @($s.Rows | Where-Object ChangeKind -eq Removed).Count -ne 1){throw 'Missing removal finding.'}
   if($case.Name -eq 'RelaxSharing' -and @($s.Rows | Where-Object {$_.Property -eq 'SharingCapability' -and $_.Check.Status -eq 'FAIL'}).Count -ne 1){throw 'Missing sharing relaxation finding.'}
   $coverage++
  }
 }
 if($negative -ne 8 -or $coverage -ne 5){throw 'Unexpected test counts.'}
 Write-Host 'PASS Phase04I drift and coverage cases: 5/5'
 Write-Host 'PASS Phase04I negative snapshots: 8/8'
}finally{Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
Write-Host 'PASS Phase04I configuration drift (offline only); tenant runtime NOT RUN.'
