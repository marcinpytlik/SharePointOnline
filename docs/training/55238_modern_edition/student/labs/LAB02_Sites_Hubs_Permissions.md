# LAB02 – Sites, Hubs & Permissions

Phase 03C | Day 1 | 55 min | DRAFT; runtime NOT RUN.
Powiązanie: [M02](../../instructor/modules/M02_Sites_Hubs_Permissions.md), [Hub](../../instructor/demonstrations/DEMO-M02-01_Hub.md), [ACL](../../instructor/demonstrations/DEMO-M02-02_Permissions.md).

## Cel i warunki
Contoso potrzebuje portalu, witryn działowych i kontrolowanego dostępu. Zaliczone LAB00/LAB01; wyłącznie dedykowany tenant, zatwierdzone zasoby i role. Prowadzący przygotowuje Communication Sites LAB55238-M02-Portal, LAB55238-M02-HR, LAB55238-M02-ACL oraz Team Site LAB55238-M02-IT (z zatwierdzoną grupą, jeśli group-connected). Nie twórz dodatkowej grupy M365 bez zgody. LAB-OWNER zachowuje dostęp; A jest członkiem ACL i uprawnionym czytelnikiem HR, B czytelnikiem portalu i ACL, bez dostępu HR. Konta zwykłe, niezależne profile, brak dodatkowych grantów/linków; prowadzący weryfikuje to przed rozpoczęciem. Synchronizacja hub permissions wyłączona. Biblioteka LabDocuments w ACL początkowo dziedziczy, zawiera Test.txt. Żadnych danych rzeczywistych. [Safety](../00_Safety.md). STOP przy nieznanym zakresie, braku ownera, nieoczekiwanym dostępie, retencji lub braku rollbacku.

## 1. Preflight – 5 min
Zapisz stan początkowy: typy witryn, skojarzenia hub, grupy, dziedziczenie, dostęp A/B, zatwierdzony zakres. Sprawdź bezpośrednio Test.txt jako A i B: obaj czytają. HR: A czyta, B odmowa. Jeśli wyniki inne, BLOCKED; nie naprawiaj w ciemno. T01: baseline.

## 2. Typy witryn – 10 min
W Active sites prowadzący pokazuje przygotowane Portal, HR i IT. Uczestnik porównuje Communication Site z Team Site, sposób publikacji i członkostwo. W przypadku grupy M365 sprawdź członkostwo przez wspierany interfejs, bez zmiany. Zapisz wybór typu dla dwóch wymagań biznesowych. Tworzenie nowych witryn jest opcjonalne, wyłącznie w zatwierdzonym oknie; w podstawowym labie korzystamy z istniejących. T02: mapa witryn.

## 3. Hub i nawigacja – 10 min
Prowadzący w Active sites rejestruje wyłącznie przygotowany Portal jako hub, jeśli wcześniej nie był hubem i operacja jest zatwierdzona. Ogranicza osoby uprawnione do skojarzeń. Kojarzy HR oraz IT, zapisując poprzedni stan. Owner dodaje testowy link HR w nawigacji. Nie włączać synchronizacji hub permissions ani global navigation. Odczytaj skojarzenie w GUI; opcjonalnie Get-SPOSite -Identity z właściwym URL i HubSiteId oraz Get-SPOHubSite dla URL huba, nie dla HR. Po propagacji sprawdź HR bezpośrednim URL jako A/B; A czyta, B odmowa. Nie uznawaj widoczności linku za dowód dostępu. T03: skojarzenie i kontrola.

## 4. Dziedziczenie ACL – 10 min
W LAB55238-M02-ACL > LabDocuments > Library settings > Permissions for this document library. Potwierdź dziedziczenie, zachowaj baseline. Owner wybiera Stop Inheriting Permissions; usuwa wyłącznie przypisanie testowej grupy Visitors z biblioteki (nie z witryny). Zachowaj Owners i Members, nie modyfikuj ACL dokumentu. Jeśli B ma inne granty, zatrzymaj test i eskaluj. T04: stan przed/po i zakres zmiany.

