# DEMO-M01-02 – Inwentaryzacja witryn SPO

15 minut. Read-only. Windows, wspierany SPO Shell, SharePoint Administrator, MFA, laboratoryjny adres admin center.

1. W SharePoint admin center otwórz Active sites. Porównaj typy i storage; sprawdź tenant i zakres geograficzny.
2. W świeżej sesji wykonaj:
```powershell
.\docs\training\55238_modern_edition\scripts\Get-M01SiteInventory.ps1 -TenantAdminUrl 'https://TENANT-admin.sharepoint.com'
```
3. Wynik agreguje liczby witryn i użycie przestrzeni według szablonu. Nie zapisuje URL witryn ani właścicieli. OneDrive nie wchodzi do tego raportu; nie jest to pełny raport tenant storage. Dla Multi-Geo sprawdź każde geo oddzielnie. Porównaj zakres GUI i API przed interpretacją rozbieżności.
4. Oczekiwane: przynajmniej jedna grupa, jeżeli istnieją witryny w zakresie; brak wyników wymaga wyjaśnienia. Nie testuj odmowy przez zmianę ról; użyj odrębnego konta tylko jeśli przygotowano je wcześniej.
5. Zapisz agregaty i czas UTC, nie zrzuty zawierające dane klientów.
Rollback: brak zmian tenantowych; zamknięcie połączenia SPO.

Źródła: https://learn.microsoft.com/powershell/sharepoint/sharepoint-online/connect-sharepoint-online ; https://learn.microsoft.com/powershell/module/sharepoint-online/get-sposite
Status: NOT RUN.
