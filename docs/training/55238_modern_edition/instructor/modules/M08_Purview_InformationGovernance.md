# M08 – Microsoft Purview & Information Governance

Status: IMPLEMENTED / DRAFT; runtime NOT RUN. 150 min: 55 wykład, 40 demo, 55 praktyka. Źródła dotyczące retencji, Audit i DLP sprawdzone 2026-12-10.

## Cele i preflight
Uczestnik odróżnia klasyfikację, kontrolę dostępu, retencję, DLP, audyt i hold; projektuje politykę i jej zakres, wyjaśnia wzrost storage i blokady usuwania, analizuje ślady audytowe. Dedykowany tenant, syntetyczna witryna LAB55238-M08-Compliance, testowe konta, wcześniej potwierdzone licencje i role Purview. Żadnych rzeczywistych danych osobowych, numerów kart ani danych klientów. Nie aktywujemy retencji, regulatory records, Preservation Lock ani eDiscovery hold na potrzeby pokazu. DLP wyłącznie symulacja w izolowanym zakresie po zgodzie. Rozdziel administratora SPO od ról compliance, Audit Reader i eDiscovery.

## 1. Architektura (5 min)
Purview obejmuje różne rozwiązania zarządzania informacją, ryzykiem i zgodnością. W M08 koncentrujemy się na Microsoft 365. ACL reguluje dostęp, sensitivity label klasyfikację i opcjonalną ochronę, retention zachowanie/usuwanie, DLP ograniczenia operacji na podstawie polityk, Audit dowody aktywności, eDiscovery zabezpieczenie i wyszukiwanie danych w sprawie. Funkcje nie zastępują backupu ani siebie nawzajem.
```mermaid
flowchart TD
 D[Dokument SharePoint / OneDrive] --> S[Sensitivity - klasyfikacja i ochrona]
 D --> R[Retention - cykl życia]
 D --> L[DLP - wykrywanie i kontrola]
 D --> A[Audit - zdarzenia]
 D --> E[eDiscovery - sprawa i hold]
 R --> P[Preservation Hold Library - gdy wymagane]
 E --> P
```

## 2. Sensitivity Labels (10 min)
Zakres Files & emails i Groups & sites rozróżnia ochronę zawartości od ustawień kontenera. Etykieta kontenera może kontrolować np. prywatność grupy, external sharing lub dostęp z urządzeń niezarządzanych, zależnie od konfiguracji i licencji; nie nadaje automatycznie tej samej etykiety plikom. Etykieta pliku może zawierać oznaczenia i szyfrowanie; ochrona może podążać za plikiem poza bibliotekę. Publikacja etykiet decyduje o ich dostępności; auto-labeling jest osobną funkcją. Domyślna etykieta biblioteki ma odrębne wymagania i nie zastępuje testu istniejących plików. Nie myl pola taxonomy Confidential z etykietą Purview. Testuj dostęp uprawnionego i nieuprawnionego użytkownika, zgodność klientów, udostępnianie i wpływ szyfrowania na integracje.

## 3. Retention Policies i Labels (10 min)
Polityka obejmuje lokalizacje i ich zawartość; label klasyfikuje cykl życia pojedynczego elementu. Działania: retain only, delete only, retain then delete. Początek okresu zależy od konfiguracji (np. utworzenie, modyfikacja, zastosowanie etykiety lub zdarzenie dla odpowiedniej funkcji). Zakres statyczny i adaptive scopes mają różne wymagania. W konfliktach retencja ma pierwszeństwo przed usuwaniem, zachowanie przez dłuższy obowiązujący okres ma pierwszeństwo; przy usuwaniu istotne jest jawne przypisanie i reguły najkrótszego okresu. Nie sprowadzaj wszystkich konfliktów do jednego MAX(days). Sprawdź pełną macierz zasad Microsoft, aktywne hold i źródło okresu.
Przykład: polityka zachowuje 7 lat, druga usuwa po 3 latach: wcześniejsze usunięcie nie może naruszyć obowiązującej retencji. To przykład techniczny, nie wymóg prawny. Usunięcie przez użytkownika może usunąć plik z widoku, a kopia nadal pozostaje zachowana przez usługę.

## 4. Records Management (5 min)
Retention label może oznaczać record lub regulatory record. Ograniczenia edycji, usuwania i zmiany etykiet zależą od typu rekordu, konfiguracji i stanu blokady. Disposition review to proces zatwierdzania dalszego losu informacji; nie jest zwykłym koszem. Event-based retention wymaga kontrolowanego zdarzenia i poprawnych metadanych. Regulatory records i Preservation Lock mają poważne ograniczenia odwracalności; omawiamy koncepcyjnie, bez konfiguracji.

