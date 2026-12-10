#Requires -Version 7.4
[CmdletBinding()]
param([Parameter(Mandatory)][string]$OutputDirectory,
 [ValidateSet('All','LAB00','LAB01','LAB02','LAB03','LAB04','LAB05','LAB06','LAB07','LAB08','LAB09','CAPSTONE')][string]$Lab='All')
$ErrorActionPreference='Stop'
$student=Split-Path $PSScriptRoot -Parent
$root=Split-Path $student -Parent
$catalog=[ordered]@{
 LAB00=@('LAB00_Preflight',15,'T01 T02 T03 T04','Sprawdź stanowisko, konto, MFA i zakres.')
 LAB01=@('LAB01_Microsoft365_Administration',30,'T01 T02 T03 T04 T05 T06 E01 C01','Zdiagnozuj incydent portalu, stan usług i inwentaryzację.')
 LAB02=@('LAB02_Sites_Hubs_Permissions',55,'T01 T02 T03 T04 T05 T06 E01 C01','Sprawdź hub, ACL A/B i przywróć dziedziczenie.')
 LAB03=@('LAB03_UserProfiles_OneDrive',35,'T01 T02 T03 T04 T05 T06 E01 C01','Porównaj profile, targeting, udostępnij plik i cofnij dostęp.')
 LAB04=@('LAB04_DataIntegration_Automation',45,'T01 T02 T03 T04 T05 T06 E01 C01','Sprawdź listę, flow i cztery decyzje zakupowe.')
 LAB05=@('LAB05_Taxonomy_ManagedMetadata',35,'T01 T02 T03 T04 T05 T06 E01 C01','Zweryfikuj terminy, typ zawartości i propagację.')
 LAB06=@('LAB06_MicrosoftSearch',30,'T01 T02 T03 T04 T05 T06 E01 C01','Wykonaj KeyQL i kontrole A/B.')
 LAB07=@('LAB07_SPFx_AppManagement',40,'T01 T02 T03 T04 T05 T06 E01 C01','Sprawdź pakiety, instalację, upgrade i plan rollback.')
 LAB08=@('LAB08_Purview_InformationGovernance',55,'T01 T02 T03 T04 T05 T06 E01 C01','Przeanalizuj governance, symulację DLP i audyt.')
 LAB09=@('LAB09_OperationalAdministration',40,'T01 T02 T03 T04 T05 T06 E01 C01','Porównaj baseline, DHC i odzyskaj plik.')
 CAPSTONE=@('CAPSTONE_EnterpriseITPortal',90,((1..30|ForEach-Object{'C{0:D2}' -f $_}) -join ' '),'Zintegruj dowody wszystkich obszarów.')
}
$assetMap=@{
 LAB00=@();LAB01=@();LAB02=@('Test.txt');LAB03=@('M03Share.txt')
 LAB04=@('PurchaseRequests.xlsx');LAB05=@('M06Public.docx','M06Restricted.docx','M05ITPolicy.docx')
 LAB06=@('M06Public.docx','M06Restricted.docx');LAB07=@()
 LAB08=@('M08Audit.docx','M08DlpPositive.docx','M08DlpNegative.docx');LAB09=@()
 CAPSTONE=@('CAP-IT-Policy.docx','CAP-IT-Restricted.docx')
}
if(-not [IO.Path]::IsPathFullyQualified($OutputDirectory)){throw 'Use absolute private output path.'}
$out=[IO.Path]::GetFullPath($OutputDirectory)
if(-not [IO.Directory]::Exists($out)){throw 'Create output directory first.'}
$a=[IO.DirectoryInfo]::new($out)
while($a){if(($a.Attributes -band [IO.FileAttributes]::ReparsePoint) -or (Test-Path -LiteralPath (Join-Path $a.FullName '.git'))){throw 'Git/reparse output prohibited.'};$a=$a.Parent}
$ids=@(if($Lab -eq 'All'){$catalog.Keys}else{$Lab})
foreach($id in $ids){if(Test-Path -LiteralPath (Join-Path $out ($id+'_Student.zip'))){throw "Existing ZIP: $id"}}
$work=Join-Path $out ('.stage-'+[guid]::NewGuid().ToString('N'))
$null=[IO.Directory]::CreateDirectory($work)
function WriteText($path,[string]$value){
 $null=[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
 [IO.File]::WriteAllText($path,$value,[Text.UTF8Encoding]::new($false))
}
function CopySafe($source,$dest){
 if(-not [IO.File]::Exists($source)){throw "Missing source: $source"}
 if(([IO.File]::GetAttributes($source) -band [IO.FileAttributes]::ReparsePoint)){throw "Reparse source: $source"}
 $null=[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest))
 [IO.File]::Copy($source,$dest,$false)
}
$linkRx=[regex]'\[([^\]\r\n]+)\]\(([^)\r\n]+)\)'
function AssertPackage($package){
 foreach($file in Get-ChildItem -LiteralPath $package -Recurse -File -Filter '*.md'){
  $raw=[IO.File]::ReadAllText($file.FullName)
  if($raw -match '(?i)\.\\docs\\training\\|student/data/|student\\data\\'){throw "Repository path remains: $($file.Name)"}
  foreach($m in $linkRx.Matches($raw)){
   $target=$m.Groups[2].Value
   if($target -match '^https?://|^#'){continue}
   $full=[IO.Path]::GetFullPath((Join-Path $file.DirectoryName (($target -split '#',2)[0])))
   $rel=[IO.Path]::GetRelativePath($package,$full).Replace('\','/')
   if($rel -match '^\.\.(/|$)' -or -not [IO.File]::Exists($full)){throw "Unresolved package link: $($file.Name) => $target"}
  }
 }
}
try{
 $generated=Join-Path $work 'generated'
 $null=[IO.Directory]::CreateDirectory($generated)
 if(@($ids | Where-Object {$assetMap[$_].Count -gt 0}).Count){$null=& (Join-Path $student 'assets/Generate-LabAssets.ps1') -OutputDirectory $generated}
 foreach($id in $ids){
  $spec=$catalog[$id]
  $package=Join-Path $work $id
  $null=[IO.Directory]::CreateDirectory($package)
  $mainSource='labs/'+$spec[0]+'.md'
  $map=[ordered]@{}
  $map[$mainSource]='01_Lab_Manual.md'
  $map['00_Safety.md']='00_Safety.md'
  $map['00_Environment.md']='00_Environment.md'
  $map['00_Cleanup.md']='05_Cleanup.md'
  $map['templates/Evidence.md']='03_Student_Report.md'
  $map['architecture/Role_Matrix.md']='architecture/Role_Matrix.md'
  $map['assessment/Assessment_Standard.md']='assessment/Assessment_Standard.md'
  $queue=[Collections.Generic.Queue[string]]::new()
  foreach($key in $map.Keys){$queue.Enqueue($key)}
  $scripts=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  while($queue.Count){
   $source=$queue.Dequeue()
   $dest=$map[$source]
   $path=Join-Path $student $source
   if(-not [IO.File]::Exists($path)){throw "Missing student dependency: $source"}
   if([IO.Path]::GetExtension($source) -ne '.md'){CopySafe $path (Join-Path $package $dest);continue}
   $raw=[IO.File]::ReadAllText($path)
   if($source -eq 'labs/LAB00_Preflight.md'){
    $raw=@'
# LAB00 – przygotowanie stanowiska (15 min)

1. Rozpakuj ZIP do prywatnego katalogu; otwórz PowerShell 7.4+ w katalogu paczki. Git nie jest wymagany.
2. Przeczytaj Safety, Environment i Role Matrix. Potwierdź przypisany tenant, rolę i zakres z prowadzącym. Nie zapisuj sekretów.
3. Uruchom $PSVersionTable oraz Get-Module -ListAvailable Microsoft.Online.SharePoint.PowerShell,PnP.PowerShell,Microsoft.Graph.Authentication,Microsoft.Graph.Reports,ExchangeOnlineManagement. Zapisz wersje; brak modułu zgłoś.
4. Sprawdź obecność sześciu głównych plików MD i Safety. Testy regresji repozytorium wykonuje prowadzący.
5. Przygotuj niezależne profile A/B; otwórz tylko zatwierdzony adres labu, potwierdź konto i MFA. Brak dostępu = BLOCKED runtime.
6. Odrzuć proponowany adres produkcyjny bez logowania. Uzupełnij raport T01 (stanowisko), T02 (tenant/konto), T03 (odrzucony zakres), T04 (brak sekretów). Prowadzący potwierdza go/no-go. Zamknij zbędne sesje; bez zmian tenantu.

Expected result: gotowość stanowiska i jawne ograniczenia; nie jest to dowód regresji źródłowego kursu.
'@
   }
   if($source -eq '00_Environment.md'){$raw=$raw.Replace('git --version','')}
   $raw=$raw.Replace('.\docs\training\55238_modern_edition\scripts\','.\scripts\').Replace('.\docs\training\55238_modern_edition\student\data','.\data').Replace('.\docs\training\55238_modern_edition\scripts','.\scripts').Replace('.\docs\training\55238_modern_edition','.')
   $raw=$raw.Replace('student/data/','data/')
   if($source -eq 'templates/Evidence.md'){
    $rows=($spec[2].Split(' ') | ForEach-Object{"| $_ | | | NOT RUN | |"}) -join [Environment]::NewLine
    $raw=[regex]::Replace($raw,'(?m)^\| T01 \| \| \| NOT RUN \| \|\r?\n\| T02 \| \| \| NOT RUN \| \|', {param($m) $rows})
   }
   $raw=$linkRx.Replace($raw,{
    param($m)
    $label=$m.Groups[1].Value;$target=$m.Groups[2].Value
    if($target -match '^https?://|^#'){return $m.Value}
    $parts=$target -split '#',2
    $absolute=[IO.Path]::GetFullPath((Join-Path ([IO.Path]::GetDirectoryName($path)) $parts[0]))
    $relative=[IO.Path]::GetRelativePath($student,$absolute).Replace('\','/')
    if($relative -notmatch '^(labs/[^/]+\.md|data/[^/]+\.(csv|json|txt)|scenarios/[^/]+\.md|architecture/Role_Matrix\.md|assessment/(Assessment_Standard|Capstone_Rubric)\.md|templates/(Evidence|Capstone_Handover)\.md|00_(Safety|Environment|Cleanup)\.md)$'){
     return "$label (materiał omawiany przez prowadzącego)"
    }
    if(-not $map.Contains($relative)){
     $map[$relative]=if($relative.StartsWith('labs/')){"references/$relative"}else{$relative}
     $queue.Enqueue($relative)
    }
    $targetPath=Join-Path $package $map[$relative]
    $from=[IO.Path]::GetDirectoryName((Join-Path $package $dest))
    $local=[IO.Path]::GetRelativePath($from,$targetPath).Replace('\','/')
    if($parts.Count -eq 2){$local+='#'+$parts[1]}
    return "[$label]($local)"
   })
   foreach($match in [regex]::Matches($raw,'(?:Get-M0[1-9][A-Za-z]+|Compare-M09TenantBaseline)\.ps1')){$null=$scripts.Add($match.Value)}
   WriteText (Join-Path $package $dest) $raw
  }
  foreach($script in $scripts){CopySafe (Join-Path $root "scripts/$script") (Join-Path $package "scripts/$script")}
  foreach($asset in $assetMap[$id]){CopySafe (Join-Path $generated $asset) (Join-Path $package "data/$asset")}
  $offline=if($id -eq 'LAB00'){'Bez tenantu wykonaj kontrolę lokalną LAB00.'}else{'Alternatywa: [tabletop](scenarios/'+$id+'_Offline.md).'}
  WriteText (Join-Path $package '00_START_HERE.md') @"
# $id – Student Package

Czas: $($spec[1]) min. Rozpakuj cały ZIP. Git nie jest wymagany.
1. Otwórz [zadanie](02_Student_Assignment.md), [Safety](00_Safety.md) i [Environment](00_Environment.md).
2. Otwórz [instrukcję](01_Lab_Manual.md). Czytaj wymagania i wykonuj Exercises; nie powtarzaj obu wersji instrukcji.
3. Polecenia PowerShell uruchamiaj z katalogu paczki, nie z scripts/scenarios. Użyj Set-Location z rzeczywistą ścieżką rozpakowanego folderu.
4. $offline
5. Uzupełnij [raport](03_Student_Report.md), sprawdź [diagnostykę](04_Troubleshooting.md) i [cleanup](05_Cleanup.md). Oddaj raport prywatnym kanałem wskazanym przez prowadzącego.
6. Brak licencji, ról, flow, indeksu, pakietu SPFx lub tenantu = BLOCKED/NOT RUN dla runtime; tabletop oceniany oddzielnie. Nie przyznawaj sobie uprawnień.

Dane logowania, adresy i zatwierdzenia otrzymasz osobno. Nie są w ZIP.
"@
  WriteText (Join-Path $package '02_Student_Assignment.md') @"
# Zadanie – $id

Czas: $($spec[1]) min.
$($spec[3])

Wykonaj [instrukcję](01_Lab_Manual.md) w zatwierdzonym zakresie. Testy: $($spec[2]).
Oddaj [raport](03_Student_Report.md) z rzeczywistymi obserwacjami, UTC, ograniczeniami i cleanup. Nie kopiuj przewidywanych wyników jako dowodów. Kryteria i punkty: instrukcja oraz [standard](assessment/Assessment_Standard.md). LAB00 ma bramkę go/no-go zamiast punktów.
"@
  WriteText (Join-Path $package '04_Troubleshooting.md') @"
# Diagnostyka – $id

- 401/403: sprawdź konto, tenant, rolę, consent i MFA z prowadzącym.
- Brak modułu lub funkcji: zapisz wersję i BLOCKED; nie instaluj samodzielnie.
- Brak wyniku: sprawdź scope, kontrole pozytywne, propagację i UTC.
- Nieoczekiwany dostęp lub obcy tenant: STOP, przerwij operacje, zgłoś prowadzącemu.
- Szczegóły właściwe dla labu i rollback: [instrukcja](01_Lab_Manual.md).
- $offline
"@
  AssertPackage $package
  $zipPath=Join-Path $work ($id+'_Student.zip')
  [IO.Compression.ZipFile]::CreateFromDirectory($package,$zipPath,[IO.Compression.CompressionLevel]::Optimal,$false)
 }
 foreach($id in $ids){$name=$id+'_Student.zip';[IO.File]::Move((Join-Path $work $name),(Join-Path $out $name),$false)}
 foreach($id in $ids){Get-FileHash -LiteralPath (Join-Path $out ($id+'_Student.zip')) -Algorithm SHA256}
}finally{[IO.Directory]::Delete($work,$true)}
