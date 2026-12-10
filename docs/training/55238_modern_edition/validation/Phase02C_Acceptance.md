# Phase 02C – Acceptance

Baseline 9f81b1b. IMPLEMENTED; odbiór oczekuje.

| ID | Kryterium | Stan |
|---|---|---|
| C01 | Wykład 65 min, demo 45 min, praktyka 55 min | do przeglądu |
| C02 | Trzy demo: hub, ACL/sharing, restore | do przeglądu |
| C03 | Istniejąca dokumentacja portalu wykorzystana bez wykonywania Apply | do przeglądu |
| C04 | Read-only skrypt z ograniczeniem adresu do labu | do przeglądu |
| C05 | Parser PowerShell | NOT RUN |
| C06 | Test hub/ACL i dwa konta | NOT RUN |
| C07 | Test sharing i gościa (jeśli dozwolony) | NOT RUN |
| C08 | Test odzyskania witryny | NOT RUN |
| C09 | Indeks i traceability | do przeglądu |

## Odczyt lokalny i parser
```powershell
git diff --stat 9f81b1b...HEAD
$file = Get-Item .\docs\training\55238_modern_edition\scripts\Get-M02SitePolicy.ps1
$tokens = $null
$errors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
if ($errors.Count) { $errors | Format-List; throw 'M02 syntax failed' }
Write-Host "PASS syntax: $($file.Name)" -ForegroundColor Green
```

Runtime (osobna świeża sesja, po potwierdzeniu testowego tenantu):
```powershell
.\docs\training\55238_modern_edition\scripts\Get-M02SitePolicy.ps1 -TenantAdminUrl 'https://TENANT-admin.sharepoint.com' -SiteUrl 'https://TENANT.sharepoint.com/sites/LAB55238-M02-ACL'
```
Oczekiwane: jeden obiekt z politykami i sufitem sharingu, bez URL/kont. Nie jest to ocena efektywnego dostępu. Testy runtime w Phase 06, bez produkcji. Następny etap 02D.
