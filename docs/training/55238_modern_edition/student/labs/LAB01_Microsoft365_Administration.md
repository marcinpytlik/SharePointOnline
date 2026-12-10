# LAB01 – Microsoft 365 Administration

Phase 03B | Dzień 1 | 30 min | DRAFT, runtime NOT RUN.
Powiązanie: [M01](../../instructor/modules/M01_Microsoft365_Administration.md), [Service Health](../../instructor/demonstrations/DEMO-M01-01_ServiceHealth.md), [Inventory](../../instructor/demonstrations/DEMO-M01-02_Inventory.md).

## Cel i scenariusz biznesowy
Firma Contoso otrzymuje zgłoszenie INC-LAB01: użytkownik nie może otworzyć portalu. Jako administrator ustal zakres incydentu, odczytaj stan usług, wykonaj zbiorczą inwentaryzację i zaproponuj dalsze działania. Nie zmieniaj uprawnień, ustawień ani licencji.

## Wymagania i STOP
Zaliczone [LAB00](LAB00_Preflight.md), dedykowany tenant, zatwierdzone role i MFA. Do Service Health potrzebna odpowiednia rola oraz zgoda delegated ServiceHealth.Read.All; do tenant inventory SharePoint Administrator lub zatwierdzony prowadzący. Windows i moduły zgodne z [Environment](../00_Environment.md). Zwykły uczestnik obserwuje odczyt prowadzącego lub analizuje fixture, zamiast uzyskiwać role. Nie akceptuj nowego consent samodzielnie. Brak uprawnień/zgody, zły tenant, dane rzeczywiste: STOP i BLOCKED. Stosuj [Safety](../00_Safety.md).

## 1. Role i odpowiedzialność – 5 min
Dopasuj minimalną rolę do odczytu Service Health, listy wszystkich witryn i lokalnego zarządzania biblioteką. Uzasadnij wybór; rozdziel uprawnienie do API od roli użytkownika. Nie przypisuj ról. Dowód T01: trzy decyzje i ich granice.

## 2. Centra administracyjne – 5 min
W zatwierdzonej sesji otwórz https://admin.microsoft.com i sprawdź kontekst organizacji. Zlokalizuj Health > Service health, Message center oraz SharePoint admin center > Active sites. Porównaj zakres tych widoków. Jeśli brak dostępu, prowadzący pokazuje widok albo użyj tabletop. Dowód T02: mapa narzędzi, bez zrzutów zawierających dane kont.

## 3. Service Health – 5 min
W osobnym świeżym procesie PowerShell, po potwierdzeniu zgody i roli, podstaw GUID przekazany przez prowadzącego (nie publikuj go):
```powershell
$tenantId = Read-Host 'Approved lab tenant GUID'
.\docs\training\55238_modern_edition\scripts\Get-M01ServiceHealth.ps1 -TenantId $tenantId
```
Skrypt odczytuje Graph v1.0, sprawdza tenant i Delegated, zwraca Service/Status; nie zapisuje tokenów. Porównaj stan SharePoint Online z GUI i odnotuj UTC. Jeśli brak wyników, 401/403 lub niezgodność, nie zwiększaj uprawnień. Dowód T03: stan usługi i ograniczenie interpretacji. ServiceOperational nie dowodzi dostępności konkretnej witryny.

## 4. Inwentaryzacja – 10 min
Nowy proces PowerShell na Windows. Zweryfikuj admin URL z prowadzącym i konto wybrane w przeglądarce:
```powershell
$adminUrl = Read-Host 'Approved lab SharePoint admin root URL'
$inventory = @( .\docs\training\55238_modern_edition\scripts\Get-M01SiteInventory.ps1 -TenantAdminUrl $adminUrl )
$inventory | Format-Table -AutoSize
$inventory | Measure-Object -Property SiteCount -Sum
$inventory | Measure-Object -Property StorageUsageMB -Sum
```
Porównaj z Active sites w zgodnym zakresie. Skrypt grupuje po Template, pomija osobiste witryny OneDrive i zwraca agregaty SiteCount/StorageUsageMB. Nie utożsamiaj StorageUsageMB z quota ani licencjonowanym storage. Wyniki GUI/API mogą różnić się zakresem i czasem. Dowód T04: agregaty, zakres, UTC, wyjaśnienie rozbieżności. Nie eksportuj adresów witryn.
Negatywna kontrola T05: uruchom inventory z syntetycznym niepoprawnym adresem (bez połączenia):
```powershell
.\docs\training\55238_modern_edition\scripts\Get-M01SiteInventory.ps1 -TenantAdminUrl 'https://example.invalid/'
```
Oczekuj odrzucenia przed Connect-SPOService. Na systemie innym niż Windows skrypt również odrzuca host; nie jest to dowód walidacji URL. Nie testuj cudzych tenantów.

## 5. Incydent i dowody – 5 min
Właściciel potwierdził istnienie portalu; jedno konto zgłasza odmowę dostępu, drugie otwiera portal. Zaproponuj kolejność testów: zakres wpływu, konto, URL, logowanie, ACL, polityki, klient; oddziel dowody od hipotez. Nie naprawiaj problemu przez eskalację uprawnień. Dowód T06: decyzja i właściciel kolejnego kroku, UTC.