## 5. DLP (10 min)
Microsoft Purview DLP analizuje zawartość i kontekst w obsługiwanych lokalizacjach. Sensitive Information Types, sensitivity labels i inne klasyfikatory zależą od reguły i licencji. Warunki, wyjątki, akcje, policy tips, powiadomienia i alerty projektuj oddzielnie. Simulation mode umożliwia ocenę dopasowań bez egzekwowania blokad; powiadomienia i alerty zależą od ustawień, więc symulacja nie oznacza braku skutków ubocznych. Weryfikuj fałszywe pozytywy/negatywy, zakres i opóźnienie. Nie przełączaj na enforcement bez formalnej akceptacji. Power Platform DLP z M04 klasyfikuje konektory, a nie treść plików.

## 6. Audit (5 min)
Audit Standard i Premium różnią się m.in. zakresem funkcji i okresem przechowywania; nie zakładaj jednakowego okresu dla wszystkich zdarzeń i użytkowników. W portalu Audit wybierz UTC, typ operacji, zakres i konto. Search-UnifiedAuditLog nadaje się do ograniczonej diagnostyki; dla dużego/ciągłego eksportu Microsoft zaleca Management Activity API. Własność zdarzenia, opóźnienie ingest, licencje, scope administracyjny i retencja wpływają na kompletność. Brak wyniku nie dowodzi braku aktywności. Nie publikuj surowego AuditData.

## 7. eDiscovery i Preservation Hold Library (5 min)
Sprawa eDiscovery, wyszukiwanie, hold, review i eksport są odrębnymi etapami; dostęp zależy od ról i członkostwa sprawy. Hold może zachowywać dane niezależnie od polityk retencji. PHL to zarządzana przez usługę biblioteka kopii wymaganych do zachowania, tworzona w razie potrzeby; nie jest kopią każdego zapisu ani zwykłym backupem. Zachowane dane zużywają quota witryny. Zachowanie i późniejsze usuwanie zależą od typu polityki, etykiety, wersji i hold. Nie usuwaj ręcznie PHL, nie zwalniaj hold dla odzyskania miejsca. Przy blokadzie usuwania witryny ustal wszystkie obowiązujące polityki i skonsultuj Compliance.

## 8. Licencje i role (5 min)
Patrz [macierz licencji](../licensing/M08_Purview_Matrix.md). Licencja administratora, użytkowników objętych funkcją i konfiguracja usługi to osobne warunki. Nie ucz, że E3/E5 automatycznie gwarantuje każdą funkcję. Weryfikuj konkretną funkcję i SKU przed zajęciami.

## Demonstracje (40 min)
- [Retention design](../demonstrations/DEMO-M08-01_RetentionDesign.md) – 15 min.
- [Audit](../demonstrations/DEMO-M08-02_Audit.md) – 15 min.
- [DLP simulation](../demonstrations/DEMO-M08-03_DLPSimulation.md) – 10 min.
Przygotuj zdarzenia i opcjonalne dopasowania przed zajęciami; nie obiecuj natychmiastowych wyników.

## Praktyka (55 min)
20 min: projekt etykiet, retencji i odpowiedzialności dla HR/IT/Finance. 15 min: analiza blokady usunięcia witryny i wzrostu PHL, bez zwalniania hold. 20 min: macierz DLP (positive/negative), dowody Audit i decyzja o wdrożeniu. Wynik: zakres, funkcja, właściciel, licencja, ryzyko, kontrola pozytywna, rollback albo jawna nieodwracalność.

## Pytania kontrolne
Czy etykieta witryny szyfruje wszystkie dokumenty? Czy delete po 3 latach może wygrać z retain 7 lat? Czy PHL jest backupem? Czy brak zdarzenia dowodzi braku działania? Czy Power Platform DLP wykrywa dane w pliku?

## Źródła
- https://learn.microsoft.com/en-us/purview/get-started-with-sensitivity-labels
- https://learn.microsoft.com/en-us/purview/sensitivity-labels-teams-groups-sites
- https://learn.microsoft.com/en-us/purview/retention
- https://learn.microsoft.com/en-us/purview/retention-policies-sharepoint
- https://learn.microsoft.com/en-us/purview/records-management
- https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-get-started
- https://learn.microsoft.com/en-us/purview/audit-search
- https://learn.microsoft.com/en-us/purview/audit-solutions-overview
- https://learn.microsoft.com/en-us/purview/edisc-hold-manage
- https://learn.microsoft.com/powershell/module/exchange/search-unifiedauditlog
- [Runbook](../troubleshooting/M08_Runbook.md)
