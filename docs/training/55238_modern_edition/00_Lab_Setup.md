# Środowisko laboratoryjne

- Osobny tenant szkoleniowy z potwierdzonymi licencjami SPO, Power Platform i Purview; trial nie jest gwarantowany.
- Konta: SharePoint Administrator, właściciel witryny, członek, opcjonalny gość; role Purview tylko do odpowiednich ćwiczeń.
- MFA, dane syntetyczne, unikatowy prefiks LAB55238, bez sekretów w Git.
- Windows: SPO Management Shell; w PowerShell 7 na Windows użyj zgodności Windows PowerShell, jeśli wymaga tego moduł. PnP.PowerShell: wspierana wersja PowerShell i własna rejestracja Entra, ClientId, delegowane uprawnienia minimalne. Graph: oddzielna sesja i minimalne scopes.

```powershell
Get-Module -ListAvailable Microsoft.Online.SharePoint.PowerShell,PnP.PowerShell,Microsoft.Graph.Authentication
# W obsługiwanej sesji SPO:
Connect-SPOService -Url 'https://TENANT-admin.sharepoint.com'
Get-SPOSite -Limit All | Select-Object Url, StorageUsageCurrent
```

Przed zmianami zapisz stan początkowy. Po ćwiczeniach usuń wyłącznie zasoby laboratoryjne, z zachowaniem obowiązujących polityk retencji. Nie uruchamiaj skryptów legacy bez przeglądu.

Źródła: https://learn.microsoft.com/powershell/sharepoint/sharepoint-online/connect-sharepoint-online ; https://pnp.github.io/powershell/articles/authentication.html ; https://learn.microsoft.com/powershell/microsoftgraph/overview
