# M09 – Operational Administration & Disaster Recovery

Status: IMPLEMENTED / DRAFT; runtime NOT RUN. 120 min: 45 lecture, 35 demo, 40 practice.

## Cele i preflight
Dedykowany tenant, SharePoint Administrator, zatwierdzone konto MFA, Windows i aktualny SPO Management Shell; PS7 z Windows compatibility albo Windows PowerShell 5.1. Witryna LAB55238-M09-Ops i syntetyczna biblioteka. Żadnej zmiany tenantowej. Uczestnik odróżnia baseline, drift, alert, backup, retencję i restore.

## Tenant settings (5 min)
Sharing, OneDrive, unmanaged devices, Conditional Access, default links, site creation i Targeted Release. Ustawienia tenantowe oraz lokalne mają odrębne zakresy. CA jest polityką Entra; odczyt wybranych ustawień SPO nie dowodzi pełnej zgodności CA.

## Baseline i drift (5 min)
Baseline to zatwierdzony punkt odniesienia, nie automatycznie konfiguracja bezpieczna. Zapisuj schemat, zakres, tenant, UTC, właściciela i akceptację. Porównuj wyłącznie zgodne schematy; brak pola to błąd, nie brak zmian. Nie wykonuj automatycznej naprawy. Pliki lokalne poza repo.

## Storage (5 min)
Rozróżnij entitlement, alokację i wykorzystanie. Automatic/manual storage management wpływa na interpretację quota. PHL, wersje i kosze mogą wpływać na zajętość. StorageQuotaAllocated nie jest miarą faktycznie użytych danych. Nie sumuj limitów witryn jako rzeczywistego zużycia.

## Version history (10 min)
Automatic i manual count/time limits; ustawienia organizacji dla nowych bibliotek, site/library overrides oraz osobne operacje na istniejących bibliotekach. Zmiana limitu nie jest natychmiastowym trim. Batch trim może nieodwracalnie usunąć wersje; retention/hold wpływa na zachowanie. Nie uruchamiamy trim. Wersjonowanie nie jest niezależnym backupem.

## Backup i restore (5 min)
Version restore, recycle bin (łącznie 93 dni od pierwotnego usunięcia), deleted sites (93 dni, grupa M365 ma odrębny cykl), restore library (ostatnie 30 dni w obsługiwanym scenariuszu), Microsoft 365 Backup jako osobno konfigurowana ochrona. Sprawdź bieżący zakres, licencje/billing, restore points i ograniczenia przed zakupem. Eksport plików nie odtwarza automatycznie ACL, wersji i konfiguracji.

## DR (5 min)
RPO = akceptowalna utrata danych w czasie; RTO = akceptowalny czas do przywrócenia funkcji. Zmierz oba w ćwiczeniu, nie utożsamiaj czasu operacji restore z pełnym RTO. Uzgodnij zakres odtwarzania i walidację z właścicielem biznesowym. Nie uruchamiaj masowego restore w labie.

## DHC (5 min)
Read-only kontrole: zgodność baseline, wykorzystanie przestrzeni pojedynczej witryny (próg szkoleniowy), lock state, Service Health z M01 i gotowość recovery. PASS/WARN/FAIL/UNKNOWN; UNKNOWN nie jest PASS. DHC nie jest kompletnym monitoringiem tenantowym. Trend wymaga wielu obserwacji.

## Incident & change (5 min)
Zgłoszenie, wpływ, UTC, korelacja zmian, Service Health, odczyt stanu, hipotezy, zatwierdzona naprawa, walidacja i RCA. Nie cofaj polityk bezpieczeństwa ani hold w celu odzyskania dostępności.
```mermaid
flowchart LR
 B[Baseline] --> H[DHC]
 H --> D[Drift / alert]
 D --> I[Incident analysis]
 I --> C[Approved change]
 C --> V[Validation]
 V --> B
```

## Demonstracje (35 min)
- [Baseline](../demonstrations/DEMO-M09-01_Baseline.md) – 12 min
- [Restore](../demonstrations/DEMO-M09-02_Restore.md) – 13 min
- [DHC](../demonstrations/DEMO-M09-03_DailyHealthCheck.md) – 10 min

## Praktyka (40 min)
15 min porównanie baseline, 15 min recovery pliku i pomiar RTO/RPO, 10 min tabletop incydentu quota/hold. Dowody bez danych klientów. Pytania: czy baseline oznacza compliance? Czy 93 dni to dwa kosze po 93? Czy quota allocated to usage? Czy restore przywraca wszystkie zależności?

## Źródła
- https://learn.microsoft.com/en-us/powershell/module/microsoft.online.sharepoint.powershell/get-spotenant
- https://learn.microsoft.com/powershell/module/sharepoint-online/get-sposite
- https://learn.microsoft.com/sharepoint/document-library-version-history-limits
- https://learn.microsoft.com/en-us/sharepoint/site-version-limits
- https://learn.microsoft.com/en-us/sharepoint/restore-deleted-items-from-site-collection-recycle-bin
- https://learn.microsoft.com/en-us/sharepoint/restore-deleted-site-collection
- https://learn.microsoft.com/en-us/compliance/assurance/assurance-sharepoint-onedrive-data-resiliency
- [Runbook](../troubleshooting/M09_Runbook.md)
