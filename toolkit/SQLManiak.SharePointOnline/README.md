# SQLManiak.SharePointOnline Toolkit

Phase 04A | 0.1.0 | foundation only | tenant runtime NOT RUN.

Niezależny moduł administracyjny PowerShell 7.4+ (minimalna wersja rdzenia; wymagania dostawców będą ustalone osobno). Nie zastępuje jeszcze istniejących skryptów ani materiałów szkoleniowych. Import nie instaluje modułów, nie loguje, nie zapisuje plików i nie wykonuje operacji chmurowych.

## Start offline
Z katalogu repozytorium:
```powershell
Import-Module .\toolkit\SQLManiak.SharePointOnline\src\SQLManiak.SharePointOnline.psd1 -Force
Get-Command -Module SQLManiak.SharePointOnline
Get-SMToolkitInfo
$result = New-SMCheckResult -RunId ([guid]::NewGuid()) -CheckId 'Foundation.Smoke' -Status PASS -ReasonCode 'LOCAL_SMOKE' -DurationMs 0
$result | ConvertTo-Json
.\toolkit\SQLManiak.SharePointOnline\validation\Test-Phase04A.ps1
```
Pester opcjonalnie, jeśli lokalnie zainstalowany Pester 5:
```powershell
Invoke-Pester -Path .\toolkit\SQLManiak.SharePointOnline\tests -Output Detailed
```
Nie instaluj automatycznie zależności. Wynik PASS powyższego przykładu jest lokalną deklaracją użytkownika, nie dowodem stanu Microsoft 365.

## Dokumentacja
- [Architecture](docs/Architecture.md)
- [Roadmap](docs/Roadmap.md)
- [Safety](docs/Safety.md)
- [Result contract](docs/Result_Contract.md)
- [Existing tools inventory](docs/Existing_Tools.md)
- [Phase04A acceptance](validation/Phase04A_Acceptance.md)

Status: foundation implemented; local acceptance pending. Real tenant operations unavailable in 04A.
