#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase04J.ps1')
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
$dir=Join-Path ([IO.Path]::GetTempPath()) ('SM-DHC-'+[guid]::NewGuid().ToString('N'))
try{
 . (Join-Path $root 'tests/DailyHealthCheck.Fixture.ps1')
 $config=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $p=@{Configuration=$config;RunId=[guid]::NewGuid();Evidence=(Read-SMDhcEvidence $root);AsOfUtc=[datetimeoffset]'2026-12-10T12:00:00Z';AuditStartUtc=[datetimeoffset]'2026-12-10T08:00:00Z';AuditEndUtc=[datetimeoffset]'2026-12-10T12:00:00Z'}
 $names=@(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name)
 if($names.Count -ne 33 -or @('ConvertTo-SMHealthReport','Export-SMHealthReport' | Where-Object {$_ -notin $names}).Count){throw 'Unexpected exports.'}
 Write-Host 'PASS Phase04K public exports: 33/33'
 $h=Invoke-SMDailyHealthCheck @p
 $s=ConvertTo-SMHealthReport $h
 if($s.Checks.Count -ne 58 -or $s.OverallStatus -cne 'FAIL' -or $s.Completeness -cne 'Partial' -or ($s | ConvertTo-Json -Depth 10) -match 'sharepoint\.com'){throw 'Report projection mismatch.'}
 Write-Host 'PASS Phase04K minimized report: 58 checks'
 $null=[IO.Directory]::CreateDirectory($dir)
 $null=Export-SMHealthReport $h -OutputDirectory $dir -WhatIf
 if(@(Get-ChildItem -LiteralPath $dir).Count){throw 'WhatIf wrote files.'}
 $files=@(Export-SMHealthReport $h -OutputDirectory $dir)
 if($files.Count -ne 3){throw 'Missing exports.'}
 foreach($f in $files){if((Get-FileHash -LiteralPath $f.Path).Hash.ToLowerInvariant() -cne $f.SHA256){throw 'Hash mismatch.'}}
 $csv=($files | Where-Object Format -eq CSV).Path
 $json=($files | Where-Object Format -eq JSON).Path
 $html=($files | Where-Object Format -eq HTML).Path
 if(@(Import-Csv -LiteralPath $csv).Count -ne 58 -or (Get-Content -LiteralPath $json -Raw | ConvertFrom-Json).Checks.Count -ne 58 -or (Get-Content -LiteralPath $html -Raw) -notmatch 'Tenant runtime NOT RUN'){throw 'Export content mismatch.'}
 Write-Host 'PASS Phase04K JSON/CSV/HTML and SHA256: 3/3'
 $rejected=$false
 try{$null=Export-SMHealthReport $h -OutputDirectory $dir}catch{$rejected=$true}
 if(-not $rejected -or @(Get-ChildItem -LiteralPath $dir).Count -ne 3){throw 'Overwrite gate failed.'}
 $null=[IO.Directory]::CreateDirectory((Join-Path $dir '.git'))
 $rejected=$false
 try{$null=Export-SMHealthReport $h -OutputDirectory $dir -Format JSON}catch{$rejected=$true}
 if(-not $rejected){throw 'Git gate failed.'}
 Write-Host 'PASS Phase04K WhatIf, no overwrite and Git gate'
 foreach($kind in @('Counts','RunId','Status','Duplicate','Formula','Runtime')){
  $h=Invoke-SMDailyHealthCheck @p
  switch($kind){
   Counts {$h.StatusCounts.PASS++}
   RunId {$h.Sections[0].Checks[0].RunId=[guid]::NewGuid().ToString('D')}
   Status {$h.OverallStatus='PASS'}
   Duplicate {$h.Sections[1].Checks[0].CheckId=$h.Sections[0].Checks[0].CheckId}
   Formula {$h.Sections[0].Checks[0].ReasonCode='=1+1'}
   Runtime {$h.RuntimeEnabled=$true}
  }
  $rejected=$false
  try{$null=ConvertTo-SMHealthReport $h}catch{$rejected=$true}
  if(-not $rejected){throw "Invalid report accepted: $kind"}
 }
 Write-Host 'PASS Phase04K negative reports: 6/6'
}finally{
 if([IO.Directory]::Exists($dir)){[IO.Directory]::Delete($dir,$true)}
 Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue
}
Write-Host 'PASS Phase04K reporting and export (offline only); tenant runtime NOT RUN.'
