#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$generator=Join-Path $root 'student/distribution/New-StudentLabPackages.ps1'
$tokens=$null;$errors=$null
$null=[System.Management.Automation.Language.Parser]::ParseFile($generator,[ref]$tokens,[ref]$errors)
if($errors.Count){throw $errors[0].Message}
$dir=Join-Path ([IO.Path]::GetTempPath()) ('55238-dist-'+[guid]::NewGuid().ToString('N'))
$null=[IO.Directory]::CreateDirectory($dir)
$ids=@(0..9|ForEach-Object{'LAB{0:D2}' -f $_})+@('CAPSTONE')
$required=@('00_START_HERE.md','01_Lab_Manual.md','02_Student_Assignment.md','03_Student_Report.md','04_Troubleshooting.md','05_Cleanup.md','00_Safety.md','00_Environment.md')
try{
 $hashes=@(& $generator -OutputDirectory $dir)
 if($hashes.Count -ne 11 -or @(Get-ChildItem -LiteralPath $dir -File -Filter '*.zip').Count -ne 11){throw 'ZIP count mismatch'}
 foreach($id in $ids){
  $file=Join-Path $dir ($id+'_Student.zip')
  $zip=[IO.Compression.ZipFile]::OpenRead($file)
  try{
   $entries=@($zip.Entries|ForEach-Object{$_.FullName.Replace('\','/')})
   if(@($entries|Where-Object{$_ -match '(^|/)(instructor|toolkit|validation|\.git)(/|$)|^\.\.|^/|^[A-Za-z]:'}).Count){throw "Forbidden entry in $id"}
   if(@($entries|Sort-Object -Unique).Count -ne $entries.Count){throw "Duplicate entry in $id"}
   foreach($name in $required){if($entries -cnotcontains $name){throw "Missing $id/$name"}}
   if($id -ne 'LAB00' -and $entries -cnotcontains "scenarios/$($id)_Offline.md"){throw "Missing offline scenario: $id"}
   if($id -eq 'LAB01'){
    foreach($name in @('scripts/Get-M01ServiceHealth.ps1','scripts/Get-M01SiteInventory.ps1','data/LAB01_ServiceHealth.csv','data/LAB01_SiteInventory.csv')){
     if($entries -cnotcontains $name){throw "Missing LAB01 dependency: $name"}
    }
    $reader=[IO.StreamReader]::new($zip.GetEntry('03_Student_Report.md').Open())
    try{$report=$reader.ReadToEnd()}finally{$reader.Dispose()}
    foreach($test in @('T01','T02','T03','T04','T05','T06','E01','C01')){if($report -notmatch ('(?m)^\| '+$test+' \|')){throw "Missing report row: $test"}}
   }
   if($id -eq 'LAB04' -and $entries -cnotcontains 'data/PurchaseRequests.xlsx'){throw 'Missing XLSX'}
   if($id -eq 'LAB08' -and $entries -cnotcontains 'data/M08DlpPositive.docx'){throw 'Missing DLP document'}
  }finally{$zip.Dispose()}
  $expected=@($hashes|Where-Object{$_.Path -eq $file})
  if($expected.Count -ne 1 -or (Get-FileHash -LiteralPath $file).Hash -ne $expected[0].Hash){throw "Hash mismatch: $id"}
  Write-Host "PASS Phase03O package: $id"
 }
 $single=Join-Path $dir 'single'
 $null=[IO.Directory]::CreateDirectory($single)
 $one=@(& $generator -OutputDirectory $single -Lab LAB01)
 if($one.Count -ne 1 -or -not [IO.File]::Exists((Join-Path $single 'LAB01_Student.zip'))){throw 'Single package gate failed'}
 $before=$one[0].Hash
 $rejected=$false
 try{$null=& $generator -OutputDirectory $single -Lab LAB01}catch{$rejected=$true}
 if(-not $rejected -or (Get-FileHash -LiteralPath $one[0].Path).Hash -ne $before){throw 'Overwrite guard failed'}
 Write-Host 'PASS Phase03O single package and no overwrite'
 Write-Host 'PASS Phase03O distribution: 11/11; offline packaging only; tenant runtime NOT RUN.'
}finally{[IO.Directory]::Delete($dir,$true)}
