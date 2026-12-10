#Requires -Version 5.1
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$student = Join-Path $root 'student'
& (Join-Path $PSScriptRoot 'Test-Phase03Regression.ps1')
$expected = [ordered]@{
 LAB01=30; LAB02=55; LAB03=35; LAB04=45; LAB05=35; LAB06=30; LAB07=40; LAB08=55; LAB09=40; CAPSTONE=90
}
foreach ($id in $expected.Keys) {
 $files = @(Get-ChildItem -LiteralPath (Join-Path $student 'labs') -File -Filter ($id + '_*.md'))
 if ($files.Count -ne 1) { throw "Invalid lab inventory: $id" }
 $body = Get-Content -LiteralPath $files[0].FullName -Raw -Encoding UTF8
 $sections = [regex]::Matches($body,'(?m)^##\s+\d+\.\s+.*?\s+[–-]\s+(\d+)\s+min(?:[ \t]+\([^\r\n]*\))?[ \t]*\r?)
 if ($sections.Count -eq 0) { throw "No timed sections: $id" }
 $sum = 0
 foreach ($m in $sections) { $sum += [int]$m.Groups[1].Value }
 if ($sum -ne $expected[$id]) { throw "Invalid section timing: $id ($sum)" }
 if ($id -ne 'CAPSTONE') {
  $score = [regex]::Matches($body,'(?m)^\|\s*(?:T0[1-6]|E01|C01)\s*\|[^\r\n]*?\|\s*(\d+)\s*\|\s*$')
  $points = 0
  foreach ($m in $score) { $points += [int]$m.Groups[1].Value }
  if ($score.Count -ne 8 -or $points -ne 100) { throw "Invalid lab scoring: $id ($points)" }
 }
}
Write-Host 'PASS Phase03L timed sections: 10/10; scoring: 9/9'
foreach ($name in @('Get-M05ContentTypeSchema.ps1','Get-M06SearchDiagnostics.ps1')) {
 $body = Get-Content -LiteralPath (Join-Path $root ('scripts/' + $name)) -Raw
 if ($body -match 'Disconnect-PnPOnline\s+-Connection' -or $body -notmatch '\$connection\s*=\s*\$null') { throw "Invalid PnP cleanup: $name" }
}
Write-Host 'PASS Phase03L PnP cleanup contract: 2/2'
# Copy only course plus linked 55215 training material to preserve relative links.
$training = Split-Path $root -Parent
$temp = Join-Path ([IO.Path]::GetTempPath()) ('Phase03L-' + [guid]::NewGuid().ToString())
[void](New-Item -ItemType Directory -Path $temp)
try {
 Copy-Item -LiteralPath $root -Destination $temp -Recurse
 Copy-Item -LiteralPath (Join-Path $training '55215_automation_edition') -Destination $temp -Recurse
 $copyRoot = Join-Path $temp (Split-Path $root -Leaf)
 $validator = Join-Path $copyRoot 'validation/Test-Phase03Regression.ps1'
 foreach ($case in @('Points','Search')) {
  $relative = if ($case -eq 'Points') {'student/data/CAPSTONE_Requirements.csv'} else {'student/data/CAPSTONE_TestMatrix.csv'}
  $path = Join-Path $copyRoot $relative
  $original = Get-Content -LiteralPath $path -Raw
  $changed = if ($case -eq 'Points') { $original -replace '(?m)^(B10,.*),10\r?$','$1,11' } else { $original -replace '(?m)^C18,B10,M06Restricted\.docx,B,NOT_FOUND\r?$','C18,B10,M06Restricted.docx,B,FOUND' }
  if ($changed -ceq $original) { throw "Mutation did not apply: $case" }
  try {
   Set-Content -LiteralPath $path -Value $changed -Encoding UTF8
   $rejected = $false
   try { & $validator *> $null }
   catch {
    $expectedError = if ($case -eq 'Points') {'Invalid Capstone requirements.'} else {'Invalid Capstone test matrix.'}
    if ($_.Exception.Message -ne $expectedError) { throw }
    $rejected = $true
   }
   if (-not $rejected) { throw "Capstone mutation accepted: $case" }
  } finally { Set-Content -LiteralPath $path -Value $original -Encoding UTF8 }
 }
} finally { Remove-Item -LiteralPath $temp -Recurse -Force }
Write-Host 'PASS Phase03L Capstone negative mutations: 2/2'
Write-Host 'PASS Phase03L technical acceptance (offline only); tenant runtime NOT RUN.'
)
 if ($sections.Count -eq 0) { throw "No timed sections: $id" }
 $sum = 0
 foreach ($m in $sections) { $sum += [int]$m.Groups[1].Value }
 if ($sum -ne $expected[$id]) { throw "Invalid section timing: $id ($sum)" }
 if ($id -ne 'CAPSTONE') {
  $score = [regex]::Matches($body,'(?m)^\|\s*(?:T0[1-6]|E01|C01)\s*\|[^\r\n]*?\|\s*(\d+)\s*\|\s*$')
  $points = 0
  foreach ($m in $score) { $points += [int]$m.Groups[1].Value }
  if ($score.Count -ne 8 -or $points -ne 100) { throw "Invalid lab scoring: $id ($points)" }
 }
}
Write-Host 'PASS Phase03L timed sections: 10/10; scoring: 9/9'
foreach ($name in @('Get-M05ContentTypeSchema.ps1','Get-M06SearchDiagnostics.ps1')) {
 $body = Get-Content -LiteralPath (Join-Path $root ('scripts/' + $name)) -Raw
 if ($body -match 'Disconnect-PnPOnline\s+-Connection' -or $body -notmatch '\$connection\s*=\s*\$null') { throw "Invalid PnP cleanup: $name" }
}
Write-Host 'PASS Phase03L PnP cleanup contract: 2/2'
# Copy only course plus linked 55215 training material to preserve relative links.
$training = Split-Path $root -Parent
$temp = Join-Path ([IO.Path]::GetTempPath()) ('Phase03L-' + [guid]::NewGuid().ToString())
[void](New-Item -ItemType Directory -Path $temp)
try {
 Copy-Item -LiteralPath $root -Destination $temp -Recurse
 Copy-Item -LiteralPath (Join-Path $training '55215_automation_edition') -Destination $temp -Recurse
 $copyRoot = Join-Path $temp (Split-Path $root -Leaf)
 $validator = Join-Path $copyRoot 'validation/Test-Phase03Regression.ps1'
 foreach ($case in @('Points','Search')) {
  $relative = if ($case -eq 'Points') {'student/data/CAPSTONE_Requirements.csv'} else {'student/data/CAPSTONE_TestMatrix.csv'}
  $path = Join-Path $copyRoot $relative
  $original = Get-Content -LiteralPath $path -Raw
  $changed = if ($case -eq 'Points') { $original -replace '(?m)^(B10,.*),10\r?$','$1,11' } else { $original -replace '(?m)^C18,B10,M06Restricted\.docx,B,NOT_FOUND\r?$','C18,B10,M06Restricted.docx,B,FOUND' }
  if ($changed -ceq $original) { throw "Mutation did not apply: $case" }
  try {
   Set-Content -LiteralPath $path -Value $changed -Encoding UTF8
   $rejected = $false
   try { & $validator *> $null }
   catch {
    $expectedError = if ($case -eq 'Points') {'Invalid Capstone requirements.'} else {'Invalid Capstone test matrix.'}
    if ($_.Exception.Message -ne $expectedError) { throw }
    $rejected = $true
   }
   if (-not $rejected) { throw "Capstone mutation accepted: $case" }
  } finally { Set-Content -LiteralPath $path -Value $original -Encoding UTF8 }
 }
} finally { Remove-Item -LiteralPath $temp -Recurse -Force }
Write-Host 'PASS Phase03L Capstone negative mutations: 2/2'
Write-Host 'PASS Phase03L technical acceptance (offline only); tenant runtime NOT RUN.'
