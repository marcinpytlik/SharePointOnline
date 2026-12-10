#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase03M.ps1')
$root=Split-Path $PSScriptRoot -Parent
$assets=Join-Path $root 'student/assets'
$generator=Join-Path $assets 'Generate-LabAssets.ps1'
$tokens=$null;$errors=$null
$null=[System.Management.Automation.Language.Parser]::ParseFile($generator,[ref]$tokens,[ref]$errors)
if($errors.Count){throw $errors[0].Message}
$dir=Join-Path ([IO.Path]::GetTempPath()) ('55238-'+[guid]::NewGuid().ToString('N'))
$null=[IO.Directory]::CreateDirectory($dir)
function ReadPart($zip,$name){
 $e=$zip.GetEntry($name)
 if($null -eq $e){throw "Missing OOXML part: $name"}
 $reader=[IO.StreamReader]::new($e.Open())
 try{[xml]$reader.ReadToEnd()}finally{$reader.Dispose()}
}
try{
 $hashes=@(& $generator -OutputDirectory $dir)
 if($hashes.Count -ne 11 -or @(Get-ChildItem -LiteralPath $dir -File).Count -ne 11){throw 'Asset count mismatch.'}
 foreach($h in $hashes){if((Get-FileHash -LiteralPath $h.Path).Hash -ne $h.Hash){throw 'Hash mismatch.'}}
 $docs=@('M06Public','M06Restricted','M05ITPolicy','CAP-IT-Policy','CAP-IT-Restricted','M08Audit','M08DlpPositive','M08DlpNegative')
 foreach($name in $docs){
  $zip=[IO.Compression.ZipFile]::OpenRead((Join-Path $dir ($name+'.docx')))
  try{
   $null=ReadPart $zip '[Content_Types].xml';$null=ReadPart $zip '_rels/.rels'
   $doc=ReadPart $zip 'word/document.xml'
   $marker=$doc.InnerText.Contains('LAB55238-M08-DLP-TEST')
   if($marker -ne ($name -eq 'M08DlpPositive')){throw 'DLP marker mismatch.'}
  }finally{$zip.Dispose()}
 }
 $zip=[IO.Compression.ZipFile]::OpenRead((Join-Path $dir 'PurchaseRequests.xlsx'))
 try{
  foreach($part in @('[Content_Types].xml','_rels/.rels','xl/workbook.xml','xl/_rels/workbook.xml.rels')){$null=ReadPart $zip $part}
  $sheet=ReadPart $zip 'xl/worksheets/sheet1.xml'
  $values=@($sheet.SelectNodes("//*[local-name()='c' and starts-with(@r,'B')]/*[local-name()='v']") | ForEach-Object InnerText)
  if(($values -join ',') -ne '300,1000,2500,5000'){throw 'Purchase amount mismatch.'}
 }finally{$zip.Dispose()}
 $rejected=$false
 try{$null=& $generator -OutputDirectory $dir}catch{$rejected=$true}
 if(-not $rejected){throw 'Overwrite guard failed.'}
 Write-Host 'PASS Phase03N asset generation: 11/11; OOXML parts, marker, purchase amounts, hashes and no overwrite'
 foreach($path in @('README.md','powerautomate/Build-Flow.md','spfx/README.md','spfx/LabNoticeWebPart.ts')){
  if(-not(Test-Path -LiteralPath (Join-Path $assets $path) -PathType Leaf)){throw "Missing asset documentation: $path"}
 }
 if(-not(Test-Path -LiteralPath (Join-Path $root 'instructor/architecture/Phase03N_Provisioning.md'))){throw 'Missing provisioning runbook.'}
 Write-Host 'PASS Phase03N preparation files; SPFx build and flow runtime NOT RUN'
}finally{[IO.Directory]::Delete($dir,$true)}
Write-Host 'PASS Phase03N offline assets; Office rendering, SPFx packages and tenant runtime NOT RUN.'
