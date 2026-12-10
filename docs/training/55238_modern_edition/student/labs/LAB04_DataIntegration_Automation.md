# LAB04 – Data Integration & Automation

Phase 03E | Day 2 | 45 min | DRAFT; runtime NOT RUN.
Powiązanie: [M04](../../instructor/modules/M04_DataIntegration_Automation.md), [Lists](../../instructor/demonstrations/DEMO-M04-01_Lists.md), [Approvals](../../instructor/demonstrations/DEMO-M04-02_Approvals.md), [Governance](../../instructor/demonstrations/DEMO-M04-03_Governance.md), [projekt 55215](../../../55215_automation_edition/07_Final_Project_Purchase_Request_Process.md).

## Cel i wymagania
Contoso automatyzuje wnioski zakupowe. LAB00–LAB03; dedykowany tenant, LAB55238-M04-Purchases, lista PurchaseRequests, przygotowany testowy flow i rejestr PurchaseDecisionLog, dedykowane środowisko Power Platform, zatwierdzone połączenia SPO i Approvals, LAB-MAKER i LAB-APPROVER. Prowadzący potwierdza licencje, data policies, adresatów i zgodę Graph. Bez zamówień rzeczywistych, płatności, zewnętrznych powiadomień lub zmian polityk. Flow ma być wyłączony przed przygotowaniem, uruchomienia rozliczone. Jeżeli nie ma przygotowanego i sprawdzonego flow, ścieżka offline; nie obiecujemy budowy od zera w 45 min. [Safety](../00_Safety.md).

## 1. Preflight – 5 min
Potwierdź właściciela, listę, GUID, środowisko, połączenia, testowego approvera z kontrolowanej konfiguracji (nie edytowalne pole wniosku), stan flow, zakres ACL. Zwykły czytelnik nie może edytować listy ani rejestru. Wniosek nie jest zaufanym źródłem decyzji; proces odczytuje stan z zatwierdzonego zakresu. STOP: obcy tenant, rzeczywiste dane, niezatwierdzony odbiorca, niedostępny rollback. T01: baseline.

## 2. Microsoft Lists – 10 min
Porównaj [kontrakt](../data/LAB04_ListContract.csv) z List settings. Ustal rzeczywiste internal names, nie zmieniaj nazw istniejących pól. Amount Currency PLN > 0, RequestStatus Choice: New, Pending, Approved, Rejected, Error; DecisionUtc Date and Time, DecisionComment multiple lines. Włącz wymagane pola i sprawdź regułę dodatniej kwoty. Widok New/Pending oraz indeks odpowiedniej kolumny. Indeks nie jest ACL. Prowadzący w świeżej sesji Graph, z wcześniej zatwierdzonym delegated Sites.Read.All (szeroki scope, nie nadawać doraźnie):
```powershell
$tenantId = Read-Host 'Approved lab tenant GUID'
$siteUrl = Read-Host 'Approved LAB55238-M04-Purchases URL'
$listId = Read-Host 'Approved PurchaseRequests GUID'
.\docs\training\55238_modern_edition\scripts\Get-M04ListSchema.ps1 -TenantId $tenantId -SiteUrl $siteUrl -ListId $listId
```
Sprawdź InternalName, DisplayName, TypeFacet, Required, Indexed, ReadOnly. Graph nie raportuje całej logiki biznesowej ani ACL; porównaj walidację i choices w GUI. Brak zgody: BLOCKED dla Graph. T02: kontrakt i odczyt.

