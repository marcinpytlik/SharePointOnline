#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
& (Join-Path $PSScriptRoot 'Test-Phase04K.ps1')
$manifest=Join-Path $root 'src/SQLManiak.SharePointOnline.psd1'
$null=Test-ModuleManifest -Path $manifest
Import-Module $manifest -Force
try{
 $info=Get-SMToolkitInfo
 if($info.Version -cne '0.12.0' -or $info.Phase -cne '04L' -or $info.RuntimeEnabled -ne $false -or $info.ResultSchemaVersion -ne 1){throw 'Invalid acceptance candidate metadata.'}
 $expected=@(Get-ChildItem -LiteralPath (Join-Path $root 'src/Public') -File -Filter '*.ps1' | ForEach-Object BaseName | Sort-Object)
 $actual=@(Get-Command -Module SQLManiak.SharePointOnline | ForEach-Object Name | Sort-Object)
 if($actual.Count -ne 33 -or ($actual -join ',') -cne ($expected -join ',')){throw 'Public API mismatch.'}
 Write-Host 'PASS Phase04L exact public API: 33/33'
 foreach($phase in @('A','B','C','D','E','F','G','H','I','J','K','L')){
  foreach($name in @("Test-Phase04$phase.ps1","Phase04$($phase)_Acceptance.md")){
   if(-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot $name) -PathType Leaf)){throw "Missing acceptance artifact: $name"}
  }
 }
 Write-Host 'PASS Phase04L acceptance artifacts: 24/24'
 $links=0
 foreach($file in Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.md'){
  foreach($m in [regex]::Matches((Get-Content -LiteralPath $file.FullName -Raw),'\[[^\]]+\]\(([^)\s]+)\)')){
   $target=$m.Groups[1].Value
   if($target -match '^[a-zA-Z][a-zA-Z0-9+.-]*:' -or $target.StartsWith('#')){continue}
   $target=$target.Split('#')[0]
   if(-not (Test-Path -LiteralPath (Join-Path $file.DirectoryName $target))){throw "Missing local Markdown link: $($file.Name) -> $target"}
   $links++
  }
 }
 Write-Host "PASS Phase04L local Markdown links: $links"
}finally{Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
$module=Get-Module -ListAvailable -Name Pester | Where-Object {$_.Version.Major -eq 5} | Sort-Object Version -Descending | Select-Object -First 1
if($null -eq $module){throw 'Pester 5 required; no automatic installation.'}
Import-Module -Name $module.Path -Force
$result=Invoke-Pester -Path (Join-Path $root 'tests') -Output Detailed -PassThru
if($result.TotalCount -ne 123 -or $result.PassedCount -ne 123 -or $result.FailedCount -ne 0 -or $result.SkippedCount -ne 0 -or $result.NotRunCount -ne 0 -or $result.Result -ne 'Passed'){throw 'Final Pester gate failed.'}
Write-Host 'PASS Phase04L Pester: 123/123'
Write-Host 'PASS Phase04L technical acceptance (offline only); tenant runtime NOT RUN.'
