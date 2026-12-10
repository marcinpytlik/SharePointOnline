# Phase 02F – Acceptance

Baseline a1fdf46. IMPLEMENTED; odbiór oczekuje.

| ID | Kryterium | Stan |
|---|---|---|
| F01 | 35 min wykładu, 30 demo, 35 praktyka | do przeglądu |
| F02 | Term Store Closed i role | NOT RUN |
| F03 | Typ opublikowany i zastosowany w bibliotece | NOT RUN |
| F04 | Propagacja i porównanie dwóch witryn | NOT RUN |
| F05 | Read-only PnP i jawny ClientId | do przeglądu |
| F06 | Parser regresji 6 skryptów | NOT RUN |
| F07 | Statyczny przegląd dwóch istniejących skryptów | wykonany; runtime NOT RUN |
| F08 | Runbook, indeks, traceability | do przeglądu |

```powershell
$files = @(Get-ChildItem .\docs\training\55238_modern_edition\scripts -Filter '*.ps1' -File)
if ($files.Count -ne 6) { throw "Expected 6 scripts, found $($files.Count)" }
foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { $errors | Format-List; throw "Parse failed: $($file.Name)" }
    Write-Host "PASS syntax: $($file.Name)"
}
```

Runtime: świeży PS7 w wersji wspieranej przez zainstalowany PnP; zatwierdzona aplikacja; test HR/IT, brakujący typ, błędny prefiks, błędne uprawnienia, porównanie GUID z GUI. Skrypt nie odczytuje dokumentów i nie wykonuje zmian tenantowych. TermSetId odczytywany z XML jest diagnostyczny, może być pusty; nie stanowi samodzielnego dowodu poprawnego powiązania. Nie uruchomiono publikacji. Następny etap: 02G.