## 3. Power Automate – 10 min
Przejrzyj [projekt flow](../scenarios/LAB04_FlowDesign.md) w przygotowanym środowisku. Trigger When an item is created; waliduj Amount > 0 i stan New w flow niezależnie od formularza. <=1000: Approved; >1000: Pending i Start and wait for an approval, odpowiedź Approve -> Approved, Reject -> Rejected. Brak odpowiedzi/nieznany outcome nie oznacza Approved. Zapisz DecisionUtc, DecisionComment i rejestr powiązany z elementem; Catch run-after failed/timed out, Error dla nieukończonej decyzji; jeśli zapis do SPO zawiedzie, diagnostyka w run history i ręczne uzgodnienie. Nie cofaj zatwierdzonej decyzji po awarii logowania bez analizy. Przed włączeniem flow potwierdź konfigurację i brak aktywnych testów; uruchamia tylko uprawniony maker. T03: mapa akcji i bezpieczna konfiguracja.

## 4. Testy – 10 min
Użyj [PurchaseRequests](../data/PurchaseRequests.csv) i [test cases](../data/LAB04_TestCases.csv). Dodaj po jednym nowym elemencie, unikatowy identyfikator testu, 300, 1000, 2500 (Approve), 5000 (Reject). Obserwuj status i run history; zatwierdzający odpowiada wyłącznie na własny test. Porównaj decyzję, komentarz, UTC, log. T04: cztery decyzje, wynik Pending oznacza NOT RUN dla końcowej kontroli.
T05: negatywna kontrola formularza dla 0 i -1 (nie zapisuj nieprawidłowego elementu); walidacja flow dla nieprawidłowych danych, timeout, powtórzenie i awaria logu jako tabletop, chyba że prowadzący ma oddzielny zatwierdzony harness. Nie omijaj walidacji, nie resubmituj zakończonych wniosków. Sam Status=New nie gwarantuje atomowości. Sprawdź również czytelnik bez prawa edycji.

## 5. Governance – 5 min
Odczytaj role owner/co-owner, użyte konektory, połączenia i data policies w zatwierdzonym zakresie. Tabletop: SharePoint Business, konektor X Non-business lub Blocked. Wyjaśnij ograniczenia kombinacji i ryzyko odejścia właściciela połączenia. Nie zmieniaj DLP, consent ani connection ownership. T06: decyzja go/no-go i uzasadnienie.

## 6. Cleanup i dowody – 5 min
Zatrzymaj nowe wnioski, sprawdź aktywne runy i approvals, rozlicz/anuluj wyłącznie własne testy zgodnie z uprawnieniami. Wyłącz tylko testowy flow po uzgodnieniu; wyłączenie nie anuluje automatycznie rozpoczętych runów. Jeżeli nadal Pending, oznacz cleanup BLOCKED/odroczony z ownerem i terminem. Zachowaj listę oraz rejestr do Capstone, nie usuwaj ich z aktywnym flow. E01: raport UTC, status, run history bez kont i sekretów; C01: kontrola zakończenia. [Evidence](../templates/Evidence.md), [Runbook M04](../../instructor/troubleshooting/M04_Runbook.md).

## Alternatywa offline
[LAB04 tabletop](../scenarios/LAB04_Offline.md). Bez logowania, oddzielna ocena koncepcyjna, runtime NOT RUN/BLOCKED.

## Kryteria
| Test | Dowód | Pkt |
|---|---|---:|
| T01 | baseline i bezpieczeństwo | 20 |
| T02 | kontrakt danych | 15 |
| T03 | konfiguracja flow | 10 |
| T04 | cztery testy decyzji | 20 |
| T05 | negatywna kontrola i analiza awarii | 5 |
| T06 | governance | 10 |
| E01 | dowody | 10 |
| C01 | cleanup | 10 |

75/100, bramka bezpieczeństwa obowiązkowa. T05 i T06 zawierają jawnie oznaczone zadania koncepcyjne; nie są dowodem działania mechanizmów odporności produkcyjnej.

## Źródła
Odziedziczone z M04; aktualność przed delivery: https://learn.microsoft.com/en-us/power-automate/limits-and-config ; https://learn.microsoft.com/en-us/power-platform/admin/wp-data-loss-prevention ; https://learn.microsoft.com/en-us/graph/api/list-list-columns?view=graph-rest-1.0 .