## Alternatywa offline
[LAB01 tabletop](../scenarios/LAB01_Offline.md) wykorzystuje dwa syntetyczne CSV. Nie wymaga logowania. Zapisz osobno ocenę koncepcyjną i status BLOCKED/NOT RUN dla runtime.

## Kryteria zaliczenia
| Test | Oczekiwany dowód | Pkt |
|---|---|---:|
| T01 | role i bezpieczeństwo | 20 |
| T02 | poprawny wybór widoków i zakresu | 10 |
| T03 | odczyt health i interpretacja | 10 |
| T04 | agregacja i porównanie zakresów | 15 |
| T05 | kontrola negatywna przed połączeniem | 10 |
| T06 | pozytywna kontrola dostępu drugiego konta potwierdzona przez prowadzącego lub uczestnika w labie, wnioski incydentu | 15 |
| E01 | raport, UTC, ograniczenia | 10 |
| C01 | zakończenie sesji i brak zmian | 10 |

Próg 75/100, bramka bezpieczeństwa obowiązkowa. T06 runtime wymaga realnej pozytywnej kontroli w zatwierdzonym labie; sam opis scenariusza wystarcza wyłącznie do tabletop. Nie deklaruj zaliczenia runtime za fixture. Użyj [Evidence](../templates/Evidence.md).

## Troubleshooting i cleanup
401/403: sprawdź tenant, konto, scope, rolę i CA z prowadzącym; nie obchodź zabezpieczeń. Brak modułu lub parametru UseSystemBrowser: BLOCKED, nie przechodź na legacy auth. Pusty raport: sprawdź zakres; nie uznawaj za zdrowy stan. [Runbook M01](../../instructor/troubleshooting/M01_Runbook.md). Skrypty zamykają sesje; zamknij dedykowane procesy i nie zapisuj wyników w Git. Brak zmian tenantowych. Zachowaj zatwierdzone zasoby do LAB02.

## Pytania kontrolne
Czy SPO Administrator automatycznie czyta każdy dokument? Czym różni się Service Health od Message Center? Co obejmuje SiteCount? Czy brak awarii usługi wyklucza błąd ACL?

## Źródła
https://learn.microsoft.com/graph/api/serviceannouncement-list-healthoverviews?view=graph-rest-1.0
https://learn.microsoft.com/powershell/sharepoint/sharepoint-online/connect-sharepoint-online
https://learn.microsoft.com/powershell/module/sharepoint-online/get-sposite
Źródła odziedziczone z M01; ponowna weryfikacja przed delivery.


## Instrukcja wykonawcza krok po kroku – Phase 03M

Nazwy GUI są angielskie; przy różnicach interfejsu użyj odpowiednika zatwierdzonego przez prowadzącego. Poniższe kroki uszczegóławiają zadania powyżej, nie dodają czasu ani praw. Runtime NOT RUN.

### Exercise 1 – Sprawdź dostępność usług (T01–T03)
1. W profilu administratora labu otwórz https://admin.microsoft.com. Sprawdź konto i organizację w prawym górnym rogu.
2. W lewym menu wybierz Show all > Health > Service health. Wyszukaj SharePoint Online; otwórz szczegóły statusu, zanotuj stan, UTC i ewentualny identyfikator incydentu w prywatnym raporcie.
3. Przejdź do Health > Message center. Odczytaj przykładową zapowiedź zmiany; nie oznaczaj wiadomości ani nie zmieniaj preferencji. Rozróżnij zapowiedź i incydent.
4. W Show all > Admin centers > SharePoint otwórz Sites > Active sites. Porównaj zakres z Service health.
5. W świeżym procesie uruchom polecenie Service Health z sekcji 3. Wprowadź zatwierdzony GUID i wybierz właściwe konto w oknie logowania. Przy 403 przerwij; nie udzielaj consent.
**Expected result:** stan SharePoint Online z dwóch źródeł; brak awarii nie dowodzi dostępności portalu.

### Exercise 2 – Inwentaryzacja, incydent i cleanup (T04–T06)
1. W Active sites sprawdź dostępne kolumny i filtry. Nie eksportuj listy adresów.
2. W osobnym procesie uruchom blok Inventory z sekcji 4; wprowadź admin URL podany przez prowadzącego. Zapisz sumy SiteCount i StorageUsageMB oraz użyte filtry.
3. Uruchom podaną kontrolę z example.invalid; oczekuj odrzucenia przed połączeniem.
4. W profilach A/B otwórz zatwierdzony portal z identycznego URL, odnotuj rezultat każdego konta i UTC. Przy nieoczekiwanym dostępie STOP.
5. Zapisz hipotezę i następne działanie: jeśli usługa działa, a problem dotyczy jednego konta, skieruj do weryfikacji tożsamości/ACL, bez zmiany praw.
6. Zamknij procesy i sesję administratora; zapisz Evidence T01–T06/E01/C01 poza Git.
**Expected result:** agregat i decyzja diagnostyczna, żadnych zmian.
