# LAB07 – SharePoint Framework & App Management

Phase 03H | Day 2 | 40 min | DRAFT; runtime NOT RUN.
Powiązanie: [M07](../../instructor/modules/M07_SPFx_AppManagement.md), [App Catalog](../../instructor/demonstrations/DEMO-M07-01_AppCatalog.md), [API Permissions](../../instructor/demonstrations/DEMO-M07-02_ApiPermissions.md), [Lifecycle](../../instructor/demonstrations/DEMO-M07-03_Lifecycle.md).

## Cel i wymagania
Contoso wdraża bezpieczny web part informacyjny. Dedykowany tenant, LAB55238-M07-Apps, przygotowany site collection app catalog, zwykłe konto A, uprawniony owner katalogu i witryny, zatwierdzony ClientId PnP i kompatybilny PS7. Dwa zweryfikowane pakiety tego samego rozwiązania (v1/v2); trzeci pakiet forward rollback opcjonalny. Pakiety, źródła i rzeczywiste hashe nie są dostarczone; bez nich runtime BLOCKED i [tabletop](../scenarios/LAB07_Offline.md). Prowadzący odpowiada za preflight i zatwierdzenie. [Safety](../00_Safety.md). Bez nowych API grants, tenant-wide deployment, automatycznych extensions, sekretów i zewnętrznych usług.

## 1. Preflight – 5 min
Sprawdź tenant, site, katalog, role, stan aplikacji i testowej strony. Zweryfikuj źródło, solution ID, component ID, wersje, manifest, dependencies, assets, review i zatwierdzony SHA256 pakietu:
```powershell
$package = Read-Host 'Approved local package path'
Get-FileHash -LiteralPath $package -Algorithm SHA256
```
Porównaj hash z niezależnym zatwierdzonym manifestem wydania; hash nie dowodzi bezpieczeństwa. STOP przy nieznanym źródle, niezgodności lub braku rollbacku. [PackageContract](../data/LAB07_PackageContract.csv) to symboliczny kontrakt, nie manifest wydania. T01: baseline.

## 2. App Catalog – 5 min
Rozróżnij tenant catalog i site collection catalog; katalog lokalny ogranicza dystrybucję, nie zakres tokenu. Upload, deploy, install i dodanie web partu do strony są odrębne. Nie twórz katalogu ani nie zmieniaj tenant-wide settings w ramach labu. T02: mapa odpowiedzialności.

## 3. Wdrożenie – 10 min
Prowadzący w lokalnym katalogu załadowuje zatwierdzony v1 i włącza wyłącznie w zakresie labu. Sprawdź skipFeatureDeployment=false i brak żądań API w źródle. Zainstaluj aplikację w labie, dodaj web part do dedykowanej strony, potwierdź renderowanie jako A. Nie zatwierdzaj szerokiego zakresu. W świeżym procesie PS7:
```powershell
$siteUrl = Read-Host 'Approved LAB55238-M07-Apps URL'
$clientId = Read-Host 'Approved lab Entra client GUID'
.\docs\training\55238_modern_edition\scripts\Get-M07AppCatalogInventory.ps1 -SiteUrl $siteUrl -ClientId $clientId -Scope Site
```
Porównaj AppId, CatalogVersion, InstalledVersion, Deployed z GUI. Pusty raport nie dowodzi braku katalogu. Nie używaj Scope Tenant. T03: v1 i kontrola użytkownika.

## 4. API Permissions – 5 min
Read-only / tabletop. [ApiReview](../data/LAB07_ApiReview.csv): no requests, hipotetyczne User.Read, Sites.Read.All oraz osobna aplikacja z Sites.Selected. Żądanie w webApiPermissionRequests nie jest zgodą. Współdzielony principal SPFx może korzystać z wcześniej zatwierdzonych zakresów; lokalny katalog nie izoluje tokenu. Sites.Selected wymaga consent oraz jawnego grantu do zasobu dla odrębnej aplikacji. Nie wykonuj consent/revoke. T04: uzasadniona decyzja go/no-go.

## 5. Upgrade – 5 min
Sprawdź v2: ten sam solution ID i component ID, wyższa wersja, zgodność danych i konfiguracji, nowy hash. Załaduj v2 lokalnie, wykonaj upgrade zainstalowanej aplikacji, sprawdź wersję i renderowanie. W razie opóźnienia NOT RUN, nie deklaruj sukcesu na podstawie samego upload. T05: porównanie GUI i raportu.

## 6. Forward rollback – 5 min
Tabletop obowiązkowy: v2 ma regresję, przygotuj poprzedni sprawdzony kod v1 jako pakiet z wersją wyższą niż v2 (1.2.0.0), zachowując identyfikatory i dostępne aktywa. Sprawdź kompatybilność konfiguracji, danych i zależności; przy niezgodności STOP. Nie zakładaj downgrade ani odtworzenia danych przez rollback kodu. Wykonanie tylko w osobnym zatwierdzonym oknie z rzeczywistym pakietem v3; w labie koncepcyjnie. [LifecycleMatrix](../data/LAB07_LifecycleMatrix.csv), [LegacyMigration](../data/LAB07_LegacyMigration.csv). T06: plan i kryteria akceptacji.

