# LAB03 – User Profiles & OneDrive Administration

Phase 03D | Day 1 | 35 min | DRAFT; runtime NOT RUN.
Powiązanie: [M03](../../instructor/modules/M03_UserProfiles_OneDrive.md), [Profiles](../../instructor/demonstrations/DEMO-M03-01_Profiles_Targeting.md), [Storage](../../instructor/demonstrations/DEMO-M03-02_OneDrive_Storage.md), [Offboarding](../../instructor/demonstrations/DEMO-M03-03_Offboarding.md).

## Cel i wymagania
Contoso planuje przekazanie dokumentacji odchodzącego pracownika. LAB00–LAB02, dedykowany tenant, A/B z provisionowanym OneDrive, testowa Communication Site LAB55238-M03-Profiles, syntetyczna strona, przygotowany link kierowany do grupy A (B nie jest członkiem), obaj mają Read do strony. A jest właścicielem osobnego syntetycznego pliku M03Share.txt w swoim OneDrive, B nie ma wcześniejszego dostępu. Zatwierdzony link Specific people z prawem odczytu wyłącznie dla B. Bez gości, Anyone links, zmian licencji, kont lub polityk. Prowadzący przygotowuje zasoby i sprawdza baseline. Role do odczytu profili i raportów przydzielone wcześniej; Reports.Read.All delegated wymaga uprzedniej zgody i odpowiedniej roli raportowej. [Safety](../00_Safety.md). STOP przy nieznanym tenantcie, dodatkowym grancie, błędnej tożsamości lub niemożności rollbacku.

## 1. Preflight – 5 min
Potwierdź konta A/B w oddzielnych profilach przeglądarki, przypisaną witrynę, syntetyczny plik, właściciela, brak dodatkowego dostępu B. B nie otwiera pliku przed udostępnieniem; nie używaj konta administratora do negatywnej kontroli. Sprawdź dostęp obu kont do strony docelowej. T01: baseline oraz granice ról.

## 2. Entra i User Profiles – 5 min
Prowadzący z odpowiednią rolą porównuje Department i Job title syntetycznego konta w Entra i SharePoint admin center > More features > User profiles > Manage User Profiles. Odnotuj źródło atrybutu i czas odczytu; rozbieżność nie dowodzi awarii synchronizacji. Nie zmieniaj atrybutów ani nie wymuszaj synchronizacji. T02: mapa źródeł i obserwacja.

## 3. Provisioning i Storage – 5 min
A otwiera własny wcześniej provisionowany OneDrive. Potwierdź poprawne konto, istnienie osobistej witryny i dostęp do pliku; nie wyprowadzaj URL wyłącznie z UPN. Omów quota, usage, Files On-Demand i różnicę między synchronizacją a backupem. Jeśli brak provisioningu, BLOCKED; prowadzący decyduje o osobnym przygotowaniu. Nie uruchamiaj masowego provisioningu. T03: stan i zakres.

## 4. Targeting i sharing A/B – 5 min
W przygotowanej nawigacji sprawdź: A widzi kierowany link, B nie widzi, obaj otwierają stronę bezpośrednim URL. Jeżeli propagacja nie zakończyła się, NOT RUN dla obserwacji linku. A udostępnia własny testowy plik B (Specific people, Can view, wyłącznie zatwierdzone konto wewnętrzne); B otwiera link w swojej sesji. Nie zmieniaj ustawień tenant/site. Jeśli polityka zabrania sharingu, BLOCKED. T04: obserwacje wg [macierzy](../data/LAB03_AccessMatrix.csv). Nie traktuj ukrytego linku jako ACL.

## 5. Raport OneDrive – 5 min
W świeżym procesie, przy zatwierdzonej roli i consent:
```powershell
$tenantId = Read-Host 'Approved lab tenant GUID'
$report = @( .\docs\training\55238_modern_edition\scripts\Get-M03OneDriveStorage.ps1 -TenantId $tenantId -Period D30 )
$report | Sort-Object ReportDate,SiteType | Format-Table
$report | Group-Object SiteType | ForEach-Object {
    $_.Group | Sort-Object ReportDate | Select-Object -Last 1
}
```
Sprawdź datę raportu i odświeżenia, typ witryny, bajty i GiB (1 GiB = 1073741824 bajtów). Raport jest szeregiem czasowym, nie sumuj dni jako bieżącego użycia. Nie sumuj agregatów zachodzących na siebie. Porównaj z portalem tylko dla zgodnego zakresu i okresu. Pusty raport/403/brak consent: BLOCKED, bez zwiększania praw. T05: interpretacja i ograniczenia.

## 6. Offboarding – 5 min (tabletop obowiązkowy)
Przeanalizuj [scenariusze](../scenarios/LAB03_Offboarding.md). Wskaż role, kolejność i bramki: zatwierdzenie HR, blokada logowania i odwołanie sesji zgodnie z polityką, identyfikacja danych i hold, decyzja o czasowym dostępie, przekazanie i walidacja, decyzja o licencji/usunięciu konta, odebranie dostępów i dowody. Nie opóźniaj blokady dla kopiowania. Nie wykonuj żadnej z tych zmian w tenantcie. T06: plan koncepcyjny, nie dowód runtime.

## 7. Cleanup i dowody – 5 min
A usuwa wyłącznie utworzony testowy link/grant; sprawdza Manage access i B ponownie próbuje bezpośredniego URL, A nadal czyta. Nie usuwaj istniejących grantów. Jeśli B nadal ma dostęp, STOP i eskalacja do ownera. Nie usuwaj kont ani OneDrive. Zakończ sesje, raport lokalnie poza Git. C01: rollback; E01: dowody UTC bez danych kont.
[Evidence](../templates/Evidence.md), [Runbook M03](../../instructor/troubleshooting/M03_Runbook.md).

## Alternatywa offline
[LAB03 tabletop](../scenarios/LAB03_Offline.md). Dane syntetyczne, osobna ocena koncepcyjna; runtime NOT RUN/BLOCKED.

## Kryteria
| Test | Dowód | Pkt |
|---|---|---:|
| T01 | baseline i bezpieczeństwo | 20 |
| T02 | profile i źródła | 10 |
| T03 | provisioning i storage | 10 |
| T04 | targeting i udostępnianie A/B | 25 |
| T05 | interpretacja raportu | 10 |
| T06 | plan offboardingu (tabletop) | 5 |
| E01 | dowody i diagnostyka | 10 |
| C01 | cleanup i kontrola dostępu | 10 |

75/100, bramka bezpieczeństwa obowiązkowa. T06 jest oceną koncepcyjną także w ścieżce runtime. Pozostałe testy runtime wymagają dowodów, a nie danych fixture.

## Źródła
Odziedziczone z M03, ponowna weryfikacja przed delivery: https://learn.microsoft.com/en-us/sharepoint/user-profile-sync ; https://learn.microsoft.com/en-us/graph/api/reportroot-getonedriveusagestorage?view=graph-rest-1.0 ; https://learn.microsoft.com/en-us/sharepoint/retention-and-deletion ; https://learn.microsoft.com/en-us/sharepoint/unlicensed-onedrive-accounts .
