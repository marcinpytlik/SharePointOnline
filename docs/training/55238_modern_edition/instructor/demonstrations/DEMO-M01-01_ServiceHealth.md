# DEMO-M01-01 – Role i Service Health

15 minut. Read-only w tenantcie. Konto z odpowiednią rolą Service Health, zatwierdzony delegated scope ServiceHealth.Read.All, Graph Authentication. Osobna sesja PowerShell. Zgoda na scope jest warunkiem wstępnym, nie częścią demonstracji; nie zatwierdzaj nowych zgód bez procesu administracyjnego.

1. W admin.microsoft.com otwórz Health > Service health; pokaż różnicę między stanem usługi i komunikatami. Sprawdź konto i tenant.
2. W PowerShell wykonaj skrypt z jawnym GUID tenantu:
```powershell
.\docs\training\55238_modern_edition\scripts\Get-M01ServiceHealth.ps1 -TenantId '00000000-0000-0000-0000-000000000000'
```
Zastąp GUID rzeczywistym testowym tenantem.
3. Porównaj nazwy usług i statusy z GUI, uwzględniając czas odczytu. Nie wymuszaj identycznej kolejności ani istnienia aktywnego incydentu.
4. Test negatywny: jeśli dostępne jest konto bez uprawnień, sprawdź odmowę bez dodawania roli; brak odmowy wymaga analizy rzeczywistych uprawnień, nie automatycznego PASS.
5. Zapisz czas UTC, liczbę usług i status wykonania. Nie publikuj szczegółów incydentów klienta, tokenów i identyfikatorów kont.
Rollback: brak zmian konfiguracji; skrypt zamyka sesję Graph. Jeżeli wystąpi prompt zgody, przerwij do czasu zatwierdzenia.

Oczekiwane: niepusta lista usług lub jawny błąd. NOT RUN.
Źródło: https://learn.microsoft.com/graph/api/serviceannouncement-list-healthoverviews?view=graph-rest-1.0
