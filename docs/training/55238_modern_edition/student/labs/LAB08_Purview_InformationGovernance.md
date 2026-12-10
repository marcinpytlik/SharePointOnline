# LAB08 – Microsoft Purview & Information Governance

Phase 03I | Day 3 | 55 min | DRAFT; runtime NOT RUN.
Powiązanie: [M08](../../instructor/modules/M08_Purview_InformationGovernance.md), [Retention](../../instructor/demonstrations/DEMO-M08-01_RetentionDesign.md), [Audit](../../instructor/demonstrations/DEMO-M08-02_Audit.md), [DLP](../../instructor/demonstrations/DEMO-M08-03_DLPSimulation.md).

## Cel i wymagania
Dedykowany tenant, LAB55238-M08-Compliance, syntetyczny M08Audit.docx oraz dwa dokumenty DLP opisane w [DLP cases](../data/LAB08_DlpCases.csv). Prowadzący przygotowuje pliki i znane zdarzenia przed zajęciami; rzeczywiste pliki i polityki nie są dostarczone. Potwierdź role LAB-COMPLIANCE i LAB-AUDIT, licencje konkretnej funkcji, zakres i zgodę. [Safety](../00_Safety.md). Nie twórz ani nie aktywuj polityk retencji, hold, regulatory records, Preservation Lock, etykiet szyfrujących ani enforcement DLP. Żadnych rzeczywistych danych osobowych. Brak funkcji/roli lub pozytywnej kontroli oznacza BLOCKED/NOT RUN dla runtime.

## 1. Preflight – 5 min
Sprawdź tenant, site, role, zatwierdzone licencje, zakres i czas przygotowanych obserwacji. Nie utożsamiaj SPO Administrator z Audit Reader lub członkostwem sprawy eDiscovery. STOP przy nieznanym zakresie lub danych produkcyjnych. T01: baseline.

## 2. Sensitivity Labels – 10 min
Tabletop: [Governance cases](../data/LAB08_GovernanceCases.csv). Rozróżnij etykietę pliku od etykiety kontenera Groups & sites, publikację etykiet, szyfrowanie i ACL. Etykieta kontenera nie etykietuje automatycznie każdego pliku. Pole taxonomy z LAB05 nie jest etykietą Purview. Zaprojektuj test uprawnionego i nieuprawnionego użytkownika oraz zgodność klientów. T02: model, bez aktywacji.

## 3. Retention and Records – 10 min
Tabletop: [Retention cases](../data/LAB08_RetentionCases.csv). Rozróżnij retain only, delete only, retain then delete, zakres i początek okresu. Przykład szkoleniowy: retain 7 lat vs delete po 3 latach; usuwanie nie może naruszyć obowiązującego zachowania. Nie wyprowadzaj pełnej daty usunięcia bez wszystkich polityk, etykiet, hold i reguł początku okresu. Okresy nie są poradą prawną. Records, regulatory records i disposition review analizuj bez zmian. T03: decyzja i właściciel biznesowy.

## 4. eDiscovery / PHL – 5 min
Tabletop: sprawa, wyszukiwanie, hold, review, eksport są odrębne. Wzrost quota i blokada usunięcia witryny: sprawdź zakres polityk i hold, eskaluj do Compliance. PHL zachowuje wymagane kopie, nie jest backupem każdego zapisu. Nie usuwaj PHL ani nie zwalniaj hold. T04: plan diagnostyczny.

## 5. Purview DLP – 10 min
Odczytaj wyłącznie wcześniej zatwierdzoną symulację ograniczoną do labu, bez enforcement, policy tips i powiadomień użytkownika; sprawdź alerty/integracje. Syntetyczny marker LAB55238-M08-DLP-TEST wymaga rzeczywiście skonfigurowanego i zatwierdzonego klasyfikatora/warunku; sam tekst nie gwarantuje dopasowania. Porównaj plik pozytywny i negatywny po przetworzeniu. Brak wyników/izolacji/licencji oznacza tabletop. Nie zmieniaj polityki, nie przełączaj na enforcement. Symulacja nie dowodzi blokady; Power Platform DLP z LAB04 dotyczy konektorów. T05: kontrola pozytywna/negatywna i decyzja.

## 6. Audit – 10 min
Prowadzący przygotowuje upload, access i modification M08Audit.docx, zapisuje UTC i czeka na ingest. W portalu Audit sprawdź znane zdarzenie, zakres i operacje. W świeżym procesie z zatwierdzoną rolą:
```powershell
$upn = Read-Host 'Approved audit account UPN'
$org = Read-Host 'Approved lab onmicrosoft.com domain'
$site = Read-Host 'Approved LAB55238-M08-Compliance URL'
$start = [datetimeoffset]::Parse((Read-Host 'Start UTC ISO 8601 ending +00:00'))
$end = [datetimeoffset]::Parse((Read-Host 'End UTC ISO 8601 ending +00:00'))
.\docs\training\55238_modern_edition\scripts\Get-M08AuditSummary.ps1 -UserPrincipalName $upn -Organization $org -SiteUrl $site -StartUtc $start -EndUtc $end
```
Okno w przeszłości, maks. 24 h, UTC. Zweryfikuj tenant niezależnie. Skrypt zwraca agregat dla witryny, nie dowód konkretnego pliku; portal służy do pozytywnej kontroli. Limit 5000, możliwe opóźnienie ingest, filtr ObjectIds i lokalna kontrola zakresu. Brak trafienia nie dowodzi braku działania; błąd weryfikacji Organization lub modułu oznacza BLOCKED, nie obchodź guardu. [Audit fixture](../data/LAB08_AuditSummary.csv) i [Audit diagnostics](../data/LAB08_AuditCases.csv) to dane offline. T06: dowód, zakres, ograniczenia.

## 7. Dowody i cleanup – 5 min
Zakończ sesje; zapisuj tylko agregaty, UTC, aliasy, decyzje i ograniczenia lokalnie, bez surowego AuditData/UPN/IP. Nie usuwaj polityk, klasyfikatorów, danych objętych hold ani PHL. Cleanup zasobów wyłącznie przez prowadzącego po ocenie Compliance. E01/C01. [Evidence](../templates/Evidence.md), [Runbook M08](../../instructor/troubleshooting/M08_Runbook.md).

## Alternatywa offline
[LAB08 tabletop](../scenarios/LAB08_Offline.md). Ocena koncepcyjna oddzielnie, runtime NOT RUN/BLOCKED.

## Kryteria
| Test | Dowód | Pkt |
|---|---|---:|
| T01 | baseline i bezpieczeństwo | 20 |
| T02 | klasyfikacja | 10 |
| T03 | retencja | 15 |
| T04 | hold i PHL | 10 |
| T05 | DLP | 10 |
| T06 | audit | 15 |
| E01 | dowody | 10 |
| C01 | cleanup | 10 |

75/100, bramka bezpieczeństwa obowiązkowa. T02–T04 tabletop. T05/T06 wymagają rzeczywistych obserwacji dla runtime. Źródła odziedziczone z M08; ponowna weryfikacja przed delivery.
