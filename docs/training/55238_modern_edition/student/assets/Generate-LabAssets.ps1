#Requires -Version 7.4
[CmdletBinding()]
param([Parameter(Mandatory)][string]$OutputDirectory)
$ErrorActionPreference='Stop'
if(-not [IO.Path]::IsPathFullyQualified($OutputDirectory)){throw 'Use an absolute private output path outside Git.'}
$dir=[IO.Path]::GetFullPath($OutputDirectory)
if(-not [IO.Directory]::Exists($dir)){throw 'Create a private output directory first.'}
$a=[IO.DirectoryInfo]::new($dir)
while($a){if(($a.Attributes -band [IO.FileAttributes]::ReparsePoint) -or (Test-Path -LiteralPath (Join-Path $a.FullName '.git'))){throw 'Git/reparse output prohibited.'};$a=$a.Parent}
$docs=[ordered]@{
 'M06Public.docx'=@('Contoso HR – public within lab','Synthetic onboarding policy. Reference LAB-M06-PUBLIC. No personal data.')
 'M06Restricted.docx'=@('Contoso HR – restricted lab','Synthetic restricted policy. Reference LAB-M06-RESTRICTED. No personal data.')
 'M05ITPolicy.docx'=@('Contoso IT policy','Synthetic IT policy. Reference LAB-M05-IT.')
 'CAP-IT-Policy.docx'=@('Contoso IT portal policy','Synthetic capstone policy. Reference CAP-IT-POLICY.')
 'CAP-IT-Restricted.docx'=@('Contoso IT restricted','Synthetic document for A/B access test.')
 'M08Audit.docx'=@('Contoso audit test','Synthetic document for upload, access and modification.')
 'M08DlpPositive.docx'=@('Contoso simulation positive','LAB55238-M08-DLP-TEST')
 'M08DlpNegative.docx'=@('Contoso simulation negative','Ordinary synthetic training content.')
}
$ns='http://schemas.openxmlformats.org/package/2006/relationships'
$ct='http://schemas.openxmlformats.org/package/2006/content-types'
$office='http://schemas.openxmlformats.org/officeDocument/2006/relationships'
$word='http://schemas.openxmlformats.org/wordprocessingml/2006/main'
$sheet='http://schemas.openxmlformats.org/spreadsheetml/2006/main'
function EscapeXml([string]$s){[Security.SecurityElement]::Escape($s)}
function WritePackage($path,$entries){
 $stream=[IO.File]::Open($path,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write)
 try{
  $zip=[IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Create,$true)
  try{foreach($key in $entries.Keys){$entry=$zip.CreateEntry($key);$writer=[IO.StreamWriter]::new($entry.Open(),[Text.UTF8Encoding]::new($false));try{$writer.Write($entries[$key])}finally{$writer.Dispose()}}}finally{$zip.Dispose()}
 }finally{$stream.Dispose()}
}
$names=@($docs.Keys)+@('PurchaseRequests.xlsx','Test.txt','M03Share.txt')
foreach($name in $names){if(Test-Path -LiteralPath (Join-Path $dir $name)){throw "Existing asset: $name"}}
foreach($name in $docs.Keys){
 $paragraphs=($docs[$name]|ForEach-Object{'<w:p><w:r><w:t>'+ (EscapeXml $_)+'</w:t></w:r></w:p>'}) -join ''
 WritePackage (Join-Path $dir $name) ([ordered]@{
 '[Content_Types].xml'="<Types xmlns='$ct'><Default Extension='rels' ContentType='application/vnd.openxmlformats-package.relationships+xml'/><Default Extension='xml' ContentType='application/xml'/><Override PartName='/word/document.xml' ContentType='application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml'/></Types>"
 '_rels/.rels'="<Relationships xmlns='$ns'><Relationship Id='rId1' Type='$office/officeDocument' Target='word/document.xml'/></Relationships>"
 'word/document.xml'="<w:document xmlns:w='$word'><w:body>$paragraphs<w:sectPr/></w:body></w:document>"
 })
}
$data=Import-Csv -LiteralPath (Join-Path $PSScriptRoot '../data/PurchaseRequests.csv')
$rows='<row r="1"><c r="A1" t="inlineStr"><is><t>Title</t></is></c><c r="B1" t="inlineStr"><is><t>Amount</t></is></c><c r="C1" t="inlineStr"><is><t>RequestStatus</t></is></c></row>'
$i=1
foreach($row in $data){$i++;$amount=[int]$row.Amount;$title=EscapeXml $row.Title;$status=EscapeXml $row.RequestStatus;$rows+="<row r='$i'><c r='A$i' t='inlineStr'><is><t>$title</t></is></c><c r='B$i'><v>$amount</v></c><c r='C$i' t='inlineStr'><is><t>$status</t></is></c></row>"}
WritePackage (Join-Path $dir 'PurchaseRequests.xlsx') ([ordered]@{
 '[Content_Types].xml'="<Types xmlns='$ct'><Default Extension='rels' ContentType='application/vnd.openxmlformats-package.relationships+xml'/><Default Extension='xml' ContentType='application/xml'/><Override PartName='/xl/workbook.xml' ContentType='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml'/><Override PartName='/xl/worksheets/sheet1.xml' ContentType='application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml'/></Types>"
 '_rels/.rels'="<Relationships xmlns='$ns'><Relationship Id='rId1' Type='$office/officeDocument' Target='xl/workbook.xml'/></Relationships>"
 'xl/workbook.xml'="<workbook xmlns='$sheet' xmlns:r='$office'><sheets><sheet name='PurchaseRequests' sheetId='1' r:id='rId1'/></sheets></workbook>"
 'xl/_rels/workbook.xml.rels'="<Relationships xmlns='$ns'><Relationship Id='rId1' Type='$office/worksheet' Target='worksheets/sheet1.xml'/></Relationships>"
 'xl/worksheets/sheet1.xml'="<worksheet xmlns='$sheet'><sheetData>$rows</sheetData></worksheet>"
})
foreach($name in @('Test.txt','M03Share.txt')){$s=[IO.File]::Open((Join-Path $dir $name),[IO.FileMode]::CreateNew);try{$bytes=[Text.Encoding]::UTF8.GetBytes('Synthetic Contoso training document.');$s.Write($bytes,0,$bytes.Length)}finally{$s.Dispose()}}
foreach($name in $names){Get-FileHash -LiteralPath (Join-Path $dir $name) -Algorithm SHA256}
