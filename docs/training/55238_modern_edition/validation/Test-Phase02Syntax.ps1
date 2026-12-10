#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$files = @(Get-ChildItem (Join-Path $PSScriptRoot '../scripts') -Filter '*.ps1' -File)
if ($files.Count -ne 12) { throw "Expected 12 scripts, found $($files.Count)" }
foreach ($file in $files) {
 $tokens = $null; $errors = $null
 [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$errors)
 if ($errors.Count) { $errors | Format-List; throw "Parse failed: $($file.Name)" }
 Write-Host "PASS syntax: $($file.Name)"
}
Write-Host 'PASS syntax: 12/12; runtime not assessed.'
