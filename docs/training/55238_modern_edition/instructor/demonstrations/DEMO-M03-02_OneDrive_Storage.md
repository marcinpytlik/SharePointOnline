# DEMO-M03-02 – OneDrive Storage

10 min. Read-only. Świeża sesja PowerShell, Microsoft.Graph.Reports i Authentication, zatwierdzone Reports.Read.All oraz właściwa rola raportowa. GUID dedykowanego tenantu. Brak nowych zgód podczas pokazu.

1. Microsoft 365 admin center > Reports > Usage > OneDrive: porównaj okres, datę odświeżenia i agregaty storage.
2. Uruchom z katalogu repo:
```powershell
.\docs\training\55238_modern_edition\scripts\Get-M03OneDriveStorage.ps1 -TenantId '00000000-0000-0000-0000-000000000000' -Period D30
```
Zastąp GUID rzeczywistym identyfikatorem labu. Skrypt zwraca agregat szeregu czasowego, nie listę właścicieli.
3. Wyjaśnij różnicę między bajtami i GiB (1 GiB = 2^30 bajtów) oraz datą raportu i czasem pobrania. Nie sumuj kolejnych dni szeregu jako wykorzystania bieżącego.
4. Jeżeli raport jest pusty lub brak danych, zapisz błąd i sprawdź zakres/licencje; nie zwiększaj uprawnień automatycznie.

Rollback: zamknięcie Graph i usunięcie pliku tymczasowego. Dowody: agregaty i daty, bez danych osobowych. NOT RUN.
Źródło: https://learn.microsoft.com/en-us/graph/api/reportroot-getonedriveusagestorage?view=graph-rest-1.0
