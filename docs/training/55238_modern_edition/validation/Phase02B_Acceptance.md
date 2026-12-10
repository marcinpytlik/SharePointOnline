# Phase 02B – Acceptance

Baseline 4b7f4a8. Status: IMPLEMENTED, odbiór oczekuje.

| ID | Kryterium | Stan |
|---|---|---|
| B01 | Wykład M01, cele, 45 min, diagram, role i narzędzia | do przeglądu |
| B02 | Dwa demo po 15 min, preflight i rollback | do przeglądu |
| B03 | 30 min praktyki, runbook, źródła | do przeglądu |
| B04 | Dwa skrypty read-only względem tenantu | do przeglądu |
| B05 | Parser PowerShell obu plików | NOT RUN |
| B06 | Service Health na tenantcie | NOT RUN |
| B07 | Inventory na tenantcie | NOT RUN |
| B08 | Indeks i traceability z aktualnym statusem | do przeglądu |

## Lokalny test parsera (bez logowania)
```powershell
$root = '.\docs\training\55238_modern_edition\scripts'
$files = @(Get-ChildItem $root -Filter 'Get-M01*.ps1' -File)
if ($files.Count -ne 2) { throw "Expected 2 scripts, found $($files.Count)" }
foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { $errors | Format-List; throw "Parse failed: $($file.Name)" }
    Write-Host "PASS syntax: $($file.Name)"
}
```
Parser nie potwierdza dostępności cmdletów ani poprawności działania. Runtime wymaga testowego tenantu, uprawnień i zatwierdzonych zgód. Nie uruchamiać obu demonstracji w istniejących sesjach administracyjnych. Wyniki zanonimizowane, bez sekretów. Następna faza: 02C.
