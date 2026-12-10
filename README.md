# SharePointOnline

Jedno uporządkowane repo dla skryptów i materiałów związanych z **SharePoint Online**, **OneDrive for Business**, opcjonalnie **Microsoft Teams** oraz materiałami szkoleniowymi 55215 / Power Automate oraz 55238 Modern Edition.

Repo powstało z połączenia:

- uporządkowanego pakietu administracyjnego SharePoint Online,
- wcześniejszych skryptów SPO / Teams,
- materiałów z paczki `Jutro.zip`,
- paczki wdrożeniowej portalu korporacyjnego SharePoint Online.

> Uwaga: z paczki `Jutro.zip` celowo nie przeniesiono katalogów `.git`, `desktop.ini` oraz lokalnego katalogu `.psmodules`. Moduły PowerShell należy instalować skryptem z repo albo przez `Install-Module`.

## Struktura repo

```text
SharePointOnline
├── config
│   ├── corporate_portal
│   ├── settings.json
│   ├── sites.txt
│   └── onedrive_urls.txt
├── docs
│   ├── checklists
│   ├── howto
│   ├── labs
│   ├── modules
│   │   └── corporate_portal_deployment
│   ├── training
│   │   └── 55215_automation_edition
│   └── legacy-notes
├── scripts
│   ├── 00_setup
│   ├── 01_inventory
│   ├── 02_security_sharing
│   ├── 03_permissions_audit
│   ├── 04_backup_export
│   ├── 05_storage_cleanup
│   ├── 06_governance
│   ├── 07_teams_optional
│   ├── 08_corporate_portal_deployment
│   └── helpers
├── output
└── archive
```

## Szybki start

Zainstaluj moduły:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\00_setup\00_Install-AllRequiredModules.ps1
```

Jeżeli chcesz również moduły Teams:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\00_setup\00_Install-AllRequiredModules.ps1 -IncludeTeams
```

## Najważniejsze obszary

### 1. Inventory SharePoint Online

```powershell
.\scripts\01_inventory\01_Report-TenantSites.ps1 `
    -TenantAdminUrl "https://TENANT-admin.sharepoint.com" `
    -OutputRoot ".\output"
```

### 2. Raport bibliotek

```powershell
.\scripts\01_inventory\03_Report-Libraries.ps1 `
    -SitesFile ".\config\sites.txt" `
    -OutputRoot ".\output"
```

### 3. Udostępnienia SPO + OneDrive

```powershell
.\scripts\02_security_sharing\13_Report-SPO-OneDrive-Sharing.ps1 `
    -UrlsFile ".\config\sites.txt" `
    -OutputRoot ".\output" `
    -AllDocumentLibraries
```

### 4. Backup / eksport plików SharePoint Online

```powershell
.\scripts\04_backup_export\01_Backup-SPO-SiteFiles.ps1 `
    -SiteUrl "https://TENANT.sharepoint.com/sites/IT" `
    -BackupRoot ".\output\backup" `
    -AllDocumentLibraries
```

### 5. Backup / eksport plików OneDrive

```powershell
.\scripts\04_backup_export\02_Backup-OneDrive-Files.ps1 `
    -OneDriveUrl "https://TENANT-my.sharepoint.com/personal/user_domain_com" `
    -BackupRoot ".\output\onedrive_backup"
```

### 6. Portal korporacyjny SharePoint Online

Konfiguracja:

```text
config\corporate_portal\corporate-portal.structure.json
config\corporate_portal\corporate-termstore.json
```

Skrypty:

```text
scripts\08_corporate_portal_deployment\Deploy-CorporatePortal.ps1
scripts\08_corporate_portal_deployment\Deploy-CorporateTermStore.ps1
scripts\08_corporate_portal_deployment\preparing.ps1
```

Dokumentacja:

```text
docs\modules\corporate_portal_deployment\README.md
docs\modules\corporate_portal_deployment\Notatki_wdrozeniowe.md
```

### 7. Materiały szkoleniowe 55215 / Power Automate

```text
docs\training\55215_automation_edition
```

Znajdziesz tam agendę, laboratoria, checklisty Power Automate, projekt końcowy i materiały DOCX.

## 8. MS-55238 – Modern Edition 2026

[Program administracyjny, laboratoria i matryca modernizacji](docs/training/55238_modern_edition/README.md).

Materiały autorskie; dziewięć zaktualizowanych modułów, projekt końcowy i wymagania środowiskowe. Wycofane technologie nie są częścią aktywnych ćwiczeń.

## Praca z Git

Po rozpakowaniu do lokalnego repo:

```powershell
git status
git add .
git commit -m "Merge SPO materials and corporate portal pack"
git push
```

Jeżeli chcesz nadpisać GitHub zawartością lokalną:

```powershell
git push --force origin main
```

