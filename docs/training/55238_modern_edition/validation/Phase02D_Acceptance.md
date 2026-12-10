# Phase 02D – Acceptance

Baseline 4168392. Status IMPLEMENTED; odbiór oczekuje.

| ID | Kryterium | Stan |
|---|---|---|
| D01 | Wykład 40 min, demo 30 min, praktyka 35 min | do przeglądu |
| D02 | Profile, targeting i test ACL | NOT RUN |
| D03 | Raport Graph v1.0, agregaty bez właścicieli | NOT RUN |
| D04 | Offboarding tabletop, bez zmian tenantu | NOT RUN |
| D05 | Aktualna dokumentacja unlicensed storage i retencji | do przeglądu |
| D06 | Parser regresji 4 skryptów | NOT RUN |
| D07 | Runbook, indeks, traceability | do przeglądu |

```powershell
$files = @(Get-ChildItem .\docs\training\55238_modern_edition\scripts -Filter '*.ps1' -File)
if ($files.Count -ne 4) { throw "Expected 4 scripts, found $($files.Count)" }
foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { $errors | Format-List; throw "Parse failed: $($file.Name)" }
    Write-Host "PASS syntax: $($file.Name)"
}
```

Runtime M03: zgodność daty i zakresu raportu z GUI, nieujemna liczba bajtów, brak nazw i URL użytkowników, usunięcie pliku tymczasowego, zamknięcie sesji. Parser nie potwierdza cmdletów ani uprawnień. Testy tenantowe w Phase 06. Następna faza: 02E.
