# Phase 02E – Acceptance

Baseline 31b4997. IMPLEMENTED; odbiór oczekuje.

| ID | Kryterium | Stan |
|---|---|---|
| E01 | Wykład 40 min, demo 35 min, praktyka 45 min | do przeglądu |
| E02 | Kontrakt listy i test ACL | NOT RUN |
| E03 | Approval auto/approve/reject/error | NOT RUN |
| E04 | DLP/ACP i orphaned flow tabletop | NOT RUN |
| E05 | Read-only Graph schema, zakres labowy i kontrola kontekstu | do przeglądu |
| E06 | Parser regresji 5 skryptów | NOT RUN |
| E07 | Governance matrix, runbook, indeks, traceability | do przeglądu |

```powershell
$files = @(Get-ChildItem .\docs\training\55238_modern_edition\scripts -Filter '*.ps1' -File)
if ($files.Count -ne 5) { throw "Expected 5 scripts, found $($files.Count)" }
foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { $errors | Format-List; throw "Parse failed: $($file.Name)" }
    Write-Host "PASS syntax: $($file.Name)"
}
```

Runtime (fresh session, lab tenant and preapproved delegated scope):
```powershell
.\docs\training\55238_modern_edition\scripts\Get-M04ListSchema.ps1 -TenantId '<lab GUID>' -SiteUrl 'https://TENANT.sharepoint.com/sites/LAB55238-M04-Purchases' -ListId '<PurchaseRequests GUID>'
```
Zastąp oba GUID rzeczywistymi. Wymagana lista PurchaseRequests. Oczekiwane: schemat bez odczytu elementów; kolumny porównane z GUI. Negatywne testy: błędny host, prefiks, GUID, niezgodny tenant/lista. Graph Sites.Read.All jest szerokie; nie nadawaj zgód na produkcji. Parser nie sprawdza działania cmdletów. Żaden flow nie został wdrożony przez tę fazę; demonstracja opiera się na przygotowaniu ręcznym według scenariusza 55215. Runtime w Phase 06. Następna faza 02F.