## 5. External Sharing – 5 min
Właściwy administrator odczytuje tenant/site sharing w GUI lub w świeżym procesie Windows z zatwierdzonymi modułami:
```powershell
$adminUrl = Read-Host 'Approved lab admin root URL'
$siteUrl = Read-Host 'Approved LAB55238-M02-ACL URL'
.\docs\training\55238_modern_edition\scripts\Get-M02SitePolicy.ps1 -TenantAdminUrl $adminUrl -SiteUrl $siteUrl
```
Porównaj TenantSharingCapability, SiteSharingCapability, ConfiguredSharingCeiling. To limit konfiguracji, nie efektywna autoryzacja. Nie zmieniaj sharingu tenant/site, nie twórz linku Anyone, nie zapraszaj rzeczywistych gości. Test gościa tylko jako dodatkowe demo prowadzącego przy uprzedniej zgodzie; nie jest wymagany do LAB02. T05: raport i ograniczenia.

## 6. Kontrole A/B – 10 min
Otwórz bezpośredni URL witryny ACL i Test.txt w dwóch niezależnych profilach. A czyta oba; B nadal czyta witrynę, ale Test.txt odmowa. Sprawdź także HR: A czyta, B odmowa. Wypełnij [macierz oczekiwań](../data/LAB02_AccessMatrix.csv) w osobnym raporcie poza Git. T06: rzeczywisty wynik dla obu kont; nie nadawaj B praw w celu zaliczenia.

## 7. Rollback – 5 min
Owner przywraca dziedziczenie wyłącznie w bibliotece, która początkowo dziedziczyła i nie zawiera nowych wyjątków do zachowania. B ponownie czyta Test.txt. Prowadzący usuwa dodany link, odłącza wyłącznie skojarzenia dodane podczas ćwiczenia i wyrejestrowuje wyłącznie nowo zarejestrowany hub po sprawdzeniu zależności; jeżeli rollback wymaga propagacji, odnotuj NOT RUN dla nieukończonych kontroli i uzgodnij dalszy cleanup. Nie usuwaj witryn. Zachowaj zasoby wg rejestru. C01: stan przywrócony lub zatwierdzone odroczenie; E01: dowody UTC bez danych kont.
Odzyskiwanie usuniętej witryny pozostaje osobnym [demo prowadzącego](../../instructor/demonstrations/DEMO-M02-03_Restore.md), nie częścią 55 min; nie wykonuj Delete ani permanent delete w LAB02.

## Alternatywa offline
[LAB02 tabletop](../scenarios/LAB02_Offline.md). Runtime NOT RUN/BLOCKED, ocena koncepcyjna oddzielnie.

## Kryteria
| Test | Dowód | Pkt |
|---|---|---:|
| T01 | baseline i bezpieczeństwo | 20 |
| T02 | wybór witryn | 10 |
| T03 | skojarzenie i zakres nawigacji | 10 |
| T04 | kontrolowana zmiana ACL | 10 |
| T05 | limit sharingu | 5 |
| T06 | testy A/B przed i po | 25 |
| E01 | dowody i diagnostyka | 10 |
| C01 | rollback i kontrola | 10 |

75/100 i obowiązkowa bramka bezpieczeństwa. Oczekiwania CSV nie są dowodami runtime. Przy nieoczekiwanym ALLOW zatrzymaj lab i eskaluj. [Evidence](../templates/Evidence.md), [Runbook M02](../../instructor/troubleshooting/M02_Runbook.md).

## Pytania kontrolne
Czy hub nadaje ACL? Czy ukrycie linku chroni dokument? Czy B może czytać witrynę, ale nie bibliotekę? Czy tenant sharing ceiling wystarcza do ustalenia dostępu gościa?

## Źródła
Odziedziczone z M02, ponowna weryfikacja przed delivery: https://learn.microsoft.com/en-us/sharepoint/planning-hub-sites ; https://learn.microsoft.com/sharepoint/modern-experience-sharing-permissions ; https://learn.microsoft.com/en-us/sharepoint/external-sharing-overview .


