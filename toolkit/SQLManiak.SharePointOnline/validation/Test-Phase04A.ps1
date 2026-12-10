#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$required = @('README.md','src/SQLManiak.SharePointOnline.psd1','src/SQLManiak.SharePointOnline.psm1','src/Public/Get-SMToolkitInfo.ps1','src/Public/New-SMCheckResult.ps1','docs/Architecture.md','docs/Safety.md','docs/Result_Contract.md','docs/Roadmap.md','docs/Existing_Tools.md','tests/Foundation.Tests.ps1','validation/Phase04A_Acceptance.md','validation/Test-Phase04A.ps1')
foreach ($p in $required) {
 $path = Join-Path $root $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty file: $p" }
}
Write-Host 'PASS Phase04A required files: 13/13'
$code = @(Get-ChildItem -LiteralPath $root -File -Recurse | Where-Object Extension -in @('.ps1','.psm1','.psd1'))
foreach ($file in $code) {
 $tokens = $null; $errors = $null
 [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$errors)
 if ($errors.Count) { throw "Parser failed: $($file.Name): $($errors[0].Message)" }
}
Write-Host "PASS Phase04A syntax: $($code.Count)/$($code.Count)"
$manifest = Join-Path $root 'src/SQLManiak.SharePointOnline.psd1'
$null = Test-ModuleManifest -Path $manifest
Import-Module $manifest -Force
try {
 $names = @(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name | Sort-Object)
 if (@('Get-SMToolkitInfo','New-SMCheckResult' | Where-Object { $_ -notin $names }).Count -ne 0) { throw 'Unexpected public exports.' }
 Write-Host 'PASS Phase04A required public exports: 2/2'
 $info = Get-SMToolkitInfo
 if ($info.RuntimeEnabled -ne $false -or $info.ResultSchemaVersion -ne 1 -or [version]$info.Version -lt [version]'0.1.0') { throw 'Invalid toolkit info.' }
 $run = [guid]::NewGuid()
 foreach ($status in @('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')) {
  $result = New-SMCheckResult -RunId $run -CheckId Foundation.Test -Status $status -ReasonCode SYNTHETIC -DurationMs 7
  if (($result.PSObject.Properties.Name -join ',') -cne 'SchemaVersion,RunId,CheckId,Status,ReasonCode,CapturedUtc,DurationMs' -or $result.SchemaVersion -ne 1 -or $result.RunId -cne $run.ToString('D') -or $result.CheckId -cne 'Foundation.Test' -or $result.Status -cne $status -or $result.ReasonCode -cne 'SYNTHETIC' -or $result.DurationMs -ne 7 -or ([datetimeoffset]::Parse($result.CapturedUtc)).Offset.TotalMinutes -ne 0) { throw "Invalid result: $status" }
 }
 Write-Host 'PASS Phase04A result contract: 6/6 statuses'
 $bad = @(
  @{RunId=[guid]::Empty;CheckId='X';Status='PASS';ReasonCode='TEST'},
  @{RunId=$run;CheckId='bad id';Status='PASS';ReasonCode='TEST'},
  @{RunId=$run;CheckId='X';Status='OK';ReasonCode='TEST'},
  @{RunId=$run;CheckId='X';Status='PASS';ReasonCode='TEST';DurationMs=-1},
  @{RunId=$run;CheckId='X';Status='PASS';ReasonCode='bad code'}
 )
 foreach ($inputCase in $bad) {
  $rejected = $false
  try { $null = New-SMCheckResult @inputCase } catch { $rejected = $true }
  if (-not $rejected) { throw 'Invalid input accepted.' }
 }
 Write-Host 'PASS Phase04A negative inputs: 5/5'
} finally { Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue }
Write-Host 'PASS Phase04A foundation (offline only); tenant runtime NOT RUN.'
