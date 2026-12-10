# LAB06 – Microsoft Search

Phase 03G | Day 2 | 30 min | DRAFT; runtime NOT RUN.
Powiązanie: [M06](../../instructor/modules/M06_MicrosoftSearch.md), [KeyQL](../../instructor/demonstrations/DEMO-M06-01_Search_KeyQL.md), [Schema](../../instructor/demonstrations/DEMO-M06-02_SearchSchema.md), [Security Trimming](../../instructor/demonstrations/DEMO-M06-03_SecurityTrimming.md), [LAB05](LAB05_Taxonomy_ManagedMetadata.md).

## Cel i wymagania
Contoso zgłasza brak dokumentów HR w search. Dedykowany tenant, LAB55238-M05-HR / LabDocuments, przygotowane i zindeksowane M06Public.docx oraz M06Restricted.docx, unikatowe nazwy w witrynie, wartości Reference z LAB05. A ma dostęp do obu, B tylko do Public. Dwa zwykłe konta, osobne sesje; bez app-only. PS7 zgodny z PnP, zatwierdzony własny ClientId i delegated permissions. Prowadzący przygotowuje mapowanie i indeks przed zajęciami. [Safety](../00_Safety.md). Nie zmieniaj ACL dla zaliczenia; STOP przy ujawnieniu chronionego wyniku.

## 1. Preflight – 5 min
Sprawdź tenant, faktyczne konto, bibliotekę, nazwy i bezpośredni dostęp A/B zgodnie z [DocumentFixtures](../data/LAB05_DocumentFixtures.csv). Nie używaj administratora zamiast A/B. Sprawdź brak dodatkowych grantów i linków. T01: baseline.

## 2. KeyQL – 5 min
Użyj [QueryCases](../data/LAB06_QueryCases.csv). Podstaw zatwierdzony host zamiast TENANT, zachowaj zakres Path. W GUI lub zatwierdzonej powierzchni SharePoint Search porównaj Path, IsDocument, FileType, FileName oraz alias. Zapytania mogą zwrócić inne dokumenty; porównuj dokładne nazwy i ścieżki, nie samą liczbę wyników. KeyQL nie jest Kusto ani SQL; dwukropek nie zawsze oznacza ścisłą równość. T02: zapytania i zakres.

## 3. Crawled/Managed Properties – 5 min
Zidentyfikuj rzeczywisty internal name i GUID pola LAB55238 Reference (F02). W search schema sprawdź faktyczną crawled property oraz nieużywaną RefinableStringXX, alias LAB55238M06Reference i Queryable. Nie zgaduj nazw ani numeru slotu. [SchemaContract](../data/LAB06_SchemaContract.csv). Omów Searchable, Queryable, Retrievable, Refinable, Sortable. T03: mapowanie i ograniczenia.

## 4. Search Schema / reindex – 5 min
Podstawowy wariant read-only: prowadzący pokazuje wcześniej przygotowane lokalne mapowanie i dowód zakończenia indeksowania. Alias testuj wartościami LAB-M06-PUBLIC i LAB-M06-RESTRICTED z LAB05. Opcjonalnie prowadzący w oddzielnym zatwierdzonym oknie mapuje wolny slot i zgłasza jeden reindex biblioteki, po zapisaniu baseline. Nie nadpisuj istniejących mapowań ani nie reindeksuj tenantu. Brak właściwości/indeksu -> BLOCKED/NOT RUN dla zależnego testu; nie czekaj bez końca. T04: stan i dowód, nie sam fakt zgłoszenia reindex.

## 5. Security Trimming – 5 min
W osobnych świeżych procesach PS7 dla A i B, potwierdzając konto podczas interaktywnego logowania, wykonaj dla obu nazw:
```powershell
$siteUrl = Read-Host 'Approved LAB55238-M05-HR URL'
$clientId = Read-Host 'Approved lab Entra client GUID'
.\docs\training\55238_modern_edition\scripts\Get-M06SearchDiagnostics.ps1 -SiteUrl $siteUrl -ClientId $clientId -FileName M06Public.docx
.\docs\training\55238_modern_edition\scripts\Get-M06SearchDiagnostics.ps1 -SiteUrl $siteUrl -ClientId $clientId -FileName M06Restricted.docx
```
Jeśli logowanie/cleanup skryptu zawiedzie, przerwij i odnotuj BLOCKED; nie używaj innej tożsamości. W razie potrzeby każdy odczyt wykonaj w nowym procesie. Porównaj ExactNameHits, ReturnedRows, ReportedTotalRows, PageLimit i UTC. Skrypt zwraca ograniczoną stronę (50), nie dowód pełnego braku wyników. Jeżeli nie można wykluczyć obcięcia albo niejednoznacznych trafień, NOT RUN dla wniosku negatywnego. A musi znaleźć oba pliki, B publiczny, a restricted ma być niedostępny bezpośrednio i niewidoczny w tym kontrolowanym zapytaniu. [SecurityMatrix](../data/LAB06_SecurityMatrix.csv). Jeżeli B widzi restricted, STOP i eskalacja; nie publikuj treści. T05: komplet kontroli.

## 6. Diagnostyka i cleanup – 5 min
Przeanalizuj [DiagnosticCases](../data/LAB06_DiagnosticCases.csv). Odróżnij brak indeksowania, błąd mapowania, 403 i potencjalne ujawnienie. T06: decyzja na podstawie kontroli pozytywnej. E01: alias konta, UTC, query, liczba trafień, ograniczenia; bez rzeczywistych URL i chronionej treści w Git. C01: zamknij procesy; read-only nie wymaga rollbacku. Jeśli prowadzący zmienił mapowanie w odrębnym oknie, przywraca dokładny baseline i planuje pojedynczy reindex według potrzeb. Nie kasuj pól/dokumentów; dalszy cleanup po LAB05/06 zgodnie z rejestrem. [Evidence](../templates/Evidence.md), [Runbook M06](../../instructor/troubleshooting/M06_Runbook.md).

## Alternatywa offline
[LAB06 tabletop](../scenarios/LAB06_Offline.md). Runtime NOT RUN/BLOCKED, ocena koncepcyjna osobno.

## Kryteria
| Test | Dowód | Pkt |
|---|---|---:|
| T01 | baseline i bezpieczeństwo | 20 |
| T02 | KeyQL | 10 |
| T03 | mapowanie | 10 |
| T04 | indeks i dowody | 10 |
| T05 | kontrole A/B | 25 |
| T06 | diagnostyka | 5 |
| E01 | dowody | 10 |
| C01 | cleanup | 10 |

75/100, bramka bezpieczeństwa obowiązkowa. Brak kontroli pozytywnej blokuje wniosek security trimming. Fixture nie dowodzi runtime.

## Źródła
Odziedziczone z M06; ponowna weryfikacja przed delivery: https://learn.microsoft.com/en-us/sharepoint/manage-search-schema ; https://learn.microsoft.com/en-us/sharepoint/crawl-site-content ; https://learn.microsoft.com/en-us/sharepoint/dev/general-development/keyword-query-language-kql-syntax-reference .
