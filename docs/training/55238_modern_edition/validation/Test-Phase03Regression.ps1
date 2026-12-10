#Requires -Version 5.1
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'Test-Phase02Syntax.ps1')
& (Join-Path $PSScriptRoot 'Test-Phase03A.ps1')
$root = Split-Path $PSScriptRoot -Parent
$student = Join-Path $root 'student'
$required = @('labs/LAB01_Microsoft365_Administration.md','scenarios/LAB01_Offline.md','data/LAB01_ServiceHealth.csv','data/LAB01_SiteInventory.csv')
foreach ($p in $required) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB01 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $required[0]) -Raw -Encoding UTF8
foreach ($marker in @('30 min','Get-M01ServiceHealth.ps1','Get-M01SiteInventory.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB01 marker: $marker" }
}
$health = @(Import-Csv -LiteralPath (Join-Path $student $required[2]))
if ($health.Count -ne 3 -or ($health[0].PSObject.Properties.Name -join ',') -ne 'Service,Status' -or ($health.Service -join '|') -ne 'Exchange Online|Microsoft Teams|SharePoint Online' -or @($health | Where-Object Status -ne 'serviceOperational').Count -ne 0) { throw 'Invalid LAB01 health fixture.' }
$inv = @(Import-Csv -LiteralPath (Join-Path $student $required[3]))
if ($inv.Count -ne 3 -or ($inv[0].PSObject.Properties.Name -join ',') -ne 'Template,SiteCount,StorageUsageMB' -or ($inv.Template -join '|') -ne 'GROUP#0|SITEPAGEPUBLISHING#0|STS#3' -or ($inv.SiteCount -join ',') -ne '8,3,4' -or ($inv.StorageUsageMB -join ',') -ne '40960,6144,8192') { throw 'Invalid LAB01 inventory fixture.' }
if (($inv | Measure-Object SiteCount -Sum).Sum -ne 15 -or ($inv | Measure-Object StorageUsageMB -Sum).Sum -ne 55296) { throw 'Invalid LAB01 fixture totals.' }
foreach ($name in @('Test-Phase03A.ps1','Test-Phase03Regression.ps1')) {
 $tokens = $null; $errors = $null
 [void][System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot $name),[ref]$tokens,[ref]$errors)
 if ($errors.Count) { throw "Validation parser failed: $name" }
}
Write-Host 'PASS LAB01 files: 4/4'
Write-Host 'PASS LAB01 fixture schemas and values'
$lab02 = @('labs/LAB02_Sites_Hubs_Permissions.md','scenarios/LAB02_Offline.md','data/LAB02_AccessMatrix.csv','data/LAB02_SharingCases.csv')
foreach ($p in $lab02) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB02 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $lab02[0]) -Raw -Encoding UTF8
foreach ($marker in @('55 min','Get-M02SitePolicy.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB02 marker: $marker" }
}
$matrix = @(Import-Csv -LiteralPath (Join-Path $student $lab02[2]))
if ($matrix.Count -ne 18 -or ($matrix[0].PSObject.Properties.Name -join ',') -ne 'Phase,Resource,Actor,Expected') { throw 'Invalid LAB02 access matrix schema.' }
foreach ($phase in @('Before','After','Rollback')) {
 foreach ($resource in @('HR','ACL-Site','ACL-Document')) {
  foreach ($actor in @('A','B')) {
   $rows = @($matrix | Where-Object { $_.Phase -ceq $phase -and $_.Resource -ceq $resource -and $_.Actor -ceq $actor })
   $expected = if ($actor -eq 'B' -and ($resource -eq 'HR' -or ($phase -eq 'After' -and $resource -eq 'ACL-Document'))) { 'DENY' } else { 'ALLOW' }
   if ($rows.Count -ne 1 -or $rows[0].Expected -cne $expected) { throw "Invalid LAB02 access matrix: $phase/$resource/$actor" }
  }
 }
}
$sharing = @(Import-Csv -LiteralPath (Join-Path $student $lab02[3]))
if ($sharing.Count -ne 4 -or ($sharing[0].PSObject.Properties.Name -join ',') -ne 'CaseId,TenantSharingCapability,SiteSharingCapability') { throw 'Invalid LAB02 sharing schema.' }
$expectedSharing = @(
 'S01|ExternalUserAndGuestSharing|ExternalUserSharingOnly',
 'S02|ExternalUserSharingOnly|Disabled',
 'S03|ExistingExternalUserSharingOnly|ExistingExternalUserSharingOnly',
 'S04|Disabled|Disabled'
)
for ($i=0; $i -lt $sharing.Count; $i++) {
 $row = $sharing[$i]
 if (('{0}|{1}|{2}' -f $row.CaseId,$row.TenantSharingCapability,$row.SiteSharingCapability) -cne $expectedSharing[$i]) { throw "Invalid LAB02 sharing case: $i" }
}
Write-Host 'PASS LAB02 files: 4/4'
Write-Host 'PASS LAB02 access matrix: 18/18'
Write-Host 'PASS LAB02 sharing cases: 4/4'
$lab03 = @('labs/LAB03_UserProfiles_OneDrive.md','scenarios/LAB03_Offline.md','scenarios/LAB03_Offboarding.md','data/LAB03_OneDriveStorage.csv','data/LAB03_AccessMatrix.csv')
foreach ($p in $lab03) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB03 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $lab03[0]) -Raw -Encoding UTF8
foreach ($marker in @('35 min','Get-M03OneDriveStorage.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB03 marker: $marker" }
}
$offboarding = Get-Content -LiteralPath (Join-Path $student $lab03[2]) -Raw -Encoding UTF8
foreach ($id in @('O01','O02','O03')) {
 if (-not $offboarding.Contains($id)) { throw "Missing offboarding case: $id" }
}
$storage = @(Import-Csv -LiteralPath (Join-Path $student $lab03[3]))
if ($storage.Count -ne 3 -or ($storage[0].PSObject.Properties.Name -join ',') -cne 'Report Refresh Date,Site Type,Storage Used (Byte),Report Date,Report Period') { throw 'Invalid LAB03 storage schema.' }
$dates = @('2026-12-06','2026-12-07','2026-12-08')
$expectedBytes = @(107374182400L,110058536960L,112742891520L)
$expectedGiB = @(100,102.5,105)
for ($i=0; $i -lt $storage.Count; $i++) {
 $row = $storage[$i]
 $bytes = 0L
 if (-not [long]::TryParse([string]$row.'Storage Used (Byte)', [ref]$bytes) -or $bytes -ne $expectedBytes[$i] -or $row.'Report Date' -cne $dates[$i] -or $row.'Report Refresh Date' -cne '2026-12-09' -or $row.'Site Type' -cne 'All' -or $row.'Report Period' -cne '30' -or [math]::Round($bytes / 1GB,3) -ne $expectedGiB[$i]) { throw "Invalid LAB03 storage observation: $i" }
}
$access = @(Import-Csv -LiteralPath (Join-Path $student $lab03[4]))
if ($access.Count -ne 10 -or ($access[0].PSObject.Properties.Name -join ',') -cne 'Phase,Resource,Actor,Expected') { throw 'Invalid LAB03 access schema.' }
$expectedAccess = @(
 'Prepared|TargetedLink|A|VISIBLE',
 'Prepared|TargetedLink|B|HIDDEN',
 'Prepared|TargetPage|A|ALLOW',
 'Prepared|TargetPage|B|ALLOW',
 'Before|OneDriveFile|A|ALLOW',
 'Before|OneDriveFile|B|DENY',
 'Shared|OneDriveFile|A|ALLOW',
 'Shared|OneDriveFile|B|ALLOW',
 'Rollback|OneDriveFile|A|ALLOW',
 'Rollback|OneDriveFile|B|DENY'
)
$actualAccess = @($access | ForEach-Object { '{0}|{1}|{2}|{3}' -f $_.Phase,$_.Resource,$_.Actor,$_.Expected })
if (($actualAccess -join ';') -cne ($expectedAccess -join ';')) { throw 'Invalid LAB03 access observations.' }
Write-Host 'PASS LAB03 files: 5/5'
Write-Host 'PASS LAB03 storage observations: 3/3'
Write-Host 'PASS LAB03 access matrix: 10/10'
Write-Host 'PASS LAB03 offboarding cases: 3/3'
$lab04 = @('labs/LAB04_DataIntegration_Automation.md','scenarios/LAB04_FlowDesign.md','scenarios/LAB04_Offline.md','data/LAB04_ListContract.csv','data/LAB04_TestCases.csv')
foreach ($p in $lab04) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB04 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $lab04[0]) -Raw -Encoding UTF8
foreach ($marker in @('45 min','Get-M04ListSchema.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB04 marker: $marker" }
}
$contract = @(Import-Csv -LiteralPath (Join-Path $student $lab04[3]))
if ($contract.Count -ne 5 -or ($contract[0].PSObject.Properties.Name -join ',') -cne 'InternalName,Type,Required,Constraint') { throw 'Invalid LAB04 list contract schema.' }
$expectedContract = @(
 'Title,text,true,NonEmpty',
 'Amount,currency,true,PositivePLN',
 'RequestStatus,choice,true,New|Pending|Approved|Rejected|Error',
 'DecisionUtc,dateTime,false,UTC',
 'DecisionComment,text,false,Multiline'
)
$actualContract = @($contract | ForEach-Object { '{0},{1},{2},{3}' -f $_.InternalName,$_.Type,$_.Required,$_.Constraint })
if (($actualContract -join ';') -cne ($expectedContract -join ';')) { throw 'Invalid LAB04 list contract values.' }
$cases = @(Import-Csv -LiteralPath (Join-Path $student $lab04[4]))
if ($cases.Count -ne 10 -or ($cases[0].PSObject.Properties.Name -join ',') -cne 'CaseId,Amount,InitialStatus,Event,ExpectedStatus,ExpectedAction,Mode') { throw 'Invalid LAB04 test case schema.' }
$expectedCases = @(
 'P01,300,New,None,Approved,AutoApprove,Runtime',
 'P02,1000,New,None,Approved,AutoApprove,Runtime',
 'P03,2500,New,Approve,Approved,Approval,Runtime',
 'P04,5000,New,Reject,Rejected,Approval,Runtime',
 'N01,0,New,None,NotCreated,RejectInput,Runtime',
 'N02,-1,New,None,NotCreated,RejectInput,Runtime',
 'N03,0,New,BypassForm,Error,RejectInput,Tabletop',
 'N04,2500,New,Timeout,Error,ReconcileApproval,Tabletop',
 'N05,2500,Approved,Replay,Approved,SkipOrReconcile,Tabletop',
 'N06,2500,New,LogWriteFailure,Reconcile,PreserveDecision,Tabletop'
)
$actualCases = @($cases | ForEach-Object { '{0},{1},{2},{3},{4},{5},{6}' -f $_.CaseId,$_.Amount,$_.InitialStatus,$_.Event,$_.ExpectedStatus,$_.ExpectedAction,$_.Mode })
if (($actualCases -join ';') -cne ($expectedCases -join ';')) { throw 'Invalid LAB04 test case values.' }
$purchaseInputs = @(Import-Csv -LiteralPath (Join-Path $student 'data/PurchaseRequests.csv'))
for ($i=0; $i -lt 4; $i++) {
 $case = $cases[$i]
 $amount = [decimal]::Parse($case.Amount,[Globalization.CultureInfo]::InvariantCulture)
 if ($amount -le 0 -or $case.Amount -cne $purchaseInputs[$i].Amount -or $case.InitialStatus -cne $purchaseInputs[$i].RequestStatus) { throw "LAB04 input mismatch: $i" }
 $action = if ($amount -le 1000) { 'AutoApprove' } else { 'Approval' }
 $status = if ($amount -le 1000 -or $case.Event -eq 'Approve') { 'Approved' } elseif ($case.Event -eq 'Reject') { 'Rejected' } else { 'Unknown' }
 if ($case.ExpectedAction -cne $action -or $case.ExpectedStatus -cne $status) { throw "LAB04 business rule mismatch: $i" }
}
Write-Host 'PASS LAB04 files: 5/5'
Write-Host 'PASS LAB04 list contract: 5/5'
Write-Host 'PASS LAB04 test cases: 10/10 (6 runtime candidates, 4 tabletop)'
Write-Host 'PASS LAB04 purchase rule consistency: 4/4'
$lab05 = @('labs/LAB05_Taxonomy_ManagedMetadata.md','scenarios/LAB05_Offline.md','data/LAB05_MetadataContract.csv','data/LAB05_PropagationMatrix.csv','data/LAB05_DocumentFixtures.csv')
foreach ($p in $lab05) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB05 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $lab05[0]) -Raw -Encoding UTF8
foreach ($marker in @('35 min','Get-M05ContentTypeSchema.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB05 marker: $marker" }
}
$metadata = @(Import-Csv -LiteralPath (Join-Path $student $lab05[2]))
if ($metadata.Count -ne 3 -or ($metadata[0].PSObject.Properties.Name -join ',') -cne 'FieldKey,DisplayName,TypeAsString,Required,TermSet,IntroducedIn') { throw 'Invalid LAB05 metadata schema.' }
$expectedMetadata = @('F01|LAB55238 Department|TaxonomyFieldType|false|Departments|V1','F02|LAB55238 Reference|Text|false||V1','F03|LAB55238 ReviewNote|Text|false||V2')
$actualMetadata = @($metadata | ForEach-Object { '{0}|{1}|{2}|{3}|{4}|{5}' -f $_.FieldKey,$_.DisplayName,$_.TypeAsString,$_.Required,$_.TermSet,$_.IntroducedIn })
if (($actualMetadata -join ';') -cne ($expectedMetadata -join ';')) { throw 'Invalid LAB05 metadata contract.' }
$propagation = @(Import-Csv -LiteralPath (Join-Path $student $lab05[3]))
if ($propagation.Count -ne 24 -or ($propagation[0].PSObject.Properties.Name -join ',') -cne 'Version,Site,Scope,FieldKey,Expected') { throw 'Invalid LAB05 propagation schema.' }
foreach ($version in @('V1','V2')) {
 foreach ($site in @('HR','IT')) {
  foreach ($scope in @('Site','Library')) {
   foreach ($field in @('F01','F02','F03')) {
    $rows = @($propagation | Where-Object { $_.Version -ceq $version -and $_.Site -ceq $site -and $_.Scope -ceq $scope -and $_.FieldKey -ceq $field })
    $expected = if ($version -eq 'V1' -and $field -eq 'F03') { 'Absent' } else { 'Present' }
    if ($rows.Count -ne 1 -or $rows[0].Expected -cne $expected) { throw "Invalid LAB05 propagation: $version/$site/$scope/$field" }
   }
  }
 }
}
$docs = @(Import-Csv -LiteralPath (Join-Path $student $lab05[4]))
if ($docs.Count -ne 3 -or ($docs[0].PSObject.Properties.Name -join ',') -cne 'Site,Library,FileName,Department,Reference,AccessA,AccessB') { throw 'Invalid LAB05 document schema.' }
$expectedDocs = @('HR|LabDocuments|M06Public.docx|HR|LAB-M06-PUBLIC|ALLOW|ALLOW','HR|LabDocuments|M06Restricted.docx|HR|LAB-M06-RESTRICTED|ALLOW|DENY','IT|LabDocuments|M05ITPolicy.docx|IT|LAB-M05-IT|NOT_TESTED|NOT_TESTED')
$actualDocs = @($docs | ForEach-Object { '{0}|{1}|{2}|{3}|{4}|{5}|{6}' -f $_.Site,$_.Library,$_.FileName,$_.Department,$_.Reference,$_.AccessA,$_.AccessB })
if (($actualDocs -join ';') -cne ($expectedDocs -join ';')) { throw 'Invalid LAB05 document fixtures.' }
$termLabels = @((Import-Csv -LiteralPath (Join-Path $student 'data/DepartmentTerms.csv')).Label)
foreach ($doc in $docs) {
 if ($termLabels -cnotcontains $doc.Department) { throw "Unknown department: $($doc.Department)" }
}
Write-Host 'PASS LAB05 files: 5/5'
Write-Host 'PASS LAB05 metadata contract: 3/3'
Write-Host 'PASS LAB05 propagation matrix: 24/24'
Write-Host 'PASS LAB05 document fixtures: 3/3 (LAB06 dependencies)'
$lab06 = @('labs/LAB06_MicrosoftSearch.md','scenarios/LAB06_Offline.md','data/LAB06_QueryCases.csv','data/LAB06_SchemaContract.csv','data/LAB06_SecurityMatrix.csv','data/LAB06_DiagnosticCases.csv')
foreach ($p in $lab06) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB06 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $lab06[0]) -Raw -Encoding UTF8
foreach ($marker in @('30 min','Get-M06SearchDiagnostics.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB06 marker: $marker" }
}
$queries = @(Import-Csv -LiteralPath (Join-Path $student $lab06[2]))
if ($queries.Count -ne 6 -or ($queries[0].PSObject.Properties.Name -join ',') -cne 'CaseId,Query,Target,Prerequisite') { throw 'Invalid LAB06 query schema.' }
$prefix = 'Path:"https://TENANT.sharepoint.com/sites/LAB55238-M05-HR/" AND '
$expectedQueries = @(
 'Q01|IsDocument:1|LabDocuments|Indexed',
 'Q02|FileType:docx|LabDocuments|Indexed',
 'Q03|IsDocument:1 AND FileName:"M06Public.docx"|M06Public.docx|Indexed',
 'Q04|IsDocument:1 AND FileName:"M06Restricted.docx"|M06Restricted.docx|Indexed',
 'Q05|LAB55238M06Reference:"LAB-M06-PUBLIC"|M06Public.docx|MappedAndIndexed',
 'Q06|LAB55238M06Reference:"LAB-M06-RESTRICTED"|M06Restricted.docx|MappedAndIndexed'
)
for ($i=0; $i -lt $queries.Count; $i++) {
 $row = $queries[$i]
 if (-not $row.Query.StartsWith($prefix,[StringComparison]::Ordinal)) { throw "Invalid LAB06 query scope: $i" }
 $actual = '{0}|{1}|{2}|{3}' -f $row.CaseId,$row.Query.Substring($prefix.Length),$row.Target,$row.Prerequisite
 if ($actual -cne $expectedQueries[$i]) { throw "Invalid LAB06 query: $i" }
}
$schema = @(Import-Csv -LiteralPath (Join-Path $student $lab06[3]))
if ($schema.Count -ne 1 -or ($schema[0].PSObject.Properties.Name -join ',') -cne 'FieldKey,DisplayName,CrawledProperty,ManagedProperty,Alias,Queryable,Scope') { throw 'Invalid LAB06 mapping schema.' }
$mapping = $schema[0]
if (('{0}|{1}|{2}|{3}|{4}|{5}|{6}' -f $mapping.FieldKey,$mapping.DisplayName,$mapping.CrawledProperty,$mapping.ManagedProperty,$mapping.Alias,$mapping.Queryable,$mapping.Scope) -cne 'F02|LAB55238 Reference|DiscoverActual|VerifiedFreeRefinableStringXX|LAB55238M06Reference|true|SiteCollection') { throw 'Invalid LAB06 mapping contract.' }
$field = @($metadata | Where-Object FieldKey -ceq $mapping.FieldKey)
if ($field.Count -ne 1 -or $field[0].DisplayName -cne $mapping.DisplayName -or $field[0].TypeAsString -cne 'Text') { throw 'LAB06 mapping does not match LAB05.' }
$security = @(Import-Csv -LiteralPath (Join-Path $student $lab06[4]))
if ($security.Count -ne 8 -or ($security[0].PSObject.Properties.Name -join ',') -cne 'Actor,FileName,Surface,Expected') { throw 'Invalid LAB06 security schema.' }
foreach ($doc in @($docs | Where-Object Site -ceq 'HR')) {
 foreach ($actor in @('A','B')) {
  $access = if ($actor -eq 'A') { $doc.AccessA } else { $doc.AccessB }
  foreach ($surface in @('Direct','Search')) {
   $rows = @($security | Where-Object { $_.Actor -ceq $actor -and $_.FileName -ceq $doc.FileName -and $_.Surface -ceq $surface })
   $expected = if ($surface -eq 'Direct') { $access } elseif ($access -eq 'ALLOW') { 'FOUND' } else { 'NOT_FOUND' }
   if ($rows.Count -ne 1 -or $rows[0].Expected -cne $expected) { throw "Invalid LAB06 security case: $actor/$($doc.FileName)/$surface" }
  }
 }
}
$diagnostics = @(Import-Csv -LiteralPath (Join-Path $student $lab06[5]))
if ($diagnostics.Count -ne 6 -or ($diagnostics[0].PSObject.Properties.Name -join ',') -cne 'CaseId,Observation,ExpectedDecision') { throw 'Invalid LAB06 diagnostic schema.' }
$expectedDiagnostics = @('D01|CheckIndexAndScope','D02|CheckMappingAndReindex','D03|CheckIdentityAndPermissions','D04|StopAndEscalate','D05|Inconclusive','D06|ControlledTrimmingEvidence')
for ($i=0; $i -lt $diagnostics.Count; $i++) {
 $row = $diagnostics[$i]
 if ([string]::IsNullOrWhiteSpace($row.Observation) -or ('{0}|{1}' -f $row.CaseId,$row.ExpectedDecision) -cne $expectedDiagnostics[$i]) { throw "Invalid LAB06 diagnostic case: $i" }
}
Write-Host 'PASS LAB06 files: 6/6'
Write-Host 'PASS LAB06 query cases: 6/6'
Write-Host 'PASS LAB06 schema contract: 1/1'
Write-Host 'PASS LAB06 security matrix: 8/8 (LAB05 dependencies)'
Write-Host 'PASS LAB06 diagnostic cases: 6/6'
$lab07 = @('labs/LAB07_SPFx_AppManagement.md','scenarios/LAB07_Offline.md','data/LAB07_PackageContract.csv','data/LAB07_LifecycleMatrix.csv','data/LAB07_ApiReview.csv','data/LAB07_LegacyMigration.csv')
foreach ($p in $lab07) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB07 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $lab07[0]) -Raw -Encoding UTF8
foreach ($marker in @('40 min','Get-M07AppCatalogInventory.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB07 marker: $marker" }
}
function Assert-Lab07Fixture {
 param([string]$Path,[string]$Header,[string[]]$Expected)
 $rows = @(Import-Csv -LiteralPath $Path)
 if ($rows.Count -ne $Expected.Count -or ($rows[0].PSObject.Properties.Name -join ',') -cne $Header) { throw "Invalid LAB07 schema: $Path" }
 $actual = @($rows | ForEach-Object { $_.PSObject.Properties.Value -join '|' })
 if (($actual -join ';') -cne ($Expected -join ';')) { throw "Invalid LAB07 fixture values: $Path" }
}
Assert-Lab07Fixture (Join-Path $student $lab07[2]) 'PackageKey,SolutionKey,ComponentKey,Version,CodeBaseline,Scope,SkipFeatureDeployment,ApiRequestCount,ArtifactState' @(
 'V1|LAB07-SOLUTION|LAB07-WEBPART|1.0.0.0|V1|Site|false|0|NOT_PROVIDED',
 'V2|LAB07-SOLUTION|LAB07-WEBPART|1.1.0.0|V2|Site|false|0|NOT_PROVIDED',
 'V3|LAB07-SOLUTION|LAB07-WEBPART|1.2.0.0|V1|Site|false|0|NOT_PROVIDED'
)
$packages = @(Import-Csv -LiteralPath (Join-Path $student $lab07[2]))
if ([version]$packages[0].Version -ge [version]$packages[1].Version -or [version]$packages[1].Version -ge [version]$packages[2].Version -or $packages[2].CodeBaseline -cne $packages[0].CodeBaseline) { throw 'Invalid forward rollback contract.' }
Assert-Lab07Fixture (Join-Path $student $lab07[3]) 'CaseId,Stage,CatalogVersion,InstalledVersion,Expected,Mode' @(
 'L01|Baseline|None|None|NoTestApp|Runtime',
 'L02|UploadV1|1.0.0.0|None|CatalogOnly|Runtime',
 'L03|InstallV1|1.0.0.0|1.0.0.0|RenderV1|Runtime',
 'L04|UploadV2|1.1.0.0|1.0.0.0|UpgradeRequired|Runtime',
 'L05|UpgradeV2|1.1.0.0|1.1.0.0|RenderV2|Runtime',
 'L06|RegressionV2|1.1.0.0|1.1.0.0|StopAndAssess|Tabletop',
 'L07|ForwardRollback|1.2.0.0|1.2.0.0|RenderV1Behavior|Tabletop',
 'L08|Cleanup|None|None|NoTestApp|Runtime'
)
Assert-Lab07Fixture (Join-Path $student $lab07[4]) 'CaseId,Architecture,Scope,ExpectedDecision' @(
 'A01|SPFx|None|ReviewPackageOnly',
 'A02|SPFx|User.Read|RequireJustification',
 'A03|SPFx|Sites.Read.All|RejectForLab',
 'A04|SeparateBackend|Sites.Selected|ConsentAndResourceGrantRequired'
)
Assert-Lab07Fixture (Join-Path $student $lab07[5]) 'CaseId,Legacy,TargetPattern,Constraint' @(
 'M01|SharePointHostedAddIn|SPFx|ReviewUIAndData',
 'M02|ProviderHostedAddIn|SeparateBackendAndSPFx|ReviewIdentityAndIntegration',
 'M03|AzureACS|EntraApplication|ReviewPermissionsAndResourceScope',
 'M04|CustomScript|SupportedSPFxOrAutomation|ReviewFeatureCompatibility'
)
Write-Host 'PASS LAB07 files: 6/6'
Write-Host 'PASS LAB07 package contract: 3/3 (artifacts NOT PROVIDED)'
Write-Host 'PASS LAB07 lifecycle matrix: 8/8'
Write-Host 'PASS LAB07 API review: 4/4'
Write-Host 'PASS LAB07 migration cases: 4/4'
$lab08 = @('labs/LAB08_Purview_InformationGovernance.md','scenarios/LAB08_Offline.md','data/LAB08_GovernanceCases.csv','data/LAB08_RetentionCases.csv','data/LAB08_DlpCases.csv','data/LAB08_AuditSummary.csv','data/LAB08_AuditCases.csv')
foreach ($p in $lab08) {
 $path = Join-Path $student $p
 if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) { throw "Missing or empty LAB08 file: $p" }
}
$lab = Get-Content -LiteralPath (Join-Path $student $lab08[0]) -Raw -Encoding UTF8
foreach ($marker in @('55 min','Get-M08AuditSummary.ps1','T01','T02','T03','T04','T05','T06','E01','C01','NOT RUN')) {
 if (-not $lab.Contains($marker)) { throw "Missing LAB08 marker: $marker" }
}
function Assert-Lab08Fixture {
 param([string]$Path,[string]$Header,[string[]]$Expected)
 $rows = @(Import-Csv -LiteralPath $Path)
 if ($rows.Count -ne $Expected.Count -or ($rows[0].PSObject.Properties.Name -join ',') -cne $Header) { throw "Invalid LAB08 schema: $Path" }
 $actual = @($rows | ForEach-Object { $_.PSObject.Properties.Value -join '|' })
 if (($actual -join ';') -cne ($Expected -join ';')) { throw "Invalid LAB08 fixture values: $Path" }
}
Assert-Lab08Fixture (Join-Path $student $lab08[2]) 'CaseId,Mechanism,Scenario,ExpectedDecision' @(
 'G01|Sensitivity|Container label applied|VerifyContainerSettingsNotFileLabel',
 'G02|Sensitivity|File encryption planned|ReviewAccessAndClientCompatibility',
 'G03|Taxonomy|Confidential metadata|NotPurviewProtection',
 'G04|eDiscovery|Active hold and deletion request|EscalateToCompliance',
 'G05|PHL|Quota growth|ReviewPolicyAndHoldDoNotDeletePHL',
 'G06|Records|Regulatory record or Preservation Lock|TabletopOnly'
)
Assert-Lab08Fixture (Join-Path $student $lab08[3]) 'CaseId,RetainYears,DeleteAfterYears,Hold,ExpectedDecision' @(
 'R01|7|3|false|PreserveDuringRetention',
 'R02|0|3|true|PreserveUnderHold',
 'R03|7|0|false|RetainOnlyNoAutomaticDeleteAssumed',
 'R04|0|3|false|VerifyAllPoliciesAndStartDate',
 'R05|7|10|false|VerifyDeletionRulesAndStartDate'
)
Assert-Lab08Fixture (Join-Path $student $lab08[4]) 'CaseId,FileName,MarkerPresent,ClassifierState,Mode,Expected' @(
 'D01|M08DlpPositive.docx|true|Approved|Simulation|Match',
 'D02|M08DlpNegative.docx|false|Approved|Simulation|NoMatch',
 'D03|M08DlpPositive.docx|true|Missing|Tabletop|Blocked',
 'D04|M08DlpPositive.docx|true|Approved|Enforcement|NotAuthorized'
)
Assert-Lab08Fixture (Join-Path $student $lab08[5]) 'Operation,MatchedUniqueRecords,ReturnedRecords,UnmatchedScopeRecords,LimitReached,StartUtc,EndUtc' @(
 'FileUploaded|2|8|1|false|2026-12-09T08:00:00Z|2026-12-09T12:00:00Z',
 'FileAccessed|3|8|1|false|2026-12-09T08:00:00Z|2026-12-09T12:00:00Z',
 'FileModified|1|8|1|false|2026-12-09T08:00:00Z|2026-12-09T12:00:00Z'
)
$auditRows = @(Import-Csv -LiteralPath (Join-Path $student $lab08[5]))
$matched = ($auditRows | Measure-Object -Property MatchedUniqueRecords -Sum).Sum
$returned = [int]$auditRows[0].ReturnedRecords
$unmatched = [int]$auditRows[0].UnmatchedScopeRecords
if ($matched -ne 6 -or ($returned - $unmatched - $matched) -ne 1) { throw 'Invalid LAB08 audit reconciliation.' }
$start = [datetimeoffset]::Parse($auditRows[0].StartUtc)
$end = [datetimeoffset]::Parse($auditRows[0].EndUtc)
if ($start.Offset.TotalMinutes -ne 0 -or $end.Offset.TotalMinutes -ne 0 -or ($end - $start).TotalHours -ne 4) { throw 'Invalid LAB08 audit interval.' }
Assert-Lab08Fixture (Join-Path $student $lab08[6]) 'CaseId,Observation,ExpectedDecision' @(
 'A01|Known event missing|CheckIngestScopeAndRole',
 'A02|ReturnedRecords reaches 5000|NarrowIntervalIncomplete',
 'A03|Organization verification fails|StopAndCheckConnection',
 'A04|Zero matches|Inconclusive',
 'A05|Known event found in portal and aggregate plausible|BoundedDiagnosticEvidence'
)
Write-Host 'PASS LAB08 files: 7/7'
Write-Host 'PASS LAB08 governance cases: 6/6'
Write-Host 'PASS LAB08 retention cases: 5/5'
Write-Host 'PASS LAB08 DLP cases: 4/4'
Write-Host 'PASS LAB08 audit summary: 3/3 (6 unique matched records)'
Write-Host 'PASS LAB08 audit diagnostics: 5/5'
Write-Host 'PASS Student Edition regression: LAB00-LAB08; runtime not assessed.'
