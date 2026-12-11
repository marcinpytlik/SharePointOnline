# SQLManiak.SharePointOnline Toolkit

Phase 04L | 0.12.0-alpha | offline technical acceptance PASS | tenant runtime NOT RUN.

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

## Configuration and connection planning

[Configuration & Connection](docs/Configuration_Connection.md). Use only synthetic example offline. Run `validation/Test-Phase04B.ps1` for cumulative regression. Actual provider connections are not implemented.

## Inventory offline

[Inventory](docs/Inventory.md). Run `validation/Test-Phase04C.ps1` for cumulative regression. Synthetic input only; tenant-wide discovery NOT RUN.

## Permissions and sharing offline

[Permissions & Sharing](docs/Permissions_Sharing.md). Run `validation/Test-Phase04D.ps1` for cumulative regression. Synthetic input only; no effective-access claims.

## Storage and capacity offline

[Storage & Capacity](docs/Storage_Capacity.md). Run `validation/Test-Phase04E.ps1` for cumulative regression. Synthetic history, explicit AsOfUtc, no tenant capacity claims.

## Metadata offline

[Metadata](docs/Metadata.md). Run `validation/Test-Phase04F.ps1` for cumulative regression. Synthetic declared metadata only.

## Search offline

[Search](docs/Search.md). Run `validation/Test-Phase04G.ps1` for cumulative regression. Synthetic controlled observations only.

## Audit offline

[Audit](docs/Audit.md). Run `validation/Test-Phase04H.ps1` for cumulative regression. Synthetic symbolic events only; no compliance certification.

## Configuration drift offline

[Configuration Drift](docs/Configuration_Drift.md). Run `validation/Test-Phase04I.ps1` for cumulative regression. Synthetic snapshots only; no automatic remediation.

## Daily Health Check offline

[Daily Health Check](docs/Daily_Health_Check.md). Run `validation/Test-Phase04J.ps1` for cumulative regression. Seven synthetic sections; no live collection.

## Reporting offline

[Reporting](docs/Reporting.md). Run `validation/Test-Phase04K.ps1` for cumulative regression. Export minimized synthetic reports to an existing private directory outside Git.

## Final technical acceptance

[Phase04L acceptance](validation/Phase04L_Acceptance.md) and [runtime readiness gates](validation/Phase04L_Runtime_Readiness.md).

```powershell
.\toolkit\SQLManiak.SharePointOnline\validation\Test-Phase04L.ps1
```

Final acceptance requires installed Pester 5. User-confirmed offline results at 7b6ad3b: 68/68 parser files, 33/33 public functions, 24/24 acceptance artifacts, 30 local Markdown links and 123/123 Pester tests (13.78s). Windows PowerShell host: pwsh 7.6.11, Pester 5.6.1. All phases 04A–04L LOCAL PASS. No live tenant validation or production authorization. Post-merge local regression remains required.

## Phase05A – Enterprise Governance Architecture

[Governance architecture](docs/governance/Architecture.md) · [Acceptance](validation/Phase05A_Acceptance.md). Design-only increment; module remains 0.12.0-alpha. Run `validation/Test-Phase05A.ps1` for cumulative regression. Local acceptance PASS at 28baa59; runtime disabled.

## Phase05B – Identity & Least Privilege

[Identity policy](docs/governance/Identity_Least_Privilege.md) · [Acceptance](validation/Phase05B_Acceptance.md). Separate synthetic admission module, not a live authorization mechanism. Run `validation/Test-Phase05B.ps1`. Core API unchanged; LOCAL PASS at c405d07.

## Phase05C – Secret Management

[Secret reference policy](docs/governance/Secret_Management.md) · [Acceptance](validation/Phase05C_Acceptance.md). Run `validation/Test-Phase05C.ps1` for cumulative regression. Synthetic readiness only, no real secret resolution; LOCAL PASS at 93b6a3c.

## Phase05D – Operational Security & Audit

[Operational audit](docs/governance/Operational_Audit.md) · [Acceptance](validation/Phase05D_Acceptance.md). Run `validation/Test-Phase05D.ps1` for cumulative regression. Synthetic in-memory chain only; no persistent audit or authenticated evidence; LOCAL PASS at ffbc385.

## Phase05E – Scheduling & Concurrency

[Scheduling model](docs/governance/Scheduling_Concurrency.md) · [Acceptance](validation/Phase05E_Acceptance.md). Run `validation/Test-Phase05E.ps1` for cumulative regression. Synthetic scheduling and lease state only; no actual scheduler or distributed lock; LOCAL PASS at aab295e.

## Phase05F – Historical Repository

[SQL repository](docs/governance/Historical_Repository.md) · [Acceptance](validation/Phase05F_Acceptance.md). SQL Server 2022 lab foundation; run `validation/Test-Phase05F.ps1` and SQL scripts in the dedicated lab database. SQL smoke and full acceptance pending.
