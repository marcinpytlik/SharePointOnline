#Requires -Version 5.1
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$student = Join-Path $root 'student'
$required = @(
 'README.md','00_Environment.md','00_Safety.md','00_Cleanup.md',
 'architecture/Lab_Map.md','architecture/Role_Matrix.md','architecture/Resource_Registry.md',
 'templates/Lab.md','templates/Evidence.md','assessment/Assessment_Standard.md',
 'data/README.md','data/PurchaseRequests.csv','data/DepartmentTerms.csv','labs/LAB00_Preflight.md'
)
foreach ($p in $required) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty: $p" }
}
Write-Host "PASS required student files: $($required.Count)"
$links = 0
foreach ($file in Get-ChildItem -LiteralPath $student -Filter '*.md' -File -Recurse) {
 $content = Get-Content -LiteralPath $file.FullName -Raw
 foreach ($match in [regex]::Matches($content,'\]\(([^)]+)\)')) {
  $target = $match.Groups[1].Value.Split('#')[0]
  if (-not $target -or $target -match '^[a-zA-Z][a-zA-Z0-9+.-]*:') { continue }
  $path = Join-Path $file.DirectoryName $target
  if (-not (Test-Path -LiteralPath $path)) { throw "Broken local link: $($file.Name) -> $target" }
  $links++
 }
}
Write-Host "PASS local Markdown links: $links"
$map = Get-Content -LiteralPath (Join-Path $student 'architecture/Lab_Map.md')
$rows = @($map | Where-Object { $_ -match '^\| (LAB\d{2}|CAPSTONE) \|' })
$expected = [ordered]@{LAB00=15;LAB01=30;LAB02=55;LAB03=35;LAB04=45;LAB05=35;LAB06=30;LAB07=40;LAB08=55;LAB09=40;CAPSTONE=90}
$seen = @{}
foreach ($row in $rows) {
 $cells = $row.Trim('|').Split('|') | ForEach-Object { $_.Trim() }
 $id = $cells[0]
 if (-not $expected.Contains($id) -or $seen.ContainsKey($id) -or [int]$cells[3] -ne $expected[$id]) { throw "Invalid timing row: $row" }
 $seen[$id] = $true
}
if ($seen.Count -ne $expected.Count) { throw 'Incomplete lab map.' }
Write-Host 'PASS lab map: 11 blocks / 470 minutes'
$purchase = @(Import-Csv -LiteralPath (Join-Path $student 'data/PurchaseRequests.csv'))
if ($purchase.Count -ne 4 -or ($purchase[0].PSObject.Properties.Name -join ',') -ne 'Title,Amount,RequestStatus' -or ($purchase.Amount -join ',') -ne '300,1000,2500,5000' -or @($purchase | Where-Object RequestStatus -ne 'New').Count -ne 0 -or @($purchase.Title | Sort-Object -Unique).Count -ne 4) { throw 'Invalid purchase fixture.' }
$terms = @(Import-Csv -LiteralPath (Join-Path $student 'data/DepartmentTerms.csv'))
if ($terms.Count -ne 3 -or ($terms[0].PSObject.Properties.Name -join ',') -ne 'TermSet,Label,SubmissionPolicy' -or ($terms.Label -join ',') -ne 'HR,IT,Finance' -or @($terms | Where-Object { $_.TermSet -ne 'Departments' -or $_.SubmissionPolicy -ne 'Closed' }).Count -ne 0) { throw 'Invalid terms fixture.' }
Write-Host 'PASS synthetic fixtures: purchases 4, terms 3'
Write-Host 'PASS Phase 03A offline foundation; tenant runtime not assessed.'