## Instrukcja wykonawcza krok po kroku – Phase 03M

Nazwy GUI są angielskie; przy różnicach interfejsu użyj odpowiednika zatwierdzonego przez prowadzącego. Poniższe kroki uszczegóławiają zadania powyżej, nie dodają czasu ani praw. Runtime NOT RUN.

### Exercise 1 – Baseline i hub (T01–T03)
1. Otwórz zatwierdzone URL Portal, HR, IT, ACL; sprawdź konto. W A/B otwórz Test.txt i HR bezpośrednio, zapisz macierz przed zmianą.
2. Prowadzący: Microsoft 365 admin center > Show all > Admin centers > SharePoint > Sites > Active sites. Wyszukaj LAB55238-M02-Portal, zaznacz jeden wiersz, sprawdź URL i typ Communication Site.
3. Jeżeli nie jest hubem, w pasku poleceń wybierz Hub > Register as hub site. Nazwa Contoso Enterprise Portal; w polu osób mogących kojarzyć witryny wskaż wyłącznie zatwierdzonych ownerów. Nie pozostawiaj otwartego zakresu. Zapisz. Jeśli już hub, nie rejestruj ponownie.
4. W Active sites zaznacz HR > Hub > Associate with a hub > wybierz zatwierdzony Portal > Save; powtórz IT. Zapisz poprzednie asocjacje. Nie włączaj synchronizacji uprawnień.
5. Owner otwiera Portal, przy nawigacji wybiera Edit > Add link, Display name HR, URL zatwierdzonej witryny HR > OK > Save. Sprawdź link, następnie bezpośredni URL HR w A i B.
**Expected result:** HR i IT powiązane z hubem, A czyta HR, B nadal DENY.

### Exercise 2 – Zmiana ACL biblioteki (T04–T06)
1. Owner: otwórz ACL > LabDocuments > Settings (koło zębate) > Library settings (w razie potrzeby More library settings) > Permissions for this document library. Zapisz grupy i dziedziczenie.
2. Potwierdź dostęp ownera, A jako Member, B wyłącznie jako Visitor. Jeśli istnieją inne granty, STOP.
3. Wybierz Stop Inheriting Permissions > OK. Zaznacz wyłącznie przypisanie Visitors w bibliotece > Remove User Permissions > potwierdź. Nie usuwaj grupy z witryny.
4. W A/B otwórz bezpośrednio witrynę ACL i Test.txt. A ALLOW/ALLOW, B ALLOW/DENY. W HR A ALLOW, B DENY. Porównaj z macierzą CSV.
5. Prowadzący odczytuje Sharing w SharePoint admin center > Policies > Sharing oraz ustawienia wybranej witryny Active sites > Settings > More sharing settings (lub odpowiedni panel). Uruchom skrypt z sekcji 5, jeśli zatwierdzony. Nie klikaj Save.
**Expected result:** zmiana dotyczy wyłącznie biblioteki; sharing ceiling nie jest dowodem efektywnego dostępu.

### Exercise 3 – Rollback (C01/E01)
1. W uprawnieniach LabDocuments wybierz Delete unique permissions i potwierdź wyłącznie po sprawdzeniu, że nie ma nowych wyjątków do zachowania.
2. B ponownie otwiera Test.txt; oczekuj ALLOW, A nadal ALLOW.
3. Owner edytuje nawigację Portal i usuwa tylko dodany link. Prowadzący w Active sites przywraca poprzednie asocjacje HR/IT. Wyrejestruje hub tylko jeśli utworzony w tym labie i brak zależności.
4. Zapisz rzeczywiste wyniki przed/po i UTC. Nie usuwaj witryn. Jeśli propagacja trwa, odnotuj odroczony cleanup.

**Expected result:** dziedziczenie i dostęp B przywrócone, asocjacje i nawigacja zgodne z baseline lub odroczony cleanup udokumentowany.

Dokumentacja GUI: https://learn.microsoft.com/en-us/sharepoint/create-hub-site ; https://learn.microsoft.com/en-us/sharepoint/manage-sites-in-new-admin-center .
