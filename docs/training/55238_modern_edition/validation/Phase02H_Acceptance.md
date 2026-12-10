# Phase 02H – Acceptance

Baseline a242650. IMPLEMENTED; odbiór oczekuje.

| ID | Kryterium | Stan |
|---|---|---|
| H01 | 35 min wykładu, 35 demo, 40 praktyka | do przeglądu |
| H02 | App catalog i test zwykłego użytkownika | NOT RUN; pakiet wymagany |
| H03 | Review zgód i tabletop | NOT RUN |
| H04 | Upgrade i rollback | NOT RUN; pakiety wymagane |
| H05 | Read-only inventory i jawny opt-in tenant scope | do przeglądu |
| H06 | Parser regresji 8 skryptów | NOT RUN |
| H07 | Macierz migracji, runbook, indeks | do przeglądu |

```powershell
$files = @(Get-ChildItem .\docs\training\55238_modern_edition\scripts -Filter '*.ps1' -File)
if ($files.Count -ne 8) { throw "Expected 8 scripts, found $($files.Count)" }
foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { $errors | Format-List; throw "Parse failed: $($file.Name)" }
    Write-Host "PASS syntax: $($file.Name)"
}
```

Runtime w świeżym PS7 zgodnym z PnP:
```powershell
.\docs\training\55238_modern_edition\scripts\Get-M07AppCatalogInventory.ps1 -SiteUrl 'https://TENANT.sharepoint.com/sites/LAB55238-M07-Apps' -ClientId '<approved GUID>'
```
Zastąp placeholdery. Sprawdź rzeczywiste właściwości obiektów PnP oraz porównaj z GUI. Pusty raport nie dowodzi poprawności katalogu. Test negatywny: zły URL i Scope Tenant bez opt-in. Raport nie jest audytem consent ani całego tenantu; nie publikuj nazw aplikacji klienta. Pakiety sppkg nie zostały przygotowane w tej fazie. Wykonanie wymaga ich przygotowania oraz walidacji w Phase 06. Następny etap 02I.
