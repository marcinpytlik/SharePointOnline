# Phase 02G – Acceptance

Baseline d07cd94. IMPLEMENTED; odbiór oczekuje.

| ID | Kryterium | Stan |
|---|---|---|
| G01 | 35 min wykładu, 25 demo, 30 praktyka | do przeglądu |
| G02 | KeyQL i pozytywna kontrola | NOT RUN |
| G03 | Mapowanie i reindex biblioteki | NOT RUN |
| G04 | Macierz dwóch kont, ACL i search | NOT RUN |
| G05 | Odczyt PnP, jawny ClientId, ograniczona strona wyników | do przeglądu |
| G06 | Parser regresji 7 skryptów | NOT RUN |
| G07 | Indeks, traceability, runbook | do przeglądu |

```powershell
$files = @(Get-ChildItem .\docs\training\55238_modern_edition\scripts -Filter '*.ps1' -File)
if ($files.Count -ne 7) { throw "Expected 7 scripts, found $($files.Count)" }
foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { $errors | Format-List; throw "Parse failed: $($file.Name)" }
    Write-Host "PASS syntax: $($file.Name)"
}
```

Runtime w świeżym PS7 zgodnym z wersją PnP:
```powershell
.\docs\training\55238_modern_edition\scripts\Get-M06SearchDiagnostics.ps1 -SiteUrl 'https://TENANT.sharepoint.com/sites/LAB55238-M05-HR' -ClientId '<approved GUID>' -FileName M06Public.docx
```
Zastąp placeholdery. Sprawdź shape odpowiedzi PnP, pozytywne kontrole, nieprawidłowy URL, niedozwoloną nazwę, oba konta i oba pliki. Skrypt nie eksportuje URL ani treści. ExactNameHits dotyczy maksymalnie 50 zwróconych rekordów; nie jest pełną liczbą ani dowodem ACL. Testy tenantowe w Phase 06. Następna faza 02H.
