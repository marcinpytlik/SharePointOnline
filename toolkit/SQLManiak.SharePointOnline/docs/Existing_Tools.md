# Existing tools – initial inventory

Source: main at 41b36be, root README and selected scripts reviewed. Not exhaustive.

| Existing path | Observation | Target |
|---|---|---|
| config/settings.json | existing admin URL and output defaults | 04B explicit scope; separate config |
| scripts/00_setup/00_Install-AllRequiredModules.ps1 | installs modules with Force/AllowClobber | 04B dependency validation; no automatic installation |
| scripts/01_inventory/01_Report-TenantSites.ps1 | PnP interactive/global connection, CSV | 04C explicit approved connection and contract |
| scripts/02_security_sharing/13_Report-SPO-OneDrive-Sharing.ps1 | report sharing links and unique permissions | 04D scope and sensitive output review |
| scripts/04_backup_export | file export, not full backup | retain legacy; recovery separate |
| scripts/05_storage_cleanup | existing storage/cleanup area | 04E read-only; no cleanup invocation |
| docs/training/55238_modern_edition/scripts | 12 lab scripts, parser/offline evidence only | reference for 04C–04J |

No legacy code changed. PnP existing interactive syntax must be verified with actual supported client ID and module version before reuse. Existing settings not automatically loaded by toolkit.