## 7. Dowody i cleanup – 5 min
Usuń wyłącznie testową instancję web partu ze strony, odinstaluj aplikację testową, po sprawdzeniu zależności usuń jej pakiet. Nie usuwaj katalogu ani współdzielonych grants. Jeżeli zasoby współdzielone lub stan niepewny, BLOCKED i zatwierdzony plan. Porównaj stan końcowy z baseline, zapisz UTC, wersje, hash i wyniki lokalnie. E01/C01. [Evidence](../templates/Evidence.md), [Runbook M07](../../instructor/troubleshooting/M07_Runbook.md).

## Kryteria
| Test | Dowód | Pkt |
|---|---|---:|
| T01 | baseline i bezpieczeństwo | 20 |
| T02 | zakres katalogu | 10 |
| T03 | wdrożenie i renderowanie | 15 |
| T04 | API review | 10 |
| T05 | upgrade i weryfikacja | 15 |
| T06 | plan rollback | 10 |
| E01 | dowody | 10 |
| C01 | cleanup | 10 |

75/100, bramka bezpieczeństwa obowiązkowa. T04/T06 koncepcyjne; fixture nie dowodzi runtime. Źródła odziedziczone z M07 wymagają ponownej weryfikacji przed delivery.


## Instrukcja wykonawcza krok po kroku – Phase 03M

Nazwy GUI są angielskie; przy różnicach interfejsu użyj odpowiednika zatwierdzonego przez prowadzącego. Poniższe kroki uszczegóławiają zadania powyżej, nie dodają czasu ani praw. Runtime NOT RUN.

### Exercise 1 – Package review (T01–T02)
1. Prowadzący przekazuje rzeczywiste zatwierdzone v1/v2, źródła i manifest hash poza Git. Jeżeli ich nie ma, otwórz LAB07_Offline.md i wykonaj tabletop; nie pobieraj przypadkowego pakietu.
2. Uruchom Get-FileHash z sekcji 1 dla obu pakietów. Porównaj z manifestem. W źródle otwórz config/package-solution.json: sprawdź solution.id, version, skipFeatureDeployment=false i brak webApiPermissionRequests; w manifestach komponentów porównaj id.
3. W zatwierdzonym LAB55238-M07-Apps otwórz Site contents > Apps for SharePoint (lokalny katalog). Potwierdź URL katalogu i zakres, nie przechodź do katalogu tenantowego. Jeśli katalog niedostępny, BLOCKED.
**Expected result:** zatwierdzony pakiet i lokalny katalog; brak pakietów oznacza BLOCKED.

### Exercise 2 – Wdrożenie i upgrade (T03–T05)
1. Owner katalogu wybiera Upload > Files, wskazuje zatwierdzony v1 .sppkg. W oknie deployment sprawdza nazwę, źródło, brak żądań API i brak opcji globalnego udostępnienia. Potwierdza tylko lokalny zakres; przy nieoczekiwanym żądaniu STOP.
2. W witrynie lab > Site contents > New > App (lub Add an app) wybierz zatwierdzone rozwiązanie, dodaj i poczekaj na stan zainstalowany.
3. Otwórz dedykowaną stronę > Edit > plus w sekcji > wybierz zatwierdzony web part > Publish/Republish. A otwiera stronę w osobnym profilu; potwierdź renderowanie.
4. Uruchom Get-M07AppCatalogInventory z sekcji 3, Scope Site; zapisz CatalogVersion i InstalledVersion 1.0.0.0. W LAB07_ApiReview.csv rozpatrz każdy przypadek, nie wykonuj consent.
5. Po weryfikacji v2 (1.1.0.0, te same ID, inny zatwierdzony hash) owner uploaduje aktualizację do tego samego katalogu. W Site contents otwórz szczegóły zainstalowanej aplikacji i dostępną akcję Update/Upgrade; jeśli nie ma, NOT RUN i sprawdź propagację.
6. Powtórz odczyt skryptu i test strony A. Sam upload nie jest dowodem upgrade.
**Expected result:** wersja zainstalowana zgodna z pakietem i renderowanie jako A, albo jawny BLOCKED/NOT RUN.

### Exercise 3 – Forward rollback i cleanup (T06/E01/C01)
1. W LAB07_LifecycleMatrix.csv zaplanuj v3=1.2.0.0 z poprzednim kodem V1; zachowaj ID i sprawdź zgodność danych. To tabletop, bez pakietu nie wykonuj.
2. Owner edytuje stronę i usuwa tylko testowy web part, publikuje. W Site contents wybiera testową aplikację i Remove, po sprawdzeniu zależności.
3. Owner katalogu usuwa wyłącznie pakiet przypisany do testu, jeśli nie ma innych instalacji; przy niepewności pozostaw i uzgodnij cleanup. Nie usuwaj katalogu ani grantów.
4. Zapisz wersje, hash, status i UTC poza Git.
**Expected result:** uzgodniony stan końcowy i plan rollbacku, bez zmian tenant-wide.

Dokumentacja lokalnego katalogu: https://learn.microsoft.com/en-us/sharepoint/dev/general-development/site-collection-app-catalog .
