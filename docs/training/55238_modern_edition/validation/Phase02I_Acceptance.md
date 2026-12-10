# Phase 02I – Acceptance

Baseline c691922. IMPLEMENTED; odbiór oczekuje.

| ID | Kryterium | Stan |
|---|---|---|
| I01 | 55 min wykładu, 40 demo, 55 praktyka | do przeglądu |
| I02 | Retention design i PHL tabletop | NOT RUN |
| I03 | Audit i znane zdarzenie testowe | NOT RUN |
| I04 | DLP simulation positive/negative | NOT RUN |
| I05 | Bounded read-only Audit, agregacja bez surowych danych | do przeglądu |
| I06 | Parser regresji 9 skryptów | NOT RUN |
| I07 | Macierz licencji, runbook, indeks | do przeglądu |

```powershell
$files = @(Get-ChildItem .\docs\training\55238_modern_edition\scripts -Filter '*.ps1' -File)
if ($files.Count -ne 9) { throw "Expected 9 scripts, found $($files.Count)" }
foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { $errors | Format-List; throw "Parse failed: $($file.Name)" }
    Write-Host "PASS syntax: $($file.Name)"
}
```

Runtime: świeży proces, dedykowany tenant, wcześniej zatwierdzona rola audit. Sprawdź Get-ConnectionInformation i pole Organization w używanej wersji EXO; nie omijaj kontroli gdy brak pola lub niezgodność, zweryfikuj model połączenia i popraw skrypt przed testem. Użyj UTC z offsetem +00:00, przedziału <=24h i jawnego UPN. Skrypt nie jest pełnym eksportem, nie paginuje; wynik może być niekompletny również poniżej limitu. Porównaj z portalem, sprawdź znane zdarzenie, negatywny URL, błędny czas, niewłaściwy tenant. Żadnej aktywacji retencji/hold ani enforcement. Testy runtime w Phase 06. Następna faza 02J.
