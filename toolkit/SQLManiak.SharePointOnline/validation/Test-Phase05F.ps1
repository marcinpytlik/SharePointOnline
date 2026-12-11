#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
& (Join-Path $PSScriptRoot 'Test-Phase05E.ps1')
foreach($name in @('01-schema.sql','02-procedures.sql','03-security.sql','04-lab-seed.sql','05-smoke.sql','06-concurrency-seed.sql','07-concurrency-worker.sql','08-concurrency-verify.sql','09-audit-procedures.sql','10-audit-test.sql')){
 $path=Join-Path $root "repository/sql/$name"
 if(-not(Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0){throw "Missing SQL artifact: $name"}
}
Write-Host 'PASS Phase05F SQL artifacts: 10/10'
Write-Host 'PASS Phase05F offline regression; SQL execution NOT RUN; full Phase05F acceptance PENDING.'
